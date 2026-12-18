# Unit tests for catalogs/R/bmf_helpers.R
# Exercises the new BMF catalog logic against a synthetic manifest that
# mirrors the new S3 layout:
#   master/bmf/...
#   processed/bmf/YYYY_MM/...
#   processed/bmf-legacy/YYYY_MM/...

library(testthat)
library(stringr)

# Locate helpers regardless of working directory
find_helpers <- function() {
  # 1. Rscript: parse --file= from commandArgs
  args <- commandArgs(trailingOnly = FALSE)
  file_arg <- sub("^--file=", "", grep("^--file=", args, value = TRUE))
  if (length(file_arg) > 0 && nzchar(file_arg)) {
    return(file.path(dirname(dirname(normalizePath(file_arg[1]))), "R", "bmf_helpers.R"))
  }
  # 2. source(): sys.frame
  ofile <- tryCatch(sys.frame(1)$ofile, error = function(e) NULL)
  if (!is.null(ofile) && nzchar(ofile)) {
    return(file.path(dirname(dirname(normalizePath(ofile))), "R", "bmf_helpers.R"))
  }
  # 3. Fallback: assume cwd is nccs/ or catalogs/ or catalogs/tests/
  for (cand in c("catalogs/R/bmf_helpers.R", "R/bmf_helpers.R", "../R/bmf_helpers.R")) {
    if (file.exists(cand)) return(normalizePath(cand))
  }
  stop("Could not locate bmf_helpers.R")
}
source(find_helpers())

# -----------------------------------------------------------------------------
# Synthetic manifest fixture
# -----------------------------------------------------------------------------

make_fixture <- function() {
  rows <- list(
    # Master: state-sliced (superseded plain path; state-mart naming convention
    # unaffected by the ADR 0037 rename)
    # Per-state files: current name plus the old name still published for CA
    list(source = "state_mart", Key = "unified/bmf/state_marts/csv/bmf_unified_CA.csv", Size = 50e6),
    list(source = "state_mart", Key = "unified/bmf/state_marts/csv/bmf_master_CA.csv",  Size = 50e6),
    list(source = "state_mart", Key = "unified/bmf/state_marts/csv/bmf_unified_NY.csv", Size = 60e6),
    list(source = "state_mart", Key = "unified/bmf/state_marts/csv/bmf_master_TX.csv",  Size = 55e6),  # old name only
    # Unified BMF: plain headline (renamed from "Master BMF" 2026-07-01, ADR 0037)
    list(source = "unified", Key = "unified/bmf/bmf_unified.csv",     Size = 2900e6),
    list(source = "unified", Key = "unified/bmf/bmf_unified.parquet", Size = 486e6),
    list(source = "unified", Key = "unified/bmf/bmf_unified_data_dictionary.csv", Size = 9e3),
    list(source = "unified", Key = "unified/bmf/bmf_unified_quality_report.html", Size = 1.9e6),
    list(source = "unified", Key = "unified/bmf/bmf_unified_quality_report.json", Size = 19e3),
    list(source = "unified", Key = "unified/bmf/_manifest.json", Size = 6e3),
    # Geocoded master
    list(source = "geocoded", Key = "geocoding/unified-bmf/latest/bmf_unified_geocoded.csv",     Size = 3300e6),
    list(source = "geocoded", Key = "geocoding/unified-bmf/latest/bmf_unified_geocoded.parquet", Size = 550e6),
    list(source = "geocoded", Key = "geocoding/unified-bmf/latest/bmf_unified_geocoded_data_dictionary.csv", Size = 11e3),
    # Processed: monthly — each month has data csv + parquet + dictionary + QR json
    list(source = "processed", Key = "processed/bmf/2026_01/bmf_2026_01_processed.csv", Size = 200e6),
    list(source = "processed", Key = "processed/bmf/2026_01/bmf_2026_01_processed.parquet", Size = 50e6),
    list(source = "processed", Key = "processed/bmf/2026_01/bmf_2026_01_data_dictionary.csv", Size = 7e3),
    list(source = "processed", Key = "processed/bmf/2026_01/bmf_2026_01_quality_report.json", Size = 100e3),
    list(source = "processed", Key = "processed/bmf/2025_12/bmf_2025_12_processed.csv", Size = 198e6),
    list(source = "processed", Key = "processed/bmf/2025_12/bmf_2025_12_data_dictionary.csv", Size = 7e3),
    list(source = "processed", Key = "processed/bmf/2025_12/bmf_2025_12_quality_report.json", Size = 100e3),
    list(source = "processed", Key = "processed/bmf/2025_06/bmf_2025_06_processed.csv", Size = 195e6),
    # Legacy: monthly
    list(source = "legacy", Key = "processed/bmf-legacy/2024_03/bmf_legacy_2024_03_processed.csv", Size = 180e6),
    list(source = "legacy", Key = "processed/bmf-legacy/2024_03/bmf_legacy_2024_03_data_dictionary.csv", Size = 4e3),
    list(source = "legacy", Key = "processed/bmf-legacy/2024_03/bmf_legacy_2024_03_quality_report.json", Size = 90e3),
    list(source = "legacy", Key = "processed/bmf-legacy/2023_11/bmf_legacy_2023_11_processed.csv", Size = 175e6),
    # Raw legacy
    list(source = "raw_legacy", Key = "legacy/bmf/BMF-1989-06-501CX-NONPROFIT-PX.csv", Size = 80e6),
    list(source = "raw_legacy", Key = "legacy/bmf/BMF-2010-04-501CX-NONPROFIT-PX.csv", Size = 120e6),
    # Junk row that shouldn't pollute output
    list(source = "processed", Key = "processed/bmf/README.txt", Size = 1e3)
  )
  df <- do.call(rbind, lapply(rows, as.data.frame, stringsAsFactors = FALSE))
  df$URL <- paste0("https://nccsdata.s3.us-east-1.amazonaws.com/", df$Key)
  df
}

