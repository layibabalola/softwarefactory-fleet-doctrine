#!/usr/bin/env python3
"""Unit tests for tools/kernel-e2e.py.   python tools/kernel-e2e.tests.py"""
from __future__ import annotations

import importlib.util
import tempfile
import unittest
from pathlib import Path
from unittest import mock

HERE = Path(__file__).resolve().parent


def load_module():
    spec = importlib.util.spec_from_file_location("kernel_e2e_under_test", HERE / "kernel-e2e.py")
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    return mod


KE = load_module()


class ReconcileMembershipTests(unittest.TestCase):
    def test_case_insensitive_match_prevents_false_never_filed_and_unrowed(self):
        members = ["adversarialllm", "airmypc", "salesforce-tools"]
        filed = {"AdversarialLLM": "STALE", "airmypc": "HARVESTED"}
        ledger = ["adversarialllm", "airmypc"]

        never_filed, open_filings, filed_but_unrowed = KE.reconcile_membership(members, filed, ledger)

        self.assertEqual(["salesforce-tools"], never_filed)
        self.assertEqual({"AdversarialLLM": "STALE"}, open_filings)
        self.assertEqual([], filed_but_unrowed)

    def test_preserves_canonical_casing_for_genuinely_missing_and_unrowed(self):
        members = ["AlphaProj", "BetaProj"]
        filed = {"alphaproj": "HARVESTED", "GammaProj": "UNHARVESTED"}
        ledger = ["ALPHAPROJ"]

        never_filed, open_filings, filed_but_unrowed = KE.reconcile_membership(members, filed, ledger)

        self.assertEqual(["BetaProj"], never_filed)
        self.assertEqual({"GammaProj": "UNHARVESTED"}, open_filings)
        self.assertEqual(["GammaProj"], filed_but_unrowed)


class CriterionAndRosterTests(unittest.TestCase):
    def test_criterion_1_counts_distinct_projects_never_subject_sum(self):
        one_project_five = {
            "closed_projects": ["conjugal"],
            "per_project_closed": {"conjugal": 5},
            "ambiguous_subject_cells": [],
        }
        self.assertFalse(KE.criterion_1_met(one_project_five))

        five_projects = {
            "closed_projects": ["a", "b", "c", "d", "e"],
            "per_project_closed": {k: 1 for k in ("a", "b", "c", "d", "e")},
            "ambiguous_subject_cells": [],
        }
        self.assertTrue(KE.criterion_1_met(five_projects))

    def test_ambiguous_end_to_end_cell_blocks_criterion_1(self):
        ambiguous = {
            "closed_projects": ["a", "b", "c", "d", "e"],
            "per_project_closed": {k: 1 for k in ("a", "b", "c", "d", "e")},
            "ambiguous_subject_cells": ["f: 'one subject end-to-end'"],
        }
        self.assertFalse(KE.criterion_1_met(ambiguous))

    def test_roster_strips_parenthetical_annotations_and_refuses_empty(self):
        with tempfile.TemporaryDirectory() as tmp:
            kernel = Path(tmp) / "kernel.md"
            kernel.write_text(
                "## 6. Fleet mapping\n"
                "| Project | Notes |\n"
                "|---|---|\n"
                "| `cloudvore` (DropBox Vault) | ok |\n"
                "| **AdversarialLLM** | ok |\n"
                "## 7. Next\n",
                encoding="utf-8",
            )
            with mock.patch.object(KE, "KERNEL", str(kernel)):
                self.assertEqual(["AdversarialLLM", "cloudvore"], KE.roster())

            kernel.write_text("## 6. Fleet mapping\n| Project |\n|---|\n## 7. Next\n", encoding="utf-8")
            with mock.patch.object(KE, "KERNEL", str(kernel)):
                with self.assertRaises(KE.Refused):
                    KE.roster()

    def test_e2e_and_totals_uses_max_per_project_and_flags_ambiguous(self):
        rows = [
            "| 2026-12-01 | r1 | conjugal | a | b | c | 1 closed end-to-end | 10 | 2 | 0 | 1 | 3 |",
            "| 2026-12-05 | r2 | conjugal | a | b | c | 2 closed end-to-end | 5 | 1 | 0 | 0 | 2 |",
            "| 2026-12-06 | r3 | airmypc  | a | b | c | one subject end-to-end | 4 | 0 | 0 | 0 | 1 |",
        ]
        with mock.patch.object(KE, "ledger_rows", return_value=rows):
            led = KE.e2e_and_totals()
        self.assertEqual(2, led["closed_end_to_end"])
        self.assertEqual(["conjugal"], led["closed_projects"])
        self.assertEqual(1, len(led["ambiguous_subject_cells"]))
        self.assertEqual(["airmypc"], led["e2e_unreadable"])


if __name__ == "__main__":
    unittest.main()
