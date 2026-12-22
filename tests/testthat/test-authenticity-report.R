# Authenticity report states: absent (pre-1.2.0), disabled and
# enabled. Fixtures are synthetic example reports.

.enabled_report <- function() {
  read_biotrace_report(system.file(
    "extdata", "example-authenticity-synthetic-report.json",
    package = "biotrace"))
}

.disabled_report <- function() {
  read_biotrace_report(system.file(
    "extdata", "example-authenticity-disabled-report.json",
    package = "biotrace"))
}

.absent_report <- function() {
  read_biotrace_report(system.file(
    "extdata", "example-report.json", package = "biotrace"))
}

test_that("an absent authenticity object reads as before", {
  report <- .absent_report()
  expect_null(biotrace_authenticity(report))
  expect_identical(biotrace_authenticity_label(report), NA_character_)
  expect_equal(nrow(biotrace_authenticity_evidence(report)), 0L)
  expect_equal(nrow(biotrace_authenticity_datasets(report)), 0L)
  expect_equal(nrow(biotrace_authenticity_figures(report)), 0L)
  out <- capture.output(print(report))
  expect_false(any(grepl("Authenticity", out, fixed = TRUE)))
  s <- summary(report)
  expect_null(s$authenticity)
  expect_equal(s$score, 82L)
})

test_that("a disabled authenticity object normalises verdict and score", {
  report <- .disabled_report()
  auth <- biotrace_authenticity(report)
  expect_s3_class(auth, "biotrace_authenticity")
  expect_false(auth$enabled)
  expect_identical(auth$verdict, NA_character_)
  expect_identical(auth$evidence_score, NA_integer_)
  expect_identical(biotrace_authenticity_label(report), NA_character_)
  expect_equal(nrow(biotrace_authenticity_evidence(report)), 0L)
  # Print output stays as it was for a report without the section.
  out <- capture.output(print(report))
  expect_false(any(grepl("Authenticity", out, fixed = TRUE)))
  s <- summary(report)
  expect_false(s$authenticity$enabled)
  expect_identical(s$authenticity$verdict, NA_character_)
  expect_equal(s$score, 82L)
})

test_that("placeholder values in a disabled object are ignored", {
  report <- .example_report_list()
  report$authenticity <- list(
    schema_version = "1.0", enabled = FALSE, mode = "advisory",
    declared_origin = "unknown", verdict = "no_concern_detected",
    evidence_score = 0L, label = "authenticity:no-concern")
  path <- file.path(withr::local_tempdir(), "disabled.json")
  writeLines(jsonlite::toJSON(report, auto_unbox = TRUE), path)
  auth <- biotrace_authenticity(read_biotrace_report(path))
  expect_identical(auth$verdict, NA_character_)
  expect_identical(auth$evidence_score, NA_integer_)
  expect_identical(auth$label, NA_character_)
})

test_that("an enabled authenticity object parses in full", {
  report <- .enabled_report()
  auth <- biotrace_authenticity(report)
  expect_s3_class(auth, "biotrace_authenticity")
  expect_true(auth$enabled)
  expect_equal(auth$verdict, "manual_review_recommended")
  expect_equal(auth$evidence_score, 55L)
  expect_equal(auth$declared_origin, "measured")
  expect_equal(auth$mode, "advisory")
  expect_equal(auth$schema_version, "1.0")
  expect_equal(biotrace_authenticity_label(report),
               "authenticity:manual-review")
  # The reproducibility score is untouched and separate.
  expect_equal(summary(report)$score, 82L)
  expect_equal(summary(report)$authenticity$evidence_score, 55L)
})

test_that("evidence, dataset and figure frames have stable columns", {
  report <- .enabled_report()
  evidence <- biotrace_authenticity_evidence(report)
  expect_equal(names(evidence),
               names(biotrace_authenticity_evidence(.absent_report())))
  expect_equal(nrow(evidence), 3L)
  expect_true(all(evidence$family %in%
                    biotrace:::.authenticity_families))
  expect_true(length(unique(evidence$family)) >= 2L)
  expect_type(evidence$family, "character")
  expect_type(evidence$sample_size, "integer")
  expect_type(evidence$contribution, "double")
  expect_false("example_values" %in% names(evidence))
  expect_true(is.list(evidence$confounders_checked))

  datasets <- biotrace_authenticity_datasets(report)
  expect_equal(names(datasets),
               names(biotrace_authenticity_datasets(.disabled_report())))
  expect_equal(datasets$id, "assay-results")
  expect_equal(datasets$rows, 60L)
  expect_true(is.list(datasets$parse_warnings))

  figures <- biotrace_authenticity_figures(report)
  expect_equal(names(figures),
               names(biotrace_authenticity_figures(.absent_report())))
  expect_equal(figures$points_extracted, 48L)
  expect_true(is.list(figures$series))
})

