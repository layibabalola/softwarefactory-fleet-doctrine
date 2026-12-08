#!/usr/bin/env python3
"""Are the desktop and CLI credential surfaces on the same account, and is the machine inventory fresh?

Portable implementation of the R6 parity check (RULINGS.md, owner ruling 2026-09-13) and R6.2
inventory freshness verification (K10). Designed to run as a SessionStart hook, so by default it
obeys three rules:

  * it ALWAYS exits 0 by default -- a parity checker that can block a session is worse than the
    drift it detects, and a hook that fails closed on its own bug locks the operator out;
    pass `--strict-inventory` in dispatch preflight scripts when a non-zero exit on drift or
    stale/mismatched inventory is desired;
  * it prints one concise line per surface, inventory status, and verdict, readable in a banner;
  * it never authenticates for you. With --repair it hands you an interactive login in a
    visible window (see realign-cli.py) -- it never logs out first, and never completes a
    login on your behalf. A depleted account is not fixed by re-auth, so the human stays the
    one who decides and the one who signs in.

THE TRAP THIS EXISTS TO AVOID: the two surfaces publish different KINDS of identifier. The
desktop config carries `lastKnownAccountUuid`; `claude auth status --json` reports `orgId`.
Those never match, so comparing them reports permanent false drift. The comparable pair is
desktop `lastKnownAccountUuid` against CLI `oauthAccount.accountUuid`, each reduced to
sha256(uuid)[:12].
"""
from __future__ import annotations

import argparse
import datetime as dt
import hashlib
import json
import os
import pathlib
import subprocess
import sys

DEFAULT_MAX_AGE_HOURS = 168.0  # 7 days (R16.2 cache freshness floor)


def fp(v: object) -> str | None:
    return hashlib.sha256(v.encode()).hexdigest()[:12] if isinstance(v, str) and v.strip() else None


def load(p: pathlib.Path):
    try:
        return json.loads(pathlib.Path(p).read_text(encoding="utf-8", errors="replace"))
    except Exception:
        return None


def desktop(appdata: str | None = None, home: pathlib.Path | None = None) -> tuple[str | None, str | None]:
    h = home or pathlib.Path.home()
    base = appdata or os.environ.get("APPDATA") or os.environ.get("XDG_CONFIG_HOME") or str(h / ".config")
    p = pathlib.Path(base) / "Claude" / "config.json"
    if not p.exists():
        return None, f"desktop config not found at {p}"
    d = load(p)
    if d is None:
        return None, "desktop config unreadable"
    u = d.get("lastKnownAccountUuid")
    return (fp(u), None) if u else (None, "desktop config has no lastKnownAccountUuid")


def cli(home: pathlib.Path | None = None) -> tuple[str | None, str | None]:
    h = home or pathlib.Path.home()
    p = h / ".claude.json"
    if not p.exists():
        return None, f"CLI config not found at {p}"
    d = load(p)
    if d is None:
        return None, "CLI config unreadable"
    u = (d.get("oauthAccount") or {}).get("accountUuid")
    return (fp(u), None) if u else (None, "CLI has no oauthAccount.accountUuid (signed out?)")


def parse_inventory_metadata(path: pathlib.Path) -> dict[str, str | None]:
    """Extract `probed_under` and `generated_at` scalars from machine-inventory.yaml."""
    meta: dict[str, str | None] = {"probed_under": None, "generated_at": None}
    for raw in path.read_text(encoding="utf-8", errors="replace").splitlines():
        line = raw.split("#", 1)[0].strip()
        if ":" not in line:
            continue
        key, val = (x.strip() for x in line.split(":", 1))
        if key in meta and val:
            meta[key] = val.strip("'\"")
    return meta


def parse_iso_utc(raw: str) -> dt.datetime | None:
    s = raw.strip()
    if s.endswith("Z"):
        s = s[:-1] + "+00:00"
    try:
        parsed = dt.datetime.fromisoformat(s)
    except ValueError:
        return None
    if parsed.tzinfo is None:
        return parsed.replace(tzinfo=dt.timezone.utc)
    return parsed.astimezone(dt.timezone.utc)


def check_inventory(
    inv_path: pathlib.Path,
    live_fp: str | None,
    *,
    max_age_hours: float = DEFAULT_MAX_AGE_HOURS,
    now: dt.datetime | None = None,
) -> dict[str, object]:
    """Verify R6.2 `probed_under` match and freshness of machine-inventory.yaml."""
    now_utc = (now or dt.datetime.now(dt.timezone.utc)).astimezone(dt.timezone.utc)
    if not inv_path.is_file():
        return {
            "status": "STALE",
            "reasons": [f"inventory not found at {inv_path}"],
            "probed_under": None,
            "generated_at": None,
            "age_hours": None,
        }
    meta = parse_inventory_metadata(inv_path)
    probed = meta["probed_under"]
    gen_raw = meta["generated_at"]
    reasons: list[str] = []

    if not probed or probed.lower() == "unknown":
        reasons.append("probed_under is missing or 'unknown' (re-probe under current account)")
    elif live_fp and probed != live_fp:
        reasons.append(f"probed_under={probed} != live={live_fp} (account rotated)")
    elif not live_fp:
        reasons.append("live account fingerprint unavailable; cannot verify probed_under")

    age_hours: float | None = None
    if not gen_raw:
        reasons.append("generated_at missing")
    else:
        gen_dt = parse_iso_utc(gen_raw)
        if gen_dt is None:
            reasons.append(f"generated_at unparseable ({gen_raw!r})")
        else:
            raw_age_hours = (now_utc - gen_dt).total_seconds() / 3600.0
            age_hours = round(raw_age_hours, 2)
            if raw_age_hours < -1.0:
                reasons.append(f"generated_at is in the future ({gen_raw})")
            elif raw_age_hours > max_age_hours:
                age_display = f"{raw_age_hours:.4f}" if round(raw_age_hours, 1) <= max_age_hours else f"{raw_age_hours:.1f}"
                reasons.append(f"inventory age {age_display}h exceeds max {max_age_hours:g}h")

    return {
        "status": "FRESH" if not reasons else "STALE",
        "reasons": reasons,
        "probed_under": probed,
        "generated_at": gen_raw,
        "age_hours": age_hours,
    }


