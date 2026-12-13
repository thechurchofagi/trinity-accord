---
reading_page: true
scholarly_article: true
title: "Rare outcomes and the price of drift in sequential testing"
description: "Sharp costs of changing response laws and the role of rare outcomes in sequential testing."
permalink: /research/price-of-drift/
citation_title: "Rare outcomes and the price of drift in sequential testing"
citation_author: "Hongju Liu"
citation_publication_date: "2026/12/13"
citation_doi: "10.5281/zenodo.25156333"
citation_pdf_url: "https://www.trinityaccord.org/research/price-of-drift/published/price-of-drift-v1.0.pdf"
citation_technical_report_institution: "Independent researcher, Shenzhen, China"
citation_technical_report_number: "TA-TR-2026-30"
citation_language: "en"
citation_keywords: "sequential testing; controlled sensing; rare events; distribution drift; pure exploration; robust statistics"
article_identifier: "TA-TR-2026-30"
article_version: "1.0"
article_date: "2026-12-13"
article_record_url: "https://zenodo.org/records/25156333"
article_abstract: "How much longer can a reliable sequential test take when the response laws change? For a fixed problem the extra cost vanishes with the variation budget. Across problems of the same stationary difficulty, rare outcomes can preserve the full worst-case factor even at arbitrarily small positive budgets. With m experiments, at most q correct answers per type, at most K changes and no cap on the number of types, this factor is the minimum of m, q and K + 1. Three outcomes suffice."
---

# Rare outcomes and the price of drift in sequential testing

TA-TR-2026-30 · Version 1.0 · 13 December 2026 · English mathematical preprint

**Hongju Liu** · Independent researcher, Shenzhen, China · [liuhongju3@163.com](mailto:liuhongju3@163.com)

[Read the PDF](/research/price-of-drift/published/price-of-drift-v1.0.pdf) · [DOI 10.5281/zenodo.25156333](https://doi.org/10.5281/zenodo.25156333) · [Zenodo record](https://zenodo.org/records/25156333)

## Result

How much longer can a reliable sequential test take when the response laws change? For a fixed problem the extra cost vanishes with the variation budget. Across problems of the same stationary difficulty, rare outcomes can preserve the full worst-case factor even at arbitrarily small positive budgets. With m experiments, at most q correct answers per type, at most K changes and no cap on the number of types, this factor is the minimum of m, q and K + 1. Three outcomes suffice.

## A numerical comparison

Take three experiments, at most three correct answers per type, at most two changes, stationary difficulty 25 and variation budget 0.001. With three possible outcomes, the leading mean time can triple. If each outcome always has probability at least 1/6, the factor is below 1.036. Sections 7.2–7.3 explain why these bounds differ.

## Scope

The hidden type stays fixed and every experiment is available. Both time comparisons require the same error guarantee against adaptive responses. The limits concern vanishing error tolerance. [Paper 29](/research/safe-testing-frontier/) studies a different cost comparison under safety constraints. Neither paper certifies a deployed system.

## Files and citation

- [TeX source](/research/price-of-drift/published/price-of-drift-v1.0.tex) · [All 19 files](https://zenodo.org/records/25156333#files) · [Checksums](/research/price-of-drift/published/SHA256SUMS.txt)
- [Review notes and sources](https://github.com/thechurchofagi/trinity-accord/blob/main/research/price-of-drift/published/REVIEW-AND-SOURCES.md) · [Reproduction instructions and license](/research/price-of-drift/published/README-LICENSE.txt)
- [Joint bounds](/research/price-of-drift/published/audit_joint.py) · [Switches](/research/price-of-drift/published/ordered.py) · [Numerical bounds](/research/price-of-drift/published/variation_bounds.py) · [Path checks](/research/price-of-drift/published/variation_paths.py) · [Stopped histories](/research/price-of-drift/published/erasure_check.py)
- [BibTeX](/research/price-of-drift/published/citation.bib) · [RIS](/research/price-of-drift/published/citation.ris) · [CSL JSON](/research/price-of-drift/published/citation.csl.json)
- [Public readback receipt](/research/price-of-drift/publication-record.json) · [Preservation status](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-13-paper30-v10/status.json)

## Verify this edition

The PDF contains 175,124 bytes. Its SHA-256 digest is `2b0f73c6263953fa2cfe6d153de6751c888459de7a6fef20d701d7ea3bad736c`.

The [OpenTimestamps proof](https://raw.githubusercontent.com/thechurchofagi/trinity-accord/main/research/paper-timestamps/2026-12-13-paper30-v10/proofs/TA-TR-2026-30/price-of-drift-v1.0.pdf.ots) accompanies the PDF once the calendar submission succeeds. See the preservation status above for Bitcoin confirmation and Arweave verification.

## Review and disclosure

Hongju Liu is the author of record. OpenAI ChatGPT provided substantial assistance with construction, derivations, code, internal checks and writing. The preprint has not undergone independent peer review. It is adjacent first-party research and does not amend the Trinity Accord.

[Research index](/research/#price-of-drift) · [Research boundary](/research/research-boundary/)
