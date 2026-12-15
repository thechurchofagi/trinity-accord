#!/usr/bin/env python3
import hashlib
import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
DIR = ROOT / "nft-text-descriptions"
INDEX = DIR / "index.json"

# Metadata root bafkreicsxb6enpf2zy2gqu2fbszhlj24os2usbildilbgma7wosw3ryb6u.
# Hash the decoded description as UTF-8, including both final LF bytes.
KOREA_ACT_KEY = (
    "0x019372bbee377109b8eae66d7267f5c4eaadbb79",
    "85210329807936527805363210873332413577559846505703131855064182995898737885251",
)
KOREA_ACT_TITLE = "ASIMilestones: Korea's AI Act - A Global Blueprint (한국 AI 법안 - 글로벌 청사진)"
KOREA_ACT_DESCRIPTION_SHA256 = "a4616fa9c2bffe12d51a59e5f0e63f8de80052bd7e13683dc04c5a3e1ebca2bf"

errors = []

def require(cond, msg):
    if not cond:
        errors.append(msg)

require(DIR.exists(), "nft-text-descriptions directory missing")
require(INDEX.exists(), "nft-text-descriptions/index.json missing")

index = json.loads(INDEX.read_text(encoding="utf-8"))
require(len(index) == 175, f"index should contain exactly 175 entries, found {len(index)}")

# Uniqueness check
seen_keys = set()
valid = 0
empty = []
missing = []
malformed = []

for item in index:
    contract = item.get("contract", "").lower()
    token_id = str(item.get("token_id", ""))
    key = (contract, token_id)
    if key in seen_keys:
        malformed.append(f"{key}: duplicate contract/token_id in index")
    else:
        seen_keys.add(key)

    file_name = item.get("file")
    if not file_name:
        malformed.append(f"{contract} {token_id}: missing file")
        continue
    p = DIR / file_name
    if not p.exists():
        missing.append(file_name)
        continue
    raw = p.read_bytes()
    text = raw.decode("utf-8").strip()
    if not text:
        empty.append(file_name)
        continue
    if "# " not in text:
        malformed.append(f"{file_name}: missing '# ' heading")
        continue
    if "**Contract**:" not in text:
        malformed.append(f"{file_name}: missing '**Contract**:'")
        continue
    if "**Token ID**:" not in text:
        malformed.append(f"{file_name}: missing '**Token ID**:'")
        continue
    header, _, body = raw.partition(b"\n## Description\n\n")
    if not body.strip():
        malformed.append(f"{file_name}: missing description heading or empty body")
        continue
    if (b"Description Pending" in header or "Description Pending" in item.get("name", "")
            or body.lstrip().startswith(b"NFT metadata description pending on-chain verification")):
        malformed.append(f"{file_name}: unresolved metadata placeholder")
        continue
    if key == KOREA_ACT_KEY:
        require(
            item.get("name") == KOREA_ACT_TITLE and header.startswith(("# " + KOREA_ACT_TITLE + "\n").encode()),
            "Chronicle #76 title differs from recovered metadata",
        )
        require(
            hashlib.sha256(body).hexdigest() == KOREA_ACT_DESCRIPTION_SHA256,
            "Chronicle #76 description differs from recovered metadata, including final newlines",
        )
    valid += 1

require(KOREA_ACT_KEY in seen_keys, "missing recovered Chronicle #76 identity")
require(valid == 175, f"expected exactly 175 non-empty valid descriptions, found {valid}")
require(len(empty) == 0, f"empty description files found: {empty[:10]}")
require(len(missing) == 0, f"missing description files found: {missing[:10]}")
require(len(malformed) == 0, f"malformed description files found: {malformed[:10]}")

if errors:
    print("NFT_TEXT_DESCRIPTION_MIRROR_INTEGRITY_FAIL")
    for e in errors:
        print("-", e)
    sys.exit(1)

print("NFT_TEXT_DESCRIPTION_MIRROR_INTEGRITY_OK")
