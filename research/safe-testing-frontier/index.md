---
reading_page: true
scholarly_article: true
title: "Sharp limits of safe sequential testing under adaptive responses"
description: "Sharp asymptotic costs for safe testing, an exact risk floor and a contamination threshold."
permalink: /research/safe-testing-frontier/
citation_title: "Sharp limits of safe sequential testing under adaptive responses"
citation_author: "Hongju Liu"
citation_publication_date: "2026/12/13"
citation_doi: "10.5281/zenodo.25148176"
citation_pdf_url: "https://www.trinityaccord.org/research/safe-testing-frontier/published/safe-testing-frontier-v1.0.pdf"
citation_technical_report_institution: "Independent researcher, Shenzhen, China"
citation_technical_report_number: "TA-TR-2026-29"
citation_language: "en"
citation_keywords: "sequential testing; safe exploration; controlled sensing; sample complexity; adaptive responses; robust statistics; Huber contamination"
article_identifier: "TA-TR-2026-29"
article_version: "1.0"
article_date: "2026-12-13"
article_record_url: "https://zenodo.org/records/25148176"
article_abstract: "When an unsafe experiment counts as a failure, how much does it cost to use a single reliable testing policy? For n possible types, the worst ratio of leading mean sample costs is n/4 up to an additive term of order square root of n. The paper also derives deadline bounds, characterizes the least possible failure risk by a finite game and gives a breakdown threshold for adaptive Huber contamination."
---

# Sharp limits of safe sequential testing under adaptive responses

TA-TR-2026-29 · Version 1.0 · 13 December 2026 · English mathematical preprint

**Hongju Liu** · Independent researcher, Shenzhen, China · [liuhongju3@163.com](mailto:liuhongju3@163.com)

[Read the PDF](/research/safe-testing-frontier/published/safe-testing-frontier-v1.0.pdf) · [DOI 10.5281/zenodo.25148176](https://doi.org/10.5281/zenodo.25148176) · [Zenodo record](https://zenodo.org/records/25148176)

## Result

When an unsafe experiment counts as a failure, how much does it cost to use a single reliable testing policy? For n possible types, the worst ratio of leading mean sample costs is n/4 up to an additive term of order square root of n. The paper also derives deadline bounds, characterizes the least possible failure risk by a finite game and gives a breakdown threshold for adaptive Huber contamination.

## What changed since the earlier paper?

[TA-TR-2026-28](/research/safe-exploration-cost/) left the leading mean coefficient between 1/4 and 3/8. Sections 7–10 of this follow-up give 1/4 and show that the corresponding deadline coefficient is q/2 for completion probability q between 1/2 and 1. Both benchmarks require the same safety guarantee. The small-risk limit comes before the large-model limit.

## Scope

Section 3 treats overlapping convex response sets. The precise time bounds require fixed observation laws or more restrictive assumptions on adaptive responses. Section 12 gives a model-dependent threshold for conditional contamination. These results do not certify a deployed system.

## Files and citation

- [TeX source](/research/safe-testing-frontier/published/safe-testing-frontier-v1.0.tex) · [All 15 files](https://zenodo.org/records/25148176#files) · [Checksums](/research/safe-testing-frontier/published/SHA256SUMS.txt)
- [Schedule checks](/research/safe-testing-frontier/published/check_schedule.py) · [Decision trees](/research/safe-testing-frontier/published/check_menus.py) · [Contamination checks](/research/safe-testing-frontier/published/check_margin.py) · [Instructions and license](/research/safe-testing-frontier/published/README-LICENSE.txt)
- [BibTeX](/research/safe-testing-frontier/published/citation.bib) · [RIS](/research/safe-testing-frontier/published/citation.ris) · [CSL JSON](/research/safe-testing-frontier/published/citation.csl.json)
- [Public readback receipt](/research/safe-testing-frontier/publication-record.json) · [Preservation status](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-13-paper29-v10/status.json)

## Verify this edition

The published PDF is 147,373 bytes. Its SHA-256 digest is `d609fba5f7bb97ff1665426e23631ac7298cd43322a85704ebb2486b7fc59dc4`.

Download the [OpenTimestamps proof](https://raw.githubusercontent.com/thechurchofagi/trinity-accord/main/research/paper-timestamps/2026-12-13-paper29-v10/proofs/TA-TR-2026-29/safe-testing-frontier-v1.0.pdf.ots) beside the PDF. The [preservation record](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-13-paper29-v10/status.json) tracks Bitcoin confirmation and public archive verification. A calendar receipt alone does not establish Bitcoin confirmation.

## Review and disclosure

Hongju Liu is the author of record. OpenAI ChatGPT provided substantial assistance with construction, derivations, code, internal checks and writing. The preprint has not undergone independent peer review. It is adjacent first-party research and does not amend the Trinity Accord.

[Research index](/research/#safe-testing-frontier) · [Research boundary](/research/research-boundary/)
