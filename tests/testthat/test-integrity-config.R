# Integrity config constructors and writers. The authenticity check
# runs in the GitHub Action; these tests cover config shape only and
# never read a dataset or figure file.

.minimal_integrity <- function() {
  biotrace_integrity_config(
    enabled = TRUE,
    mode = "advisory",
    declared_origin = "measured",
    datasets = list(
      biotrace_integrity_dataset(
        id = "assay-results",
        path = "data/assay_results.csv",
        columns = list(include = "concentration")
      )
    )
  )
}

test_that("the minimal example builds and writes valid YAML", {
  integrity <- .minimal_integrity()
  expect_s3_class(integrity, "biotrace_integrity_config")
  path <- file.path(withr::local_tempdir(), ".github", "biotrace.yml")
  use_biotrace_integrity(integrity, path = path)
  expect_true(file.exists(path))
  expect_invisible(validate_biotrace_config(path))
  parsed <- read_biotrace_config(path)
  expect_equal(parsed$version, 1L)
  section <- parsed$integrity
  expect_true(section$enabled)
  expect_equal(section$mode, "advisory")
  expect_equal(section$declared_origin, "measured")
  dataset <- section$datasets[[1L]]
  expect_equal(dataset$id, "assay-results")
  expect_equal(dataset$path, "data/assay_results.csv")
  expect_equal(unlist(dataset$columns$include), "concentration")
  text <- paste(readLines(path), collapse = "\n")
  expect_true(grepl("enabled: true", text, fixed = TRUE))
  expect_false(grepl("enabled: yes", text, fixed = TRUE))
})

test_that("constructor defaults match the upstream defaults", {
  integrity <- biotrace_integrity_config()
  expect_true(integrity$enabled)
  expect_equal(integrity$mode, "advisory")
  expect_null(integrity$declared_origin)
  expect_null(integrity$datasets)
})

test_that("constructors reject values outside the schema enums", {
  expect_error(biotrace_integrity_config(mode = "loud"),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_config(declared_origin = "guessed"),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_dataset(format = "parquet2"),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_dataset(profile = "western"),
               class = "biotrace_integrity_arg")
  expect_error(
    biotrace_integrity_dataset(transformations = "smoothed"),
    class = "biotrace_integrity_arg")
  expect_error(
    biotrace_integrity_dataset(
      column_rules = list(x = list(type = "ordinal"))),
    class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_figure(type = "pie"),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_axis(scale = "log"),
               class = "biotrace_integrity_arg")
  expect_error(
    biotrace_integrity_seed_replay(generators = "julia"),
    class = "biotrace_integrity_arg")
})

test_that("constructors check types and whole numbers", {
  expect_error(biotrace_integrity_config(enabled = "yes"),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_dataset(path = ""),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_dataset(path = "a.csv", glob = "b*"),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_dataset(expected_rows = 2.5),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_dataset(expected_rows = -1),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_seed_replay(declared_seeds = 42.5),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_seed_replay(time_budget_ms = 0),
               class = "biotrace_integrity_arg")
  expect_error(
    biotrace_integrity_seed_replay(search_from = 10, search_to = 1),
    class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_config(limits = list(maximum_rows = 0)),
               class = "biotrace_integrity_arg")
  expect_error(biotrace_integrity_config(limits = list(rows = 10)),
               class = "biotrace_integrity_arg")
  expect_error(
    biotrace_integrity_config(report = list(include_points = TRUE)),
    class = "biotrace_integrity_arg")
})

test_that("axis checks cover order and log scales", {
  expect_error(biotrace_integrity_axis(minimum = 10, maximum = 1),
               class = "biotrace_integrity_arg")
  expect_error(
    biotrace_integrity_axis(scale = "log10", minimum = 0, maximum = 100),
    class = "biotrace_integrity_arg")
  axis <- biotrace_integrity_axis(scale = "log10", minimum = 0.1,
                                  maximum = 100, label = "Dose")
  expect_s3_class(axis, "biotrace_integrity_axis")
  expect_equal(axis$minimum, 0.1)
})

