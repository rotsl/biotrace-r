# CLI report flags for the authenticity section. The check runs in
# the GitHub Action; the CLI reads the report.

.cli <- function(...) biotrace:::biotrace_cli(c(...))

test_that("help lists the authenticity report flags and no check command", {
  out <- capture.output(code <- .cli("--help"))
  expect_equal(code, 0L)
  text <- paste(out, collapse = "\n")
  expect_true(grepl("--authenticity", text, fixed = TRUE))
  expect_true(grepl("--authenticity-evidence-csv", text, fixed = TRUE))
  expect_true(grepl("Authenticity checks run in the GitHub", text,
                    fixed = TRUE))
  expect_false(grepl("biotrace check", text, fixed = TRUE))
  expect_false(grepl("authenticity check", text, fixed = TRUE))
})

test_that("report --authenticity handles absent, disabled and enabled", {
  absent <- system.file("extdata", "example-report.json",
                        package = "biotrace")
  out <- capture.output(code <- .cli("report", absent, "--authenticity"))
  expect_equal(code, 0L)
  expect_true(any(grepl("no authenticity section", out, fixed = TRUE)))
  expect_true(any(grepl("1.2.0", out, fixed = TRUE)))

  disabled <- system.file(
    "extdata", "example-authenticity-disabled-report.json",
    package = "biotrace")
  out <- capture.output(code <- .cli("report", disabled,
                                     "--authenticity"))
  expect_equal(code, 0L)
  expect_true(any(grepl("disabled", out, fixed = TRUE)))

  enabled <- system.file(
    "extdata", "example-authenticity-synthetic-report.json",
    package = "biotrace")
  out <- capture.output(code <- .cli("report", enabled,
                                     "--authenticity"))
  expect_equal(code, 0L)
  text <- paste(out, collapse = "\n")
  expect_true(grepl("manual_review_recommended", text, fixed = TRUE))
  expect_true(grepl("evidence index", text, fixed = TRUE))
  expect_false(grepl("999.123", text, fixed = TRUE))
})

test_that("report without new flags behaves as before", {
  absent <- system.file("extdata", "example-report.json",
                        package = "biotrace")
  out <- capture.output(code <- .cli("report", absent))
  expect_equal(code, 0L)
  expect_true(any(grepl("BioTrace report", out, fixed = TRUE)))
  expect_false(any(grepl("Authenticity", out, fixed = TRUE)))

  enabled <- system.file(
    "extdata", "example-authenticity-synthetic-report.json",
    package = "biotrace")
  out <- capture.output(code <- .cli("report", enabled))
  expect_equal(code, 0L)
  expect_true(any(grepl("Reproducibility score", out, fixed = TRUE)))
})

test_that("evidence CSV export writes rows and refuses to overwrite", {
  enabled <- system.file(
    "extdata", "example-authenticity-synthetic-report.json",
    package = "biotrace")
  csv <- file.path(withr::local_tempdir(), "evidence.csv")
  out <- capture.output(code <- .cli(
    "report", enabled, "--authenticity-evidence-csv", csv))
  expect_equal(code, 0L)
  expect_true(file.exists(csv))
  rows <- utils::read.csv(csv, stringsAsFactors = FALSE)
  expect_equal(nrow(rows), 3L)
  expect_true("family" %in% names(rows))
  expect_false("example_values" %in% names(rows))
  text <- paste(readLines(csv), collapse = "\n")
  expect_false(grepl("999.123", text, fixed = TRUE))

  out <- capture.output(code <- .cli(
    "report", enabled, "--authenticity-evidence-csv", csv))
  expect_equal(code, 1L)
  out <- capture.output(code <- .cli(
    "report", enabled, "--authenticity-evidence-csv", csv, "--force"))
  expect_equal(code, 0L)
})

test_that("evidence CSV export is header-only without evidence", {
  for (name in c("example-report.json",
                 "example-authenticity-disabled-report.json")) {
    report <- system.file("extdata", name, package = "biotrace")
    csv <- file.path(withr::local_tempdir(), "evidence.csv")
    out <- capture.output(code <- .cli(
      "report", report, "--authenticity-evidence-csv", csv))
    expect_equal(code, 0L)
    lines <- readLines(csv)
    expect_equal(length(lines), 1L)
    expect_true(grepl("family", lines[[1L]], fixed = TRUE))
  }
})

test_that("a verdict alone does not change the CLI exit code", {
  enabled <- system.file(
    "extdata", "example-authenticity-synthetic-report.json",
    package = "biotrace")
  out <- capture.output(code <- .cli("report", enabled,
                                     "--authenticity"))
  expect_equal(code, 0L)
})

test_that("config validate accepts the example integrity config", {
  path <- system.file("extdata", "example-integrity.yml",
                      package = "biotrace")
  out <- capture.output(code <- .cli("config", "validate", path))
  expect_equal(code, 0L)
  expect_true(any(grepl("valid", out, fixed = TRUE)))

  bad <- file.path(withr::local_tempdir(), "bad.yml")
  writeLines(c("version: 1", "integrity:", "  mode: loud"), bad)
  out <- capture.output(code <- .cli("config", "validate", bad))
  expect_equal(code, 1L)
})
