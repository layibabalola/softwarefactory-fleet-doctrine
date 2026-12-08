#!/usr/bin/env bash
# Derive this machine's provider inventory by DISPATCHING to each candidate model,
# not by asserting a table. Writes ~/.claude/machine-inventory.yaml.
#
# Why probe rather than declare: a model id that has been retired or mistyped still
# answers -- the CLI returns an unrecognized-model error, on stdout, at a byte count
# LARGER than a real reply. Neither exit code nor output size separates a live model
# from a dead one. Asking for a fixed token and requiring exactly it does.
#
# Usage: probe-machine-inventory.sh [--dry-run] [--print-config] [--allow-unknown-parity]
set -u

DRY=0
PRINT_CONFIG=0
ALLOW_UNKNOWN_PARITY=0
for arg in "$@"; do
  case "$arg" in
    --dry-run) DRY=1 ;;
    --print-config) PRINT_CONFIG=1 ;;
    --allow-unknown-parity) ALLOW_UNKNOWN_PARITY=1 ;;
  esac
done

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUS_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
DEST="${MACHINE_INVENTORY:-$HOME/.claude/machine-inventory.yaml}"
SENTINEL="INVENTORY-OK"

PYTHON_BIN="${PYTHON_BIN:-}"
if [ -z "$PYTHON_BIN" ]; then
  if command -v python3 >/dev/null 2>&1; then PYTHON_BIN="python3"
  elif command -v python >/dev/null 2>&1; then PYTHON_BIN="python"
  fi
fi

# Resolve Codex tier slugs dynamically via cli-currency.py --resolve (R13.3/R16.2),
# falling back to policy/model-posture.json (never hardcoded retired 5.6 IDs).
resolve_codex_tier() {
  local tier=$1 fallback=$2 resolved=""
  if [ -n "$PYTHON_BIN" ] && [ -f "$SCRIPT_DIR/cli-currency.py" ]; then
    resolved="$("$PYTHON_BIN" "$SCRIPT_DIR/cli-currency.py" --resolve "$tier" 2>/dev/null | tr -d '\r\n')"
  fi
  if [ -z "$resolved" ] && [ -n "$PYTHON_BIN" ] && [ -f "$BUS_ROOT/policy/model-posture.json" ]; then
    resolved="$("$PYTHON_BIN" -c '
import json, sys
p = json.load(open(sys.argv[1], encoding="utf-8")).get("providers", {}).get("codex", {})
tier = sys.argv[2]
for entry in p.values():
    if isinstance(entry, dict) and entry.get("tier") == tier and entry.get("resolved_2026_10_22"):
        print(entry["resolved_2026_10_22"])
        break
' "$BUS_ROOT/policy/model-posture.json" "$tier" 2>/dev/null | tr -d '\r\n')"
  fi
  printf '%s' "${resolved:-$fallback}"
}

# Auto-derive the live account fingerprint (R6.1/R6.2) so probed_under never silently defaults to unknown.
resolve_probe_identity() {
  local out="" rc=0 id_lower=""
  if [ -n "${PROBE_IDENTITY:-}" ]; then
    id_lower="$(printf '%s' "$PROBE_IDENTITY" | tr '[:upper:]' '[:lower:]')"
    if [ "$id_lower" = "unknown" ] && [ "$ALLOW_UNKNOWN_PARITY" != 1 ]; then
      echo "REFUSE (R6.2): PROBE_IDENTITY is 'unknown'; refusing to overwrite machine-inventory.yaml with probed_under: unknown (pass --allow-unknown-parity or set PROBE_IDENTITY=<fp>)." >&2
      return 2
    fi
    printf '%s' "$PROBE_IDENTITY"
    return 0
  fi
  if [ -n "$PYTHON_BIN" ] && [ -f "$SCRIPT_DIR/check-account-parity.py" ]; then
    out="$("$PYTHON_BIN" "$SCRIPT_DIR/check-account-parity.py" --print-fingerprint 2>&1)"
    rc=$?
    if [ "$rc" -eq 0 ] && [ -n "$out" ]; then
      printf '%s' "$(printf '%s' "$out" | tr -d '\r\n')"
      return 0
    fi
    if printf '%s' "$out" | grep -q '^DRIFT:'; then
      echo "REFUSE (R6.1): desktop and CLI accounts are drifted ($out); align accounts before probing inventory." >&2
      return 2
    fi
  fi
  if [ "$ALLOW_UNKNOWN_PARITY" = 1 ]; then
    printf '%s' "unknown"
    return 0
  fi
  echo "REFUSE (R6.2): account parity is UNKNOWN (${out:-check-account-parity.py unavailable}); refusing to overwrite machine-inventory.yaml with probed_under: unknown (pass --allow-unknown-parity or set PROBE_IDENTITY=<fp>)." >&2
  return 2
}

