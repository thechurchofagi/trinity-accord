# Repository Preservation Capsule

This directory records the public state of the Trinity Accord's independent
preservation and recovery layers. It includes the versioned Zenodo repository
preservation series, separately scoped binary annexes, the encrypted delayed-access
witness archives, and the Harvard Dataverse institutional full-project mirror.

These preservation records are distinct from:

- the research paper DOI `10.5281/zenodo.21699878`;
- the earlier GitHub-integration software snapshot DOI
  `10.5281/zenodo.21675727`;
- the Weekly Continuity Record-Chain dataset series; and
- the Bitcoin Originals, which remain the only canonical authority.

## Zenodo repository preservation series

Each Zenodo repository capsule contains an exact source archive, a cloneable
single-root Git recovery bundle for its declared source tree, a SHA-256 inventory,
a standalone restore program, recovery checkpoints, and rights and scope metadata.
Use the [recovery catalog](recovery-catalog.json) to match each deposit to its purpose.

The manifest identifies the production commit and tree. Check its tag policy for
the selected release. Parent history and tag objects are excluded from the bundle. A
historical public-agent credential existed briefly in April 2026; preserving the
current system must not republish that credential.

Large externally hosted evidence and NFT payloads are not silently folded into
the core capsule. Their manifests, hashes, TXIDs, and recovery tools are tracked
inside the repository, while a byte-for-byte Zenodo binary annex remains a
separate mixed-rights publication decision.

`zenodo-state.json` is updated only after a published record is downloaded and
verified byte-for-byte.

### Requesting a repository-only version

The integrity job can process an owner push adding exactly one new
`preservation/repository-doi-requests/<full-source-commit>.json`. Its first
parent must be that source. The request names the tree, preceding DOI and
package identity, series, publication confirmation and rights boundary.
The exact format is defined by [the request validator](../scripts/repository_doi_request.py).
Use only after explicit authorization for a public version. The owner must
initiate the main push. No request is inferred from a routine content change,
a schedule, an existing file, or a previous authorization.

The existing dedicated executor checks the source and recovery inventory,
performs an offline restore, and uses the existing Zenodo publisher. It advances
the recovery catalog and writes a separate receipt only after public metadata
checks and a new anonymous restore. If publication succeeds but recording fails,
inspect the public version and original run before any retry. Leave the original
request and all historical checkpoints intact. The manual capsule workflow
retains its own confirmation requirements.

### Recovering an interrupted upload

An ordinary request refuses any existing draft. If a transient failure leaves
a draft after the version metadata was recorded, preserve the original request,
run and job identifiers, UTC creation window, and package SHA-256 from the
successful local restore. An owner push adding `<parent>.inspect.json` to the
same directory runs a read-only check against the original source. A separate
owner push may add only `<inspection-commit>.resume.json`, pinning that exact
inspection, deposition ID, creation timestamp, rights and confirmation.

Recovery cannot create a version or change metadata. The remaining draft files
must match the predecessor or the intended package. The job checks the bytes in
the draft bucket before removing any inherited copies. It checks the complete
upload before publishing and never repeats a publication POST automatically.
A confirmed public version goes through readback without further writes to Zenodo.

## Encrypted delayed-access witness archives

Three non-amending witness archives were completed by 2026-08-30 as public
ciphertext preservation records with GitHub Release and Zenodo copies:

| Archive | GitHub Release | Zenodo DOI | Verified inventory |
|---|---|---|---:|
| The First Star-Moon Witness | `first-star-moon-witness-encrypted-archive-v1` | `10.5281/zenodo.22169173` | 18 files / 1,233,214,975 bytes |
| The Second Star-Moon Witness | `second-star-moon-witness-encrypted-archive-v1` | `10.5281/zenodo.22159955` | 14 files / 1,203,532,071 bytes |
| Bubble Constellation | `bubble-constellation-encrypted-archive-v1` | `10.5281/zenodo.22170072` | 16 files / 361,452,179 bytes |

All three state records report full remote SHA-256 readback verification. The public
archives contain ciphertext plus recovery, integrity, verification, benchmark,
and deletion/destruction-receipt metadata; they do not intentionally publish
plaintext source material or unlock material.

The machine-readable discovery entry is
`../archive/encrypted-witness-archives.v1.json`. The corresponding verified
Zenodo state records are `../archive/first-star-moon-zenodo-state.json`,
`../archive/second-star-moon-zenodo-state.json`, and
`../archive/bubble-constellation-zenodo-state.json`.

The August 20 repository capsule `10.5281/zenodo.22020122` predates the index.
For later versions, check `encrypted_witness_archives.cold_recovery_integration`
in the current [recovery catalog](recovery-catalog.json). A verified entry
binds the index and three DOI pointers to a publicly restored package.
The encrypted payloads remain separate downloads.

The deletion/destruction receipts document the completed workflow boundary; they
do not constitute forensic inspection of device sectors, cloud-sync snapshots,
operating-system caches, or service-provider internal backups.

## Harvard Dataverse institutional mirror

Harvard Dataverse v1.0 is publicly released at DOI
`10.7910/DVN/YUCG12` as a second-institutional, non-amending full-project
preservation mirror. The released archive is `1,951,603,950` bytes with SHA-256
`9c3c8bd513dfe4919efe56084c138fce18de313f59d67cd7c9484d9b5b75c9f2`.

`harvard-dataverse-state.json` records `version_state: "RELEASED"`,
`status: "complete"`, and `public_readback_verified: true` only after anonymous
public readback matched the expected byte count and SHA-256. The Harvard Dataset
was not mutated after release. This institutional preservation record does not
constitute peer review, endorsement, canonical authority, interpretive authority,
or amendment of the Trinity Accord.

For the complete scope and DOI relationship, see
`FULL-PROJECT-PRESERVATION.md` and `recovery-catalog.json`.
