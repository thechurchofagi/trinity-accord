#!/usr/bin/env python3
"""Read-only check of Chronicle mint offsets against the pinned block-count capture."""
import argparse
import datetime as dt
import gzip
import hashlib
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
AUDIT = ROOT / 'audit/chronicle-logs'
RESOLUTION = AUDIT / 'resolution.json'
TIMES = 'nft-text-descriptions/eth-mint-timestamps.json'
INDEX = 'nft-identity-index.json'
CHRONICLE = 'nft-text-descriptions/chronicle-index.json'
WITNESSES = 'evidence/nft-proof-annex-v1/proof-material/CAPTURE-SUMMARY.json'
COUNTS = 'audit/chronicle-logs/block.json.gz'
DIGESTS = {
    TIMES: '1e2b520ded7e66bdfbd46573db9f78418a5f26817b3b702ee38169312449f4f6',
    INDEX: 'b98f93eccc9517333616c4d7d9348387c4a222b66e0e7515596f7fee50b3c944',
    CHRONICLE: 'cf9c165b0d06f9d440784d3c1140ffe70f477548b2f512a6cf3a882a56a09af2',
    WITNESSES: '1d9f0bcf188d9d0558835cb72b4d5eca40cb282bf1d921d9da30a8a14be132a5',
    COUNTS: '2fe3cc450b8b08040f0f3d4d680687387182dfcbb55736ddfce294d04a46e936',
}


def require(condition, message):
    if not condition:
        raise ValueError(message)


def read(name):
    data = (ROOT / name).read_bytes()
    require(hashlib.sha256(data).hexdigest() == DIGESTS[name], f'input drift: {name}')
    return json.loads(gzip.decompress(data) if name == COUNTS else data)


def key(row):
    return (row.get('contract') or row['contract_address']).lower(), row['token_id']


def by_key(rows):
    result = {key(r): r for r in rows}
    require(len(rows) == len(result) == 175, 'duplicate or incomplete inventory')
    return result


def offset(counts, tx_index, position):
    require(all(type(n) is int and n >= 0 for n in counts), 'bad receipt log count')
    require(type(tx_index) is int and 0 <= tx_index < len(counts), 'bad transaction position')
    require(type(position) is int and 0 <= position < counts[tx_index], 'bad receipt position')
    return sum(counts[:tx_index]) + position


def reconcile():
    entries = read(CHRONICLE)['entries']
    old_rows = read(TIMES)
    legacy, assets = by_key(old_rows), by_key(read(INDEX)['assets'])
    require(by_key(entries).keys() == legacy.keys() == assets.keys(), 'NFT identities differ')
    witnesses = read(WITNESSES)['l2_witnesses']
    proofs = {w['tx_hash']: w for w in witnesses}
    observations = read(COUNTS)
    require(len(witnesses) == len(proofs) == 175 and proofs.keys() == observations.keys(),
            'wrong witness inventory')
    require([e['ordinal'] for e in entries] == list(range(1, 176)), 'wrong Chronicle order')
    rows = []
    for entry in entries:
        k = key(entry)
        old, asset = legacy[k], assets[k]
        m = asset['mint']
        tx = m['transaction_hash']
        w = proofs[tx]
        block = observations[tx][1]
        idx, pos = w['transaction_index'], w['receipt_log_position']
        counts = block['counts']
        # Neither of the two historical log numbers is used to derive the answer.
        resolved = offset(counts, idx, pos)
        original = old['log_index']
        old_idx, old_pos, addr, _, other = block['old_at']
        require(asset['chain'] == {'namespace': 'eip155', 'chain_id': '1'} and
                w['canonical_key'] == f'1:{k[0]}:{k[1]}' and m['receipt_verified'] is True and
                m['receipt_status'] == '1' and m['from'] == '0x' + '0'*40, f'mint identity: {tx}')
        require(block['tx'] == old['tx_hash'] == tx and idx == int(m['transaction_index']) and
                w['block_hash'] == m['block_hash'] and
                old['block'] == entry['block'] == block['block'] == int(m['block_number']),
                f'transaction or block mismatch: {tx}')
        utc = dt.datetime.fromtimestamp(old['timestamp'], dt.timezone.utc).strftime('%Y-%m-%dT%H:%M:%SZ')
        require(old['timestamp'] == entry['timestamp'] and utc == old['datetime'] == entry['datetime'],
                f'timestamp mismatch: {tx}')
        require(resolved == int(m['log_index']) == block['computed'] == block['declared'] == block['reported']
                and block['index_disagreements'] == 0, f'block offset mismatch: {tx}')
        require(offset(counts, old_idx, old_pos) == original == block['old'], f'legacy offset: {tx}')
        if original == resolved:
            require((old_idx, old_pos, other, addr.lower()) == (idx, pos, tx, k[0]), f'control: {tx}')
        else:
            require(old_idx < idx and other != tx and addr.lower() != k[0], f'legacy event: {tx}')
        rows.append(dict(ordinal=entry['ordinal'], contract=old['contract'], token_id=k[1],
                         standard=asset['standard'], tx_hash=tx, block=old['block'], block_hash=m['block_hash'],
                         datetime=utc, transaction_index=idx, receipt_log_position=pos,
                         receipt_log_count=counts[idx], preceding_logs=sum(counts[:idx]),
                         legacy_log_index=original, log_index=resolved,
                         legacy_transaction_index=old_idx, legacy_receipt_position=old_pos))
    require(len({r['tx_hash'] for r in rows}) == len({r['block'] for r in rows}) == 175, 'coverage')
    distribution = Counter((r['standard'], r['receipt_log_count'], r['receipt_log_position'],
                            r['log_index'] - r['legacy_log_index']) for r in rows)
    require(distribution == {('erc721', 3, 0, 3): 171, ('erc1155', 5, 4, 5): 2, ('erc721', 3, 0, 0): 2},
            'unexpected offset distribution')
    require([r['ordinal'] for r in rows if r['log_index'] == r['legacy_log_index']] == [70, 74],
            'unexpected controls')
    return dict(schema='trinityaccord.chronicle-mint-log-resolution.v1', chain_id=1,
                scope='Zero-based block log_index. Join by chain, contract and decimal token_id.',
                source_sha256=DIGESTS, receipts=sum(len(x['counts']) for _, x in observations.values()),
                logs=sum(sum(x['counts']) for _, x in observations.values()),
                entries=rows)


