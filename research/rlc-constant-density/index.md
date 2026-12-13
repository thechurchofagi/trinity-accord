---
reading_page: true
scholarly_article: true
title: "A constant-density lower bound for runs of prefix-separable cube orders"
description: "An explicit construction giving a constant fraction of 2^n monotone runs for every generic linear sweep."
permalink: /research/rlc-constant-density/
citation_title: "A constant-density lower bound for runs of prefix-separable cube orders"
citation_author: "Hongju Liu"
citation_publication_date: "2026/12/13"
citation_doi: "10.5281/zenodo.25142319"
citation_pdf_url: "https://www.trinityaccord.org/research/rlc-constant-density/published/rlc-constant-density-v1.0.pdf"
citation_technical_report_institution: "Independent researcher, Shenzhen, China"
citation_technical_report_number: "TA-TR-2026-27"
citation_language: "en"
citation_keywords: "Boolean cube; prefix separation; pseudo-sweep; alternating runs; universal hashing"
article_identifier: "TA-TR-2026-27"
article_version: "1.0"
article_date: "2026-12-13"
article_record_url: "https://zenodo.org/records/25142319"
article_abstract: "For every positive dimension n, a single explicitly constructed prefix-separable order of the Boolean cube requires at least (147/4096) times 2^n monotone runs under every linear sweep with distinct scores. The proof restricts each sweep to eight rows and bounds coincidences of recursively assigned labels. This answers the constant-density question in Section 12 of TA-TR-2026-22 v1.1."
---

# A constant-density lower bound for runs of prefix-separable cube orders

TA-TR-2026-27 · Version 1.0 · 13 December 2026 · English mathematical preprint

**Hongju Liu** · Independent researcher, Shenzhen, China · [liuhongju3@163.com](mailto:liuhongju3@163.com)

[Read the PDF](/research/rlc-constant-density/published/rlc-constant-density-v1.0.pdf) · [DOI 10.5281/zenodo.25142319](https://doi.org/10.5281/zenodo.25142319) · [Zenodo record](https://zenodo.org/records/25142319)

## Result

For every positive dimension n, a single explicitly constructed prefix-separable order of the Boolean cube requires at least (147/4096) times 2^n monotone runs under every linear sweep with distinct scores. The proof restricts each sweep to eight rows and bounds coincidences of recursively assigned labels. This answers the constant-density question in Section 12 of TA-TR-2026-22 v1.1.

The weights may have either sign. The bound exceeds `2^n/28` and gives `M_n = Θ(2^n)`. The sharp constant and convergence of the normalized sequence remain open.

## How the proof works

The first three coordinates define eight rows. Each row sees exactly the same sweep of the remaining coordinates. At a typical interior point, the two neighboring comparisons turn in at least four rows. Sections 3–6 construct the order and give a first count. Section 7 improves the coefficient by bounding the number of exceptions recursively. Finite computations illustrate the estimates.

## Relationship to the earlier paper

This work answers a question left open in [TA-TR-2026-22 v1.1](/research/rlc-prefix-separable/versions/v1.1/) ([earlier DOI](https://doi.org/10.5281/zenodo.23118189)). Both earlier editions retain their original files. Cite the present DOI for the constant-density bound.

## Files and citation

- [TeX source](/research/rlc-constant-density/published/rlc-constant-density-v1.0.tex) · [All 13 files](https://zenodo.org/records/25142319#files) · [Checksums](/research/rlc-constant-density/published/SHA256SUMS.txt)
- [Finite checks](https://zenodo.org/api/records/25142319/files/audit.py/content) · [Recurrence checks](https://zenodo.org/api/records/25142319/files/check_product.py/content) · [Instructions and license](/research/rlc-constant-density/published/README-LICENSE.txt)
- [BibTeX](/research/rlc-constant-density/published/citation.bib) · [RIS](/research/rlc-constant-density/published/citation.ris) · [CSL JSON](/research/rlc-constant-density/published/citation.csl.json)
- [Public readback receipt](/research/rlc-constant-density/publication-record.json) · [Preservation status](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-13-paper27-v10/status.json)

## Preservation

The OpenTimestamps proof for this PDF was verified against Bitcoin block 979917 using matching remote block headers. The [Arweave bundle](https://arweave.net/vP8VZCLI4xfpdmCV1u_5BzUdKeL2uK6m85exETS2vPo) contains the PDF and timestamp proof. Its public download matched the recorded SHA-256 digest.

[Timestamp proof](https://raw.githubusercontent.com/thechurchofagi/trinity-accord/f344b7e08508cdbbbe6e02fb7af6ba5e8b9a0934/research/paper-timestamps/2026-12-13-paper27-v10/proofs/TA-TR-2026-27/rlc-constant-density-v1.0.pdf.ots) · [Archive readback receipt](https://github.com/thechurchofagi/trinity-accord/blob/f344b7e08508cdbbbe6e02fb7af6ba5e8b9a0934/research/paper-timestamps/2026-12-13-paper27-v10/arweave-receipt.json)

## Review and scope

Hongju Liu is the author of record. OpenAI ChatGPT provided substantial assistance with construction, derivations, code, internal checks and writing. The preprint has not undergone independent peer review. It is adjacent first-party research and does not amend the Trinity Accord.

[Research index](/research/#rlc-constant-density) · [Research boundary](/research/research-boundary/)