test_that("each verdict maps to its upstream label", {
  expected <- c(
    insufficient_evidence = "authenticity:insufficient-evidence",
    no_concern_detected = "authenticity:no-concern",
    consistent_with_declared_origin = "authenticity:no-concern",
    synthetic_pattern_detected = "authenticity:synthetic-pattern",
    inconsistent_with_declared_origin = "authenticity:inconsistent",
    manual_review_recommended = "authenticity:manual-review"
  )
  for (verdict in names(expected)) {
    report <- .example_report_list()
    report$authenticity <- list(
      schema_version = "1.0", enabled = TRUE, mode = "advisory",
      declared_origin = "measured", verdict = verdict,
      evidence_score = 10L)
    path <- file.path(withr::local_tempdir(), "report.json")
    writeLines(jsonlite::toJSON(report, auto_unbox = TRUE), path)
    expect_equal(
      biotrace_authenticity_label(read_biotrace_report(path)),
      unname(expected[[verdict]]))
  }
})

test_that("print shows the verdict and score as an index, without raw values", {
  report <- .enabled_report()
  out <- paste(capture.output(print(report)), collapse = "\n")
  expect_true(grepl("Reproducibility score: 82/100", out, fixed = TRUE))
  expect_true(grepl("manual_review_recommended", out, fixed = TRUE))
  expect_true(grepl("evidence index, not a probability", out,
                    fixed = TRUE))
  expect_true(grepl("Seed replay", out, fixed = TRUE))
  expect_true(grepl("Confounders not checked", out, fixed = TRUE))
  # Example values from the fixture never print.
  expect_false(grepl("999.123", out, fixed = TRUE))

  auth_out <- paste(
    capture.output(print(biotrace_authenticity(report))),
    collapse = "\n")
  expect_true(grepl("normal practice", auth_out, fixed = TRUE))
  expect_false(grepl("999.123", auth_out, fixed = TRUE))
})

test_that("no_concern_detected print keeps the upstream caution", {
  report <- .example_report_list()
  report$authenticity <- list(
    schema_version = "1.0", enabled = TRUE, mode = "advisory",
    declared_origin = "measured", verdict = "no_concern_detected",
    evidence_score = 0L, datasets = list(), figures = list(),
    evidence = list(), findings = list())
  path <- file.path(withr::local_tempdir(), "report.json")
  writeLines(jsonlite::toJSON(report, auto_unbox = TRUE), path)
  out <- paste(capture.output(print(read_biotrace_report(path))),
               collapse = "\n")
  expect_true(grepl("does not mean the data are genuine", out,
                    fixed = TRUE))
})

test_that("a malformed authenticity object is a clear error", {
  report <- .example_report_list()
  report$authenticity <- list(enabled = TRUE, verdict = "guilty",
                              evidence_score = 10L)
  path <- file.path(withr::local_tempdir(), "bad.json")
  writeLines(jsonlite::toJSON(report, auto_unbox = TRUE), path)
  expect_error(read_biotrace_report(path),
               class = "biotrace_authenticity_malformed")

  report$authenticity <- list(enabled = "yes")
  writeLines(jsonlite::toJSON(report, auto_unbox = TRUE), path)
  expect_error(read_biotrace_report(path),
               class = "biotrace_authenticity_malformed")

  report$authenticity <- "not an object"
  writeLines(jsonlite::toJSON(report, auto_unbox = TRUE), path)
  expect_error(read_biotrace_report(path),
               class = "biotrace_authenticity_malformed")
})

test_that("unknown authenticity fields are kept in raw and ignored", {
  report <- .example_report_list()
  report$authenticity <- list(
    schema_version = "1.0", enabled = TRUE, mode = "advisory",
    declared_origin = "measured", verdict = "no_concern_detected",
    evidence_score = 0L, future_field = list(answer = 42L))
  path <- file.path(withr::local_tempdir(), "future.json")
  writeLines(jsonlite::toJSON(report, auto_unbox = TRUE), path)
  auth <- biotrace_authenticity(read_biotrace_report(path))
  expect_equal(auth$raw$future_field$answer, 42L)
  out <- capture.output(print(auth))
  expect_false(any(grepl("future_field", out, fixed = TRUE)))
})

