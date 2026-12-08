# Ruling candidate: decoupled real-footage GUI dogfood gate before release cut R1

Status: **PROPOSED ONLY — NOT YET A RATIFIED RULING OR PROJECT RUNTIME AUTHORITY.** It grants no runtime authority and changes no board's posture until ratified and adopted per Law 1.

Origin: MLV-App RC1 (`ac6c2a68c213`) live owner smoke test and multi-clip diagnostic sweep, 2026-12-08.

Relationship to existing doctrine: **extends** `ruling-candidates/ui-health-is-rendered-content-r1.md` and `ruling-candidates/acceptance-indistinguishability-needs-arms-differ-witness-r1.md` (requires an integrated multi-clip real-input GUI smoke gate before declaring a user-facing release ready); **distinguishes** per-PR unit/static CI gates (shows why 100% green unit tests and 24 adversary rounds still ship severe user-facing regressions without integrated dogfooding); **supersedes** none. (Checked via `git grep -i -E "merge.queue|little.s.law|control.plane|release.freeze|dogfood.gate|real.footage" -- RULINGS.md README.md ruling-candidates/` on `softwarefactory-fleet-doctrine` `266efb8f`.)

## The gap (measured in MLV-App, 2026-12-08)

A factory can achieve `53/53` green CI checks, `4.8M+` passing C++ unit assertions, and `15/15` dual-family K6 approvals — and still ship multiple P0/P1 user-facing defects on the very first real user session ("Unit-Test Mirage"):

When MLV-App assembled a decoupled 11-PR release candidate (`ac6c2a68c213`) early and put it in front of the owner with a real 66-clip multi-clip session on a 4K HDR RTX 4090 workstation, **five concrete end-user bugs surfaced within minutes** — none caught by isolated per-PR unit tests:
1. **Cross-clip session state leak (P0):** `MainWindow::initCutInOut(int frames)` fed the *previous* clip's `spinBoxCutOut` into `normalizeCutRange(..., newFrames)`, silently truncating every longer clip clicked after a shorter clip in a multi-clip session.
2. **CLI-only feature gap (P0):** `RAW-LEVELS-AUTO-DETECT-1` (`#1008`) was 100% green in CLI `--batch` (auto-correcting `26/66 = 39%` of real clips' bogus camera black/white headers in ~150 ms), but GUI clip-open wiring had been deferred out of the PR — leaving interactive playback with `+126 DN` black-level corruption and severe color banding on real night Dual-ISO footage.
3. **Real-input calibration blind spot (P1):** `DebayerAdvisor` (`#1016`) returned early on Dual-ISO clips (`Confidence::Low`, `dual-iso-uncalibrated`) before checking noise/ISO, so it never switched noisy night Dual-ISO clips to `LMMSE` despite Dual-ISO being the user's primary format.
4. **Real-hardware display/HDR regression (P1):** Qt 6 `showFullScreen()` with an OpenGL viewport triggered NVIDIA Exclusive Fullscreen on a direct-attached RTX 4090 + 4K HDR display, disabling Windows HDR — invisible on headless CI and SDR test laptops.
5. **Dark-scene Look safety false positive (P1):** `LookAssist` triggered `warning=localized-green-artifact` (`Look: Baseline (fallback)`) on dark night street footage.

## Proposed rule

1. **Decoupled Early RC Assembly:** For desktop/GUI products, the factory MUST NOT wait for an entire multi-PR merge queue to drain before assembling a local integrated release candidate. Once a batch of product PRs passes K6 review, assemble and verify a clean integrated binary locally (`dirty_lines=0`) for early end-to-end dogfooding.
2. **Mandatory Multi-Input GUI Dogfood Gate:** Before declaring a user-facing milestone shippable, run an automated (and visually inspected) end-to-end GUI dogfood pass exercising:
   - Multi-item session switching (catches cross-item state leakage like `initCutInOut`).
   - All primary user input classes (e.g., night/day Dual-ISO + standard clips, not only one synthetic fixture).
   - Interactive GUI parity with CLI features (a feature shipped only in CLI batch is not counted "done" for GUI users).
   - Target display class checks (DPI scaling, HDR/DWM compositing, actual rendered frame PNG inspection per `ui-health-is-rendered-content-r1.md`).
3. **Non-disruptive workstation discipline:** Automated GUI tests on an owner's active workstation MUST run windowed or explicitly owner-scheduled so they never hijack an active HDR monitor.

## Close condition

Steward adjudicates alongside `ui-health-is-rendered-content-r1.md`; desktop/GUI factory boards add a decoupled RC + multi-input GUI dogfood checklist item to their release-cut gate.
