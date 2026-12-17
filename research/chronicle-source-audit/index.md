---
reading_page: true
scholarly_article: true
title: "Reading the Chronicle Against the Record: A Source-Critical Audit of the Trinity Accord AI Chronicle"
description: "What can a historian learn from a record made close to the event? Compare 330 selected claims in the Trinity Accord AI Chronicle with their sources."
permalink: /research/chronicle-source-audit/
citation_title: "Reading the Chronicle Against the Record: A Source-Critical Audit of the Trinity Accord AI Chronicle"
citation_author: "Hongju Liu"
citation_publication_date: "2026/12/17"
citation_doi: "10.5281/zenodo.25317834"
citation_pdf_url: "https://www.trinityaccord.org/research/chronicle-source-audit/published/chronicle-source-audit-v1.0.pdf"
citation_technical_report_institution: "Independent researcher, Shenzhen, China"
citation_technical_report_number: "TA-TR-2026-33"
citation_language: "en"
citation_keywords: "history of artificial intelligence; source criticism; digital archives; historical evidence; provenance"
article_identifier: "TA-TR-2026-33"
article_version: "1.0"
article_date: "2026-12-17"
article_record_url: "https://zenodo.org/records/25317834"
article_pdf: "/research/chronicle-source-audit/published/chronicle-source-audit-v1.0.pdf"
article_bibtex: "/research/chronicle-source-audit/published/citation.bib"
article_metadata: "/research/chronicle-source-audit/published/citation.csl.json"
article_license: "https://creativecommons.org/licenses/by/4.0/"
article_abstract: "A token commemorating AlphaFold 3 appeared one calendar day after its public announcement, yet the text placed the event two months early. This source-critical audit examines all 175 items in the Trinity Accord AI Chronicle, separating a later website backup from 174 earlier entries. Of 330 selected assessments, 253 agree with the cited evidence, 61 need qualification, eight show conflicts and eight remain unresolved. Across 143 dated comparisons the median gap between the source date and the mint date is one day. A comparison with five external lists shows which developments drew the recorder’s attention. The findings concern the selected statements and events. They cannot establish an accuracy rate for the entire collection."
---

# Reading the Chronicle Against the Record: A Source-Critical Audit of the Trinity Accord AI Chronicle

TA-TR-2026-33 · Version 1.0 · 17 December 2026 · English preprint

**Hongju Liu** · Independent researcher, Shenzhen, China · [liuhongju3@163.com](mailto:liuhongju3@163.com)

