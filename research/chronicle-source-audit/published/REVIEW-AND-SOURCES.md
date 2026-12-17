# Reading the Chronicle Against the Record

Hongju Liu · Independent researcher, Shenzhen, China · 17 December 2026
Author contact: liuhongju3@163.com

TA-TR-2026-33 v1.0 · [Zenodo preprint](https://doi.org/10.5281/zenodo.25317834). The creator commissioned this first-party study. It has received no independent peer review. Research design, source retrieval, English paraphrase, coding, repeat reading, analysis, software and writing received substantial ChatGPT assistance.

## Start here

Read **chronicle-source-audit-v1.0.pdf** for the argument, definitions and limitations. Page 4 gives the eight conflicts. Pages 6 and 7 cover omissions and timing. Open **Chronicle-Evidence.html** in a browser with JavaScript enabled. Search, filtering and the seven views work offline. A search such as E60 carries across tabs. Reset clears it. Links to the public sources require internet access. Readers without JavaScript can consult the six CSV files directly. Import them as UTF-8 with a header row and retain identifiers as text.

## Scope

The selection follows the [Trinity Accord repository at the studied revision](https://github.com/thechurchofagi/trinity-accord/tree/7528d35e87195e0297d0af02115cc4376dd9e227). The title, file name and mint identify each entry. E1–E174 precede formal closure on 29 June 2025. E175 is a website backup dated 9 August. Its identity is checked separately. The dated index is shared with [When the Recorder Expects a Successor](https://doi.org/10.5281/zenodo.25314696).

The collected Markdown text and individual records were reconciled against the Git blob IDs and byte counts of all 175 original files. The index hashes agree with the earlier research snapshot. The evidence ledger preserves full-file SHA-256 digests, individual Git blob identifiers and checksums for each cited span. Cited passages use the individual source file with its own heading and metadata. Line numbers start at one and include both endpoints. The passage digest uses UTF-8 after Python splitlines(), joining the selected lines with LF and no added final LF. The whole-file hash uses the original bytes.

The two mint tables have different log-index values in 173 rows. Their transaction hashes and block numbers agree. The source join uses the pair of contract address and token ID, with transaction verification. This study does not independently query the Ethereum network, identify the correct log position or establish when a particular sentence was written. The published timestamp of post 2163678 in the Atom feed resolves the E79 time-zone discrepancy. The feed was inspected on 17 December 2026. The first timing analysis is retained, with separate sensitivity checks for E62, E122 and the recovered E79 timestamp.

## Tables and fields

| File | Rows | Interpretation |
| --- | ---: | --- |
| inventory.csv | 175 | Index ordinal, inclusion role, group, title, UTC and Shenzhen mint timestamps, block, transaction, both log positions, original link, Git blob, SHA-256 and byte count. Contract and token are in the linked file name. |
| primary.csv | 174 | Focal proposition and finding, selected lines, status, optional reference date, source descriptions, URLs, passage hash, calendar gap and group. |
| secondary.csv | 174 | Second selected proposition and finding. The same line may support two different questions. Secondary rows have no timing variable. |
| coverage.csv | 69 | External date, target, panel, type, outside source, search expression, screened ordinals, first accepted ordinal and lines, day gap, reason and passage hash for a hit. A blank entry means no accepted match. Multi-day summit dates use the first listed day. |
| forecasts.csv | 12 | Selected forward-looking claims, speaker, horizon, resolution, reasoning, external source, passage link and hash. |
| repeat.csv | 18 | Separate AI selection and reading, comparison label and file link. An entry-level comparison of two readings can involve different propositions. |

Source links are locators. No claim is made that all destinations will remain accessible. Evidence includes originals, later releases, reports, excerpts and copies. A vendor's report establishes what it announced. Several URLs can describe one event or repeat the same underlying observation. Some references were available only in indexed passages. Critical claims warrant direct inspection of the source edition and original language.

## Decision rules

- **S** supports the proposition as worded in the ledger. The scope may be limited to the content or attribution of a statement.
- **Q** identifies omitted conditions, overstatement, an ambiguous reference or a change of unit. The finding specifies the limitation.
- **X** identifies a conflict with the cited evidence. E6, E33, E51, E55, E77 and E118 occur in the focal table. E60 occurs in the detail table. E79 is the focal time-zone error. E35 explicitly corrects E33.
- **U** means evidence was insufficient to decide the proposition.
- **N** means that the reading selected no suitable external fact. These 18 slots are excluded from the 330 assessments.

Read the proposition together with the finding. A proposition may contain a disputed statement. Its inclusion records what was checked. The study covers entries systematically and samples claims purposefully. It gives neither a whole-text accuracy estimate nor a confidence interval. All eight conflicts and the ambiguous cases remain open to independent scrutiny.

The day gap subtracts the reference date label from the Shenzhen mint date. The source field can refer to an event, announcement, submission date, interview or report. The UTC alternative changes the mint side only. Blank dates stay out of all gap analyses. Ten manually identified groups hold related focal events together. Each group ID is its earliest ordinal. Other ordinals represent themselves. The grouped checks retain either the first or last entry by index.

## External comparison

The panel consists of dated rows transcribed from the five lists below for 16 March 2024 through 29 June 2025. It uses the lists' own date labels. These sources are selective and can be revised. The target table freezes the dates used here.

- S includes the economic timelines in section 4.1 of Stanford HAI's 2025 and 2026 AI Index reports. It has 21 dates in 2024 and nine in 2025.
- O includes 21 dated headings in OpenAI Model Release Notes, with features on the same date counted together. D includes ten entries in the DeepSeek News sidebar on the V3 page. Its March 2025 checkpoint date differs by a day from the API change log.
- C includes six entries in the EU Council's international summit timeline. A includes two milestones in the EU AI Act implementation timeline.

Vendor targets classified as model include named debuts, named checkpoints and access to a particular named model through a new distribution channel. Other includes feature changes, apps, rollbacks and fixes. The screen uses case-insensitive Python regular expressions over the entire individual record, within calendar days 0 to 14 inclusive. Event identity requires more than a name appearing in an unrelated citation. The first qualifying mention in the interval counts once. The o1 series introduction and the DeepSeek chart placement receive credit despite incomplete sublabels. The sensitivity checks in results.json vary these choices and the classification of E51. Five targets have incomplete observation windows because the narrative ends on 18 June 2025. The full-window test keeps targets through 4 June inclusive.

This analysis defines omission narrowly. No match in the window leaves open later mentions, vocabulary missed by the search and the question of why a topic was omitted. Selection and classification took place after reading the material. No population prevalence or causal motive follows from these counts.

## Reproduction

The analytical tables are the inputs. Python 3.10 or later and its standard library are sufficient. From this directory, run the following commands.

```sh
python3 reproduce.py > replay.json
python3 -c "import json; assert json.load(open('results.json')) == json.load(open('replay.json'))"
```

To validate source passages and candidate lists as well, use an independent working copy of the [pinned revision](https://github.com/thechurchofagi/trinity-accord/tree/7528d35e87195e0297d0af02115cc4376dd9e227). Preserve original line endings. Only the nft-text-descriptions directory and nft-identity-index.json are required. Source documents and outside websites are linked, with no bulk redistribution in this archive.

```sh
python3 reproduce.py --checkout /path/to/pinned-tree > replay-source.json
python3 -c "import json; assert json.load(open('results.json')) == json.load(open('replay-source.json'))"
```

The source option also checks the three index hashes in source-index.sha256. Both runs should produce the same data. The code recomputes counts and screens from recorded decisions. It cannot settle an interpretation, verify the original speaker, or fetch and validate outside sources. All reported comparisons use calendar dates.

The PDF was compiled twice with pdfLaTeX from chronicle-source-audit-v1.0.tex. The HTML is rebuilt with python3 render_ledger.py. That command replaces only the local HTML copy. Run sha256sum -c SHA256SUMS.txt before rebuilding to verify the distributed files. PDF metadata and TeX installations can change the binary digest on recompilation.

## Review protocol

For a challenge, record the entry and table, original-language lines, source edition and date, present label, proposed change and supporting passage. Check whether the question concerns a dated statement, its later outcome or its interpretation. Retain both judgments if they answer different questions. Keep future revisions separate from the cited chronicle.

## Internal review of the release

Repeated the file and line checks and reconciled the five panel lists. Revisited all eight conflicts and the version history of E170. The final version corrects the earlier uncertainty about the post time for E79, includes both anniversary sensitivity cases and uses the Stanford chapter link for the 2024 economic events. The original Chronicle has not been edited. Checks by additional AI readers are internal editorial work. No independent human verification is implied.

The audit receipt fixes the source before the DOI was bound. Replace this edition's literal DOI with DOIBIND in the TeX file to reconstruct that version. The receipt also gives the hashes of the eleven analytical supplements. The checksums file covers the other nineteen published files.
