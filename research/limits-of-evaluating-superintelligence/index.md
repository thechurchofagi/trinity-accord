---
reading_page: true
scholarly_article: true
title: "The Limits of Evaluating Superintelligence: Information, Time, and Risk Under Strategic Adaptation"
description: "What evidence can justify a deployment decision when the system can influence the test?"
permalink: /research/limits-of-evaluating-superintelligence/
citation_title: "The Limits of Evaluating Superintelligence: Information, Time, and Risk Under Strategic Adaptation"
citation_author: "Hongju Liu"
citation_publication_date: "2026/12/15"
citation_doi: "10.5281/zenodo.25219474"
citation_pdf_url: "https://www.trinityaccord.org/research/limits-of-evaluating-superintelligence/published/limits-of-evaluating-superintelligence-v1.0.pdf"
citation_technical_report_institution: "Independent researcher, Shenzhen, China"
citation_technical_report_number: "TA-TR-2026-31"
citation_language: "en"
citation_keywords: "AI evaluation; sequential testing; minimax risk; inspection games; adaptive responses"
article_identifier: "TA-TR-2026-31"
article_version: "1.0"
article_date: "2026-12-15"
article_record_url: "https://zenodo.org/records/25219474"
article_abstract: "When can an evaluator trust a decision if the system recognizes the test, changes its response or influences the report? For a fixed number of states we give a criterion for making worst-case failure tend to zero under a deadline and a risk of incidents during testing. We then examine which audit results transfer to use, how much private information matters, and when checking a different object cannot resolve the risk."
---

# The Limits of Evaluating Superintelligence: Information, Time, and Risk Under Strategic Adaptation

TA-TR-2026-31 · Version 1.0 · 15 December 2026 · English mathematical preprint

**Hongju Liu** · Independent researcher, Shenzhen, China · [liuhongju3@163.com](mailto:liuhongju3@163.com)

[Read the PDF](/research/limits-of-evaluating-superintelligence/published/limits-of-evaluating-superintelligence-v1.0.pdf) · [DOI 10.5281/zenodo.25219474](https://doi.org/10.5281/zenodo.25219474) · [Zenodo record](https://zenodo.org/records/25219474)

## Result

When can an evaluator trust a decision if the system recognizes the test, changes its response or influences the report? For a fixed number of states we give a criterion for making worst-case failure tend to zero under a deadline and a risk of incidents during testing. We then examine which audit results transfer to use, how much private information matters, and when checking a different object cannot resolve the risk.

For each group of states with no common valid decision, compare how far a test separates their possible records with the time and incident risk it consumes. The paper proves when those comparisons suffice and gives a bound when some reports can be altered. Separate audits can miss a connection between errors on the same task.

## A decision at one percent

In the model of Section 6, an operator must release 100 approved objects in order. Each object can be changed before its checks. With 700 checks and a pool of 714 channels, nine paired openings cannot meet a one percent risk limit. Ten suffice under the stated sensitivity and incident bounds. Section 7 then allows the reader of an audit to cooperate with the system. Changing who learns a single sampling decision changes whether one percent is attainable.

## Scope

These are mathematical examples. Applying them requires control over the evidence actually sampled, the information available to the system and the identity of the object being used. The preprint extends questions raised by [Paper 29](/research/safe-testing-frontier/) and [Paper 30](/research/price-of-drift/). It gives no empirical safety rating for any AI system.

## Files and citation

- [TeX source](/research/limits-of-evaluating-superintelligence/published/limits-of-evaluating-superintelligence-v1.0.tex) · [All 19 files](https://zenodo.org/records/25219474#files) · [Checksums](/research/limits-of-evaluating-superintelligence/published/SHA256SUMS.txt)
- [Review notes and sources](https://github.com/thechurchofagi/trinity-accord/blob/main/research/limits-of-evaluating-superintelligence/published/REVIEW-AND-SOURCES.md) · [Reproduction instructions and license](/research/limits-of-evaluating-superintelligence/published/README-LICENSE.txt)
- [Conflicts](https://github.com/thechurchofagi/trinity-accord/blob/main/research/limits-of-evaluating-superintelligence/published/core.py) · [Transfer](https://github.com/thechurchofagi/trinity-accord/blob/main/research/limits-of-evaluating-superintelligence/published/transfer.py) · [Clues](https://github.com/thechurchofagi/trinity-accord/blob/main/research/limits-of-evaluating-superintelligence/published/clues.py) · [Joint evidence](https://github.com/thechurchofagi/trinity-accord/blob/main/research/limits-of-evaluating-superintelligence/published/binding.py) · [Release calculations](https://github.com/thechurchofagi/trinity-accord/blob/main/research/limits-of-evaluating-superintelligence/published/batch.py)
- [BibTeX](/research/limits-of-evaluating-superintelligence/published/citation.bib) · [RIS](/research/limits-of-evaluating-superintelligence/published/citation.ris) · [CSL JSON](/research/limits-of-evaluating-superintelligence/published/citation.csl.json)
- [Public readback receipt](/research/limits-of-evaluating-superintelligence/publication-record.json) · [Preservation status](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-15-paper31-v10/status.json)

## Verify this edition

The PDF contains 274,756 bytes. Its SHA-256 digest is `993955dff70c300de4d8e60fc2ca7e3fc3dd4dbee512c88c10785b727cdb9a47`.

The [OpenTimestamps proof](https://raw.githubusercontent.com/thechurchofagi/trinity-accord/main/research/paper-timestamps/2026-12-15-paper31-v10/proofs/TA-TR-2026-31/limits-of-evaluating-superintelligence-v1.0.pdf.ots) accompanies the PDF once the calendar submission succeeds. See the preservation status above for Bitcoin confirmation and Arweave verification.

## Review and disclosure

Hongju Liu is the author of record. OpenAI ChatGPT provided substantial assistance with construction, derivations, code, internal checks and writing. The preprint has not undergone independent peer review. It is adjacent first-party research and does not amend the Trinity Accord.

[Research index](/research/#limits-of-evaluating-superintelligence) · [Research boundary](/research/research-boundary/)
