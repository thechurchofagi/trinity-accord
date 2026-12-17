# Chronicle mint log reconciliation

17 December 2026 · Ethereum mainnet · 175 mint transactions in 175 blocks

For event lookup, use [resolution.json](resolution.json) → `entries[].log_index` or [the identity index](../../nft-identity-index.json) → `assets[].mint.log_index`. All 175 match the reconstructed positions. The [timestamp export](../../nft-text-descriptions/eth-mint-timestamps.json) is a historical input to [TA-TR-2026-33](https://doi.org/10.5281/zenodo.25317834). Keep it intact. Its `log_index` points to another transaction and another emitting contract in 173 cases. All 175 transaction hashes, block numbers and UTC block timestamps agree with the verified mints.

## What differed

[JSON-RPC defines logIndex within the block](https://ethereum.org/en/developers/docs/apis/json-rpc/#eth_getfilterchanges). Transaction positions, receipt-local log positions and block log positions all start at zero. For a transaction at position *i*, count every log in every receipt before *i*, then add the position of the mint inside receipt *i*. The receipt encoding contains the ordered logs. It does not store a block-wide log number.

| Chronicle entries | Count | Logs in target receipt | Mint position in receipt | Reconstructed minus old |
| --- | ---: | ---: | ---: | ---: |
| ERC-721 with discrepancies | 171 | 3 | 0 | +3 |
| ERC-1155 E8 and E9 | 2 | 5 | 4 | +5 |
| ERC-721 E70 and E74 | 2 | 3 | 0 | 0 |

In [E1](https://etherscan.io/tx/0x10f94d9e8572108b12b31d33e81c5cb2f2330a77da2190616f9c847c07cace5c), block 19,446,149 has 157 logs before transaction 120. The mint is that transaction's first log. Position 154 falls in transaction 119. In E8 there are 379 earlier logs and four logs before the mint inside the receipt, giving 383. The old value was 378. E9 moves from 214 to 219. E70 and E74 retain 314 and 266. A blanket addition would corrupt both controls.

Join on chain ID, case-normalized contract and full decimal token ID. The 175 rows contain only 156 distinct token IDs across four contracts. E70 is last in the timestamp export. E74 is row 73 there. Ordinals follow [the Chronicle index](../../nft-text-descriptions/chronicle-index.json).

## Where the error entered

1. [Before the bulk scan](https://github.com/thechurchofagi/trinity-accord/blob/02149d06262c72e815b12c5765bb37ecd88b8cc0/nft-text-descriptions/eth-mint-timestamps.json) the file had 175 placeholders and no log numbers. The [20 May 2026 bulk result](https://github.com/thechurchofagi/trinity-accord/commit/de1faef7dd575f41f4105617102e26961c199c61) populated 174. All 173 discrepancies were already present. Only E74 matched among these hits.
2. The [historical scanner](https://github.com/thechurchofagi/trinity-accord/blob/de1faef7dd575f41f4105617102e26961c199c61/scripts/enrich_nft_timestamps.py#L237-L250) copied `eth_getLogs` → `logIndex` with hexadecimal-to-integer conversion. It fetched time from the block and accepted the event coordinate without checking the transaction receipt or preceding receipts. The [single recovery](https://github.com/thechurchofagi/trinity-accord/commit/9c9ec2be2b5d6034c3991298719a1ef2a3be478b) supplied E70. The file has remained byte-identical since that recovery.
3. The [July identity generator](https://github.com/thechurchofagi/trinity-accord/blob/c2cdb84532e806fceefe822927edd4ec711d0b94/scripts/generate_nft_identity_index.mjs#L398-L424) checked the selected event against its transaction receipt. This follow-up also reconstructs the number from the start of the block.

**Mechanism and attribution.** Every discrepancy equals exactly one complete target receipt's log count. A known way to produce this pattern is to read a stored first-log offset as the offset immediately after the transaction and subtract its log count again. For a starting offset `S`, length `N` and local position `p`, this yields `S − N + p` instead of `S + p`. See the [Erigon receipt format change](https://github.com/erigontech/erigon/pull/15918/files) and [maintainer discussion of historical snapshots](https://github.com/erigontech/erigon/issues/18656#issuecomment-3750255327). This mechanism reproduces all 173 deviations. The [original run](https://github.com/thechurchofagi/trinity-accord/actions/runs/26156646331) no longer exposes the job log or raw responses. The scanner accepted configured endpoints and fallbacks. The evidence cannot identify the original provider, client, version or why E74 escaped the offset.

## Reproduction

The [first capture](https://github.com/thechurchofagi/trinity-accord/actions/runs/49998656218) checked all 175 frozen L2 witnesses, verified the timestamp against each hashed execution header, and captured block receipts, individual transaction receipts and filtered mint logs. The [second capture and offline replay](https://github.com/thechurchofagi/trinity-accord/actions/runs/49999235879) reconstructed every receipts trie from ordered receipt bytes. All 175 roots matched the frozen block headers. All 175 target receipts matched the existing proof bytes. The second block capture used BlockPI for 160 blocks and dRPC for 15. The first used dRPC for all 175. Agreement with the header roots is the check even where providers overlap.

### Quick check in this checkout

```sh
python3 scripts/verify_chronicle_mint_logs.py
python3 -m unittest discover -s tests -p test_chronicle_mint_logs.py
python3 scripts/verify_chronicle_mint_logs.py --timestamps > /tmp/chronicle-timestamps-resolved.json
```

This checks the SHA-256 pins, identity joins, per-transaction counts in [block.json.gz](block.json.gz), lookup positions and exact derived JSON. The optional export preserves the original file's row order and every field except the 173 wrong log numbers. The `--json` option prints the crosswalk. Each entry retains `legacy_log_index` and the transaction and receipt position it actually selects. The compact counts alone cannot prove a receipts root.

### Full offline replay

[The separate audit snapshot](https://github.com/thechurchofagi/trinity-accord/tree/b504ad26350dcd38c8212945fa6ffbf62baafb97/audit/chronicle-logs) includes the 175 compressed ordered receipt lists, their hashes, the compact capture, individual receipts, filtered logs and the capture and replay scripts. In a separate checkout of commit `b504ad26350dcd38c8212945fa6ffbf62baafb97`, install the pinned proof dependencies once. The replay itself needs no network.

```sh
python3 -m pip install 'trie==3.1.0' 'eth-hash[pycryptodome]==0.7.1' 'rlp==4.1.0'
python3 audit/chronicle-logs/replay.py
```

Expected totals are 175 matching roots, 34,435 receipts and 89,182 logs. The main checkout and the replay snapshot share the same `block.json.gz` (SHA-256 `2fe3cc450b8b08040f0f3d4d680687387182dfcbb55736ddfce294d04a46e936`). The [existing proof annex](../../evidence/nft-proof-annex-v1/README.md) supplies the execution headers, transaction inclusion, receipt inclusion and mint semantics. Its checkpoint assumptions still apply.

The two timestamp scanners now produce diagnostics outside the historical directory and check reported hits against the resolution. Both manual workflows have read-only repository permissions. The Chronicle texts, timestamp export, identity index, proof annex, historical paper and original replication material retain their original bytes. This finding concerns where to locate mint events. It does not assess the historical truth of narrative claims or infer authorship.
