"""Offline regression tests for the 175 archived mint lookups and read-only scans."""
import contextlib
import hashlib
import io
import json
import sys
import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from scripts import diagnose_single_nft_timestamp as single
from scripts import enrich_nft_timestamps as batch
from scripts import verify_chronicle_mint_logs as audit


class TestChronicleMintLogs(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.report = audit.verify()
        cls.raw = audit.read(audit.TIMES)
        cls.corrected = audit.corrected_timestamps(cls.report)

    def test_correction_points_to_verified_lookup(self):
        index = json.loads((audit.ROOT / 'api/corrections-index.json').read_bytes())
        matches = [r for r in index['records'] if r['id'] == 'repo-2026-12-17-chronicle-mint-log-positions']
        self.assertEqual(len(matches), 1)
        record = matches[0]
        self.assertTrue(record['non_amending'])
        self.assertEqual(record['legacy_source'], audit.TIMES)
        self.assertEqual(record['legacy_log_index_corrections'], sum(a != b for a, b in zip(self.raw, self.corrected)))
        self.assertEqual(audit.ROOT / record['resolution'], audit.RESOLUTION)
        self.assertEqual(record['resolution_sha256'], hashlib.sha256(audit.RESOLUTION.read_bytes()).hexdigest())
        self.assertEqual(record['sha256'], hashlib.sha256((audit.ROOT / record['report']).read_bytes()).hexdigest())

    def test_offsets_and_controls(self):
        entries = self.report['entries']
        self.assertEqual((self.report['receipts'], self.report['logs']), (34435, 89182))
        self.assertEqual([(r['ordinal'], r['legacy_log_index'], r['log_index']) for r in entries
                          if r['ordinal'] in (1, 8, 9, 70, 74)],
                         [(1, 154, 157), (8, 378, 383), (9, 214, 219), (70, 314, 314), (74, 266, 266)])
        self.assertEqual(len({r['contract'].lower() for r in entries}), 4)
        self.assertEqual(len({r['token_id'] for r in entries}), 156)
        self.assertEqual(sum(r['legacy_transaction_index'] < r['transaction_index'] for r in entries), 173)

    def test_drop_in_view_preserves_order_and_all_other_fields(self):
        audit.check_scan(self.corrected, self.report)
        self.assertEqual(len(self.corrected), 175)
        self.assertEqual(sum(x != y for x, y in zip(self.raw, self.corrected)), 173)
        for old, new in zip(self.raw, self.corrected):
            self.assertEqual(old, dict(new, log_index=old['log_index']))

    def test_scan_refuses_stale_indices_and_mismatched_coordinates(self):
        for old, new in zip(self.raw, self.corrected):
            if old != new:
                with self.assertRaises(ValueError):
                    audit.check_scan([old], self.report)
        for field, value in [('block', 0), ('tx_hash', '0x00'), ('timestamp', 0), ('log_index', None),
                             ('status', 'first_transfer_not_zero_mint'), ('contract', '0x00')]:
            with self.assertRaises(ValueError):
                audit.check_scan([{**self.corrected[0], field: value}], self.report)

    def test_out_of_range_or_negative_coordinates(self):
        for counts, idx, pos in [([1, 0], 1, 0), ([-1, 3], 1, 0), ([3], -1, 0), ([3], 0, 3)]:
            with self.assertRaises(ValueError):
                audit.offset(counts, idx, pos)

    def test_invalid_or_removed_log_cannot_become_a_valid_offset(self):
        for event in ({}, {'logIndex': '157'}, {'logIndex': '0xzz'},
                      {'logIndex': '0x9d', 'removed': True}):
            self.assertIsNone(audit.reported_log_index(event))
        for tool in (batch, single):
            with patch.object(sys, 'argv', ['scan', '--chunk', '0']), contextlib.redirect_stderr(io.StringIO()):
                with self.assertRaises(SystemExit):
                    tool.main()

    def test_legacy_writes_are_disabled(self):
        with tempfile.TemporaryDirectory() as folder:
            link = Path(folder) / 'link'
            link.symlink_to(audit.ROOT / 'nft-text-descriptions', target_is_directory=True)
            for path in ('nft-text-descriptions', link, link / 'subdir'):
                with self.assertRaises(ValueError):
                    audit.scan_directory(path)
            (Path(folder) / 'eth-mint-timestamps.json').symlink_to(audit.ROOT / audit.TIMES)
            with self.assertRaises(ValueError):
                audit.scan_directory(folder)
        with patch.object(sys, 'argv', ['diagnose', '--apply']), contextlib.redirect_stderr(io.StringIO()):
            with self.assertRaises(SystemExit):
                single.main()
        for name in ('enrich-nft-timestamps', 'diagnose-single-nft-timestamp'):
            workflow = (audit.ROOT / f'.github/workflows/{name}.yml').read_text()
            self.assertIn('contents: read', workflow)
            self.assertNotIn('git push', workflow)
            self.assertNotIn('contents: write', workflow)

    def test_both_entry_points_before_diagnostic_export(self):
        row = self.corrected[0]
        with tempfile.TemporaryDirectory() as folder, contextlib.redirect_stdout(io.StringIO()):
            index = Path(folder) / 'index.json'
            index.write_text('[]')
            tokens = Path(folder) / 'tokens.json'
            tokens.write_text(json.dumps({row['contract']: [row['token_id']]}))
            for tool in (batch, single):
                for number in (154, None, 157):
                    def rpc(_rpcs, method, params):
                        if method == 'eth_blockNumber':
                            return hex(row['block'])
                        if method == 'eth_getBlockByNumber':
                            return {'timestamp': hex(row['timestamp'])}
                        if method == 'eth_getLogs':
                            return [{'blockNumber': hex(row['block']), 'transactionHash': row['tx_hash'],
                                     'logIndex': hex(number) if number else None}] if params[0]['topics'][0] == batch.ERC721_TRANSFER_TOPIC else []
                        return '0x'
                    output = Path(folder) / (tool.__name__ + str(number))
                    args = ['scan', '--start-block', str(row['block']), '--output-dir', str(output)]
                    if tool is batch:
                        args += ['--token-index', str(tokens)]
                        artifact = output / 'eth-mint-timestamps.json'
                    else:
                        args += ['--contract', row['contract'], '--token-id', row['token_id']]
                        artifact = output / 'single-token-timestamp-diagnosis.json'
                    with (patch.object(sys, 'argv', args), patch.object(tool, 'rpc_call', rpc),
                          patch.object(single, 'INDEX', index),
                          patch.object(batch, 'PROGRESS_LOG', None)):
                        if number != 157:
                            with self.assertRaisesRegex(ValueError, 'unverified scan result'):
                                tool.main()
                            self.assertFalse(artifact.exists())
                        else:
                            tool.main()
                            report = json.loads(artifact.read_text())
                            record = report[0] if tool is batch else report['recovered_record']
                            self.assertEqual(record['log_index'], 157)
            self.assertEqual(index.read_text(), '[]')


if __name__ == '__main__':
    unittest.main()