state_mapping_min <- c(
  "CA" = "California",
  "NY" = "New York",
  "TX" = "Texas",
  "WY" = "Wyoming"   # intentionally absent from the fixture -> tests dash render
)

# =============================================================================
# extract_bmf_year_month
# =============================================================================

test_that("extract_bmf_year_month parses /YYYY_MM/ segment", {
  keys <- c(
    "processed/bmf/2026_01/BMF.csv",
    "processed/bmf-legacy/2023_11/BMF.csv",
    "master/bmf/BMF_MASTER.csv",
    "processed/bmf/README.txt"
  )
  out <- extract_bmf_year_month(keys)
  expect_equal(out$year,  c("2026", "2023", NA, NA))
  expect_equal(out$month, c("01",   "11",   NA, NA))
})

test_that("extract_bmf_year_month tolerates empty input", {
  out <- extract_bmf_year_month(character(0))
  expect_equal(nrow(out), 0)
})

# =============================================================================
# extract_bmf_state
# =============================================================================

test_that("extract_bmf_state handles common naming conventions", {
  keys <- c(
    "master/bmf/BMF_MASTER_CA.csv",  # _BMF_..._XX.csv variant
    "harmonized/bmf/unified/2024-12-25_BMF_NY.csv",
    "master/bmf/BMF-TX.csv",
    "master/bmf/BMF_MASTER.csv",     # no state code
    "master/bmf/random.csv"
  )
  out <- extract_bmf_state(keys)
  expect_equal(out, c("CA", "NY", "TX", NA, NA))
})

# =============================================================================
# build_quality_report_url
# =============================================================================

test_that("build_quality_report_url templates correctly and is NA-safe", {
  urls <- build_quality_report_url(c("2026", "2023", NA), c("01", "11", "05"))
  expect_equal(
    urls,
    c(
      "https://urbaninstitute.github.io/nccs-data-bmf/quality-reports/bmf_2026_01_quality_report.html",
      "https://urbaninstitute.github.io/nccs-data-bmf/quality-reports/bmf_2023_11_quality_report.html",
      NA
    )
  )
})

