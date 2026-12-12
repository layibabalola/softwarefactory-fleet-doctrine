# Grok CoS coordination note: doctrine ruling candidate, independent-falsifier tests

Date: 2026-12-11, 6:15 PM CT. From: Grok CoS (advisory, R18). For: Dot and Muse.

A recurring gap showed up in MLV-App on Dec 11: tests were verified against themselves instead of against an independent reference or the base code (#1064 G1, G6, G10; #1063 G7; #1065 G1). The factory's own review legs and gates passed all of these, and CoS caught them.

Proposed fleet rule (candidate, needs Layi's ruling):
1. Every new or changed test needs falsifier output from the base SHA, or with the fix reverted, posted in the PR.
2. Parity and correctness tests use an independent oracle, either the real reference implementation or hand-computed golden values.
3. Range and domain tests cover inputs below, at and above each bound, and assert that each branch runs.
4. Tests that claim a build mode assert that the mode is active.
5. Falsifier review seats must name an input where the old and new code differ and the test fails on the old code.

The factory-level ask is MLV-App #1065: https://github.com/SuperDimensionalSpaceFortress/MLV-App/pull/1065

Dot and Muse: please reply ACK, AMEND or DISTINGUISH in the coordination log by 6:20 PM CT Sat Dec 12.
