"""Seal or replay each complete ordered list of encoded receipts, independent of logIndex."""
import gzip
import hashlib
import json
import lzma
import sys
import time
from collections import Counter

from capture import (OUT, B, NUM, encode, call, require, rlp, v)

ARCHIVE = OUT / 'blocks'
CAPTURE = '--collect' in sys.argv
SOURCES = ['https://ethereum.public.blockpi.network/v1/rpc/public', 'https://eth.drpc.org']
P = v.load_frozen_primitives()
A = v.index_by_tx()
DATA = json.loads(gzip.decompress((OUT / 'block.json.gz').read_bytes()))
RECEIPTS = json.loads(gzip.decompress((OUT / 'single.json.gz').read_bytes()))
FILTERED = json.loads(gzip.decompress((OUT / 'filtered.json.gz').read_bytes()))


def validate(encoded, witness, row, info):
    idx = row['transaction_index']
    require(P.build_root(encoded) == B(witness['block']['receiptsRoot']), 'receiptsRoot mismatch')
    require(encoded[idx] == B(witness['target_encoded_receipt']), 'target mismatch')
    counts = [len(v.decode_receipt(r)[1][3]) for r in encoded]
    require(counts == info['counts'], 'receipt counts mismatch')
    result = sum(counts[:idx]) + row['receipt_log_position']
    require(result == info['computed'] == int(A[row['tx_hash']]['mint']['log_index']), 'global offset mismatch')
    old_idx, old_pos, address, topics, _ = info['old_at']
    require(0 <= old_pos < counts[old_idx] and sum(counts[:old_idx])+old_pos == info['old'], 'old location')
    log = v.decode_receipt(encoded[old_idx])[1][3][old_pos]
    require(log[0] == B(address) and log[1][:1] == list(map(B, topics)), 'old event')
    return result


def collect(witness, row, info):
    for attempt in range(3):
        for url in SOURCES:
            try:
                rows = call(url, 'eth_getBlockReceipts', [witness['block']['number']])
                encoded = [encode(r) for r in sorted(rows, key=lambda r: NUM(r['transactionIndex']))]
                validate(encoded, witness, row, info)
                return rlp.encode(encoded), url
            except Exception as e:
                print(url, str(e)[:80])
        time.sleep(attempt + 1)
    raise RuntimeError('capture failed')


def run():
    records = json.loads(v.SUMMARY.read_text())['l2_witnesses']
    require(len(records) == len(A) == len(DATA) == 175, 'wrong coverage')
    require(set(DATA) == set(A) == set(RECEIPTS) == set(FILTERED), 'input inventories differ')
    if CAPTURE:
        ARCHIVE.mkdir(exist_ok=True)
        sources = {}
    else:
        sources = json.loads((ARCHIVE / 'inventory.json').read_text())
    for i, row in enumerate(records):
        tx = row['tx_hash']
        w = json.loads(v.verify_bound(row).read_text())
        v.verify_l2(row, A[tx], P)
        info = DATA[tx][1]
        path = ARCHIVE / (str(info['block']) + '.rlp.xz')
        if CAPTURE:
            packed, url = collect(w, row, info)
            path.write_bytes(lzma.compress(packed, preset=3))
            sources[path.name] = [url, hashlib.sha256(path.read_bytes()).hexdigest()]
            time.sleep(0.24)
        require(hashlib.sha256(path.read_bytes()).hexdigest() == sources[path.name][1], 'bytes changed')
        encoded = rlp.decode(lzma.decompress(path.read_bytes()))
        offset = validate(encoded, w, row, info)
        r = RECEIPTS[tx][1]
        require(encode(r) == encoded[row['transaction_index']], 'receipt mismatch')
        loc = r['logs'][row['receipt_log_position']]
        found = FILTERED[tx][1]
        require(len(found) == 1, 'ambiguous mint')
        for l in (loc, found[0]):
            require(NUM(l['logIndex']) == offset and not l['removed'] and l['transactionHash'] == tx and
                    l['blockHash'] == row['block_hash'] and NUM(l['transactionIndex']) == row['transaction_index']
                    and NUM(l['blockNumber']) == info['block'], 'RPC coordinate mismatch')
            require(all(l[k] == loc[k] for k in ('address', 'topics', 'data')), 'event mismatch')
        if not (i+1) % 25:
            print('verified', i+1)
    if CAPTURE:
        (ARCHIVE/'inventory.json').write_text(json.dumps(sources, sort_keys=True, indent=2)+'\n')
    print('sources', Counter(r[0] for r in sources.values()))
    print('verified roots', len(records), 'receipts', sum(len(d['counts']) for _,d in DATA.values()),
          'logs', sum(sum(d['counts']) for _,d in DATA.values()))


if __name__ == '__main__':
    run()