test_that("build_quality_report_url uses the legacy filename convention when legacy = TRUE", {
  urls <- build_quality_report_url(c("1989", "2022"), c("06", "08"), legacy = TRUE)
  expect_equal(
    urls,
    c(
      "https://urbaninstitute.github.io/nccs-data-bmf/quality-reports/bmf_legacy_1989_06_quality_report.html",
      "https://urbaninstitute.github.io/nccs-data-bmf/quality-reports/bmf_legacy_2022_08_quality_report.html"
    )
  )
})

test_that("make_quality_report_links renders dash for NA", {
  links <- make_quality_report_links(c(
    "https://example.com/r1.html",
    NA
  ))
  expect_match(links[1], "Quality report")
  expect_match(links[1], "<a href=")
  expect_equal(links[2], "&mdash;")
})

# =============================================================================
# build_state_files_section
# =============================================================================

test_that("build_state_files_section joins states and preserves order", {
  manifest <- make_fixture()
  out <- build_state_files_section(manifest, state_mapping_min)

  expect_equal(nrow(out), length(state_mapping_min))
  # Order matches state_mapping order
  expect_equal(out$state, unname(state_mapping_min))

  # Present states render a real download button
  expect_true(grepl("Download", out$download[out$state == "California"]))
  expect_match(out$size[out$state == "California"], "mb$")

  # Missing states render an em-dash, not a phantom row
  expect_equal(out$download[out$state == "Wyoming"], "&mdash;")
  expect_equal(out$size[out$state == "Wyoming"],     "&mdash;")
})

test_that("build_state_files_section links the current file name once per state", {
  manifest <- make_fixture()
  out <- build_state_files_section(manifest, state_mapping_min)
  # CA is listed under both names: link the current one only.
  expect_match(out$download[out$state == "California"], "bmf_unified_CA\\.csv")
  expect_false(any(grepl("bmf_master_CA\\.csv", out$download)))
  # TX only has the old name so far: still linked.
  expect_match(out$download[out$state == "Texas"], "bmf_master_TX\\.csv")
  # Headline unified/bmf/ files never contaminate state rows.
  expect_false(any(grepl("bmf_unified\\.csv'", out$download)))
})

# =============================================================================
# build_combined_monthly_section
# =============================================================================

test_that("build_combined_monthly_section collapses sibling artifacts to one row per month", {
  manifest <- make_fixture()
  out <- build_combined_monthly_section(manifest, n_recent = NA)

  # 3 processed months + 2 legacy months = 5 rows (sibling artifacts collapsed)
  expect_equal(nrow(out), 5)

  # Sort: most recent first
  expect_equal(out$year[1],  "2026")
  expect_equal(out$month[1], "01")

  # Era column tags both pipelines
  expect_true("Transformed" %in% out$era)
  expect_true("Harmonized legacy" %in% out$era)
})

test_that("build_combined_monthly_section links data CSV, dictionary, and HTML quality report", {
  manifest <- make_fixture()
  out <- build_combined_monthly_section(manifest, n_recent = NA)

  top <- out[1, ]
  expect_match(top$download,       "bmf_2026_01_processed\\.csv")
  expect_match(top$dictionary,     "bmf_2026_01_data_dictionary\\.csv")
  expect_match(top$dictionary,     "Dictionary")
  expect_match(top$quality_report, "bmf_2026_01_quality_report\\.html")
  expect_match(top$size,           "200")  # data CSV size, not parquet/dictionary
})

test_that("build_combined_monthly_section uses the legacy quality-report filename for harmonized legacy months", {
  # The two pipelines publish per-month HTML quality reports under different
  # filenames on the nccs-data-bmf Pages site (bmf_YYYY_MM_... vs
  # bmf_legacy_YYYY_MM_...) — a plain era-blind template 404s for every
  # legacy month.
  manifest <- make_fixture()
  out <- build_combined_monthly_section(manifest, n_recent = NA)

  legacy_row <- out[out$year == "2024" & out$month == "03", ]
  expect_equal(nrow(legacy_row), 1)
  expect_match(legacy_row$quality_report, "bmf_legacy_2024_03_quality_report\\.html")
  expect_false(grepl("^bmf_2024_03_quality_report", legacy_row$quality_report))
})