test_that("the example authenticity reports validate against the schema", {
  for (name in c("example-authenticity-synthetic-report.json",
                 "example-authenticity-disabled-report.json",
                 "example-report.json")) {
    path <- system.file("extdata", name, package = "biotrace")
    expect_invisible(validate_biotrace_report(path))
  }
})

test_that("GitHub output parsing handles the disabled placeholder", {
  disabled <- biotrace_authenticity_outputs(list(
    "authenticity-verdict" = "disabled",
    "authenticity-score" = "0"))
  expect_equal(disabled$authenticity_verdict, "disabled")
  expect_identical(disabled$authenticity_score, NA_integer_)

  enabled <- biotrace_authenticity_outputs(list(
    "authenticity-verdict" = "no_concern_detected",
    "authenticity-score" = "0"))
  expect_equal(enabled$authenticity_verdict, "no_concern_detected")
  expect_identical(enabled$authenticity_score, 0L)

  scored <- biotrace_authenticity_outputs(c(
    authenticity_verdict = "manual_review_recommended",
    authenticity_score = "55"))
  expect_identical(scored$authenticity_score, 55L)

  missing <- biotrace_authenticity_outputs(list())
  expect_identical(missing$authenticity_verdict, NA_character_)
  expect_identical(missing$authenticity_score, NA_integer_)
})

test_that("metadata evidence with a null statistic validates and reads", {
  report <- .example_report_list()
  report$authenticity <- list(
    schema_version = "1.0", enabled = TRUE, mode = "advisory",
    declared_origin = "measured", verdict = "no_concern_detected",
    evidence_score = 0L, score_label = "evidence_index",
    calibrated_probability = NULL, stability = "stable",
    label = "authenticity:no-concern",
    datasets = list(list(
      id = "assay", path = "data/assay.csv", format = "csv",
      rows = 30L, columns = 1L, file_columns = 3L,
      selected_columns = 1L, values_used = 30L,
      declared_origin = "measured", parse_warnings = list(),
      sampled = FALSE)),
    figures = list(),
    seed_replay = list(
      enabled = TRUE, generators_tried = list("python_random"),
      seeds_tried = 1L, hypotheses_counted = 1L, best_match = NULL,
      truncated = FALSE, coverage_complete = TRUE,
      searched_space = "synthetic test"),
    evidence = list(list(
      code = "authenticity.metadata_figure_software",
      module = "metadata", family = "metadata",
      figure_id = "figure-1", test = "figure_software_string",
      sample_size = 1L, statistic = NULL, p_value = NULL,
      q_value = NULL, effect_size = NULL, direction = "neutral",
      contribution = 0,
      explanation = "Figure metadata names creation software.",
      confounders_checked = list("metadata is easy to change"))),
    evidence_total = 1L, evidence_truncated = FALSE,
    findings = list(), confounders_checked = list(),
    confounders_not_checked = list(),
    recommended_next_evidence = list(), limits_hit = list(),
    checks_skipped = list(), code_evidence = list(),
    manuscript_statistics = list(), note = "synthetic test")
  dir <- withr::local_tempdir()
  path <- file.path(dir, "metadata.json")
  writeLines(
    jsonlite::toJSON(report, auto_unbox = TRUE, null = "null"), path)
  expect_true(validate_biotrace_report(path))
  parsed <- read_biotrace_report(path)
  evidence <- biotrace_authenticity_evidence(parsed)
  expect_equal(nrow(evidence), 1L)
  expect_true(is.na(evidence$statistic))
  expect_true(is.list(evidence$details))
  datasets <- biotrace_authenticity_datasets(parsed)
  expect_equal(datasets$file_columns, 3L)
  expect_equal(datasets$selected_columns, 1L)
  csv <- file.path(dir, "evidence.csv")
  expect_equal(
    biotrace:::biotrace_cli(
      c("report", path, "--authenticity-evidence-csv", csv)),
    0L)
  expect_true(file.exists(csv))
  expect_equal(
    biotrace:::biotrace_cli(c("report", path, "--authenticity")), 0L)
})