test_that("duplicate ids and unknown figure references are rejected", {
  dataset <- biotrace_integrity_dataset(id = "a", path = "data/a.csv")
  expect_error(
    biotrace_integrity_config(datasets = list(dataset, dataset)),
    class = "biotrace_integrity_arg")
  figure <- biotrace_integrity_figure(
    id = "fig", path = "figures/f.svg",
    compare_to = list(dataset = "missing", y_column = "value"))
  expect_error(
    biotrace_integrity_config(datasets = list(dataset),
                              figures = list(figure)),
    class = "biotrace_integrity_arg")
  ok <- biotrace_integrity_config(
    datasets = list(dataset),
    figures = list(biotrace_integrity_figure(
      id = "fig", path = "figures/f.svg",
      compare_to = list(dataset = "a", y_column = "value"))))
  expect_equal(ok$figures[[1L]]$compare_to$dataset, "a")
})

test_that("seeds stay integers and paths use forward slashes", {
  integrity <- biotrace_integrity_config(
    declared_origin = "simulated",
    datasets = list(biotrace_integrity_dataset(
      id = "sim", path = "data\\simulated_values.csv")),
    code = "analysis\\simulate.py",
    seed_replay = biotrace_integrity_seed_replay(declared_seeds = 42)
  )
  path <- file.path(withr::local_tempdir(), "biotrace.yml")
  use_biotrace_integrity(integrity, path = path)
  text <- paste(readLines(path), collapse = "\n")
  expect_true(grepl("- 42", text, fixed = TRUE))
  expect_false(grepl("42.0", text, fixed = TRUE))
  expect_true(grepl("data/simulated_values.csv", text, fixed = TRUE))
  expect_true(grepl("analysis/simulate.py", text, fixed = TRUE))
  expect_false(grepl("\\", text, fixed = TRUE))
  expect_invisible(validate_biotrace_config(path))
})

test_that("NULL fields are omitted from the YAML output", {
  integrity <- biotrace_integrity_config(
    datasets = list(biotrace_integrity_dataset(id = "a",
                                               path = "data/a.csv")))
  out <- capture.output(print(integrity))
  text <- paste(out, collapse = "\n")
  expect_true(grepl("integrity:", text, fixed = TRUE))
  expect_false(grepl("declared_origin", text, fixed = TRUE))
  expect_false(grepl("null", text, fixed = TRUE))
  expect_false(grepl("~", text, fixed = TRUE))
})

test_that("add_biotrace_integrity preserves fields and guards overwrite", {
  config <- list(version = 1L, future_section = list(answer = 42L))
  updated <- add_biotrace_integrity(config, .minimal_integrity())
  expect_equal(updated$future_section$answer, 42L)
  expect_error(add_biotrace_integrity(updated, .minimal_integrity()),
               class = "biotrace_refuse_overwrite")
  replaced <- add_biotrace_integrity(
    updated, biotrace_integrity_config(mode = "warning"),
    overwrite = TRUE)
  expect_equal(replaced$integrity$mode, "warning")
  expect_equal(replaced$future_section$answer, 42L)
})

test_that("plain lists keep unknown fields when merged", {
  section <- list(enabled = TRUE, mode = "advisory",
                  future_option = "kept")
  updated <- add_biotrace_integrity(list(version = 1L), section)
  expect_equal(updated$integrity$future_option, "kept")
})

test_that("use_biotrace_integrity rewrites an existing file with a warning", {
  dir <- withr::local_tempdir()
  path <- file.path(dir, "biotrace.yml")
  writeLines(c("# a comment", "version: 1", "labels:", "  create: true"),
             path)
  expect_warning(
    use_biotrace_integrity(.minimal_integrity(), path = path),
    class = "biotrace_yaml_comments_lost")
  parsed <- read_biotrace_config(path)
  expect_true(parsed$labels$create)
  expect_equal(parsed$integrity$mode, "advisory")
  expect_invisible(validate_biotrace_config(path))
  # A second write refuses without overwrite.
  expect_error(
    suppressWarnings(use_biotrace_integrity(.minimal_integrity(),
                                            path = path)),
    class = "biotrace_refuse_overwrite")
  expect_warning(
    use_biotrace_integrity(.minimal_integrity(), path = path,
                           overwrite = TRUE),
    class = "biotrace_yaml_comments_lost")
})