test_that("build_combined_monthly_section em-dashes a missing dictionary", {
  manifest <- make_fixture()
  # 2025-06 has no dictionary in the fixture
  out <- build_combined_monthly_section(manifest, n_recent = NA)
  row_2025_06 <- out[out$year == "2025" & out$month == "06", ]
  expect_equal(nrow(row_2025_06), 1)
  expect_equal(row_2025_06$dictionary, "&mdash;")
})

test_that("build_combined_monthly_section caps to n_recent", {
  manifest <- make_fixture()
  out <- build_combined_monthly_section(manifest, n_recent = 3)
  expect_equal(nrow(out), 3)
  # The cap takes the 3 most recent (2026-01, 2025-12, 2025-06)
  expect_equal(out$year, c("2026", "2025", "2025"))
})

# =============================================================================
# build_geocoded_master_row
# =============================================================================

test_that("build_geocoded_master_row returns one row when present", {
  manifest <- make_fixture()
  out <- build_geocoded_master_row(manifest)
  expect_equal(nrow(out), 1)
  expect_match(out$file[1], "geocoded")
  expect_match(out$download[1], "Download")
})

test_that("build_geocoded_master_row returns NULL when absent", {
  manifest <- make_fixture()
  manifest <- manifest[manifest$source != "geocoded", , drop = FALSE]
  out <- build_geocoded_master_row(manifest)
  expect_null(out)
})

# =============================================================================
# build_master_headline_table
# =============================================================================

test_that("build_master_headline_table puts geocoded first", {
  manifest <- make_fixture()
  out <- build_master_headline_table(manifest)
  expect_equal(out$variant[1], "Unified BMF (geocoded)")
  expect_equal(out$variant[2], "Unified BMF")
  # Geocoded points at the consumer-facing latest/ folder (ADR 0042)
  expect_match(out$download[1], "geocoding/unified-bmf/latest/bmf_unified_geocoded")
  # Plain points at the unified BMF file, not the superseded master path
  expect_match(out$download[2], "unified/bmf/bmf_unified\\.csv")
})

test_that("build_master_headline_table picks per-variant dictionary URLs", {
  manifest <- make_fixture()
  out <- build_master_headline_table(manifest)
  expect_true(all(grepl("Dictionary", out$dictionary)))
  # Geocoded row uses the geocoded dictionary
  expect_match(out$dictionary[1],
               "geocoding/unified-bmf/latest/bmf_unified_geocoded_data_dictionary\\.csv")
  # Plain row uses the unified BMF dictionary
  expect_match(out$dictionary[2],
               "unified/bmf/bmf_unified_data_dictionary\\.csv")
  # Geocoded row must NOT silently inherit the plain unified dictionary
  expect_false(grepl("unified/bmf/bmf_unified_data_dictionary",
                     out$dictionary[1]))
})

test_that("build_master_headline_table em-dashes when dictionary is absent", {
  manifest <- make_fixture()
  # This test checks the "no data dictionary published" case, so remove every
  # data-dictionary file from the sample manifest before building the table.
  # (The sample used to contain a dictionary only for the Unified BMF, and the
  # test removed only that one. A geocoded dictionary was later added to the
  # sample, the test kept it, and the geocoded row therefore still got a
  # dictionary link, which made the test fail.)
  manifest <- manifest[!grepl("data_dictionary", basename(manifest$Key)), ,
                       drop = FALSE]
  out <- build_master_headline_table(manifest)
  expect_true(all(out$dictionary == "&mdash;"))
})

test_that("build_master_headline_table prefers a manifest-supplied quality report over the fallback URL", {
  manifest <- make_fixture()
  out <- build_master_headline_table(manifest)
  expect_true(all(grepl("Quality report", out$quality_report)))
  # Geocoded has no HTML quality report in the fixture -> falls back to the
  # producer's Pages copy of the geocoded report
  expect_match(out$quality_report[1], "bmf_unified_geocoded_quality_report\\.html")
  # Unified BMF ships its own per-build HTML quality report in the manifest -> use it, not the fallback
  expect_match(out$quality_report[2], "unified/bmf/bmf_unified_quality_report\\.html")
  expect_false(grepl("bmf_master_quality_report", out$quality_report[2]))
})

