---
layout: default
reading_page: true
title: "The Trinity Accord Research Corpus | Public Annotations and Source Index"
description: "Stand-off annotations, reading cases, audit findings and source coordinates for three Bitcoin inscriptions and 175 Ethereum collection descriptions. This download contains no source text payloads."
permalink: /research/accord-corpus/
---
<script type="application/ld+json">{
  "@context": "https://schema.org",
  "@type": "Dataset",
  "name": "The Trinity Accord Research Corpus: Public Annotations and Source Index",
  "description": "Stand-off annotations, reading cases, audit findings and source coordinates for three Bitcoin inscriptions and 175 Ethereum collection descriptions. This download contains no source text payloads.",
  "version": "1.0",
  "url": "https://www.trinityaccord.org/research/accord-corpus/",
  "creator": {
    "@type": "Person",
    "name": "Hongju Liu"
  },
  "inLanguage": [
    "en",
    "zh"
  ],
  "isBasedOn": "https://doi.org/10.5281/zenodo.25317834",
  "distribution": {
    "@type": "DataDownload",
    "contentUrl": "https://www.trinityaccord.org/research/accord-corpus/Trinity-Accord-Annotations-v1.0.zip",
    "encodingFormat": "application/zip",
    "contentSize": "476469 bytes",
    "sha256": "c139bfbb17abf3080b6b38ed83872114c052f34c4be4500d4bcf61caf778c0fa"
  },
  "license": "https://creativecommons.org/licenses/by/4.0/",
  "identifier": "https://doi.org/10.5281/zenodo.25369697",
  "sameAs": "https://zenodo.org/records/25369697",
  "datePublished": "2026-12-18"
}</script>

# The Trinity Accord Research Corpus

**Public annotations and source index** · Version 1.0 · Hongju Liu · 18 December 2026

[Dataset DOI 10.5281/zenodo.25369697](https://doi.org/10.5281/zenodo.25369697) · [Zenodo record](https://zenodo.org/records/25369697) · [Publication receipt](/research/accord-corpus/publication-record.json)

[Download the dataset (476 kB, ZIP)](/research/accord-corpus/Trinity-Accord-Annotations-v1.0.zip) · [Browse the source directory](/chronicle/sources/) · [Read the source audit](/research/chronicle-source-audit/)

This research dataset links 178 source documents to 927 annotated selections and 4,152 passage ranges. The download includes Chinese reading notes, 348 selected checks, 12 forecast assessments and 12 bilingual reading cases. Each document has a fixed source link and a SHA-256 digest. The original texts remain at their existing locations.

## Two questions to try

* **When did the account change?** Compare the disputed year in C033 with its correction in C035. Both records remain available to study how the account evolved.
* **Who is speaking?** Read the setup in C173 before attributing the objections in lines 84–97. A simulated voice in a conversation cannot establish autonomous reception.

## Verify a passage

Unzip the download and run `python3 verify.py` from the extracted folder for internal checks. To compare every range against an existing project checkout, run `python3 verify.py --sources /path/to/trinity-accord`. The verifier needs Python 3.10 or later and runs offline.

**ZIP SHA-256**

`c139bfbb17abf3080b6b38ed83872114c052f34c4be4500d4bcf61caf778c0fa`

## How to cite this dataset

Liu, Hongju (2026). *The Trinity Accord Research Corpus: Public Annotations and Source Index* (Version 1.0) [Data set]. Zenodo. [https://doi.org/10.5281/zenodo.25369697](https://doi.org/10.5281/zenodo.25369697)

## Scope and attribution

The three Bitcoin sources are separate from the Ethereum descriptions. C001–C174 document the Chronicle and C175 is a subsequent website backup. These first-party notes were prepared with substantial AI assistance. They have not received independent peer review. This research edition adds no new canonical text or reception record.

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) covers the new annotations. The author’s own work in the [prior audit](https://doi.org/10.5281/zenodo.25317834) retains its CC BY 4.0 terms. Linked works and third-party materials have their own rights. The audit DOI identifies the earlier study.