test_that("use_biotrace_integrity does not write an invalid section", {
  path <- file.path(withr::local_tempdir(), "biotrace.yml")
  bad <- list(enabled = TRUE, mode = "loud")
  expect_error(use_biotrace_integrity(bad, path = path),
               class = "biotrace_invalid_config")
  expect_false(file.exists(path))
})

test_that("TRUE is not accepted as a placeholder section", {
  expect_error(add_biotrace_integrity(list(version = 1L), TRUE),
               class = "biotrace_integrity_arg")
  path <- file.path(withr::local_tempdir(), "biotrace.yml")
  expect_error(use_biotrace_integrity(TRUE, path = path),
               "biotrace_integrity_config", fixed = TRUE)
  expect_false(file.exists(path))
})

test_that("the shipped example integrity configs validate", {
  for (name in c("example-integrity.yml",
                 "example-integrity-simulation.yml")) {
    path <- system.file("extdata", name, package = "biotrace")
    expect_true(nzchar(path))
    expect_invisible(validate_biotrace_config(path))
  }
})

test_that("validate_biotrace_config rejects a schema-breaking section", {
  path <- file.path(withr::local_tempdir(), "bad.yml")
  writeLines(c("version: 1", "integrity:", "  enabled: true",
               "  mode: loud"), path)
  errs <- validate_biotrace_config(path, return_errors = TRUE)
  expect_gt(length(errs), 0L)
  paths <- vapply(errs, function(e) e$path, character(1))
  expect_true(any(grepl("integrity.mode", paths, fixed = TRUE)))
  expect_error(validate_biotrace_config(path),
               class = "biotrace_invalid_config")
})

test_that("upstream example configs round trip through the constructors", {
  # The three upstream example configurations, encoded as constructor
  # calls. The shipped tests do not read an upstream checkout.
  measured <- biotrace_integrity_config(
    enabled = TRUE, mode = "advisory", declared_origin = "measured",
    datasets = list(biotrace_integrity_dataset(
      id = "elisa-results", path = "data/elisa_results.csv",
      format = "auto", id_column = "sample_id",
      group_by = "condition",
      columns = list(include = c("concentration", "absorbance")),
      column_rules = list(
        absorbance = list(type = "continuous", minimum = 0,
                          resolution = 0.001),
        concentration = list(type = "continuous", minimum = 0)),
      expected_rows = 48)),
    figures = list(biotrace_integrity_figure(
      id = "figure-2", path = "figures/figure_2.svg", type = "scatter",
      declared_origin = "measured",
      compare_to = list(dataset = "elisa-results",
                        x_column = "concentration",
                        y_column = "absorbance",
                        group_column = "condition"),
      x_axis = biotrace_integrity_axis(scale = "linear", minimum = 0,
                                       maximum = 100,
                                       label = "Concentration"),
      y_axis = biotrace_integrity_axis(scale = "linear", minimum = 0,
                                       maximum = 2,
                                       label = "Absorbance"))))
  simulation <- biotrace_integrity_config(
    enabled = TRUE, mode = "advisory", declared_origin = "simulated",
    datasets = list(biotrace_integrity_dataset(
      id = "simulated-values", path = "data/simulated_values.csv",
      format = "auto", columns = list(include = "value"),
      column_rules = list(value = list(type = "continuous")))),
    code = list(list(glob = "analysis/**/*.py")),
    seed_replay = biotrace_integrity_seed_replay(
      enabled = TRUE, declared_seeds = 42, common_seeds = TRUE,
      search_from = 0, search_to = 999))
  figure_only <- biotrace_integrity_config(
    enabled = TRUE, mode = "advisory", declared_origin = "measured",
    figures = list(biotrace_integrity_figure(
      id = "scatter", path = "figures/scatter.svg", type = "scatter",
      x_axis = biotrace_integrity_axis(scale = "linear", minimum = 0,
                                       maximum = 10, label = "Dose"),
      y_axis = biotrace_integrity_axis(scale = "linear", minimum = 0,
                                       maximum = 5, label = "Response"))))

  for (integrity in list(measured, simulation, figure_only)) {
    path <- file.path(withr::local_tempdir(), "biotrace.yml")
    use_biotrace_integrity(integrity, path = path)
    expect_invisible(validate_biotrace_config(path))
    parsed <- read_biotrace_config(path)
    # Semantic equality with the constructor output, ignoring key
    # order and comments. YAML arrays read back as lists.
    written <- biotrace:::.prepare_config_for_yaml(
      list(version = 1L, integrity = integrity))
    expect_equal(
      biotrace:::.prepare_config_for_yaml(parsed)$integrity$enabled,
      written$integrity$enabled)
    expect_equal(parsed$integrity$mode, "advisory")
    expect_equal(parsed$integrity$declared_origin,
                 written$integrity$declared_origin)
  }
  # Spot-check the nested fields that carry the example meaning.
  path <- file.path(withr::local_tempdir(), "biotrace.yml")
  use_biotrace_integrity(simulation, path = path)
  parsed <- read_biotrace_config(path)
  expect_equal(unlist(parsed$integrity$seed_replay$declared_seeds), 42L)
  expect_equal(parsed$integrity$code[[1L]]$glob, "analysis/**/*.py")
})

