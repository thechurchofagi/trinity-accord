# Offline verification of Chronicle mint positions

The repository snapshot includes 175 complete ordered Ethereum block receipt lists. No separate branch, RPC endpoint or block explorer is needed to check them. The [original investigation](README.md) and the [historical crosswalk](resolution.json) remain byte-for-byte unchanged.

## Replay on a disconnected machine

Use Python 3.12 with the existing proof dependencies (rlp 4.1.0, trie 3.1.0 and eth-hash 0.7.1 with the pycryptodome backend). Provision those packages and their dependencies before disconnecting, or install them from a local wheel directory. From the root of the restored source tree run

```sh
python3 -IB scripts/verify_chronicle_mint_logs.py
python3 -IB audit/chronicle-logs/replay.py
python3 -B evidence/nft-proof-annex-v1/verification/verify_nft_proof_annex.py
```

The first command checks the original indexes and recomputes the crosswalk using compact counts. The second reads every receipt, rebuilds each receipts trie and compares its root to the hash-checked execution header in the frozen witness. It compares each target receipt with the existing inclusion proof, checks the event and reconstructs the global offset from preceding logs plus the receipt-local position. It also checks the original per-transaction and filtered RPC observations. The third verifies the collection commitment and the existing execution and checkpoint-relative Beacon witnesses.

The full replay accepts no arguments. It never refreshes data. Expected results are 175 roots, 34,435 receipts, 89,182 logs, 173 historical differences, 2 unchanged positions and 0 differences against the identity index. A missing file, changed digest, incomplete list or mismatched root stops verification. The old log positions remain available in the timestamp table.

## Provenance and limits

[Original ordered receipt snapshot](https://github.com/thechurchofagi/trinity-accord/tree/b504ad26350dcd38c8212945fa6ffbf62baafb97/audit/chronicle-logs). The 175 `blocks/*.rlp.xz` files, [inventory and SHA-256 digests](blocks/inventory.json), `single.json.gz` and `filtered.json.gz` are exact copies. Each XZ file expands to an RLP list of encoded receipts in transaction order. The inventory SHA-256 is `eb5cec5ff8241cd6b62ddd992ccfa78adab06daac32d35fddba3fc37e8ff1aff`. The count snapshot `block.json.gz` is retained from the first capture. The new local reader omits the collection mode of the historical scripts.

The new files cover receipts. The signed mint transactions and proofs are in the [NFT annex](../../evidence/nft-proof-annex-v1/README.md). The supplemental files do not include every unrelated signed transaction, a genesis-to-tip validation or proof of narrative claims. They do not alter the Bitcoin Originals or earlier archival releases.

## Other offline checks in this repository

```sh
python3 -B evidence/bitcoin-inscription-proof-annex-v2/verification/verify_annex.py
python3 -B evidence/ethereum-evidence-annex-v1/verification/verify_annex.py
```

These cover 12 Bitcoin inscription witnesses and 12 separate Ethereum evidence anchors. [Polygon and Base](../../docs/SIDECHAIN_STRICT_VERIFICATION.md) use distinct [execution and content data](https://doi.org/10.5281/zenodo.22012616) and [settlement and finality material](https://doi.org/10.5281/zenodo.22710291). Keep both deposits and the verification source for those deeper checks. The [recovery catalog](../../preservation/recovery-catalog.json) describes the archive boundaries. A source capsule never implicitly replaces the separate binary deposits.
