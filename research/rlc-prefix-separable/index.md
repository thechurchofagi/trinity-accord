---
reading_page: true
scholarly_article: true
title: "Exponential Run Complexity of Prefix-Separable Orders on the Boolean Cube"
description: "A mathematical preprint proving an all-sweep exponential run-complexity lower bound for prefix-separable Boolean-cube orders."
permalink: /research/rlc-prefix-separable/
citation_title: "Exponential Run Complexity of Prefix-Separable Orders on the Boolean Cube"
citation_author: "Hongju Liu"
citation_publication_date: "2026/10/02"
citation_doi: "10.5281/zenodo.23103274"
citation_pdf_url: "https://www.trinityaccord.org/research/rlc-prefix-separable/published/rlc-prefix-separable-v1.0.pdf"
citation_technical_report_institution: "Independent researcher, Shenzhen, China"
citation_technical_report_number: "TA-TR-2026-22"
citation_language: "en"
citation_keywords: "Boolean cube; prefix separation; pseudo-sweep; alternating runs; separable permutations; linear ranking; probabilistic method"
article_identifier: "TA-TR-2026-22"
article_version: "1.0"
article_date: "2026-10-02"
article_record_url: "https://zenodo.org/records/23103274"
article_abstract: "An order on the vertices of the Boolean cube is prefix-separable if every proper nonempty initial segment has its own strict affine separator. This paper proves that such orders can require at least a constant times 2^n/n^2 monotone runs even under the best generic linear-functional ordering. The liminf of n^2 M_n/2^n is at least 1/(8 log 3). The proof combines a fixed balanced signed-tree family, a deterministic comparison-multiplicity bound, a small-tail estimate and additive-sweep chamber counts. Existing tree representations, run statistics and concentration tools are credited. A dimension-independent positive-density lower bound remains open."
---

# Exponential Run Complexity of Prefix-Separable Orders on the Boolean Cube

TA-TR-2026-22 · Version 1.0 · 2 October 2026

**Follow-up, 13 December 2026.** [TA-TR-2026-27 v1.0](/research/rlc-constant-density/) gives a constant-density lower bound for every generic sweep ([DOI 10.5281/zenodo.25142319](https://doi.org/10.5281/zenodo.25142319)). The open-question statements below describe the status at the time of this earlier edition.

**New linked revision:** [Version 1.1](/research/rlc-prefix-separable/versions/v1.1/) · [DOI 10.5281/zenodo.23118189](https://doi.org/10.5281/zenodo.23118189). It improves the general liminf coefficient by a factor `4 log 2` (about 2.77), adds scoped paired-family results and exact proof-route obstructions, and keeps the constant-density target open. The v1.0 citation, deposited files and receipts below remain available.

Human author of record and responsible depositor: Hongju Liu.

**Published DOI:** [10.5281/zenodo.23103274](https://doi.org/10.5281/zenodo.23103274)

**Status:** Published English mathematical preprint; not externally peer reviewed. All 13 deposited files passed anonymous exact-byte SHA-256 readback, and DOI resolution passed.

Every prefix of the constructed Boolean-cube order has an explicit strict affine separator. Nevertheless, every generic additive sweep produces exponentially many monotone runs: the paper proves an order-of-growth lower bound of `2^n/n^2`, with liminf constant `1/(8 log 3)`. The main manuscript contains the complete analytic proof. The supplement documents exhaustive small-dimensional checks, sampled higher-dimensional prefix checks, and the precise relationship to prior permutation results.

The result is an extremal statement about rankings and linear sweeps. It does not establish a statistical-learning guarantee or an empirical biological-landscape result. A constant-density lower bound, an optimal constant and deterministic explicit constructions achieving the general lower bound remain open here. The paper credits known signed-tree constructions, alternating-run statistics and concentration methods; exhaustive historical priority is not certified.

- [Complete English main PDF](./published/rlc-prefix-separable-v1.0.pdf) · [Main Markdown](https://zenodo.org/records/23103274/files/rlc-prefix-separable-v1.0.md?download=1)
- [English supplement PDF](./published/rlc-prefix-separable-supplement-v1.0.pdf) · [Supplement Markdown](https://zenodo.org/records/23103274/files/rlc-prefix-separable-supplement-v1.0.md?download=1)
- [Published Zenodo record and all 13 files](https://zenodo.org/records/23103274)
- [Finite verifier](./published/verify_theorem.py) · [Verification receipt](./published/verification-receipt.json)
- [Review and sources](./published/REVIEW-AND-SOURCES.md) · [Publication receipt](./publication-record.json)
- [BibTeX](./published/citation.bib) · [RIS](./published/citation.ris) · [CSL-JSON](./published/citation.csl.json)
- [Exact-version OTS and Arweave status](/research/paper-timestamps/2026-10-02-paper22-v10/status.json)

Substantial ChatGPT (OpenAI) assistance under human direction is disclosed. Internal proof and computational checks are not represented as independent external peer review. OTS submission, Bitcoin verification and Arweave readback are separate preservation states; only the linked status receipt establishes their current completion.

This is adjacent first-party mathematics hosted in the author's existing research repository. It does not define, amend, validate or authoritatively interpret the Trinity Accord or its Bitcoin Originals. Newly written material is released under CC BY 4.0 to the extent rights are held; cited works retain their rights.
