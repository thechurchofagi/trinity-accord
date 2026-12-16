#!/usr/bin/env python3
"""Offline verification for the Ethereum Chronicle media recovery supplement.

Python 3.10+, standard library only. The default checks archive indexes and
rebuilds directory CIDs from recorded file descriptors. With --parts DIR it
also reads every CAR, validates UnixFS and recovers the original metadata URIs.
No files are fetched, extracted to disk or rewritten.
"""
import argparse
import base64
from collections import defaultdict
from hashlib import sha256
from itertools import product
import json
from pathlib import Path
import sys
import tarfile

ROOT = Path(__file__).resolve().parents[1]
MAP = ROOT / "preservation/chronicle-media-recovery.v1.json"
MAP_DIGEST = "472158173800262168204baf98cf13a4f335e2d30d839365e92ec0d7213f05a6"
DIRECTORY = bytes.fromhex("0a020801")
HEADER = bytes.fromhex("a265726f6f747381d82a582500")
VERSION = bytes.fromhex("6776657273696f6e01")


def check(ok, *info):
    if not ok:
        raise ValueError(" ".join(map(str, info)))


def file_digest(path):
    h = sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def cid_text(cid):
    return "b" + base64.b32encode(cid).decode().rstrip("=").lower()


def cid_bytes(text):
    cid = base64.b32decode(text[1:].upper() + "=" * (-(len(text) - 1) % 8))
    check(cid_text(cid) == text and len(cid) == 36, "CID encoding", text)
    return cid


def var(n):
    return bytes([(n & 127) | 128]) + var(n >> 7) if n >= 128 else bytes([n])


def link(name, cid, size):
    def field(k, data):
        return var(k * 8 + 2) + var(len(data)) + data
    return field(2, field(1, cid) + field(2, name.encode()) + b"\x18" + var(size))


def resolve(data):
    """Exhaust all one- and two-file assignments, allowing repeated files."""
    patterns = defaultdict(set)
    for r in data["records"]:
        names = tuple(sorted(r["media"]))
        check(len(names) in (1, 2), "directory layout", r["ordinal"])
        patterns[names].add(cid_bytes(r["directory_cid"]))
    files = data["media_files"]
    answers = {}
    for names, wanted in patterns.items():
        choices = [[(tx, link(name, cid_bytes(f["file_cid"]), f["unixfs_tsize"]))
                    for tx, f in files.items()] for name in names]
        for group in product(*choices):
            encoded = b"".join(v for _, v in group) + DIRECTORY
            parent = b"\x01\x70\x12\x20" + sha256(encoded).digest()
            if parent in wanted:
                key = cid_text(parent)
                check(key not in answers, "ambiguous parent", key)
                answers[key] = dict(zip(names, (tx for tx, _ in group)))
    check(len(answers) == sum(map(len, patterns.values())) == 166, "parent count")
    return answers


def indexed(rows, contract="contract"):
    index = {(a[contract].lower(), a["token_id"]): a for a in rows}
    check(len(index) == len(rows) == 175, "asset count")
    return index