# R13.3/R16.1: Claude dispatches by family alias (never retired literal version pins);
# Codex resolves current tier slugs dynamically. Both remain env-overrideable.
CLAUDE_MODELS="${CLAUDE_MODELS:-opus:opus sonnet:sonnet haiku:haiku fable:fable}"
if [ -z "${CODEX_MODELS:-}" ]; then
  SOL_ID="$(resolve_codex_tier sol gpt-6.1-sol)"
  LUNA_ID="$(resolve_codex_tier luna gpt-6-luna)"
  ASTRA_ID="$(resolve_codex_tier astra gpt-6-astra)"
  CODEX_MODELS="sol:${SOL_ID} luna:${LUNA_ID} astra:${ASTRA_ID}"
fi

RESOLVED_IDENTITY="$(resolve_probe_identity)"
IDENTITY_RC=$?
if [ "$IDENTITY_RC" -ne 0 ]; then
  exit "$IDENTITY_RC"
fi

if [ "$PRINT_CONFIG" = 1 ]; then
  echo "probed_under: $RESOLVED_IDENTITY"
  echo "claude_models: $CLAUDE_MODELS"
  echo "codex_models: $CODEX_MODELS"
  exit 0
fi

WORK="$(mktemp -d)"; trap 'rm -rf "$WORK"' EXIT
printf 'Reply with exactly this and nothing else: %s\n' "$SENTINEL" > "$WORK/ask"

probe() {  # family nickname id
  local fam=$1 nick=$2 id=$3
  local codex_cmd="codex"
  # On Windows, the bash shim for codex is broken (TRAP: npm bash shim for codex).
  # Use codex.cmd (PowerShell native) instead of codex (bash shim).
  if [[ "$OSTYPE" == "msys" || "$OSTYPE" == "mingw"* || "$OSTYPE" == "win32" ]] || uname -s | grep -qi "MINGW"; then
    codex_cmd="codex.cmd"
  fi
  if [ "$fam" = claude ]; then
    timeout 120 claude -p --model "$id" < "$WORK/ask" > "$WORK/$fam.$nick" 2>&1
  else
    timeout 180 $codex_cmd exec -m "$id" -s read-only --skip-git-repo-check \
      -o "$WORK/$fam.$nick" - < "$WORK/ask" > /dev/null 2>&1
  fi
  # Anchored, whole-line match. An unanchored grep accepts the token wherever it appears --
  # including inside an echoed prompt or an error that quotes the instruction -- which would
  # verify a model that never answered.
  grep -qx "$SENTINEL" "$WORK/$fam.$nick" 2>/dev/null && echo "$nick:$id:VERIFIED" \
    || echo "$nick:$id:UNVERIFIED"
}

echo "probing (parallel) ..." >&2
for pair in $CLAUDE_MODELS; do probe claude "${pair%%:*}" "${pair##*:}" > "$WORK/r.claude.${pair%%:*}" & done
for pair in $CODEX_MODELS;  do probe codex  "${pair%%:*}" "${pair##*:}" > "$WORK/r.codex.${pair%%:*}"  & done
wait

