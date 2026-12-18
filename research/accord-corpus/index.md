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
  "isBasedOn": [
    "https://doi.org/10.5281/zenodo.25317834",
    "https://doi.org/10.5281/zenodo.25320371"
  ],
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
  "datePublished": "2026-12-18",
  "subjectOf": "https://www.trinityaccord.org/research/accord-corpus/reading/"
}</script>

# The Trinity Accord Research Corpus

**Public annotations and source index** · Version 1.0 · Hongju Liu · 18 December 2026

[Dataset DOI 10.5281/zenodo.25369697](https://doi.org/10.5281/zenodo.25369697) · [Zenodo record](https://zenodo.org/records/25369697) · [Publication receipt](/research/accord-corpus/publication-record.json)

[Read 12 questions in English and Chinese · 双语研究导读](/research/accord-corpus/reading/) · [Offline checks · 离线复核](#offline) · [Sampling · 分层取样](#sampling)

[Download the dataset (476 kB, ZIP)](/research/accord-corpus/Trinity-Accord-Annotations-v1.0.zip) · [Browse the source directory](/chronicle/sources/) · [Read the source audit](/research/chronicle-source-audit/)

This research dataset links 178 source documents to 927 annotated selections and 4,152 passage ranges. The download includes Chinese reading notes, 348 selected checks, 12 forecast assessments and 12 bilingual reading cases. Each document has a fixed source link and a SHA-256 digest. The original texts remain at their existing locations.

## Two questions to try

* **When did the account change?** Compare [C033, line 15](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885199.md?plain=1#L15) with [the correction in C035, line 13](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885201.md?plain=1#L13). [Read both accounts](/research/accord-corpus/reading/#R04). Both records remain available to study how the account evolved.
* **Who is speaking?** Start with [C173, lines 78–80](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885352.md?plain=1#L78-L80), then read the [first](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885352.md?plain=1#L84-L88) and [second objections](https://github.com/thechurchofagi/trinity-accord/blob/7528d35e87195e0297d0af02115cc4376dd9e227/nft-text-descriptions/0x019372bBee377109b8Eae66d7267f5C4EaAdBb79_85210329807936527805363210873332413577559846505703131855064182995898737885352.md?plain=1#L92-L97). [Compare four speakers](/research/accord-corpus/reading/#voices). A simulated voice in a conversation cannot establish autonomous reception.

## Verify a passage offline · 离线复核
{: #offline }

Unzip the download and run `python3 verify.py` from the extracted folder for internal checks. To compare every range against an existing project checkout, run `python3 verify.py --sources /path/to/trinity-accord`. The verifier needs Python 3.10 or later and runs offline.

**ZIP SHA-256**

`c139bfbb17abf3080b6b38ed83872114c052f34c4be4500d4bcf61caf778c0fa`

### Recover the sources without GitHub

Use the [frozen source archive](https://doi.org/10.5281/zenodo.25320371) with the [annotation dataset](https://doi.org/10.5281/zenodo.25369697). These two deposits serve different purposes. The source archive predates the annotations and contains all 178 matching originals. It also includes other historical materials, some of which contain personal information or third-party work.

1. Download [trinity-accord-source.tar.gz](https://zenodo.org/api/records/25320371/files/trinity-accord-source.tar.gz/content) (308,437,288 bytes). Verify its SHA-256 against the value below before unpacking into a fresh directory.
2. Extract the ZIP separately. From the folder containing verify.py, run the source check above. Set the path after --sources to the extracted trinity-accord directory.
3. Confirm that the last line reports that all local source files and ranges matched. Without --sources, only the annotation package is checked.

**Source archive SHA-256**

`366a7501b312ded2c2e5f8ea242ab3bc93d63de68125ad757382f44e0ebc707f`

原文快照与标注包可以分别下载。先核对原文压缩包的 SHA-256，再解压到空目录。在标注包内运行带 `--sources` 的命令，将路径指向原文快照解出的 `trinity-accord` 目录。只运行默认命令不会核验原文。

## Sample by event · 按事件取样
{: #sampling }

[Download the offline sampler, six tests and instructions](/research/accord-corpus/Trinity-Accord-Sampler-v1.0.zip) · Python 3.10+ · Version 1.0

Unpack the sampler. Place the **unmodified annotations ZIP** next to sample.py. The commands below run offline and require a new output directory.

~~~sh
python3 sample.py Trinity-Accord-Annotations-v1.0.zip --out results
python3 -B test_sample.py Trinity-Accord-Annotations-v1.0.zip
~~~

The tool groups 4,152 passage pointers by 2,700 distinct byte hashes. It keeps the 1,400 occurrences shared across events in a separate pool. With the default seed it selects one pointer per historical event, assigning 125 events to development and 31 to evaluation. Neither an event nor an identical passage crosses these sets. Partial quotations, translations and paraphrases still require review. Identify each Ethereum entry by its contract and token ID together, with a transaction check. The 175 entries have only 156 distinct token ID strings.

解压工具后，将未解压的标注 ZIP 放到 sample.py 旁边。默认从 156 个历史事件中各取一个片段，开发组 125 个，评测组 31 个。三份本体与第 175 条备份独立保留。结果只含定位和统计信息。工具不会下载或改写原件，也不会自动判断翻译、转述或局部重合。

**Sampler SHA-256**

`e574b85ffef09ceb00f69038d2af94ff90cb88ec0c8d4b7aa8cbc270deaa931d`

## How to cite this dataset

Liu, Hongju (2026). *The Trinity Accord Research Corpus: Public Annotations and Source Index* (Version 1.0) [Data set]. Zenodo. [https://doi.org/10.5281/zenodo.25369697](https://doi.org/10.5281/zenodo.25369697)

## Scope and attribution

The three Bitcoin sources are separate from the Ethereum descriptions. C001–C174 document the Chronicle and C175 is a subsequent website backup. These first-party notes were prepared with substantial AI assistance. They have not received independent peer review. This research edition adds no new canonical text or reception record.

[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) covers the new annotations. The author’s own work in the [prior audit](https://doi.org/10.5281/zenodo.25317834) retains its CC BY 4.0 terms. Linked works and third-party materials have their own rights. The audit DOI identifies the earlier study.
