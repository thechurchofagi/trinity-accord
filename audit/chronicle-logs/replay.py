#!/usr/bin/env python3
"""Offline, read-only reconstruction of the 175 Chronicle mint log positions.

The collection code and unmodified observations are pinned in OFFLINE.md.
No RPC call, download, package installation or output-file mutation occurs here.
"""
import datetime as dt
import gzip
import hashlib
import importlib.util
import json
import lzma
import sys
from pathlib import Path

import rlp

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
BLOCKS = HERE / "blocks"
PINS = {
    "blocks/inventory.json": "eb5cec5ff8241cd6b62ddd992ccfa78adab06daac32d35fddba3fc37e8ff1aff",
    "single.json.gz": "81c7823e7f2ea04a183d4334cc99bbe5f5fbf08a1a6955d7c59928447ff4db3c",
    "filtered.json.gz": "28a8aa053434cd07069c785eb00129e3531b1738789d4269b6e5ceb647687ce7",
}


def load_module(name, path):
    spec = importlib.util.spec_from_file_location(name, ROOT / path)
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module


compact = load_module("chronicle_log_counts", "scripts/verify_chronicle_mint_logs.py")
proof = load_module("chronicle_nft_proof", "evidence/nft-proof-annex-v1/verification/verify_nft_proof_annex.py")
require = compact.require
hex_bytes = proof.h2b


def checked_bytes(path, digest):
    data = path.read_bytes()
    require(hashlib.sha256(data).hexdigest() == digest, f"SHA-256 mismatch: {path.name}")
    return data


def snapshot(name):
    raw = checked_bytes(HERE / name, PINS[name])
    return json.loads(gzip.decompress(raw) if name.endswith(".gz") else raw)


def encode_receipt(r):
    """Recover the receipt bytes without relying on RPC logIndex fields."""
    kind = int(r.get("type", "0x0"), 16)
    logs = [[hex_bytes(log["address"]), [hex_bytes(t) for t in log["topics"]],
             hex_bytes(log["data"])] for log in r["logs"]]
    payload = [int(r["status"], 16), int(r["cumulativeGasUsed"], 16), hex_bytes(r["logsBloom"]), logs]
    return (bytes([kind]) if kind else b"") + rlp.encode(payload)


def replay_block(encoded, witness, record, observation, primitives):
    """Only the ordered block receipts and receipt-local position determine the offset."""
    header = witness["block"]
    root = primitives.build_root(encoded)
    require(root == hex_bytes(header["receiptsRoot"]) == hex_bytes(observation["receiptsRoot"]),
            f"receiptsRoot mismatch: {header['number']}")
    position = record["transaction_index"]
    local = record["receipt_log_position"]
    require(encoded[position] == hex_bytes(witness["target_encoded_receipt"]), "target receipt mismatch")
    logs = [proof.decode_receipt(data)[1][3] for data in encoded]
    counts = [len(group) for group in logs]
    require(counts == observation["counts"], "per-transaction log counts disagree")
    offset = compact.offset(counts, position, local)
    old_tx, old_pos, address, topics, _ = observation["old_at"]
    require(compact.offset(counts, old_tx, old_pos) == observation["old"], "legacy coordinates")
    event = logs[old_tx][old_pos]
    require(event[0] == hex_bytes(address) and event[1][:1] == list(map(hex_bytes, topics)),
            "legacy event does not match the archived receipt")
    return offset, sum(counts)


def run():
    report = compact.verify()
    lookup = {r["tx_hash"]: r for r in report["entries"]}
    inventory = snapshot("blocks/inventory.json")
    singles, filtered = snapshot("single.json.gz"), snapshot("filtered.json.gz")
    observed = compact.read(compact.COUNTS)
    records = compact.read(compact.WITNESSES)["l2_witnesses"]
    assets = proof.index_by_tx()
    require(set(assets) == set(lookup) == set(observed) == set(singles) == set(filtered), "capture coverage")
    files = {f"{item['block']}.rlp.xz" for item in lookup.values()}
    require(len(files) == 175 and set(inventory) == files == {p.name for p in BLOCKS.glob("*.rlp.xz")},
            "incomplete or unexpected block archive")
    primitives = proof.load_frozen_primitives()
    n_receipts = n_logs = changed = 0
    for record in records:
        tx = record["tx_hash"]
        item = lookup[tx]
        witness = json.loads(proof.verify_bound(record).read_bytes())
        validated = proof.verify_l2(record, assets[tx], primitives)
        require(validated["block_timestamp"] == int(dt.datetime.fromisoformat(
            item["datetime"].replace("Z", "+00:00")).timestamp()), f"block timestamp: {tx}")
        name = f"{item['block']}.rlp.xz"
        packed = checked_bytes(BLOCKS / name, inventory[name][1])
        encoded = rlp.decode(lzma.decompress(packed))
        index, count = replay_block(encoded, witness, record, observed[tx][1], primitives)
        require(index == item["log_index"] == int(assets[tx]["mint"]["log_index"]), f"global offset: {tx}")
        receipt = singles[tx][1]
        require(encode_receipt(receipt) == encoded[item["transaction_index"]], f"individual receipt: {tx}")
        event = receipt["logs"][record["receipt_log_position"]]
        hits = filtered[tx][1]
        require(len(hits) == 1, f"ambiguous filtered mint: {tx}")
        for log in [event, hits[0]]:
            require(log["removed"] is False and log["transactionHash"] == tx and
                    log["blockHash"] == item["block_hash"] and int(log["blockNumber"], 16) == item["block"]
                    and int(log["transactionIndex"], 16) == item["transaction_index"]
                    and int(log["logIndex"], 16) == index
                    and all(log[k] == event[k] for k in ("address", "topics", "data")), f"mint event: {tx}")
        n_receipts += len(encoded)
        n_logs += count
        changed += index != item["legacy_log_index"]
    require((len(records), n_receipts, n_logs, changed) == (175, 34435, 89182, 173), "wrong replay totals")
    return {"status": "PASS", "receipt_roots": len(records), "receipts": n_receipts, "logs": n_logs,
            "legacy_differences": changed, "unchanged": len(records)-changed, "identity_differences": 0}


if __name__ == "__main__":
    if len(sys.argv) != 1:
        raise SystemExit("Read-only replay. Run without options.")
    print(json.dumps(run(), sort_keys=True))