def render(result):
    return json.dumps(result, indent=2, ensure_ascii=False) + '\n'


def verify():
    result = reconcile()
    require(RESOLUTION.read_bytes() == render(result).encode(), 'resolution differs from reconstruction')
    return result


def corrected_timestamps(result):
    resolved = by_key(result['entries'])
    return [dict(row, log_index=resolved[key(row)]['log_index']) for row in read(TIMES)]


def scan_directory(path):
    output = (ROOT / path).resolve()
    frozen = (ROOT / "nft-text-descriptions").resolve()
    if output == frozen or frozen in output.parents:
        raise ValueError("The historical timestamp directory is read-only")
    output.mkdir(parents=True, exist_ok=True)
    for name in ("eth-mint-timestamps.json", "missing-timestamps.json",
                 "timestamp-enrichment-report.json", "enrichment-progress.log",
                 "single-token-timestamp-diagnosis.json"):
        target = output / name
        if target.is_symlink() or (target.exists() and target.stat().st_nlink > 1):
            raise ValueError(f"Refusing linked diagnostic output: {name}")
    return output


def reported_log_index(log):
    # Keep a malformed hit visible until check_scan, outside the RPC retry handlers.
    raw = log.get("logIndex")
    if log.get("removed") or not isinstance(raw, str) or not re.fullmatch(r"0x[0-9a-fA-F]+", raw):
        return None
    return int(raw, 16)


def check_scan(candidates, result):
    """Allow partial diagnostic scans. Every reported hit must match the verified mint."""
    reference = by_key(result['entries'])
    for candidate in candidates:
        if candidate.get('status') == 'missing' and candidate.get('log_index') is None:
            continue
        known = reference.get(key(candidate))
        require(known is not None and candidate.get('status') == 'mint' and
                all(candidate.get(f) == known[f] for f in ('tx_hash', 'block', 'datetime', 'log_index')) and
                type(candidate.get('log_index')) is int and
                candidate.get('timestamp') == int(dt.datetime.fromisoformat(
                    known['datetime'].replace('Z', '+00:00')).timestamp()),
                f'unverified scan result: {key(candidate)}')


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    options = parser.add_mutually_exclusive_group()
    options.add_argument('--json', action='store_true', help='print the reconstructed crosswalk')
    options.add_argument('--timestamps', action='store_true', help='print a corrected view in legacy order')
    args = parser.parse_args()
    if args.json:
        print(render(reconcile()), end='')
        return
    result = verify()
    if args.timestamps:
        print(render(corrected_timestamps(result)), end='')
    else:
        print(f"Verified 175 mints, {result['receipts']} receipts, {result['logs']} logs. "
              "173 legacy differences, 2 controls, 0 identity differences.")


if __name__ == '__main__':
    main()
