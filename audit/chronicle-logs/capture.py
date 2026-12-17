"""Read Ethereum public RPC and independently reconstruct historical block log offsets."""
import concurrent.futures as futures
import gzip
import json
import sys
import time
import urllib.request
from pathlib import Path

import rlp

OUT = Path(__file__).resolve().parent
ROOT = OUT.parents[1]
sys.path.insert(0, str(ROOT / 'evidence/nft-proof-annex-v1/verification'))
import verify_nft_proof_annex as v

RPC = ['https://ethereum-rpc.publicnode.com', 'https://eth.drpc.org',
       'https://eth.llamarpc.com', 'https://1rpc.io/eth',
       'https://ethereum.public.blockpi.network/v1/rpc/public']
NUM = lambda x: int(x, 16)
B = v.h2b


def call(endpoint, method, params):
    payload = dict(jsonrpc='2.0', id=1, method=method, params=params)
    req = urllib.request.Request(endpoint, json.dumps(payload).encode(),
                                 {'Content-Type': 'application/json', 'Accept-Encoding': 'gzip',
                                  'User-Agent': 'TrinityAccord/ChronicleReceipts-1.0'})
    with urllib.request.urlopen(req, timeout=18) as f:
        raw = f.read()
        if f.headers.get('Content-Encoding') == 'gzip':
            raw = gzip.decompress(raw)
        answer = json.loads(raw)
    if answer.get('id') != 1 or answer.get('result') is None or answer.get('error'):
        raise ValueError(str(answer.get('error'))[:140])
    return answer['result']


def require(value, reason):
    if not value:
        raise ValueError(reason)


def encode(receipt):
    typ = NUM(receipt.get('type', '0x0'))
    logs = [[B(log['address']), list(map(B, log['topics'])), B(log['data'])] for log in receipt['logs']]
    return (bytes([typ]) if typ else b'') + rlp.encode([
        NUM(receipt['status']), NUM(receipt['cumulativeGasUsed']), B(receipt['logsBloom']), logs])


def check_block(rows, witness, asset, row, primitives):
    block = witness['block']
    idx = row['transaction_index']
    rows = sorted(rows, key=lambda r: NUM(r['transactionIndex']))
    require(all(NUM(r['transactionIndex']) == k and r['blockHash'].lower() == block['hash'].lower()
                and NUM(r['blockNumber']) == NUM(block['number']) for k, r in enumerate(rows)), 'coordinates')
    encoded = list(map(encode, rows))
    require(primitives.build_root(encoded) == B(block['receiptsRoot']), 'receiptsRoot')
    require(encoded[idx] == B(witness['target_encoded_receipt']), 'L2 target receipt')
    require(rows[idx]['transactionHash'].lower() == row['tx_hash'], 'transaction hash')
    counts = [len(r['logs']) for r in rows]
    offset = sum(counts[:idx]) + row['receipt_log_position']
    logs = [(k, j, log) for k, r in enumerate(rows) for j, log in enumerate(r['logs'])]
    old = OLD[row['tx_hash']]['log_index']
    k, j, log = logs[old]
    return dict(block=NUM(block['number']), receiptsRoot=block['receiptsRoot'], tx=row['tx_hash'],
                counts=counts, computed=offset, old=old, declared=int(asset['mint']['log_index']),
                old_at=[k, j, log['address'], log['topics'][:1], log['transactionHash']],
                reported=NUM(logs[offset][2]['logIndex']),
                index_disagreements=sum(NUM(l['logIndex']) != i for i, (_, _, l) in enumerate(logs)))


def save(name, data):
    blob = json.dumps(data, separators=(',', ':'), sort_keys=True).encode()
    (OUT / (name+'.json.gz')).write_bytes(gzip.compress(blob, mtime=0))


def capture(mode, sources):
    verified = []
    for endpoint in sources:
        try:
            require(NUM(call(endpoint, 'eth_chainId', [])) == 1, 'chain ID')
            verified.append(endpoint)
        except Exception as err:
            print(mode, endpoint, str(err)[:130], flush=True)
    data = {}
    failures = []
    for i, (row, w, a) in enumerate(ITEMS):
        tx = row['tx_hash']
        num = w['block']['number']
        errors = []
        for url in verified:
            try:
                if mode == 'block':
                    rows = call(url, 'eth_getBlockReceipts', [num])
                    result = check_block(rows, w, a, row, P)
                elif mode == 'single':
                    if url == 'https://ethereum-rpc.publicnode.com':
                        continue
                    r = call(url, 'eth_getTransactionReceipt', [tx])
                    require(encode(r) == B(w['target_encoded_receipt']), 'different receipt')
                    result = r
                else:
                    topics = [wlog for wlog in TOPICS[a['standard']]]
                    if a['standard'] == 'erc721':
                        topics.append('0x%064x' % int(a['content']['token_id']))
                    res = call(url, 'eth_getLogs', [dict(address=a['contract_address'], topics=topics,
                                                         fromBlock=num, toBlock=num)])
                    result = [l for l in res if l['transactionHash'].lower() == tx]
                    require(result, 'missing mint')
                data[tx] = [url, result]
                break
            except Exception as err:
                errors.append([url, str(err)[:160]])
                if i < 2:
                    print(mode, i, errors[-1], flush=True)
        else:
            failures.append([tx, errors])
        if i % 20 == 0 or i+1 == len(ITEMS):
            save(mode, data)
            print(mode, i+1, 'ok', len(data), flush=True)
        if i >= 2 and not data:
            break
        time.sleep(0.24 if mode == 'block' else 0.32)
    save(mode, data)
    if failures:
        print(mode, 'failed', len(failures), failures[:1])
    return len(data)


ZERO = '0x' + '0'*64
TOPICS = {'erc721': ['0xddf252ad1be2c89b69c2b068fc378daa952ba7f163c4a11628f55a4df523b3ef', ZERO, None],
          'erc1155': ['0xc3d58168c5ae7397731d063d5bbf3d657854427343f4c083240f7aacaa2d0f62', None, ZERO]}
if __name__ == '__main__':
    P = v.load_frozen_primitives()
    assets = v.index_by_tx()
    OLD = {r['tx_hash']: r for r in json.loads((ROOT/'nft-text-descriptions/eth-mint-timestamps.json').read_text())}
    ITEMS = []
    for row in json.loads(v.SUMMARY.read_text())['l2_witnesses']:
        a = assets[row['tx_hash']]
        checked = v.verify_l2(row, a, P)
        require(checked['block_timestamp'] == OLD[row['tx_hash']]['timestamp'], 'timestamp')
        ITEMS.append((row, json.loads(v.verify_bound(row).read_text()), a))
    require(len(ITEMS) == len(OLD) == 175, 'inventory')
    print('175 L2 OK', flush=True)
    with futures.ThreadPoolExecutor(max_workers=3) as pool:
        tasks = [pool.submit(capture, mode, sources) for mode, sources in [
            ('block', RPC), ('single', RPC[1:]), ('filtered', RPC[2:4]+RPC[:2]+RPC[4:])]]
        totals = [task.result() for task in tasks]
    print('coverage', totals)
    require(totals == [175]*3, 'incomplete capture')