def verify_indexes(root, data):
    for name, expected in data["source_sha256"].items():
        check(file_digest(root / name) == expected, "source snapshot differs", name,
              "(use --root with commit " + data["source_commit"] + ")")

    def load(name):
        return json.loads((root / name).read_bytes())

    old = load("token_index.json")
    tokens = {(a.lower(), t): obj for a, items in old.items() for t, obj in items.items()}
    identity = indexed(load("nft-identity-index.json")["assets"], "contract_address")
    release = indexed(load("nft-text-descriptions/RELEASE-MANIFEST.json")["per_nft_assets"])
    chronicle = indexed(load("nft-text-descriptions/chronicle-index.json")["entries"])
    manifest = load("nft-text-descriptions/nft-cars-manifest.json")["files"]
    bulk = {r["txid"]: r for r in manifest}
    check(len(bulk) == len(manifest) == 434, "bulk inventory")
    paths = load("archive/evidence/digest-manifest.json")["items"]
    ledger = {r["path"].split(chr(92))[-1]: r for r in paths if "\\cars\\" in r["path"]}
    records = indexed(data["records"])
    check(tokens.keys() == records.keys() == identity.keys() == release.keys() ==
          chronicle.keys(), "token identities")
    resolved = resolve(data)
    files = data["media_files"]
    check(len(files) == 259, "media count")
    changes, expected = [], {}
    for ix, rec in enumerate(data["records"], 1):
        k = rec["contract"], rec["token_id"]
        check(chronicle[k]["ordinal"] == rec["ordinal"] == ix, "ordinal", ix)
        tok, asset = tokens[k], identity[k]["content"]
        tx = rec["metadata_txid"]
        meta = rec["metadata_root_cid"]
        source = ledger[meta + ".car"]
        check(asset["metadata"]["root_cid"] == tok["metadata"]["root_cid"] == meta
              and asset["metadata"]["arweave_txid"] == tok["metadata"]["txid"] == tx
              and source["sha256"] == bulk[tx]["sha256"] == asset["metadata"]["car_sha256"]
              and source["size_bytes"] == bulk[tx]["size"], "metadata binding", ix)
        parent = rec["directory_cid"]
        check(resolved[parent] == rec["media"], "parent mismatch", ix)
        uris = sorted("ipfs://ipfs/" + parent + "/" + name for name in rec["media"])
        expected[tx] = (rec["metadata_part"], meta, uris)
        check(len(tok["media"]) == len(rec["media"]), "leaf count", ix)
        for item in sorted(tok["media"], key=lambda m: m["leaf_path"]):
            leaf, legacy = item["leaf_path"], item["txid"]
            new = rec["media"][leaf]
            ref = files[new]
            check(item["root_cid"] == parent and any(
                x["arweave_txid"] == legacy and x["root_cid"] == parent and x["leaf_path"] == leaf
                for x in asset["media"]), "identity reference", ix, leaf)
            check(any(x["arweave_txid"] == legacy and x["expected_root_cid"] == parent
                      and x["leaf_path"] == leaf and x["match"] == item["match"]
                      for x in release[k]["files"]), "release reference", ix, leaf)
            entry = ledger[parent + "_" + leaf + ".car"]
            check(entry["sha256"] == bulk[new]["sha256"] == ref["car_sha256"]
                  and entry["size_bytes"] == bulk[new]["size"] == ref["car_size"],
                  "digest ledger", ix, leaf)
            check((legacy != new) == (item["match"] == "cid_only"), "legacy fallback", ix)
            if legacy != new:
                changes.append(dict(ordinal=ix, leaf_path=leaf, legacy_arweave_txid=legacy,
                                    resolved_arweave_txid=new))
    check(changes == data["corrections"] and len(changes) == 73, "correction table")
    check(len(expected) == 175 and sum(len(s[2]) for s in expected.values()) == 349
          and set(expected) | set(files) == set(bulk), "coverage")
    return bulk, expected, records


def verify_exhibit_notes(root, data, records):
    exhibits = json.loads((root / "museum/dist/data/sources.json").read_bytes())["items"]
    notes = []
    for e in exhibits:
        rec = records[e["contract"].lower(), e["tokenId"]]
        for m in e["media"]:
            matches = [(name, data["media_files"][tx]) for name, tx in rec["media"].items()
                       if data["media_files"][tx]["car_sha256"] == m["carSha256"]]
            check(len(matches) == 1, "museum source", e["id"])
            name, ref = matches[0]
            check(ref["file_sha256"] == m["originalFileSha256"], "original file", e["id"])
            if m["leafPath"] != name:
                notes.append(dict(exhibit=e["id"], asset=m["file"], source_leaf=m["leafPath"],
                                  verified_leaf=name, verified_car_sha256=m["carSha256"]))
    check(sorted(notes, key=lambda n: n["exhibit"]) == data["museum_source_leaf_notes"]
          and len(notes) == 12, "museum notes")


# The nine digest-pinned archives use CAR v1, CIDv1 SHA-256, raw and DAG-PB.
# This reader supports the observed subset, not arbitrary UnixFS layouts.
def number(buf, pos):
    n = 0
    for i in range(10):
        c = buf[pos]
        pos += 1
        n |= (c & 127) << (7 * i)
        if c < 128:
            return n, pos
    raise ValueError("oversized varint")


def section(buf, pos):
    n, pos = number(buf, pos)
    check(pos + n <= len(buf), "truncated field")
    return buf[pos:pos + n], pos + n


