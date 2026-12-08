# Ruling candidate: zero-overlap proof preservation across rebases R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: Adobe Document Cloud Ingester (`adobe-ingester`) post-PR #97 / PR #98 rebase-invalidation audit (with independent adversarial review), 2026-12-07..08.

Relationship to existing doctrine: **extends** `specs/fleet-factory-kernel/profiles/code.md` (`Subject identity` and `Acceptance evidence`) and `ruling-candidates/merge-gate-requires-tip-scoped-legs-r1.md`; **complements** `ruling-candidates/kernel-prose-separation-and-proportional-keys-r1.md`; **preserves** R3 (cross-family independence), R18.3(d) (merged-tree verification), and exact-tip binding on changed surfaces; **supersedes** none. (Checked via `git grep -i -E "zero.overlap|patch.id|rebase|proof.preserv|heavy.slot|ticket.pack|blast.radius" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `d1160bea`.)

## The gap (measured in `adobe-ingester`, 2026-12-07..08)

On `adobe-product`, three completed branches (`PR-A` `fdbccff`, `2a` `6f898af`, `U-min` `cca4e81`) had already accumulated green Codex reviews, mutant campaigns, and multi-thousand-test Debug/Release runs on base `39f2e45`. When PR `#97` (`6266540`, `pathgate-handlewalk`) merged to `main` touching zero overlapping files, every queued branch was invalidated simultaneously because:

1. **Copy-pasted proof scripts hardcoded the old base SHA and skip counts:** 314 `.ps1` proof scripts (8 `leg.ps1`, 25 `mutants-*.ps1`) hardcoded `39f2e45`, `SD18a_`, and old Release surface hashes; PR `#97` added 3 environment-conditional skips (`PGH_K08/F14b/F14c`), breaking all 3 branches at once.
2. **Legacy non-overlapping shards were re-burned on every `#if DEBUG` rebase:** Re-running the 36-minute legacy `other` shard (2,339 non-`AcquireNext` tests) on intermediate `#if DEBUG` branches with byte-identical Release assemblies (`AdobeSessionSpike.dll` SHA-256 unchanged) and zero file overlap against `main` burned hours of scarce `Global\HeavySlot` capacity while proving zero new risk.
3. **Byte-identical rebases lost prior proof credit:** Rebasing `2a` (`b3f71d4`, `git patch-id --stable = d25fae981fa84d4463d6ec766b4e7aa87a1908a6`) and `U-min` (`7587eb6`, `git patch-id --stable = cf79351ec3d023cd4119dce0ae19f66fa14a2b67`) onto PR `#98` (`d34f0e67`) produced zero conflict and identical patch IDs, yet naive tip-only gates treat every rebase as an unverified rewrite.

## Proposed rule

1. **Zero-overlap proof carry-forward on clean rebase:** When a branch rebases onto a new `origin/main` tip and mechanically proves all four conditions:
   - `git patch-id --stable` of every carried commit is byte-identical before and after rebase;
   - changed file sets between `old_base..new_base` and `new_base..HEAD` are strictly disjoint (including shared build/project files);
   - compiled Release surface hashes (when the branch is `#if DEBUG`-only or non-shipping) are byte-identical to `new_base`; and
   - targeted/affected test shards + Release build/surface parity pass at the exact new tip `HEAD`,
   then **unrelated legacy test shards** (e.g., 36-minute legacy suites disjoint from the touched subsystem) MAY carry forward from the last verified main-equivalent run on intermediate PRs, provided the full suite runs at the subsystem's integration/activation gate (e.g., before flipping a live feature switch or shipping Release bits).
2. **No hardcoded base SHAs or skip lists in proof runners:** Per-PR verification scripts MUST derive the comparison base dynamically from `git merge-base HEAD origin/main` and read baseline skip/surface manifests from the base tree rather than copy-pasting SHA literals across branches.
3. **Collapse stacked unmerged sub-slices before merge:** Independent unmerged branches targeting the same unwired feature behind a single activation flag SHOULD be consolidated into a single review/proof/merge unit rather than rebasing and re-gating 3–4 separate intermediate PRs serially through a contended slot.

## Close condition

Steward adjudicates alongside `kernel-prose-separation-and-proportional-keys-r1.md` and `merge-gate-requires-tip-scoped-legs-r1.md`; adopting boards replace per-PR hardcoded proof scripts with a parameterized `merge-base`-derived runner and record exact `patch-id` + disjointness + Release surface hash checks in their merge receipts whenever a legacy shard is deferred on an intermediate `#if DEBUG` PR.
