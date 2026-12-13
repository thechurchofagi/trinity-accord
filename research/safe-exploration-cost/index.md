---
reading_page: true
scholarly_article: true
title: "The cost of a common policy in safe sequential testing"
description: "The sample cost of using one reliable sequential test across all environments, with exact formulas for a binary example."
permalink: /research/safe-exploration-cost/
citation_title: "The cost of a common policy in safe sequential testing"
citation_author: "Hongju Liu"
citation_publication_date: "2026/12/13"
citation_doi: "10.5281/zenodo.25146932"
citation_pdf_url: "https://www.trinityaccord.org/research/safe-exploration-cost/published/safe-exploration-cost-v1.0.pdf"
citation_technical_report_institution: "Independent researcher, Shenzhen, China"
citation_technical_report_number: "TA-TR-2026-28"
citation_language: "en"
citation_keywords: "sequential testing; safe exploration; controlled sensing; sample complexity; linear programming"
article_identifier: "TA-TR-2026-28"
article_version: "1.0"
article_date: "2026-12-13"
article_record_url: "https://zenodo.org/records/25146932"
article_abstract: "How much more must a sequential test pay to perform well in all environments at once? Under a common bound on the probability of an unsafe experiment or an incorrect answer, the worst ratio of leading sample costs grows linearly with the number n of environments. The paper gives a finite linear program and bounds the ratio between (floor(n/2)+1)/2 and 3n/8+5/2 in the worst case. The lower bound on the supremum holds even with binary observations whose probabilities lie between 1/4 and 3/4."
---

# The cost of a common policy in safe sequential testing

TA-TR-2026-28 · Version 1.0 · 13 December 2026 · English mathematical preprint

**Hongju Liu** · Independent researcher, Shenzhen, China · [liuhongju3@163.com](mailto:liuhongju3@163.com)

[Read the PDF](/research/safe-exploration-cost/published/safe-exploration-cost-v1.0.pdf) · [DOI 10.5281/zenodo.25146932](https://doi.org/10.5281/zenodo.25146932) · [Zenodo record](https://zenodo.org/records/25146932)

## Result

How much more must a sequential test pay to perform well in all environments at once? Under a common bound on the probability of an unsafe experiment or an incorrect answer, the worst ratio of leading sample costs grows linearly with the number n of environments. The paper gives a finite linear program and bounds the ratio between (floor(n/2)+1)/2 and 3n/8+5/2 in the worst case. The lower bound on the supremum holds even with binary observations whose probabilities lie between 1/4 and 3/4.

Both benchmarks require the same risk guarantee in every environment. One policy may be tuned to minimize the expected sample count in a particular environment. The other must minimize the largest expected sample count across all environments.

## How the proof works

A preliminary estimate helps choose which experiment to run next. Stronger evidence is needed to stop protecting a candidate environment. A tree records the two sets separately. The converse extracts one such tree from coupled runs of any reliable policy. The construction implements a tree with likelihood tests. Sections 7–9 compare two ways to schedule tests and give exact costs in a noisy binary family.

This preprint left the sharp asymptotic coefficient open. The separate [follow-up TA-TR-2026-29](/research/safe-testing-frontier/) gives 1/4 for the mean in the small-risk, then large-model limit ([DOI 10.5281/zenodo.25148176](https://doi.org/10.5281/zenodo.25148176)). The finite model assumes known laws and a fixed environment. It gives no general guarantee for a changing AI system.

## Files and citation

- [TeX source](/research/safe-exploration-cost/published/safe-exploration-cost-v1.0.tex) · [All 13 files](https://zenodo.org/records/25146932#files) · [Checksums](/research/safe-exploration-cost/published/SHA256SUMS.txt)
- [Finite checks](/research/safe-exploration-cost/published/audit.py) · [Schedule checks](/research/safe-exploration-cost/published/check_cover.py) · [Instructions and license](/research/safe-exploration-cost/published/README-LICENSE.txt)
- [BibTeX](/research/safe-exploration-cost/published/citation.bib) · [RIS](/research/safe-exploration-cost/published/citation.ris) · [CSL JSON](/research/safe-exploration-cost/published/citation.csl.json)
- [Public readback receipt](/research/safe-exploration-cost/publication-record.json) · [Preservation status](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-13-paper28-v10/status.json)

## Verify this edition

The published PDF is 100,147 bytes. Its SHA-256 digest is `16cc448a3b0792bdfbb3cb14c3a52f273dc805f3a100b5fb053e245f1b189543`.

Download the [OpenTimestamps proof](https://raw.githubusercontent.com/thechurchofagi/trinity-accord/main/research/paper-timestamps/2026-12-13-paper28-v10/proofs/TA-TR-2026-28/safe-exploration-cost-v1.0.pdf.ots) beside the PDF. The [verification record](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-13-paper28-v10/status.json) reports whether a Bitcoin attestation has been verified and whether the archive has passed public readback. A pending calendar receipt alone does not establish Bitcoin confirmation.

## Review and scope

Hongju Liu is the author of record. OpenAI ChatGPT provided substantial assistance with construction, derivations, code, internal checks and writing. The preprint has not undergone independent peer review. It is adjacent first-party research and does not amend the Trinity Accord.

[Research index](/research/#safe-exploration-cost) · [Research boundary](/research/research-boundary/)