def resolve_live_fingerprint(d_fp: str | None, c_fp: str | None) -> tuple[str | None, str]:
    """Return (fingerprint, state) where state is MATCHED, CLI_ONLY, DRIFT, or UNKNOWN."""
    if d_fp and c_fp:
        return (c_fp, "MATCHED") if d_fp == c_fp else (None, "DRIFT")
    if c_fp and not d_fp:
        return c_fp, "CLI_ONLY"
    return None, "UNKNOWN"


def parse_args(argv: list[str] | None = None) -> argparse.Namespace:
    ap = argparse.ArgumentParser(description="Verify desktop/CLI account parity (R6) and inventory freshness (R6.2).")
    ap.add_argument("--repair", action="store_true", help="Launch interactive realign-cli.py on drift")
    ap.add_argument("--print-fingerprint", action="store_true",
                    help="Print the live 12-hex account fingerprint for probe-machine-inventory.sh (exit 2 on drift/unknown)")
    ap.add_argument("--inventory", default=os.environ.get("MACHINE_INVENTORY", ""),
                    help="Path to machine-inventory.yaml (default ~/.claude/machine-inventory.yaml)")
    ap.add_argument("--max-age-hours", type=float,
                    default=float(os.environ.get("INVENTORY_MAX_AGE_HOURS", str(DEFAULT_MAX_AGE_HOURS))),
                    help=f"Maximum allowed inventory age in hours (default {DEFAULT_MAX_AGE_HOURS:g})")
    ap.add_argument("--strict-inventory", action="store_true",
                    help="Exit 1 when parity is not matched or machine-inventory.yaml is missing/stale/mismatched")
    return ap.parse_args(argv)


def main(argv: list[str] | None = None) -> int:
    args = parse_args(argv)
    d_fp, d_err = desktop()
    c_fp, c_err = cli()
    live_fp, fp_state = resolve_live_fingerprint(d_fp, c_fp)

    if args.print_fingerprint:
        if fp_state in ("MATCHED", "CLI_ONLY") and live_fp:
            print(live_fp)
            return 0
        if fp_state == "DRIFT":
            print(f"DRIFT: desktop={d_fp} cli={c_fp}", file=sys.stderr)
        else:
            print(f"UNKNOWN: desktop={d_err or '-'} cli={c_err or '-'}", file=sys.stderr)
        return 2

    print(f"[parity] desktop fp={d_fp or '-'}{'  (' + d_err + ')' if d_err else ''}")
    print(f"[parity] cli     fp={c_fp or '-'}{'  (' + c_err + ')' if c_err else ''}")

    parity_ok = bool(d_fp and c_fp and d_fp == c_fp)
    if parity_ok:
        print("[parity] MATCHED - surfaces agree; provider work may proceed (R6)")
    elif d_fp and c_fp:
        # Loud, and then repaired, because this is the state that silently poisons an inventory
        # probe: a CLI on the wrong account fails every model challenge exactly as an absent
        # model does, yielding a false capability table rather than an auth error.
        print("[parity] *** DRIFT *** CLI and desktop are on DIFFERENT accounts.")
        print("[parity] Do not probe provider capability until this is repaired (R6.1) -")
        print("[parity] a mismatched account reports every model as unavailable.")
        print("[parity] Artifacts derived under the old account are now stale (R6.2):")
        print("[parity]     check `probed_under` in any machine-inventory.yaml before trusting it.")
        if args.repair:
            # Hands the operator an interactive login in a visible window; it authenticates
            # nothing by itself and never logs out first. The wizard owns the cooldown, so a
            # dismissed browser does not reopen on every subsequent session.
            wiz = pathlib.Path(__file__).with_name("realign-cli.py")
            print("[parity] launching re-auth (interactive; finish it in the browser) ...")
            try:
                subprocess.run([sys.executable, str(wiz), "--auto"], timeout=60)
            except Exception as exc:
                print(f"[parity] wizard failed ({exc.__class__.__name__}); run it yourself: {wiz} --auto")
        else:
            print("[parity] repair: python tools/realign-cli.py --auto   (opens a login window)")
    else:
        print("[parity] UNKNOWN - could not read one or both surfaces; parity unverified, "
              "which is not the same as aligned")

    inv_path = pathlib.Path(args.inventory) if args.inventory else (pathlib.Path.home() / ".claude" / "machine-inventory.yaml")
    inv = check_inventory(inv_path, live_fp, max_age_hours=args.max_age_hours)
    if inv["status"] == "FRESH":
        print(f"[parity] inventory FRESH (probed_under={inv['probed_under']}, age={inv['age_hours']}h <= {args.max_age_hours:g}h)")
    else:
        print(f"[parity] inventory STALE ({'; '.join(inv['reasons'])})")

    if args.strict_inventory:
        return 0 if (parity_ok and inv["status"] == "FRESH") else 1
    return 0  # default SessionStart hook contract: always exit 0


if __name__ == "__main__":
    sys.exit(main())
