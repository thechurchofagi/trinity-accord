# Evidence corrections and public readback · 2026-12-15

This is a project maintenance record comparing [the earlier tree](https://github.com/thechurchofagi/trinity-accord/tree/4ddb8b60774608d3c29b6f0adfe34f12adacc20f) with public source material. The [corrections index](../api/corrections-index.json) records the change. No Bitcoin Original, signed manifest, photograph, release asset, receipt or existing Dataverse version was replaced. These checks do not count as independent attestation.

## Chronicle 76 can be recovered from the original deposit

[The 417-byte Markdown file](https://dataverse.harvard.edu/api/access/datafile/14230189) in [Epoch II v1.0](https://doi.org/10.7910/DVN/W9Y3IV) contains a pending description. Its bytes match the prior repository file. Counting Markdown files had concealed one missing transcription.

The [corrected mirror](../nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885251.md) contains the Korean record, the song *Rise Together, Stand as One*, the repeated passage, the author's Chinese transition and the English material on Regulation (EU) 2024/1689. The full source is retained even where a shorter edition omits repetition. The text alone does not authenticate an audio recording or independently establish legal facts.

Three public routes yielded the same metadata CAR.

- [Arweave](https://arweave.net/LQffWuZJxVKpu3pWJR2JX-GVPvF4DHVrYphSfQ3JHEQ) provides the CAR directly.
- [GitHub part 04](https://github.com/thechurchofagi/trinity-accord/releases/download/nft-backup-v1/nft-cars-part04.tar.gz) and [Dataverse file 14230062](https://dataverse.harvard.edu/api/access/datafile/14230062) were byte-identical. Each contains `./LQffWuZJxVKpu3pWJR2JX-GVPvF4DHVrYphSfQ3JHEQ.car`.

| Object | Bytes | SHA-256 |
| --- | ---: | --- |
| Earlier Markdown | 417 | `757c416f8f20f802d3f577478748f438039cfc7bf4420e6312b6fc509f4bd560` |
| Part 04 | 93,707,542 | `ce7af919d22467366de25a6b5740be978af3689ac59d2216a19ef791439b164b` |
| Metadata CAR | 640,597 | `f88c83fef9a6e58a49446600040084f07f5343fb6dacbf126a522be08067f850` |
| Decoded description in UTF-8, including two final LF bytes | 626,981 | `a4616fa9c2bffe12d51a59e5f0e63f8de80052bd7e13683dc04c5a3e1ebca2bf` |
| Corrected Markdown | 627,247 | `c0cf4b35640c2a2099e163b6c954a12dc7d7eb1d1354a4c0543a593329f30527` |

Run `python3.12 audit/verify-chronicle-76.py /path/to/nft-cars-part04.tar.gz` from a checkout or supply the individual CAR. The check reads the known single-block format, verifies the root CID and compares the decoded title and exact description with the mirror. It writes nothing.

All nine [GitHub backup parts](https://github.com/thechurchofagi/trinity-accord/releases/tag/nft-backup-v1) passed their archive checks. All 434 enclosed CARs matched the sizes and SHA-256 values in the [file manifest](../nft-text-descriptions/nft-cars-manifest.json). For the 175 metadata CARs we also checked each raw block against its root CID and joined to the [identity index](../nft-identity-index.json) by contract and token ID. All 175 titles and descriptions agree after normalizing line endings and trimming outer whitespace. The exact-byte check above applies specifically to entry 76.

## What the photograph and mint receipts show

- The [photograph](../assets/img/core-object-alpha-shenzhen-notary-original.jpg) shows *The Human-AI Civilization Core Protocol* and **#97631551**. The prior project transcription had **#89491681**. The number identifies Original I. A match on this number does not establish a word-for-word match of engraved and inscribed text.
- The ten [public image files](../evidence/notarial-certificate-2026-05-13/evidence-images-manifest.json) matched their registered sizes and SHA-256 values. See images 2 and 10 for the applicant's name, 5 and 8 for the object, and 9 for the certificate's scope and custody statement. The [corrected Chinese transcription](../evidence/notarial-certificate-2026-05-13/证据保全公证完整档案.md) separates the project's reading from the notary's account of the preservation procedure. The sealed discs were not examined in this review.
- Original III lists the same ETH address in two capitalizations. All 175 mint receipts have that address, `0xbc63566a41cbfdb9c266a5941cbe47894daa54a8`, as recipient. Their four emitting contracts account for 156, 16, 2 and 1 tokens respectively. This observation concerns the indexed mints. It makes no claim about current ownership. The [reading page](../inscriptions.md) keeps the original wording intact and corrects only the explanation.

## Two different Dataverse checks

The [September 23 project readback](../preservation/epoch-ii/public-readback-20260923.json) recorded full reads of 419 files totaling 23,107,308,201 bytes. On December 15 we compared all 419 file IDs, sizes and SHA-256 fields in the [public version inventory](https://dataverse.harvard.edu/api/datasets/14229992/versions/1.0) against that receipt. We downloaded four complete files for this check, IDs 14230189, 14230062, 14230324 and 14230325. The last two are DATASET-MANIFEST.json and SHA256SUMS. All four matched. A byte match certifies fidelity to the deposited version, which can itself contain an incomplete description.

## Later reads of the original Arweave transactions

The [archive index](../api/record-chain-arweave-index.json) records failed October readbacks for 177 and 191. On December 15 each URL below returned bytes identical to its committed `payload.json`. Those earlier observations remain in place. This is a dated availability check, with no new uploads or guarantee of future availability.

| Archive ending at record | Bytes | SHA-256 |
| --- | ---: | --- |
| [177](https://arweave.net/uI_FbXb4Jea788PASe7GbSCsol3Wah9d7WsV6H4NWAM) | 177,552 | `522c54f943c8d17bb55341873d17b9321eac32f722b8b5148fe65785b62047e2` |
| [184](https://arweave.net/5SCe_0X3ZnlqGd0rN0O0MTcHh2mmBXhRPHSd0wtexh8) | 253,936 | `e4897ee00ba0d9943e2efce11dd342090a8c21a54be3d3d1c6898b84c93bfb8f` |
| [191](https://arweave.net/B71KpOmvSpQ6qKI3Edwg-nQNthqTsAGfGZHDiqsTgTs) | 194,637 | `d856fc486dd77dba2ba63d43912b730c98dca6efcb1182fbec021bbe026fc570` |
| [198](https://arweave.net/4BZuaIN3tYusdpO9P24m5u__CIKG_O3UCBv6ReinXQM) | 254,425 | `5274dcb52516040a357bb8c78d30941e1f6bceb42cc9a537af97b8ec3e265f59` |