test_that("build_master_headline_table's plain download excludes the quality report and manifest siblings", {
  manifest <- make_fixture()
  out <- build_master_headline_table(manifest)
  expect_false(grepl("quality_report", out$download[2]))
  expect_false(grepl("_manifest\\.json", out$download[2]))
})

test_that("build_master_headline_table omits missing variants gracefully", {
  manifest <- make_fixture()
  manifest <- manifest[manifest$source != "geocoded", , drop = FALSE]
  out <- build_master_headline_table(manifest)
  expect_equal(nrow(out), 1)
  expect_equal(out$variant, "Unified BMF")
})

test_that("build_master_headline_table excludes dictionary/QR from headline plain row", {
  manifest <- make_fixture()
  out <- build_master_headline_table(manifest)
  # Plain row's download must point at a data file, not the dictionary CSV
  expect_false(grepl("data_dictionary", out$download[2]))
  expect_false(grepl("quality_report",  out$download[2]))
})

test_that("build_master_headline_table ignores the superseded master/bmf/ path", {
  manifest <- make_fixture()
  out <- build_master_headline_table(manifest)
  # The plain row must come from unified/bmf/, not the superseded master/bmf/
  expect_false(grepl("^master/bmf/|/master/bmf/", out$download[2]))
})

# =============================================================================
# build_raw_legacy_section
# =============================================================================

test_that("build_raw_legacy_section parses vintage and templates PROFILE URL", {
  manifest <- make_fixture()
  out <- build_raw_legacy_section(manifest)

  expect_equal(nrow(out), 2)
  # Sorted descending
  expect_equal(out$year, c("2010", "1989"))
  expect_equal(out$month, c("04", "06"))

  # PROFILE URL templated from filename stem
  expect_match(out$profile[1], "BMF-2010-04-501CX-NONPROFIT-PX")
  expect_false(grepl("\\.csv", out$profile[1]))
  expect_match(out$profile[1], "<a href=")
})

test_that("build_raw_legacy_section em-dashes missing profiles", {
  manifest <- make_fixture()
  out <- build_raw_legacy_section(
    manifest,
    missing_profiles = "BMF-1989-06-501CX-NONPROFIT-PX"
  )
  # 1989 row should now show em-dash
  row_1989 <- out[out$year == "1989", , drop = FALSE]
  expect_equal(row_1989$profile, "&mdash;")
  # 2010 row still has button
  row_2010 <- out[out$year == "2010", , drop = FALSE]
  expect_match(row_2010$profile, "Profile")
})

test_that("build_raw_legacy_section handles empty source", {
  manifest <- make_fixture()
  manifest <- manifest[manifest$source != "raw_legacy", , drop = FALSE]
  out <- build_raw_legacy_section(manifest)
  expect_equal(nrow(out), 0)
})

test_that("the plain Unified BMF row links latest/ when the listing has it", {
  files <- c(
    "bmf_unified.csv",
    "bmf_unified_data_dictionary.csv",
    "bmf_unified_quality_report.html"
  )
  keys <- c(
    paste0("unified/bmf/", files),
    paste0("unified/bmf/latest/", files),
    "unified/bmf/v2026_12/bmf_unified.parquet"
  )
  listing <- data.frame(
    source = "unified",
    Key = keys,
    Size = 1e6,
    URL = paste0("https://example.org/", keys)
  )

  headline <- build_master_headline_table(listing)

  expect_match(headline$download, "unified/bmf/latest/bmf_unified.csv", fixed = TRUE)
  expect_match(headline$dictionary, "unified/bmf/latest/", fixed = TRUE)
  expect_match(headline$quality_report, "unified/bmf/latest/", fixed = TRUE)
})
