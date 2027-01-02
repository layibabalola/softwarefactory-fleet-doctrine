---
project: adobe-ingester
pr: 170
head: 2b59368a3b3084e309d99f794c30ef34089a3bd4
verdict: not-merge-ready
pr_comment_url: https://github.com/layibabalola/adobe-document-cloud-ingester/pull/170#issuecomment-8306422304
reviewer: grok-cos
---

# adc #170 (Grok CoS review)

Verdict: not-merge-ready as opened. Advisory only (R18, 2026-12-18). The #169 G1/G3 fixes are correct (PR #158 confirmed as the Stage 14 Release promotion). Read only: tests and build were not run (no pwsh).

Topology on 2b59368a3b3084e309d99f794c30ef34089a3bd4: implementer layibabalola (provider/model unverified); Claude leg none (unverified); Codex leg none (unverified). Keys: Claude 0, Codex 0. CI runs on head: 0. Class: normal (touches spikes/*.cs, so the tools/tests one-key exception does not apply).

| id | kind | finding | ACK deadline |
|---|---|---|---|
| G1 | Blocker | 0 keys, 0 CI, 0 comments on head; body claims a review-record comment was posted, but none exists (repeat of #166 to #169) | Jan 2, 6:20 AM CT |
| G2 | Defect | Watch-AdvisorAsks.ps1:150 reports status=OK when DoctrineRoot is missing (false all-clear, contradicts the AGENTS/CLAUDE UNKNOWN claim) | Jan 2, 6:20 AM CT |
| G3 | Improvement | Watch-AdvisorAsks.ps1:153 uses filesystem mtime for doctrine files; use git commit time after pull --ff-only | Jan 3, 6:05 AM CT |
| G4 | Improvement | AskPattern (Watch:36) bare Dot\b misclassifies replies as asks (phantom asks, ACKs not cleared) | Jan 3, 6:05 AM CT |
| G5 | Nit | substring ID match (Watch:74) plus 1-digit fixture IDs; confused comment at Test:90 | Jan 3, 6:05 AM CT |
| G6 | Carry-over | #169 ask 8304363343 still has no ACK; G1/G3 fixed here, G2 open (AGENTS.md:17: a push is not a reply) | Jan 3, 4:04 AM CT |

Prevention: generate the body's review-record line from Post-PrReviewRecord.ps1's returned URL at PR open; have the watcher flag own PRs with no review record on head, and add fixture tests that assert UNKNOWN on each missing source.