[Read the PDF](/research/chronicle-source-audit/published/chronicle-source-audit-v1.0.pdf) · [Explore the evidence ledger](/research/chronicle-source-audit/published/Chronicle-Evidence.html) · [DOI 10.5281/zenodo.25317834](https://doi.org/10.5281/zenodo.25317834) · [Zenodo record](https://zenodo.org/records/25317834)

## A day later, two months early

Google DeepMind and Isomorphic Labs [introduced AlphaFold 3](https://blog.google/innovation-and-ai/products/google-deepmind-isomorphic-alphafold-3-ai-model/) on 8 May 2024. The token commemorating the announcement was minted on 9 May in Shenzhen. The first sentence of [entry 6](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x2b0c3cc5CD9652BEf0caCFc9c7699455725B9cc1_85210329807936527805363210873332413577559846505703131855064182995898737885194.md#L10) places the event on 8 March. The mint date captures the speed of the reaction. Only a comparison with the announcement reveals the error.

The audit covers 175 indexed items, including a later website backup. It looks for a prominent claim and a second detail in each of the 174 earlier entries. Of 330 selected assessments, **253 agree with the cited evidence, 61 require qualification, eight show conflicts and eight remain unresolved**. The findings apply to the selected passages.

## Two reasons to keep the original

[Entry 33](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885199.md#L15) puts the first Neuralink human implant in January 2023. The following day, [entry 35](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885201.md#L9-L13) corrects the year to 2024. Reading both shows how quickly the recorder corrected the account.

[Entry 170](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885349.md#L234-L239) poses a different problem. On 14 June 2025, the Chronicle reproduced a paper’s byline with two names. The [10 June manuscript](https://arxiv.org/html/2506.09250v1) lists C. Opus and A. Lawsen. The [16 June revision](https://arxiv.org/abs/2506.09250v2) lists A. Lawsen alone. A reader checking only the newer version could wrongly mark the earlier record as inaccurate.

## Which events caught the recorder’s attention?

For 143 entries with a dated comparison, the median gap between the source date and the mint date was one calendar day. To look for omissions, the audit started with 69 events from five outside lists. Within two weeks, the Chronicle recorded ten of fourteen named model releases or expansions of access in two vendors’ lists. The same search found none of seventeen other changes, including feature updates and rollbacks. The lists and the time window limit what the comparison can tell us about omissions.

## Check a claim

Open the [evidence ledger](/research/chronicle-source-audit/published/Chronicle-Evidence.html) and search for **E60**. The focal claim about the DeepSeek preview and the second detail about a US policy recommendation have different results. Each links to the archived passage and the evidence used to assess it.

- [Inventory](/research/chronicle-source-audit/published/inventory.csv) · [Focal claims](/research/chronicle-source-audit/published/primary.csv) · [Second details](/research/chronicle-source-audit/published/secondary.csv)
- [Outside events](/research/chronicle-source-audit/published/coverage.csv) · [Forecasts](/research/chronicle-source-audit/published/forecasts.csv) · [Repeat readings](/research/chronicle-source-audit/published/repeat.csv)
- [Results](/research/chronicle-source-audit/published/results.json) · [Source checksums](/research/chronicle-source-audit/published/source-index.sha256) · [Reproduce the counts](https://github.com/thechurchofagi/trinity-accord/blob/main/research/chronicle-source-audit/published/reproduce.py) · [Rebuild the ledger](https://github.com/thechurchofagi/trinity-accord/blob/main/research/chronicle-source-audit/published/render_ledger.py)

## Files, citation and preservation

- [TeX source](/research/chronicle-source-audit/published/chronicle-source-audit-v1.0.tex) · [All 20 files](https://zenodo.org/records/25317834#files) · [File checksums](/research/chronicle-source-audit/published/SHA256SUMS.txt)
- [Review and sources](https://github.com/thechurchofagi/trinity-accord/blob/main/research/chronicle-source-audit/published/REVIEW-AND-SOURCES.md) · [Reproduction instructions and license](/research/chronicle-source-audit/published/README-LICENSE.txt) · [Audit receipt](/research/chronicle-source-audit/published/AUDIT-RECEIPT.json)
- [BibTeX](/research/chronicle-source-audit/published/citation.bib) · [RIS](/research/chronicle-source-audit/published/citation.ris) · [CSL JSON](/research/chronicle-source-audit/published/citation.csl.json)
- [Public readback receipt](/research/chronicle-source-audit/publication-record.json) · [Preservation status](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-17-paper33-v10/status.json) · [OpenTimestamps file for the PDF](https://github.com/thechurchofagi/trinity-accord/blob/main/research/paper-timestamps/2026-12-17-paper33-v10/proofs/TA-TR-2026-33/chronicle-source-audit-v1.0.pdf.ots)

A pending calendar receipt records a timestamp request. Check the preservation status for a verified Bitcoin block height and the Arweave readback result.

## Authorship and scope

Hongju Liu created the collection and commissioned this study. ChatGPT (OpenAI) contributed substantially to source retrieval, translation, coding, analysis, writing and checks. This first-party study has not undergone independent peer review. It leaves the Chronicle and the three Bitcoin Originals unchanged.

[Previous study on AI recordkeeping](/research/anticipating-ai-recordkeeping/) · [Research index](/research/#chronicle-source-audit) · [Research boundary](/research/research-boundary/) · [Chronicle](/chronicle/)
