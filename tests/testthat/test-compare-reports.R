test_that("comparing a report with itself shows no changes", {
  path <- system.file(
    "extdata", "example-authenticity-synthetic-report.json",
    package = "biotrace")
  result <- biotrace_compare_reports(path, path)
  expect_equal(result$changed, character(0))
  expect_equal(result$evidence_added, character(0))
  expect_equal(result$evidence_removed, character(0))
  expect_equal(biotrace_version()$report_schema_version, "1.0")
  expect_equal(biotrace_version()$upstream_action_version, "1.4.0")
})

test_that("comparison distinguishes absent, disabled and enabled authenticity", {
  path <- function(name) system.file("extdata", name, package = "biotrace")
  old <- path("example-report.json")
  disabled <- path("example-authenticity-disabled-report.json")
  enabled <- path("example-authenticity-synthetic-report.json")
  absent_to_disabled <- biotrace_compare_reports(old, disabled)
  expect_true(is.na(absent_to_disabled$before$verdict))
  expect_equal(absent_to_disabled$after$verdict, "disabled")
  expect_true("verdict" %in% absent_to_disabled$changed)
  comparison <- biotrace_compare_reports(disabled, enabled)
  expect_equal(comparison$after$verdict, "manual_review_recommended")
  expect_true(all(c("verdict", "evidence_score") %in% comparison$changed))
  expect_gt(length(comparison$evidence_added), 0)
})
