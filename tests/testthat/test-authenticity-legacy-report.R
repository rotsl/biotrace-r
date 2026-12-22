# Backward compatibility: a report from before searched_space,
# coverage_complete and stop_reason existed, using the older
# space_searched name and a null metadata statistic.
# The fixture is synthetic.

test_that("a legacy authenticity report reads through accessors and CSV", {
  path <- system.file(
    "extdata", "example-authenticity-legacy-report.json",
    package = "biotrace")
  expect_true(nzchar(path))
  expect_true(validate_biotrace_report(path))
  report <- read_biotrace_report(path)
  auth <- biotrace_authenticity(report)
  expect_true(auth$enabled)
  # The older property name is normalised to the emitted name.
  expect_equal(auth$seed_replay$searched_space,
               "legacy searched space text")
  expect_null(auth$seed_replay$coverage_complete)
  expect_null(auth$seed_replay$stop_reason)
  evidence <- biotrace_authenticity_evidence(report)
  expect_equal(nrow(evidence), 1L)
  expect_true(is.na(evidence$statistic))
  expect_equal(biotrace_authenticity_label(report),
               "authenticity:manual-review")
  out <- capture.output(print(auth))
  expect_true(any(grepl("Seed replay", out, fixed = TRUE)))
  dir <- withr::local_tempdir()
  csv <- file.path(dir, "evidence.csv")
  expect_equal(
    biotrace:::biotrace_cli(
      c("report", path, "--authenticity-evidence-csv", csv)),
    0L)
  expect_true(file.exists(csv))
  expect_equal(
    biotrace:::biotrace_cli(c("report", path, "--authenticity")), 0L)
})
