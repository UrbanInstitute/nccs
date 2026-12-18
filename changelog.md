---
title: "Data Changelog"
description: Plain-language record of every change to the NCCS data sets on S3, newest first. Each entry is derived from a release note kept in the nccs-contracts repository.
layout: page
permalink: /changelog/
activeLink: /datasets/
---

This page records changes to the data sets NCCS publishes, newest first. Each entry summarizes a release note in the [nccs-contracts governance record](https://github.com/UrbanInstitute/nccs-contracts/tree/main/governance/release-notes), which is the authoritative source. Architecture decision records (ADRs) linked below give the full reasoning.

## 2026-12-18: Sector in Brief version 2026.10, donor-advised fund returns counted once

**Data sets:** the Sector in Brief panel files (`sector-in-brief/v2026.10/` and `sector-in-brief/latest/`). Only the donor-advised fund panel, `daf.parquet`, differs from version 2026.09.

**What changed:** earlier versions counted a donor-advised fund return twice when the organization filed it twice (an original and a later corrected version). This version keeps the newest filing of each return. The figures fall: for 2021, contributions go from $118.3 billion to $100.6 billion and fund value from $324.7 billion to $272.2 billion; for 2022 the falls are 5.6% and 3.3%; for 2023, 3.0% and 2.4%. The number of donor-advised funds is still mostly made of values that organizations reported in error, so do not use it as a count of funds.

**What to do:** if you saved or cited donor-advised fund figures from the dashboard or from an earlier version of the file, take them again. The earlier figures were too high.

**Version:** `2026.10`, published 2026-12-18 from commit `0edd89f` of `sector-in-brief-data`.

**Attribution:** Released by: Thiyaghessan Poongundranar. Pipeline author: Thiyaghessan Poongundranar. Other credit: none.

**Source:** release note [sector-in-brief-2026-10](https://github.com/UrbanInstitute/nccs-contracts/blob/main/governance/release-notes/sector-in-brief-2026-10.md).

## 2026-12-18: Sector in Brief dashboard and data updated to version 2026.09

**Data sets:** the Sector in Brief panel files (`sector-in-brief/v2026.09/` and `sector-in-brief/latest/`) and the [Sector in Brief dashboard](https://urban-main.shinyapps.io/sector-in-brief/).

**What changed:** the dashboard's figures now come from the December 2026 BMF and the CORE files as corrected on 2026-12-07. Finances for 1989 to 2011 are lower: total revenue falls by between 1.3% and 31.9% a year, because the corrected files count each return once. 1999 is the exception and rises 95.9%, because returns with wrong period ends are back in that tax year. Finances for 2012 onward are within 0.5% of the earlier figures. Hospitals and universities are now counted in their own subsectors, not in general health and education: for 2025, hospitals go from 549 to 5,688 and universities from 636 to 3,632. The count of nonprofits for 2026 rises from 1,974,458 to 2,059,694. The number of donor-advised funds is mostly made of values that organizations reported in error (37 returns report more than one million funds each), so do not use it as a count of funds; NCCS publishes the values as filed. The dollar amounts for donor-advised funds did not change.

**What to do:** if you saved or cited dashboard figures for 1989 to 2011, or subsector counts for hospitals, universities, health or education, take them again from the dashboard. If you need the earlier figures, read `sector-in-brief/v2026.08/`. Total revenue before 2012 will change once more in a later version.

**Version:** `2026.09`, published 2026-12-18 from commit `83ce23f` of `sector-in-brief-data`.

**Attribution:** Released by: Thiyaghessan Poongundranar. Pipeline author: Thiyaghessan Poongundranar. Other credit: none.

**Source:** release note [sector-in-brief-2026-09](https://github.com/UrbanInstitute/nccs-contracts/blob/main/governance/release-notes/sector-in-brief-2026-09.md).

## 2026-12-18: December 2026 BMF files, six new columns in the Unified BMF, and three updated crosswalks

**Data sets:** monthly BMF for November and December 2026 (`processed/bmf/`), the Unified BMF (`unified/bmf/latest/`), the geocoded Unified BMF (`geocoding/unified-bmf/latest/`) and its per-state files, and the NTEE-resolved, address-resolved and census-geo-resolved crosswalks (`crosswalks/`).

**What changed:** the Unified BMF grows by 51,322 organizations, to 3,749,519. It has six new columns that give the role, legal type and field of work of each organization, as the level 1, 2 and 3 columns did in the older NCCS files. In the geocoded files, an address that the geocoder could not match now has blank coordinates, not latitude 0 and longitude 0. The three crosswalks cover the new organizations. The folder `unified/bmf/latest/` held the July 2026 build until 2026-12-08 and is now up to date.

**What to do:** if you downloaded the Unified BMF from `unified/bmf/latest/` between 2026-09-15 and 2026-12-08, download it again. If you used the older level columns, use the new ones. If you use per-state files, use the names `bmf_unified_XX.csv`. The release note lists the other changes.

**Version:** `2026_12`, published from 2026-12-08 to 2026-12-18. The release note gives the code version of each file.

**Attribution:** Released by: Thiyaghessan Poongundranar. Pipeline author: Thiyaghessan Poongundranar. Other credit: none.

**Source:** release note [bmf-2026-12](https://github.com/UrbanInstitute/nccs-contracts/blob/main/governance/release-notes/bmf-2026-12.md).

## 2026-12-07: CORE files for 1987 to 2011 and the harmonized CORE files corrected

**Data sets:** pre-2012 CORE (`processed_legacy/core/`, tax years 1987 to 2011), merged panel for tax years 1987 to 2011 (`processed_merged/core/`), and the harmonized CORE files in the classic NCCS format (`harmonized/core/`, 1989 to 2023).

**What changed:** in the pre-2012 CORE, each return (one EIN and one period end) now has one row; the files published before 2026-11-24 repeated some returns. In the pre-2012 CORE and the merged panel, blank values are filled where an older copy of the return holds the value. Period ends in the 1999 file are rebuilt, which adds 169,854 returns that were missing. In the harmonized `-V1` files published from April 2025, many dollar amounts had been replaced by a meaningless number close to zero. Those files are replaced at the same paths with checked values under the same column names, with five columns added at the end and a parquet copy beside each yearly CSV file. The corrected harmonized files do not hold everything the earlier ones did: 16,298 returns for tax years 2010 and 2011 are absent, and some columns are blank for forms or years where the CORE has no source. The release note lists these in full.

**What to do:** if you downloaded harmonized `-V1` files between April 2025 and 2026-12-07, download them again. If you count returns or sum amounts from the pre-2012 CORE or the merged panel for 1987 to 2011, download again and rerun. Every earlier file is kept, unchanged, in a `_superseded` folder beside the corrected ones. The harmonized files stop at 2023 and are not updated; for later years use the current CORE.

**Version:** published 2026-12-07 from code version `cf84adb` of `nccs-data-core`.

**Attribution:** Released by: Thiyaghessan Poongundranar. Pipeline author: Thiyaghessan Poongundranar. Other credit: an outside user reported the damaged dollar amounts through the website contact form.

**Source:** release note [core-corrections-2026-12](https://github.com/UrbanInstitute/nccs-contracts/blob/main/governance/release-notes/core-corrections-2026-12.md). Reasoning: [ADR 0056](https://github.com/UrbanInstitute/nccs-contracts/blob/main/decisions/0056-harmonized-format-compatibility-files.md) and [ADR 0057](https://github.com/UrbanInstitute/nccs-contracts/blob/main/decisions/0057-one-row-per-return-in-pre-2012-core.md).

## 2026-09-15: NTEE-V2 code correction (Unified BMF and related files)

**Data sets:** Unified BMF (plain and geocoded), per-state marts, NTEE-resolved crosswalk, and every per-month and legacy processed BMF file.

**What changed:** the `nteev2_code` and `nteev2` columns. In the NTEE-V2 scheme, codes 01 to 19 in the last two digits describe organization type and belong in the suffix; the activity slot should read `x00`. Our pipeline repeated the type in both places (`B11` was published as `EDU-B11-MS` instead of `EDU-B00-MS`) on about 8.5% of Unified BMF rows. A second correction replaces stale values that came from monthly files processed before the June 2026 NTEE cleaner fix. Values are corrected in place; no columns or rows were added, renamed, or removed, and `nteev2_subsector` and `nteev2_org_type` are unchanged.

**What to do:** if you group or filter by `nteev2_code` or `nteev2`, re-download. The monthly processed files from June 2023 through May 2026 also receive the June 2026 cleaner correction for the first time, so on those files `ntee_code_clean`, `ntee_code_major_group`, `naics_code` and the definition columns change too, and a `nteev2_subsector_definition` column is added. Files for September and October 2024 are published for the first time.

**Version:** `2026_09`, git `dbf33ae` in every manifest. The previous geocoded build stays available at `geocoding/unified-bmf/v2026_07/`.

**Credit:** the defect was identified by Jesse Lecy, Nonprofit Open Data Collective. Reasoning and verification: [ADR 0048](https://github.com/UrbanInstitute/nccs-contracts/blob/main/decisions/0048-nteev2-specialty-code-x00-rule.md); release note [nteev2-x00-correction](https://github.com/UrbanInstitute/nccs-contracts/blob/main/governance/release-notes/nteev2-x00-correction.md).

**Attribution (added 2026-11-11):** Released by: NCCS (the person who ran the build is not recorded; the build record files name code version `dbf33ae`). Pipeline author: Thiyaghessan Poongundranar. Other credit: the defect was identified by Jesse Lecy, Nonprofit Open Data Collective.

## 2026-08-11: E-file release `efile_v2_2`

**Data sets:** IRS 990 e-file tables at `s3://nccs-efile/public/efile_v2_2/` (produced by the Nonprofit Open Data Collective, documented by NCCS).

**What changed:** about 500,000 late-arriving filings for tax years 2022 to 2024 were added, and tax year 2024 coverage begins. The change is purely additive. NCCS compared all 677,121 full-990 filings shared between v2_1 and v2_2 on the government-grants field and found no revised values. Per-year additions for full 990s: tax year 2022 plus 1,057 filings, tax year 2023 plus 25,732, tax year 2024 new (about 78,000 and growing). The table set is identical to v2_1.

**What to do:** analyses built on v2_1 remain valid. Recent-year totals rise when recomputed on v2_2 because coverage improved, not because values were corrected. v2_1 stays at its existing path. Two quirks: the folder carries a row-count summary file still named `...EFILE_V2_1.CSV`, and the SUMMARY table holds about 2 million duplicate 990-EZ rows with null expenses (deduplicate on `OBJECTID` before joining).

**Source:** release note [efile-v2_2](https://github.com/UrbanInstitute/nccs-contracts/blob/main/governance/release-notes/efile-v2_2.md).

**Attribution (added 2026-11-11):** Released by: Nonprofit Open Data Collective (the producer). Pipeline author: Nonprofit Open Data Collective. Other credit: documented and checked by NCCS; release note written by Thiyaghessan Poongundranar.