def fields(buf):
    i = 0
    while i < len(buf):
        tag, i = number(buf, i)
        check(tag & 7 in (0, 2), "unsupported protobuf field")
        val, i = (section if tag & 7 else number)(buf, i)
        yield tag >> 3, val


def unixfs(raw):
    header, i = section(raw, 0)
    root = header[len(HEADER):len(HEADER) + 36]
    check(header == HEADER + root + VERSION, "CAR header")
    blocks = {}
    while i < len(raw):
        block, i = section(raw, i)
        cid, value = block[:36], block[36:]
        check(cid[:4] in (b"\x01\x55\x12\x20", b"\x01\x70\x12\x20")
              and cid[4:] == sha256(value).digest(), "CAR digest")
        blocks[cid] = value
    visited = set()

    def walk(cid):
        buf = blocks[cid]
        visited.add(cid)
        if cid[1] == 85:
            return buf, len(buf)
        node = list(fields(buf))
        meta = list(fields(dict(node)[1]))
        children = [dict(fields(v)) for k, v in node if k == 2]
        sizes = [n for k, n in meta if k == 4]
        check(dict(meta)[1] == 2 and len(children) == len(sizes), "UnixFS file")
        chunks, tsize = [dict(meta).get(2, b"")], len(buf)
        for child, size in zip(children, sizes):
            chunk, total = walk(child[1])
            check(len(chunk) == size and total == child[3], "UnixFS child size")
            chunks.append(chunk)
            tsize += total
        buf = b"".join(chunks)
        check(len(buf) == dict(meta)[3], "UnixFS file size")
        return buf, tsize

    content, tsize = walk(root)
    check(visited == blocks.keys(), "unreachable blocks")
    return cid_text(root), content, tsize, len(visited)


def verify_parts(folder, data, bulk, metadata):
    count, seen = 0, set()
    for part in data["car_parts"]:
        name = part["name"]
        path = folder / name
        if not path.exists():
            path = folder / part["harvard_datafile_id"]
        check(path.stat().st_size == part["size"] and file_digest(path) == part["sha256"],
              "archive digest", name)
        with tarfile.open(path, mode="r|gz") as archive:
            for member in archive:
                if not member.isfile():
                    continue
                tx = Path(member.name).stem
                check(tx in bulk and tx not in seen and member.name.endswith(".car")
                      and member.size == bulk[tx]["size"], "archive member", name, tx)
                seen.add(tx)
                raw = archive.extractfile(member).read()
                check(sha256(raw).hexdigest() == bulk[tx]["sha256"], "CAR SHA-256", tx)
                cid, buf, tsize, n = unixfs(raw)
                count += n
                if tx in metadata:
                    expected_part, root, uris = metadata[tx]
                    obj = json.loads(buf)
                    links = sorted(obj[k] for k in ("image", "animation_url") if obj.get(k))
                    check((name, cid, links) == (expected_part, root, uris), "metadata URI", tx)
                else:
                    ref = data["media_files"][tx]
                    check(name == ref["part"] and cid == ref["file_cid"]
                          and tsize == ref["unixfs_tsize"] and len(buf) == ref["file_size"]
                          and sha256(buf).hexdigest() == ref["file_sha256"], "media file", tx)
    check(seen == bulk.keys(), "missing CAR")
    print(f"PASS  9 archives, {len(seen)} CARs, {count} blocks, original metadata URIs and file bytes")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--root", type=Path, default=ROOT, help="Historical source checkout")
    parser.add_argument("--parts", type=Path, help="Directory with nine nft-cars-partNN.tar.gz files")
    args = parser.parse_args()
    check(file_digest(MAP) == MAP_DIGEST, "unexpected supplement SHA-256")
    data = json.loads(MAP.read_bytes())
    bulk, metadata, records = verify_indexes(args.root, data)
    verify_exhibit_notes(args.root, data, records)
    print("PASS  175 tokens, 349 references, 166 unique parent CIDs, 73 corrections, 12 exhibit notes")
    if args.parts:
        verify_parts(args.parts, data, bulk, metadata)
    else:
        print("Index only. File descriptors are recorded inputs. Add --parts DIR to verify bytes.")


if __name__ == "__main__":
    try:
        main()
    except (ValueError, TypeError, KeyError, OSError, IndexError, EOFError, tarfile.TarError) as exc:
        print("FAIL", exc, file=sys.stderr)
        sys.exit(1)