test_that("shipped schema enums match the constructor enums", {
  schema <- jsonlite::read_json(biotrace:::schema_path("config"))
  integrity <- schema$properties$integrity
  expect_false(is.null(integrity))
  props <- integrity$properties
  enum_of <- function(node) unlist(node$enum)
  expect_equal(enum_of(props$mode), c("advisory", "warning", "error"))
  expect_equal(enum_of(props$mode), biotrace:::.integrity_enums$mode)
  expect_equal(enum_of(props$declared_origin),
               biotrace:::.integrity_enums$declared_origin)
  dataset <- props$datasets$items$properties
  expect_equal(enum_of(dataset$format),
               biotrace:::.integrity_enums$format)
  expect_equal(enum_of(dataset$profile),
               biotrace:::.integrity_enums$profile)
  expect_equal(enum_of(dataset$declared_origin),
               biotrace:::.integrity_enums$declared_origin)
  expect_equal(
    enum_of(dataset$column_rules$additionalProperties$properties$type),
    biotrace:::.integrity_enums$column_type)
  expect_equal(enum_of(dataset$transformations$items),
               biotrace:::.integrity_enums$transformations)
  figure <- props$figures$items$properties
  expect_equal(enum_of(figure$type),
               biotrace:::.integrity_enums$figure_type)
  expect_equal(enum_of(figure$x_axis$properties$scale),
               biotrace:::.integrity_enums$axis_scale)
  expect_equal(enum_of(figure$y_axis$properties$scale),
               biotrace:::.integrity_enums$axis_scale)
  expect_equal(enum_of(props$seed_replay$properties$generators$items),
               biotrace:::.integrity_enums$generators)
})

test_that("use_biotrace scaffolds as before and accepts an integrity section", {
  dir <- withr::local_tempdir()
  result <- use_biotrace(project = dir)
  config_text <- paste(readLines(result$config), collapse = "\n")
  expect_equal(trimws(config_text), "version: 1")
  workflow_text <- readLines(result$workflow)
  expect_identical(workflow_text, biotrace_workflow_text())

  dir2 <- withr::local_tempdir()
  result2 <- use_biotrace(project = dir2, integrity = .minimal_integrity())
  parsed <- read_biotrace_config(result2$config)
  expect_equal(parsed$integrity$datasets[[1L]]$id, "assay-results")
  expect_invisible(validate_biotrace_config(result2$config))
  expect_identical(readLines(result2$workflow), workflow_text)

  dir3 <- withr::local_tempdir()
  expect_error(use_biotrace(project = dir3, integrity = TRUE),
               "biotrace_integrity_config", fixed = TRUE)
  expect_false(file.exists(file.path(dir3, ".github", "biotrace.yml")))
})