emit_family() {  # family  auth_probe  invoke
  local fam=$1
  local n_ok=0 lines=""
  for f in "$WORK"/r.$fam.*; do
    [ -e "$f" ] || continue
    IFS=: read -r nick id state < "$f"
    if [ "$state" = VERIFIED ]; then
      lines="$lines      $nick: $id"$'\n'; n_ok=$((n_ok+1))
    else
      lines="$lines      # $nick: $id   # UNVERIFIED -- not dispatchable"$'\n'
    fi
  done
  [ "$n_ok" -gt 0 ] && echo "    available: true" || echo "    available: false"
  echo "    models:"
  printf '%s' "$lines"
}

{
  echo "# Derived by tools/probe-machine-inventory.sh -- every id below answered a sentinel"
  echo "# challenge on this machine. Commented ids did not; they are not dispatchable."
  echo "# Re-run after a CLI upgrade or account rotation."
  echo "generated_at: $(date -Iseconds)"
  # Stamp the identity this inventory was derived UNDER (R6.2), auto-derived from
  # tools/check-account-parity.py --print-fingerprint unless overridden via PROBE_IDENTITY.
  echo "probed_under: ${RESOLVED_IDENTITY}   # auto-derived via check-account-parity.py (override with PROBE_IDENTITY=<fp>)"
  echo "host_cores: ${NUMBER_OF_PROCESSORS:-$(nproc 2>/dev/null || echo unknown)}"
  echo "agents_max: $(( ${NUMBER_OF_PROCESSORS:-4} / 2 ))"
  echo "providers:"
  echo "  claude:"
  echo "    cli_path: claude"
  echo "    auth_probe: \"python tools/check-cli-auth.py\""
  echo "    invoke: \"claude -p --model <id> --permission-mode plan --add-dir <repo> < <prompt-file>\""
  emit_family claude
  echo "  codex:"
  echo "    cli_path: codex"
  echo "    auth_probe: \"codex login status\""
  echo "    invoke: \"codex exec -m <id> -s read-only -C <repo> -o <out> - < <prompt-file>\""
  emit_family codex
} > "$WORK/inventory.yaml"

echo "--- derived ---"
cat "$WORK/inventory.yaml"

# Refuse to write an inventory in which nothing verified. On a box where the shell lacks
# `timeout`, or the CLIs are absent, or auth is dead, every probe fails the same way a
# genuinely-unavailable model does -- and an all-false inventory written from that state is
# indistinguishable from an honest one. Fail loudly instead; a missing file is a better
# signal than a confident empty one.
if ! grep -qE '^      [a-z]+: [a-z0-9.-]+$' "$WORK/inventory.yaml"; then
  echo "--- REFUSING TO WRITE: zero models verified ---" >&2
  echo "    Every probe failed. Check: CLIs on PATH, auth (\`codex login status\`," >&2
  echo "    \`python tools/check-cli-auth.py\`), and that this shell has \`timeout\`." >&2
  exit 3
fi

if [ "$DRY" = 1 ]; then
  echo "--- dry run: $DEST not written ---"
else
  if [ "$ALLOW_UNKNOWN_PARITY" != 1 ] && { [ -z "$RESOLVED_IDENTITY" ] || [ "$(printf '%s' "$RESOLVED_IDENTITY" | tr '[:upper:]' '[:lower:]')" = "unknown" ]; }; then
    echo "--- REFUSING TO WRITE $DEST: probed_under is '${RESOLVED_IDENTITY:-empty}' (pass --allow-unknown-parity or set PROBE_IDENTITY=<fp>) ---" >&2
    exit 2
  fi
  mkdir -p "$(dirname "$DEST")"
  cp "$WORK/inventory.yaml" "$DEST"
  echo "--- wrote $DEST ---"
fi
