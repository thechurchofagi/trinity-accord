"""Offline, read-only check of Chronicle 76 from the original CAR or backup part 04."""

import argparse
import base64
import hashlib
import json
from pathlib import Path
import tarfile


ROOT = Path(__file__).resolve().parents[1]
PART_SHA = "ce7af919d22467366de25a6b5740be978af3689ac59d2216a19ef791439b164b"
CAR_SIZE = 640597


def check(condition, message):
    if not condition:
        raise ValueError(message)


def read_car(path, info):
    if path.stat().st_size == CAR_SIZE:
        data = path.read_bytes()
    else:
        with path.open("rb") as part:
            check(hashlib.file_digest(part, "sha256").hexdigest() == PART_SHA,
                  "expected the exact backup part 04 or individual CAR")
        with tarfile.open(path, "r:gz") as archive:
            member = archive.getmember("./" + info["arweave_txid"] + ".car")
            check(member.isfile() and member.size == CAR_SIZE, "unexpected member")
            data = archive.extractfile(member).read()
    check(hashlib.sha256(data).hexdigest() == info["metadata_car_sha256"], "CAR mismatch")
    return data


def section(data, start):
    size = 0
    for i in range(9):
        octet = data[start + i]
        size |= (octet & 127) << (7 * i)
        if octet < 128:
            pos = start + i + 1
            check(pos + size <= len(data), "truncated CAR")
            return data[pos:pos + size], pos + size
    raise ValueError("invalid section length")


def verify(path):
    corrections = json.loads((ROOT / "api/corrections-index.json").read_bytes())
    record, = [r for r in corrections["records"] if r["id"] == "repo-2026-12-15-evidence-readings"]
    info = record["chronicle_76"]
    data = read_car(path, info)
    root = info["metadata_root_cid"]
    check(root.startswith("b"), "expected base32 CID")
    cid = base64.b32decode(root[1:].upper() + "=" * (-(len(root) - 1) % 8))
    check(len(cid) == 36 and cid[:4] == bytes.fromhex("01551220"), "expected raw SHA-256 CIDv1")
    header, pos = section(data, 0)
    # Exact DAG-CBOR encoding of this one-root CARv1 header.
    check(header == bytes.fromhex("a265726f6f747381d82a582500") + cid + bytes.fromhex("6776657273696f6e01"),
          "unexpected header")
    block, end = section(data, pos)
    check(end == len(data) and block.startswith(cid), "expected one root block")
    raw = block[len(cid):]
    check(hashlib.sha256(raw).digest() == cid[4:], "CID digest mismatch")
    obj = json.loads(raw.decode("utf-8"))
    body = obj["description"].encode("utf-8")
    check(hashlib.sha256(body).hexdigest() == info["description_utf8_sha256"], "description mismatch")
    mirror = (ROOT / info["file"]).read_bytes()
    check(hashlib.sha256(mirror).hexdigest() == info["corrected_mirror_sha256"], "file mismatch")
    check(mirror.startswith(("# " + obj["name"] + "\n").encode("utf-8")), "title mismatch")
    check(mirror.partition(b"\n## Description\n\n")[2] == body, "text mismatch")
    print("PASS", obj["name"], len(body), "UTF-8 description bytes")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path, help="metadata CAR or original nft-cars-part04.tar.gz")
    verify(parser.parse_args().source)
