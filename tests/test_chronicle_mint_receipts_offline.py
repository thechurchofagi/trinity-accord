"""Verify the real frozen blocks and fail closed on short or modified receipts."""
import importlib.util
import json
import lzma
from pathlib import Path
import socket
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
SPEC = importlib.util.spec_from_file_location("replay_chronicle", ROOT / "audit/chronicle-logs/replay.py")
replay = importlib.util.module_from_spec(SPEC)
SPEC.loader.exec_module(replay)


class OfflineMintTests(unittest.TestCase):
    def test_all_receipts_without_network(self):
        with patch.object(socket, "socket", side_effect=AssertionError("network access")):
            self.assertEqual(replay.run(), {
                "status": "PASS", "receipt_roots": 175, "receipts": 34435, "logs": 89182,
                "legacy_differences": 173, "unchanged": 2, "identity_differences": 0})

    def test_truncated_modified_and_reordered_receipts(self):
        row = replay.compact.read(replay.compact.WITNESSES)["l2_witnesses"][0]
        observation = replay.compact.read(replay.compact.COUNTS)[row["tx_hash"]][1]
        witness = json.loads(replay.proof.verify_bound(row).read_bytes())
        primitives = replay.proof.load_frozen_primitives()
        path = replay.BLOCKS / f"{observation['block']}.rlp.xz"
        raw = replay.rlp.decode(lzma.decompress(path.read_bytes()))
        with self.assertRaisesRegex(ValueError, "SHA-256 mismatch"):
            replay.checked_bytes(path, "0"*64)
        for damaged in (raw[:-1], [raw[0]+b"\0"]+raw[1:], [raw[1], raw[0]]+raw[2:]):
            with self.assertRaisesRegex(ValueError, "receiptsRoot mismatch"):
                replay.replay_block(damaged, witness, row, observation, primitives)

    def test_no_collection_mode(self):
        import subprocess
        import sys
        result = subprocess.run([sys.executable, "-IB", str(SPEC.origin), "--collect"],
                                capture_output=True, text=True)
        self.assertNotEqual(result.returncode, 0)
        self.assertIn("Read-only replay", result.stderr)


if __name__ == "__main__":
    unittest.main()
