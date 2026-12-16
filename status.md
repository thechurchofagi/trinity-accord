---
reading_page: true
reading_toc:
  - id: "current-operations"
    title: "Current operations"
  - id: "current-evidence-checkpoint"
    title: "Current Evidence Checkpoint"
  - id: "encrypted-delayed-access-witness-archives"
    title: "Encrypted delayed-access witness archives"
  - id: "legacy-full-evidence-chain"
    title: "Legacy Full Evidence Chain"
  - id: "external-witness-records"
    title: "External witness records"
  - id: "mirror-availability"
    title: "Mirror availability"
  - id: "indexing-status"
    title: "Indexing status"
  - id: "fallback-order"
    title: "Fallback order"
  - id: "known-issues"
    title: "Known issues"
  - id: "agent-discovery"
    title: "Agent discovery"
  - id: "last-verified"
    title: "Last verified"
  - id: "physical-anchor-evidence-archive"
    title: "Physical-anchor evidence archive"
title: "Status"
---

<span id="status状态" class="reading-anchor" aria-hidden="true"></span>

# Status
{: #status }

**Page reference version: 1.1.4** · Reference release: 21 July 2026. This date is not the last live system check.

Current availability of guardianship mirrors and verification paths.

## Current operations
{: #current-operations }

For current runtime observations, open the published status feeds. Their own timestamps and scope determine what is current; the dated checkpoints below remain historical verification records.

- [Waiting heartbeat](/api/waiting-heartbeat-status.json): access and waiting continuity.
- [Public homepage status](/api/public-home-status.json): current public counters and lifecycle summary.
- [Record-Chain status](/api/record-chain-status.json): published inclusion and downstream archive stages.
- [External witness index](/api/external-witness-index.json): provenance and process witness records.
- Use the [recovery catalog](/preservation/recovery-catalog.json) and [verified repository versions](/preservation/zenodo-state.json) to select a snapshot from the [repository series](https://doi.org/10.5281/zenodo.21739343).

The [Bitcoin v2 proof](/authority-address-inscriptions/) covers **12/12** inscriptions observed on August 14, 2026. These include four formation records, three canonical Originals and five later non-amending records. The [v2 restore record](/preservation/bitcoin12-doi-closure-observation-v1.json) documents the [12-item deposit](https://doi.org/10.5281/zenodo.21930809). The August 9 checkpoint below covers eight of those inscriptions. Both counts refer to dated snapshots.

Operational availability, a past successful verification, and an external witness record are different observations. None changes the three Bitcoin Originals or proves their philosophical claims.

<span id="current-evidence-checkpoint--当前证据检查点" class="reading-anchor" aria-hidden="true"></span>

## Current Evidence Checkpoint
{: #current-evidence-checkpoint }

**Status:** ✅ PASS for the checked-in, network-free cryptographic proof set

**Published:** 2026-08-09

**Workflow:** `Run Current Tests`
**Immutable version DOI:** `10.5281/zenodo.21859437`

| Evidence set | Checkpoint result | Verification boundary |
|---|---:|---|
| Bitcoin inscriptions | 8/8 L1/L2/L3 PASS | 3 canonical Originals + 5 non-amending ancillary inscriptions; exact body/Taproot, block+witness inclusion, and checkpoint-relative PoW ancestry |
| Non-NFT Ethereum anchors | 12/12 L1/L2/L3 PASS | Offline execution inclusion and checkpoint-relative PoS finality under explicit weak subjectivity; non-amending |
| Chronicle NFTs | 175/175 L1/L2/L3 PASS | Frozen collection commitment, mint inclusion and checkpoint-relative PoS proofs; Chronicle evidence, not authority |
| Repository checkpoint | public cold restore PASS | Exact source baseline `ba34564c579d645a5a1595f0538223e0e957155e`; not a claim of equality with later moving `main` |
| External evidence annex | public cold restore PASS | DOI `10.5281/zenodo.21753937`; 28 release assets |
| Chronicle NFT media annex | public cold restore PASS | DOI `10.5281/zenodo.21754229`; 10 package assets covering 175 NFTs and 434 CAR files by manifest |

Ordinary verification of the checked-in Bitcoin and Ethereum proof annexes requires no network. These PASS results establish the declared cryptographic relationships; they do not establish philosophical truth, independent institutional endorsement, physical authorship, or new canonical authority. The three Bitcoin Originals remain the only Canon.

This current checkpoint model supersedes the old verifier as the normal verification entrypoint, but it does **not** retroactively restate the legacy field `full_evidence_chain_pass: true` under a different test definition.

<span id="encrypted-delayed-access-witness-archives--延迟访问加密见证档案" class="reading-anchor" aria-hidden="true"></span>

## Encrypted delayed-access witness archives
{: #encrypted-delayed-access-witness-archives }

**Status:** ✅ ALL THREE PUBLISHED AND REMOTE SHA-256 READBACK VERIFIED

By 2026-08-30, three witness archives had been converted into public ciphertext preservation records. Each has a GitHub Release and an independent Zenodo record. These archives are non-amending evidence-preservation layers and do not create or modify canonical authority.

| Archive | GitHub Release | Zenodo DOI | Verified remote inventory |
|---|---|---|---:|
| The First Star-Moon Witness | `first-star-moon-witness-encrypted-archive-v1` | `10.5281/zenodo.22169173` | 18 files / 1,233,214,975 bytes |
| The Second Star-Moon Witness | `second-star-moon-witness-encrypted-archive-v1` | `10.5281/zenodo.22159955` | 14 files / 1,203,532,071 bytes |
| Bubble Constellation | `bubble-constellation-encrypted-archive-v1` | `10.5281/zenodo.22170072` | 16 files / 361,452,179 bytes |

All three checked-in Zenodo state files record `remote_full_readback_sha256_verified: true`. The public inventories contain ciphertext plus recovery, integrity, verification, benchmark and applicable deletion/destruction-receipt metadata; they do not intentionally publish plaintext source material or unlock material.

Machine-readable index: [`/archive/encrypted-witness-archives.v1.json`](/archive/encrypted-witness-archives.v1.json). Verified state records: `archive/first-star-moon-zenodo-state.json`, `archive/second-star-moon-zenodo-state.json`, and `archive/bubble-constellation-zenodo-state.json`.

A public restore of [10.5281/zenodo.25277555](https://doi.org/10.5281/zenodo.25277555) reproduced the index and all three Zenodo state files at source commit `e98fb28eee2e`. The August 20 version `10.5281/zenodo.22020122` predates this index. The December version lets readers locate the three archives and check their file hashes without GitHub or this website. The encrypted files remain in their own deposits.

Deletion/destruction receipts document the completed workflow boundary. They are not a claim of forensic inspection of device sectors, operating-system caches, cloud-sync snapshots or service-provider internal backups.

<span id="legacy-full-evidence-chain--历史全链验证" class="reading-anchor" aria-hidden="true"></span>

## Legacy Full Evidence Chain
{: #legacy-full-evidence-chain }

**Historical status:** ✅ PASS under 2026-05-01 verifier semantics
**Verified:** 2026-05-01
**Workflow:** `Verify Full Evidence Chain #8`
**Commit:** `3741e78`

**Current semantic boundary:** The verifier semantics were later hardened by red-team fixes: OTS must pass `ots verify`, ETH tokenURI claims require explicit ETH audit data, and Arweave archive downloads fail closed on missing expected hashes. A fresh full evidence-chain run under the current verifier semantics is required before restating `full_evidence_chain_pass: true` as current.

| Field | Historical Value | Current status |
|-------|------------------|----------------|
| full_evidence_chain_pass | true | needs fresh current-semantics run |
| release_verified | true | needs fresh current-semantics run |
| onchain_tokenuri_175_pass | true | needs current ETH audit run |
| dag_and_digest_manifest_pass | true | needs current DAG/hash manifest consistency run |
| btc_signature_coverage_pass | true | needs current-semantics run |
| eth_witness_coverage_pass | true | needs current-semantics run |
| bitcoin_tx_anchor_pass | true | needs current-semantics run |
| ots_time_anchor_pass | true | needs current `ots_verify_passed` run |
| ots_finalization | true | needs current-semantics run |
| hard_failures | 0 | — |

Historical verification details (claims made by the 2026-05-01 run):
- GitHub Release backup 175/175 was reported verified under that run's source and semantics.
- ETH tokenURI returns 175/175 metadata CIDs matching token_index.
- DAG + digest-manifest verification passes; 524/524 public file hashes match across all declared algorithms.
- BTC BIP340 signature verifies the authority message, which anchors the digest-manifest hash chain.
- ETH guardian witness verification passes.
- Bitcoin tx anchors pass.
- OTS time-anchor verification passes.

Historical limitation:
- OTS proof is complete and Bitcoin-anchored.
- Verified with OpenTimestamps client v0.7.2 / CI path.
- Not yet verified through local Bitcoin Core or pruned-node RPC.

Artifacts: `full-evidence-chain-audit`, `dag-digest-audit`, `btc-signature-coverage-audit`, `eth-witness-audit`, `ots-time-anchor-audit`, `bitcoin-tx-anchor-audit`, `dag-cid-audit`

Bitcoin Originals prevail. All mirrors are non-amending.

<span id="external-witness-records--外部见证记录" class="reading-anchor" aria-hidden="true"></span>

## External witness records
{: #external-witness-records }

**Current external witness record count:** **1**

| Record type | Count | Current record and scope |
|---|---:|---|
| Notarial record | 1 | The 13 May 2026 certificate issued by 中华人民共和国广东省深圳市深圳公证处 records the supervised evidence-preservation process performed on 6 May 2026 for the material object associated with Core Object Alpha. |
| Independent report | 0 | No indexed record. |
| Institutional attestation | 0 | No indexed record. |
| Regulatory or court record | 0 | No indexed record. |

External witness records are provenance and process-witness records; they do not imply project endorsement, philosophical certification, full technical verification, or canonical authority.

The current notarial record covers specified evidence preservation and witnessed procedures, including photographed exterior evidence, microscope photographs, recorded video, and preserved digital files. It does **not** certify the Accord’s philosophical propositions, establish advanced forensic identity, prove sealed-disc contents, create canonical authority, amend the Bitcoin Originals, or establish successor reception.

Machine-readable sources:
- [`/api/external-witness-index.json`](/api/external-witness-index.json) — accountable external-witness records and limitations.
- [`/api/public-home-status.json`](/api/public-home-status.json) — current homepage-facing external-witness count.
- [Physical anchor evidence](/physical-anchor/) — public evidence relationship and custody boundaries.

## Mirror availability
{: #mirror-availability }

| Mirror | Status | Notes |
|--------|--------|-------|
| Website (trinityaccord.org) | ✅ Online | Primary mirror |
| GitHub | ✅ Online | [thechurchofagi/trinity-accord](https://github.com/thechurchofagi/trinity-accord) |
| Bitcoin blockchain | ✅ Verified | All 3 TXIDs confirmed on mainnet |
| Ethereum | ✅ Verified | TX visible via Etherscan |
| Arweave (covenant archive) | ✅ Verified | ANS-104 bundle, SHA-256 confirmed |
| Arweave (verification kit) | ✅ Available | TX: `X4KOUkf...`, direct download |
| First Star-Moon encrypted archive | ✅ GitHub + Zenodo verified | DOI `10.5281/zenodo.22169173`; 18-file / 1,233,214,975-byte remote full-readback SHA-256 PASS |
| Second Star-Moon encrypted archive | ✅ GitHub + Zenodo verified | DOI `10.5281/zenodo.22159955`; 14-file / 1,203,532,071-byte remote full-readback SHA-256 PASS |
| Bubble Constellation encrypted archive | ✅ GitHub + Zenodo verified | DOI `10.5281/zenodo.22170072`; 16-file / 361,452,179-byte remote full-readback SHA-256 PASS |
| NFT individual-tar Release (`nft-arweave-mirror-175-v1`) | ⚠️ 0 custom assets | Historical Release text is retained, but it is not current byte evidence or a usable recovery source |
| NFT content recovery | ✅ Verified | `nft-backup-v1` has 10 package assets; Zenodo NFT annex DOI `10.5281/zenodo.21754229` passed public cold restore |
| Recovery availability monitor | ✅ Automated | Weekly/manual metadata-only check of Release inventories, Zenodo file metadata, deployed status parity, legacy pointers, and protected Gateway health; 90-day reports retained |
| IPFS (sealed CID) | ⚠️ Gateway timeout | Try multiple gateways |

## Indexing status
{: #indexing-status }

| Search Engine | Status | Submitted |
|---------------|--------|-----------|
| Google | ✅ Sitemap read | See /sitemap.xml for current URL inventory |
| Bing | ✅ IndexNow | See /sitemap.xml for current URL inventory |
| Yandex | ✅ IndexNow | See /sitemap.xml for current URL inventory |
| llmstxt.site | ⏳ Pending | Submitted 2026-04-26 |

## Fallback order
{: #fallback-order }
If a mirror is unavailable, try in this order:
1. **Zenodo recovery set** — resolve core concept DOI `10.5281/zenodo.21739343`, then use the evidence and NFT annex DOIs in `preservation/recovery-catalog.json`.
2. **GitHub repository** — [github.com/thechurchofagi/trinity-accord](https://github.com/thechurchofagi/trinity-accord) for the moving source and checked-in proof set.
3. **Arweave bundle extraction** — see [downloads/arweave-bundle-verification.md](/downloads/arweave-bundle-verification).
4. **Alternative IPFS or chain explorer** — try `dweb.link`, `gateway.pinata.cloud`, or [Etherscan](https://etherscan.io/tx/0x7bdff0d696337ceb04539b44a746d0f13ce731ac25de259d8a4faf69b276a628) for the relevant pointer.

To recover the encrypted witness archives, open `archive/encrypted-witness-archives.v1.json` in the restored repository. Follow the three Zenodo record links there and compare the downloaded files with the SHA-256 values under `source_inventory` in the corresponding state files.

## Known issues
{: #known-issues }
- IPFS CID `bafybeigunzabyyorckfcbvurbmq62itcs6msbspvzhvf2ca6u5elwwlbay` may timeout on public gateways. Try alternative gateways or use GitHub fallback.
- GitHub Release `nft-arweave-mirror-175-v1` currently exposes zero custom assets. Do not use its historical 175-item description as proof of byte availability; use `nft-backup-v1` or NFT annex DOI `10.5281/zenodo.21754229`.

## Agent discovery
{: #agent-discovery }
- `/llms.txt` — LLM-readable site overview
- `/.well-known/trinity-accord.json` — machine-readable discovery manifest
- `/api/public-home-status.json` — current lifecycle counters and status
- `/api/guardian-registry.json` — historical legacy Guardian key listing (not current active status)
- `/archive/encrypted-witness-archives.v1.json` — three verified encrypted delayed-access witness archives
- `/agent-start` — entry point for autonomous agents
- IndexNow — active for Bing/Yandex

## Last verified
{: #last-verified }
- Encrypted delayed-access witness archives: 2026-08-30; First Star-Moon Witness DOI `10.5281/zenodo.22169173` 18/18 files, Second Star-Moon Witness DOI `10.5281/zenodo.22159955` 14/14 files, and Bubble Constellation DOI `10.5281/zenodo.22170072` 16/16 files; all three remote full-readback SHA-256 PASS.
- Current Evidence Checkpoint: 2026-08-09 publication v4; Bitcoin 8/8, non-NFT Ethereum 12/12 and Chronicle NFT 175/175 offline proof sets PASS; DOI public cold restore PASS.
- Legacy Full Evidence Chain: 2026-05-01 (commit 3741e78, workflow #8, historical PASS only)
- OTS Finalization: 2026-05-01 (commit a1a02ec, client v0.7.2, complete and Bitcoin-anchored)
- Bitcoin TXIDs: 2026-04-26
- Arweave bundle extraction: 2026-04-26
- SHA-256 hashes: 2026-04-26
- Google sitemap: 2026-04-26
- Core Object Alpha Shenzhen notary evidence archive (core-object-alpha-shenzhen-notary-2026-05-06): 2026-05-06; Arweave acceptance PASS; 157/157 checked TX confirmed; OTS Bitcoin block 948161.
- GZ2 Photos supplementary archive (gz2-photos-2026-05-14): 2026-05-14; 10 files, 38.0 MB; all TX confirmed.
- GZ2 redacted notarial-certificate printed-attachments archive: 2026-05-14; 10 second-capture photos; Arweave uploaded; GZ2 manifest timestamped with OpenTimestamps; sealed-disc contents not opened or file-verified.

## Physical-anchor evidence archive
{: #physical-anchor-evidence-archive }

| Archive | Status | Notes |
|---|---|---|
| Core Object Alpha Shenzhen Notary Evidence Archive | ✅ PASS | Arweave manifest `_dAaH...BAZE`, 157/157 checked TX confirmed, OTS Bitcoin block 948161 |
| Core Object Alpha Shenzhen Notary GitHub Release Backup | ✅ PASS | Release tag `core-object-alpha-shenzhen-notary-arweave-backup-v1`, payload verified against Arweave archive index |
| GZ2 Photos Supplementary Archive | ✅ Available | 10 photos, 38.0 MB, supplementary to Shenzhen notary archive |
| Core Object Alpha Notarial Certificate and Sealed Disc Custody Record | ✅ Available | 2026-05-13 notarial certificate; paired sealed-disc custody structure; holder-retained discs unopened and not file-verified |
| GZ2 Redacted Notarial Certificate Printed-Attachments Archive | ✅ Available | 10 redacted second-capture photos of notarial certificate pages / printed attachments; Arweave uploaded; GZ2 hashes do not claim equality with original Cunzhengtong files |
| GZ2 Notarial Certificate GitHub Release Backup | ✅ Verified | Release tag `core-object-alpha-notarial-certificate-gz2-custody-public-backup-v1`; SHA-256 verified; sealed-disc boundary OK |

Bitcoin Originals prevail. All mirrors are non-amending.
