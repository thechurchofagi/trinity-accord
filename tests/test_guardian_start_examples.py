#!/usr/bin/env python3
"""Check the Guardian templates without building, signing or submitting a record."""
import json
import shlex
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


class GuardianStartExamples(unittest.TestCase):
    def test_required_options_and_participant_inputs(self):
        start = json.loads((ROOT / "api/agent-start.v2.json").read_text(encoding="utf-8"))
        protocol = start["builder_usage_safety_protocol"]
        guidance_path = ROOT / protocol["agent_field_guidance"].lstrip("/")
        guidance = json.loads(guidance_path.read_text(encoding="utf-8"))
        common = {item.split()[0] for item in guidance["formal_common_required_cli_options"]}

        for kind in ("guardian_application", "guardian_retirement"):
            with self.subTest(kind=kind):
                spec = guidance["record_types"][kind]
                command = protocol["record_type_commands"][kind]["build_command"]
                tokens = shlex.split(command)
                self.assertEqual(tokens[:3], ["node", "record-chain-builder.mjs", spec["builder_command"]])
                flags, values = tokens[3::2], tokens[4::2]
                self.assertEqual(len(flags), len(values), "each option needs one quoted value or token")
                self.assertEqual(len(set(flags)), len(flags), "duplicate option")
                options = dict(zip(flags, values))
                required = common | {item.split()[0] for item in spec["record_specific_required_cli_options"]}
                self.assertFalse(required - options.keys(), f"missing {sorted(required - options.keys())}")
                for flag in common - {"--out"}:
                    self.assertRegex(options[flag], r"^<[^<>]+>$", f"participant must supply {flag}")
                minimum = start["runtime_alignment"]["context_compatibility_minimums"][kind]
                self.assertIn(minimum, options["--context-level"])


if __name__ == "__main__":
    unittest.main()
