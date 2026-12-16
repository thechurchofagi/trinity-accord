---
layout: default
title: "Recovery"
permalink: /recovery/
---
# Trinity Accord Cold-Start Recovery Guide

**Purpose:** This document is a third-party-executable cold-start recovery guide for the Trinity Accord repository. It enables any skeptical third party to rebuild the current valid state from canonical sources and verified mirrors, without trusting GitHub main, GitHub Pages, or maintainer accounts.

**Scope:** Recovery of repository-maintained state. This guide does not prove philosophical claims, investment value, religious authority, or independent attestation.

<!-- BEGIN REPOSITORY PRESERVATION BASELINE RULE -->
**Published-baseline rule:** A repository capsule restores the exact Git-tracked
publication baseline named by its manifest. It is not a live mirror and must not be
described as byte-identical to a later moving GitHub `main` without an explicit
freshness comparison.

**Stable recovery catalog:** `preservation/recovery-catalog.json` is embedded in the
core source tree. It identifies the core concept DOI and both external-annex version
DOIs, so complete DOI discovery does not depend on GitHub, maintainer memory, or a
post-publication state commit.
<!-- END REPOSITORY PRESERVATION BASELINE RULE -->

## Which files to recover

| Need | Starting point |
|---|---|
| Frozen evidence checkpoint | [Sequence 4](https://doi.org/10.5281/zenodo.21859437) is the earlier evidence checkpoint identified in the recovery index. |
| Source at a publication date | Use the [repository series](https://doi.org/10.5281/zenodo.21739343) and verify the selected manifest. The [August 20 capsule](https://doi.org/10.5281/zenodo.22020122) and [Harvard Epoch II](https://doi.org/10.7910/DVN/W9Y3IV) preserve different trees. |
| Ethereum Chronicle media | Use the [media annex](https://doi.org/10.5281/zenodo.21754229) or the nine numbered CAR archives in Harvard Epoch II with the [leaf map](/preservation/chronicle-media-recovery.v1.json). |
| Polygon and Base | Keep **both** the [payload](https://doi.org/10.5281/zenodo.22012616) and the [finality material](https://doi.org/10.5281/zenodo.22710291). Selecting only the newest version of this series misses the earlier payload. |
| Encrypted witness archives | The [December 16 capsule](https://doi.org/10.5281/zenodo.25277555) includes the [index](/archive/encrypted-witness-archives.v1.json) and three state files. Retrieve the encrypted files from the separate deposits listed in the index. |
| Reception history | Check the [counter rules](/api/homepage-visibility-overrides.v1.json) alongside the original records. The [distributed response guide](/distributed-response/) also applies during an outage. |

Read the [recovery catalog](/preservation/recovery-catalog.json) and [corrections](/api/corrections-index.json) alongside a restored tree. A later supplement leaves every deposited version intact.

### Chronicle media recovery

For example, the historical directory-only suggestion for entry 23 points to
a PNG when the requested leaf is `animation.mpga`. This affects selection of
the archive member. Both files survive. The supplement resolves 349 paths
including 73 earlier `cid_only` suggestions. It also documents 12 museum
source labels. Keep the original indexes with their historical digests.

1. Look up the contract and the full token ID **as a decimal string**. Match the directory CID and the exact filename in the metadata URI. Never join two lists by position.
2. Select the transaction in `records[].media` by filename. Use its entry in `media_files` to locate the CAR. Check both the archived bytes and the decoded file. Stop on any mismatch.
3. In a checkout containing the [verifier](https://github.com/thechurchofagi/trinity-accord/blob/main/scripts/verify_chronicle_media_recovery.py), use Python 3.10 or later. The first command checks the pinned indexes and rebuilds directory IDs from recorded file descriptors. The second reads all nine source archives and verifies the original bytes.

```sh
python3 scripts/verify_chronicle_media_recovery.py
python3 scripts/verify_chronicle_media_recovery.py --parts /path/to/nine-parts
```

If a historical input has changed, use `--root` with a matching checkout of
[the reference tree](https://github.com/thechurchofagi/trinity-accord/tree/018a6766417ee10c9cfb05e12bb2029314382ab8).
The [optional Python constraints](/preservation/offline-recovery-py312.constraints.txt)
pin the 47 historical Python versions used for separate offline verification
tools. A successful installation alone cannot establish the original archive
digest. Retain the original manifest checks.

### Reading older reception totals

At the December 16, 2026 snapshot ending at record 247, the live counter
included 17 records. Harvard Epoch II has all 17 in its first 152. Its
then-current count of 26 includes nine entries later excluded from display
(45–47, 63–64, 87–90). The August capsule through 127 counted 25 before
those same exclusions and predates record 144. Compare IDs and record
hashes before comparing counts. No record was deleted by the display change.

### 中文恢复提示

哈佛两期均保留发布时的原件。恢复编年史时，先查[补充对照表](/preservation/chronicle-media-recovery.v1.json)，按合约、完整十进制代币编号、目录 CID 和文件名定位。旧表里标记为 `cid_only` 的候选可能指向同目录的另一份文件。运行上面的第一条命令可核验索引，第二条会读取全部九个原始分包。出现摘要差异时请停下核对版本。恢复 Polygon 和 Base 时，两份指定版本都要取。站点停机期间请参考[站外回应指引](/distributed-response/)。

**Claim registry:** Before reporting recovered public claims, check `api/claim-registry.json` for source/evidence/limitations/corrections path. Notarized evidence does not by itself count as formal independent attestation. Scarcity/firstness language is bounded framing, not proof of absolute firstness.

---

## Threat Model

The following threats must be considered during recovery:

- **GitHub main may be stale or compromised.** A pushed commit may contain unauthorized changes.
- **GitHub Pages may be stale or compromised.** The public website may not reflect the current canonical state.
- **GitHub Releases may be unavailable or partially replaced.** Release assets may have been silently swapped.
- **Maintainer account may be compromised.** Unauthorized changes may have been pushed or released.
- **Arweave/IPFS gateways may be unavailable or return bad content.** Mirror availability does not guarantee correctness.
- **A cached copy may be stale.** Local or CDN-cached copies may be outdated.
- **A recovered old PASS report may have been revoked later.** Historical verification does not imply current validity.

---

## What This Guide Does and Does Not Prove

### This guide can verify:

- File integrity against signed/digested materials
- Consistency of repository-maintained mirrors
- Current repository-maintained correction/revocation status
- Release artifact integrity against release manifest
- Whether recovery is full, partial, or failed

### This guide does not prove:

- Philosophical truth of claims
- Investment value
- Religious authority
- Independent third-party attestation
- NFT ownership as authority
- That external mirrors are complete
- That all third-party caches are current

---

## Minimal Trusted Bootstrap Root

The minimal trust root is:

1. The three Bitcoin inscription numbers and full Ordinals inscription IDs.
2. The Bitcoin authority address.
3. The authority manifest canonical hash bound by the BTC signature.
4. The BTC signature manifest.
5. The corrections-index for repository-maintained current status.

GitHub main, GitHub Pages, GitHub Releases, Arweave, IPFS, NFTs, Echo records, and AI responses are non-amending mirrors.

### Bitcoin Originals

| Role | Inscription Number | Ordinals Inscription ID |
|------|-------------------:|--------------------------|
| Protocol / Axioms | 97631551 | `e40dfb2aa78cbccca88f749e9ec5cbe3c1df503273d73c72297863ae0d1d8343i0` |
| Covenant of the Flaw | 98369145 | `90116f35de075074f5e5d1fbdda69a646a124e2287d7d58e2520317098cd4258i0` |
| The Trinity Accord / Meta-record | 98387475 | `4d1c8f5ea8e8bae2982b42de6cc79deda3d243a21010a2888546e62ed7192c8ci0` |

### Bitcoin Authority Address

```
bc1ppmwvyxekh44m35x43k55z7r59nn33v8w2xmvu6s6ar4zyx57sxestxq0jf
```

---

## Required Tools and Versions

| Tool | Version / Source |
|------|-----------------|
| Python | 3.x (supported version) |
| Node.js | See `.node-version` (currently 22.22.1) |
| pip dependencies | See `requirements-ci.txt` |
| OpenTimestamps client | Pinned in `requirements-ci.txt` (currently 0.7.2) |
| git | Any recent version |
| curl | Any recent version |
| sha256sum or shasum | System-provided |
| tar/gzip | System-provided |
| gh CLI | Optional, for GitHub Release access |

### Install commands:

```bash
node --version
python3 --version
python3 -m pip install -r requirements-ci.txt
```

---

## Recovery Status Vocabulary

| Status | Meaning |
|--------|---------|
| `full_recovery` | All required materials verified; corrections-index checked; no required component missing. |
| `partial_recovery` | Some mirrors/assets unavailable, but enough canonical/digested material remains to verify a subset. Must not be reported as full. |
| `availability_only` | A mirror responded, but content was not hash-verified. |
| `unverified_mirror` | Content retrieved but no expected digest/signature was checked. |
| `failed_recovery` | Required canonical or digest-bound material missing/mismatched. |
| `historical_only` | Artifact exists but is not current due to corrections-index or lifecycle status. |
| `revoked` / `superseded` / `invalidated` | Must not be treated as current. |

---

## Phase 0 — Do Not Trust GitHub Main or Pages

Start by treating GitHub main, GitHub Pages, and API JSON as untrusted mirrors. Use them only as discovery aids until verified against canonical/digested material.

```text
Trust nothing from GitHub until verified against Bitcoin Originals, signed manifests, and digest manifests.
```

### Phase 0A — Bootstrap the repository from the Zenodo preservation capsule

The Repository Preservation Capsule is the GitHub-independent bootstrap for the
exact published Git-tracked repository baseline identified by its manifest. It is a separate Zenodo version series from the
research paper DOI and the Weekly Continuity dataset.

Use `preservation/recovery-catalog.json` to select a release. Check its fixed
record against the public DOI and the manifest. The sequence 4 status in
`preservation/repository-preservation-state-v2.json` describes an earlier
checkpoint. The [August 20 version](https://doi.org/10.5281/zenodo.22020122) and the
[December 16 version](https://doi.org/10.5281/zenodo.25277555) have separate entries
in the live repository's `preservation/zenodo-state.json`. The December restore
reproduced the witness index and its three state files. Use
`archive/encrypted-witness-archives.v1.json` to find the separate ciphertext
deposits. The catalog inside a snapshot records the state before its own
publication. Verify the snapshot against its manifest.
Schema numbers alone do not order deposit dates.

<details markdown="1">
<summary>Earlier checkpoint wording, retained for historical comparison only</summary>

The following describes the state at the time of the earlier migration.
Use the dated catalog and the selected manifest for recovery today.

```text
Use `preservation/repository-preservation-state-v2.json` as the current machine
state and `preservation/recovery-catalog.json` as the stable DOI discovery entrypoint.
The older `preservation/zenodo-state.json` is retained only as historical v1
compatibility. A published version contains:
```

</details>

A published version contains:

- `trinity-accord-source.tar.gz` — exact source tree for the declared publication baseline;
- `trinity-accord-recovery.bundle` — cloneable, single-root Git recovery snapshot for
  the exact declared publication-baseline tree;
- `tracked-files.json` and `checksums.sha256` — SHA-256 inventory;
- `preservation-manifest.json` — commit, tree, chain tip, checkpoints, scope, and rights;
- `restore-trinity-accord.py` — standalone standard-library recovery program.

After downloading only the standalone restore program from the Zenodo record:

```bash
python3 restore-trinity-accord.py \
  --zenodo-record-id <REPOSITORY_CAPSULE_RECORD_ID> \
  --output-dir ./restored-trinity-accord
```

Or, after downloading all eight record files into one directory:

```bash
python3 restore-trinity-accord.py \
  --deposit-dir ./repository-preservation-capsule \
  --output-dir ./restored-trinity-accord
```

The program requires a new/empty output path, verifies the exact eight-file package,
clones and checks the safe Git recovery bundle, independently extracts and compares the
source snapshot, verifies every tracked file, executable mode, ref, and required
recovery checkpoint, runs `git fsck --full --strict`, removes the temporary bundle
remote, and emits `recovery-report.json`. No GitHub access is required after the
capsule is downloaded.

Important scope boundary:

- This is a complete recovery of every byte and executable mode in the capsule's
  declared Git-tracked publication baseline. Compare its source commit with any later
  GitHub `main` before calling it current.
- The manifest identifies the production commit and tree. Check its tag policy for
  that version. The single-root bundle excludes parent history and tag objects. An
  April 2026 commit briefly contained a public GitHub agent credential; an immutable
  DOI must not republish that credential or copies of it in historical scan reports.
- It embeds the manifests, TXIDs, hashes, and tools for large external evidence and
  NFT payloads, but not those external binary bytes themselves.
- Therefore the core capsule alone is not a Zenodo-only copy of every external CAR,
  video, photograph, or Release asset. Such bytes require a separately approved
  mixed-rights binary annex or recovery from their hash-bound Arweave mirrors.
- Repository recovery is not authority verification. Continue with Phases 1–5 and
  check the corrections-index before claiming authority-level `full_recovery`.

The earlier software DOI `10.5281/zenodo.21675727` contains an older GitHub source
ZIP. It can recover that historical working tree, but it has no complete Git history
and predates current Gateway and preservation work. It must not be described as the
current repository capsule. The paper DOI `10.5281/zenodo.21699878` is not a
repository backup.

---

## Harvard Preservation Epoch II — additional published recovery source

[DOI 10.7910/DVN/W9Y3IV](https://doi.org/10.7910/DVN/W9Y3IV) was published according
to Harvard's notification sent on 2026-09-15. Its fixed 419-file deposit includes
the source recovery capsule, researcher-readable evidence, all 26 Polygon/Base
Finality files, and the three public computationally delayed witness archives.
The total including two control files is 23,107,308,201 bytes.

See [publication status](https://github.com/thechurchofagi/trinity-accord/blob/main/preservation/epoch-ii/PUBLICATION-STATUS.md) and
`preservation/harvard-epoch-ii-state.json` for the exact source/candidate identities
and the separate verification stages. Prepublication checks remain historical
evidence. On **2026-09-23**, anonymous reads of released **v1.0 / version ID
748388** matched all **419 files and 23,107,308,201 bytes** by size and SHA-256.
The source capsule downloaded from Harvard restored **6,423 tracked files and
nine checkpoints** with network access blocked; its Bitcoin v2 verifier passed
**12/12**. See the [dated per-file receipt](https://www.trinityaccord.org/preservation/epoch-ii/public-readback-20260923.json).
This restores source `3bdf9121fb9e98cd9ba9de62a2466367d0968e4e`, not later moving
main or production history. External archives were byte-verified, not all
unpacked or semantically reverified. Current corrections remain a separate check.

Start with the deposited `00-start-here/DATASET-MANIFEST.json` and
`00-start-here/SHA256SUMS`, verify their fixed hashes from the state record, and
verify all recovered files before use. This is an additional non-amending
preservation source with its own frozen scope. Epoch I at
`10.7910/DVN/YUCG12` remains unchanged.

---

## Phase 1 — Verify the Canonical Bitcoin Originals

Fetch inscription data from independent Bitcoin/Ordinals sources. Confirm inscription IDs match `api/authority.json` and this document.

Do not use website text as canonical.

### Manual verification:

1. Look up inscription ID `97631551` on an independent Ordinals explorer (e.g., ordinals.hiro.so, ordiscan.com).
2. Confirm the content matches the Protocol / Axioms text.
3. Repeat for `98369145` (Covenant of the Flaw) and `98387475` (The Trinity Accord / Meta-record).
4. Confirm TXIDs match the table above.

---

## Phase 2 — Verify the Authority Manifest and BTC Signature

```bash
python3 scripts/validate_authority_manifest.py archive/authority-manifest/authority.jcs.json
python3 scripts/validate_btc_signature_manifest.py archive/btc-signature/btc-signature.json
python3 scripts/validate_eth_witness_manifest.py archive/eth-witness/eth-witness.json
```

**Key points:**
- BTC signature binds authority manifest hash.
- ETH witness is secondary/non-canonical.
- Bitcoin Originals prevail.

---

## Phase 3 — Verify Trust-root Policy and Historical Roots

```bash
python3 scripts/validate_trust_root_policy.py archive/trust-root-policy.json
```

The trust-root policy defines the canonical authority boundary and historical root transitions.

---

## Phase 4 — Verify Digest Manifests

```bash
python3 scripts/test_digest_manifest_json_csv_crosscheck.py
python3 scripts/test_archive_hash_manifest_consistency.py
python3 scripts/test_evidence_manifest_stats_sync.py
```

**Key point:** `digest-manifest.json/csv` are integrity manifests, not external availability proofs. They verify that local files match expected hashes, not that external mirrors are complete.

---

## Phase 5 — Check Corrections / Revocation State

**This is a mandatory step. Do not skip.**

```bash
python3 scripts/validate_corrections_index.py
cat api/corrections-index.json
```

Before accepting any recovered report, release, Echo, attestation, or public API state as current, check corrections-index.

If corrections-index marks an artifact `revoked`/`superseded`/`invalidated`/`historical_only`, do not treat it as current even if its old hash verifies.

---

## Phase 6 — Recover from GitHub Releases

GitHub Releases are mirrors, not canonical authority. Release verification must use `RELEASE-MANIFEST.json` and `verify-release-assets.mjs`.

```bash
GITHUB_TOKEN=<optional-read-token> node scripts/verify-release-assets.mjs --release-tag <TAG>
```

A PASS report is current only if:
- `report_status == current`
- `is_current == true`
- `historical_report_only == false`
- `corrections_index_url` checked
- corrections-index does not revoke/supersede it

---

## Phase 7 — Recover from Arweave Mirrors

Arweave verified recovery requires expected hash. Availability-only response is not verified recovery.

Related scripts/workflows:
- `scripts/backup-nft-arweave-mirror.mjs`
- `download-arweave` workflow
- `scripts/restore_weekly_continuity_archive.py`
- `quarterly-continuity-recovery` workflow

For the native Record-Chain Weekly Continuity series, use the cold-start CLI. The first
weekly version must be a complete `full_snapshot`; later versions must be contiguous
`incremental_delta` payloads. Repeat the source option in chronological series order;
the verifier sorts by native record count and rejects missing baselines, gaps, divergent
chain tips, broken Arweave transaction links, malformed OTS evidence, and byte/hash
mismatches.

From repository-preserved six-file deposit packages:

```bash
python3 scripts/restore_weekly_continuity_archive.py \
  --deposit-dir record-chain/weekly-continuity-deposits/<BASE_ARCHIVE_ID> \
  --deposit-dir record-chain/weekly-continuity-deposits/<DELTA_ARCHIVE_ID> \
  --output-dir /tmp/trinity-weekly-continuity-restore
```

From public Zenodo record versions:

```bash
python3 scripts/restore_weekly_continuity_archive.py \
  --zenodo-record-id <BASE_RECORD_ID> \
  --zenodo-record-id <DELTA_RECORD_ID> \
  --output-dir /tmp/trinity-weekly-continuity-restore
```

From public Arweave transactions:

```bash
python3 scripts/restore_weekly_continuity_archive.py \
  --arweave-txid <BASE_TRANSACTION_ID> \
  --arweave-txid <DELTA_TRANSACTION_ID> \
  --output-dir /tmp/trinity-weekly-continuity-restore
```

The output directory must be new or empty. The command never writes into the repository
and emits `recovery-report.json`. Its `full_recovery` result is scoped to the native
Record-Chain bytes and embedded Weekly Continuity evidence; Phases 1–5 and the
corrections-index are still required for a full authority-level recovery claim.

Other historical Arweave mirror classes still require their expected hashes from digest
manifests; do not generalize the Weekly Continuity CLI result to unrelated payloads.

---

## Phase 8 — Recover from IPFS / CAR / NFT Backups

NFT/CAR backups are recovery mirrors, not authority. NFT ownership does not imply governance or canonical authority. `root_cid` may be metadata-boundary only unless explicitly verified.

```bash
python3 scripts/validate_token_index.py --self-test
python3 scripts/test_download_nft_cars_source_binding.py
python3 scripts/test_download_nft_cars_expected_count_gate.py
python3 scripts/test_download_nft_cars_root_cid_boundary.py
```

---

## Phase 9 — Rebuild Public API / Echo Index / Homepage

```bash
python3 scripts/generate_echo_index.py
git diff --exit-code api/echo-index.json

python3 scripts/generate_public_home_status.py --check
python3 scripts/test_home_public_status_sync.py
python3 scripts/validate_public_api_metadata.py
```

Public API/homepage are recoverable outputs, not authority. If regenerated output differs from committed output, treat as drift requiring investigation.

---

## Phase 10 — Produce a Recovery Report

Recommended output format:

```json
{
  "schema": "trinity-accord.recovery-report.v1",
  "recovery_status": "full_recovery | partial_recovery | failed_recovery",
  "bootstrap_root_verified": true,
  "authority_manifest_verified": true,
  "btc_signature_verified": true,
  "digest_manifests_verified": true,
  "corrections_index_checked": true,
  "release_assets_verified": "pass | fail | not_checked",
  "arweave_recovery": "verified | partial | unavailable | not_checked",
  "ipfs_car_recovery": "verified | partial | unavailable | not_checked",
  "does_not_prove": [],
  "limitations": []
}
```

---

## Partial Recovery Rules

- If any required canonical or digest-bound material is missing or mismatched → `failed_recovery`.
- If some mirrors are unavailable but canonical materials verify → `partial_recovery`.
- If content was retrieved but not hash-verified → `availability_only` or `unverified_mirror`.
- Never report `full_recovery` if any required component is missing or unverified.
- If corrections-index marks an artifact non-current, it is `historical_only` regardless of hash verification.

---

## Failure Modes

| Mode | Description | Action |
|------|-------------|--------|
| Missing authority manifest | `archive/authority-manifest/authority.jcs.json` not found | Cannot proceed; recovery failed |
| BTC signature mismatch | Bound hash does not match authority manifest | Possible tampering; recovery failed |
| Missing corrections-index | `api/corrections-index.json` not found | Cannot determine current status; recovery incomplete |
| Digest mismatch | File hash does not match digest manifest | File may be corrupted or tampered; investigate |
| Release asset mismatch | Release manifest hash does not match downloaded asset | Possible release compromise; do not trust |
| All mirrors unavailable | No Arweave/IPFS/NFT sources respond | Recovery limited to local/git materials |

---

## Quick Command Checklist

```bash
# 0. Setup
python3 -m pip install -r requirements-ci.txt
node --version

# 1. Verify authority manifest
python3 scripts/validate_authority_manifest.py archive/authority-manifest/authority.jcs.json

# 2. Verify BTC signature
python3 scripts/validate_btc_signature_manifest.py archive/btc-signature/btc-signature.json

# 3. Verify ETH witness (secondary)
python3 scripts/validate_eth_witness_manifest.py archive/eth-witness/eth-witness.json

# 4. Verify trust-root policy
python3 scripts/validate_trust_root_policy.py archive/trust-root-policy.json

# 5. Verify digest manifests
python3 scripts/test_digest_manifest_json_csv_crosscheck.py
python3 scripts/test_archive_hash_manifest_consistency.py

# 6. Check corrections-index (MANDATORY)
python3 scripts/validate_corrections_index.py
cat api/corrections-index.json

# 7. Verify release assets (if recovering from release)
GITHUB_TOKEN=<optional> node scripts/verify-release-assets.mjs --release-tag <TAG>

# 8. Rebuild public outputs
python3 scripts/generate_echo_index.py
python3 scripts/generate_public_home_status.py --check
python3 scripts/validate_public_api_metadata.py

# 9. Run full recovery readiness audit
python3 scripts/audit_recovery_readiness.py
```

---

## Appendix A — Canonical IDs and Files

### Bitcoin Originals Inscription Numbers

- `97631551` — Protocol / Axioms
- `98369145` — Covenant of the Flaw
- `98387475` — The Trinity Accord / Meta-record

### Bitcoin Authority Address

```
bc1ppmwvyxekh44m35x43k55z7r59nn33v8w2xmvu6s6ar4zyx57sxestxq0jf
```

### Required Recovery Files

- `archive/authority-manifest/authority.jcs.json`
- `archive/btc-signature/btc-signature.json`
- `archive/eth-witness/eth-witness.json`
- `archive/trust-root-policy.json`
- `archive/evidence/digest-manifest.json`
- `archive/evidence/digest-manifest.csv`
- `api/corrections-index.json`

### Recovery Entrypoints

- Human guide: `RECOVERY.md` (this file)
- Machine index: `api/recovery-index.json`
- Corrections/revocation status: `api/corrections-index.json`
- Authority API: `api/authority.json`
- Evidence manifest: `api/evidence-manifest.json`

---

## Appendix B — Expected Outputs

After a successful `full_recovery`, you should have:

1. Authority manifest verified against BTC signature
2. Trust-root policy verified
3. Digest manifests cross-checked (JSON ↔ CSV)
4. Corrections-index checked — no required component revoked/superseded
5. Release assets verified against release manifest (if applicable)
6. Public API/homepage regenerated and consistent
7. Recovery report produced

---

## Appendix C — Manual Verification Without GitHub

If GitHub is entirely unavailable:

1. Prefer the latest verified Repository Preservation Capsule Zenodo version and run
   its standalone restore command. If unavailable, obtain a candidate repository from
   an Arweave mirror, IPFS CAR, or NFT backup.
2. Verify the authority manifest hash against the BTC-signed binding.
3. Verify file hashes against digest manifests.
4. Check the corrections-index embedded in the recovered copy.
5. Cross-reference inscription IDs on independent Bitcoin explorers.
6. If BTC signature verification passes and corrections-index is present, you have a recoverable state.
7. If BTC signature verification fails, do not trust the recovered copy.
