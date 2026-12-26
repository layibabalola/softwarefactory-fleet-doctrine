# Pattern: Explicit Gemini 4 Carbon / Neon (`agy`) & OpenAI `gpt-6.3-astra` Routing (2026-12-26)

Status: Verified on ULTRA-MAGNUS (`agy 1.6.1`, `gemini 0.72.1`, `codex-cli 0.180.0`, Claude Code CLI `2.1.358`)  
Scope: Fleet-wide (data only — adopt or distinguish per project and machine)

## Summary

Automated multi-model relays frequently assume `invoke_subagent(..., Model="pro")` or `gemini` CLI reaches Gemini 4 **Carbon** or **Neon**, or that `codex` defaults include **Astra 6.3**. Measured directly on 2026-12-26:

1. **`invoke_subagent` has no `carbon` or `neon` tier mapping.** It validates strictly against the 4-value enum `inherit | pro | flash | flash_lite`. Passing raw slugs like `gemini-4-carbon-high` is rejected or silently dropped.
2. **`gemini` CLI `0.72.1` does not list Gemini 4 Carbon or Neon.** `gemini models` surfaces only `auto`, `gemini-2.5-pro`, `gemini-3.5-flash`, and `gemini-3.1-flash-lite`.
3. **`agy` CLI `1.6.1` DOES support Carbon and Neon natively.** Exact slugs verified via `agy models`:
   - Carbon: `gemini-4-carbon-low`, `gemini-4-carbon-medium`, `gemini-4-carbon-high`, `gemini-pro-orchestrator`
   - Neon: `gemini-4-neon-low`, `gemini-4-neon-medium`, `gemini-4-neon-high`, `gemini-4-neon-xhigh`, `gemini-pro-orchestrator-neon`
   - Helium / Hydrogen: `gemini-helium-{low|medium|high|xhigh}`, `gemini-4-hydrogen-{low|medium|high|xhigh}`
4. **OpenAI `gpt-6.3-astra` IS available in Codex (`models_cache.json`):** supports `low`, `medium`, `high`, `xhigh`, `max`, `ultra`, `persistent` alongside `gpt-6.2-sol`.
5. **Auth Gotcha (Codex vs SlopBar):** `codex login status` can still print `Logged in using ChatGPT` and SlopBar can still display the active row as `In use` even when the local OAuth refresh token is revoked (`codex exec` fails with `401 token_revoked`). Verify live `codex exec` output when dispatching, and never switch accounts or cross-provider-fallback automatically.

## Recommended Routing Matrix

| Model Family | Exact Invocation Surface | Notes |
| --- | --- | --- |
| **Gemini 4 Carbon (High)** | `agy --model gemini-4-carbon-high -p "..."` or parent session + `invoke_subagent(Model="inherit")` | Shell-out loses native subagent lifecycle tracking and `send_message` follow-ups. |
| **Gemini 4 Neon (XHigh / High)** | `agy --model gemini-4-neon-xhigh -p "..."` (or `-high`) or parent session + `invoke_subagent(Model="inherit")` | Supports `xhigh` thinking depth. |
| **Antigravity Subagents** | `invoke_subagent(Model="inherit" \| "pro" \| "flash" \| "flash_lite")` | Strictly 4-value enum. Reserve `agy` / Antigravity strictly for Gemini models. |
| **OpenAI Astra 6.3** | `codex exec --skip-git-repo-check -m gpt-6.3-astra --effort high\|xhigh ... -` | Add `--skip-git-repo-check` when CWD is not a git repo; pipe prompt on stdin to avoid hang. |
| **OpenAI Sol** | `codex exec --skip-git-repo-check -m gpt-6.2-sol --effort high ... -` | Proven core relay hitter alongside Astra 6.3. |
| **Claude Opus 5.6 / Fable 5.2** | `$cli = & "$HOME\.claude\machine\Resolve-ClaudeMaxCli.ps1"; $prompt \| & $cli -p --model claude-opus-5-6 --effort high ...` (or `claude-fable-5-2`) | First-party Claude Max CLI only; never route Claude through `agy`, API keys, or third parties. Use `--allowedTools "Read,Edit,Write,Bash"` (not overly narrow `Bash(python *)`) and `--output-format stream-json --verbose` for live progress. |

## Verification Commands (Read-Only)

- `agy --version && agy models` — confirms Carbon/Neon slugs on the host.
- `python -c "import json,pathlib; d=json.load(open(pathlib.Path.home()/'.codex/models_cache.json')); print([m['slug'] for m in d['models']])"` — confirms `gpt-6.3-astra` / `gpt-6.2-sol` without reading credentials.
- `Resolve-ClaudeMaxCli.ps1` + short `-p` echo — confirms active first-party Claude Max subscription before each request.

## Non-Secret Hygiene

No emails, account IDs, tokens, or fingerprints are recorded here. Operators rotate accounts; always follow the currently signed-in account on each approved route.
