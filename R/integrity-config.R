#' Data authenticity configuration helpers
#'
#' These helpers build the opt-in `integrity` section of a BioTrace
#' configuration file. The authenticity check itself runs in the
#' BioTrace GitHub Action (`uses: rotsl/biotrace@v1`). For the latest
#' features, use BioTrace 1.5.0 or a `v1` tag containing it. This
#' package does not examine datasets, figures or manuscripts locally,
#' and it does not read the files named in the section.
#'
#' `biotrace_integrity_config()` builds the whole section.
#' `biotrace_integrity_dataset()`, `biotrace_integrity_figure()`,
#' `biotrace_integrity_axis()` and
#' `biotrace_integrity_seed_replay()` build nested entries.
#' `add_biotrace_integrity()` adds a section to a configuration list.
#' `use_biotrace_integrity()` writes a section into a configuration
#' file, preserving the sections already there.
#'
#' A `NULL` argument omits the key from the YAML output. Paths are
#' stored with forward slashes, as the Action expects
#' repository-relative paths. Setting a seed such as 42 is normal
#' practice for simulation and reproducible analysis; a seed on its
#' own is not evidence of anything.
#'
#' @param enabled `[logical(1)]` Enable the check. In
#'   `biotrace_integrity_config()` the default is `TRUE`, because
#'   calling the constructor is the opt-in. In
#'   `biotrace_integrity_seed_replay()`, `NULL` omits the key and the
#'   upstream default applies.
#' @param mode `[character(1)]` Highest severity the check may raise:
#'   `"advisory"` (the default), `"warning"` or `"error"`. The Action
#'   `fail-on` input still decides whether a finding fails the run.
#' @param declared_origin `[character(1)]` Declared origin of the
#'   data: `"measured"`, `"simulated"`, `"synthetic"`, `"derived"`,
#'   `"mixed"` or `"unknown"`. It can be set for the whole section,
#'   per dataset and per figure; the specific value wins upstream.
#' @param datasets `[list]` Dataset entries from
#'   [biotrace_integrity_dataset()], or plain lists with the same
#'   fields.
#' @param figures `[list]` Figure entries from
#'   [biotrace_integrity_figure()], or plain lists with the same
#'   fields.
#' @param manuscripts `[character]` Manuscript paths, or a list of
#'   lists each holding `path` or `glob`. Only reported numbers and
#'   stated facts are read upstream.
#' @param code `[character]` Analysis code paths, or a list of lists
#'   each holding `path` or `glob`. Code is scanned as text upstream
#'   and never executed.
#' @param seed_replay Seed replay settings from
#'   [biotrace_integrity_seed_replay()], or a plain list.
#' @param limits `[list]` Size and time limits. Names are
#'   `maximum_file_bytes`, `maximum_rows`, `maximum_columns`,
#'   `maximum_figure_pixels`, `maximum_total_ms`,
#'   `maximum_dataset_ms` and `maximum_figure_ms`. Values are
#'   positive whole numbers.
#' @param report `[list]` Report options:
#'   `include_extracted_points` and `include_example_values`, each
#'   `TRUE` or `FALSE`. Both default to `FALSE` upstream.
#' @param forensics `[list]` Image forensics settings from
#'   [biotrace_integrity_forensics()], or a plain list with the same
#'   fields. Defaults to disabled.
#' @param id `[character(1)]` Stable dataset or figure identifier.
#' @param path `[character(1)]` Repository-relative path. For
#'   `use_biotrace_integrity()`, the configuration file to write.
#' @param glob `[character(1)]` Repository-relative glob pattern.
#'   Give `path` or `glob`, not both.
#' @param format `[character(1)]` Dataset format, or `"auto"` to
#'   detect it from the file. See the upstream authenticity guide
#'   for the supported formats.
#' @param sheet `[character(1)]` Spreadsheet sheet or table name.
#' @param id_column `[character(1)]` Column that identifies each row.
#' @param group_by `[character]` Columns that define groups.
#' @param profile `[character(1)]` Measurement profile: `"counts"`,
#'   `"qpcr"`, `"plate_assay"`, `"percentage"`, `"likert"`,
#'   `"survival"` or `"sequence"`.
#' @param columns `[list]` Columns to use, with `include` and
#'   `exclude` character vectors.
#' @param column_rules `[list]` Named list of per-column rules. Each
#'   rule is a list with any of `type`, `minimum`, `maximum`,
#'   `resolution`, `integer_step`, `scale_minimum`, `scale_maximum`
#'   and `unit`. Rule types are `"continuous"`, `"integer"`,
#'   `"count"`, `"percentage"`, `"proportion"`, `"likert"`,
#'   `"binary"`, `"categorical"`, `"date"` and `"identifier"`.
#' @param transformations `[character]` Declared transformations:
#'   `"rounded"`, `"averaged"`, `"normalised"`, `"log_transformed"`,
#'   `"imputed"`, `"censored"`, `"winsorised"`, `"percentage"`,
#'   `"compositional"` and `"calibrated"`.
#' @param expected_rows `[integer(1)]` Expected number of data rows.
#' @param type `[character(1)]` Figure type: `"auto"`, `"scatter"`,
#'   `"bar"`, `"line"`, `"box"`, `"histogram"`, `"heatmap"`,
#'   `"volcano"` or `"kaplan_meier"`.
#' @param panels `[character]` Panel labels in reading order.
#' @param compare_to `[list]` Dataset the figure should match, with
#'   `dataset` (a dataset `id`) and optional `x_column`, `y_column`
#'   and `group_column`.
#' @param x_axis,y_axis Axis settings from
#'   [biotrace_integrity_axis()], or plain lists.
#' @param scale `[character(1)]` Axis scale: `"linear"`, `"log10"`,
#'   `"log2"` or `"ln"`.
#' @param minimum,maximum `[numeric(1)]` Axis values at the low and
#'   high ends. `minimum` must be below `maximum`, and above zero
#'   for a log scale.
#' @param label `[character(1)]` Axis label text.
#' @param pixel_minimum,pixel_maximum `[numeric(1)]` Pixel
#'   coordinates of the axis ends, when the plot area is known.
#' @param declared_seeds `[integer]` Seeds declared by the authors.
#' @param common_seeds `[logical(1)]` Search common seed values.
#' @param search_from,search_to `[integer(1)]` First and last seed
#'   in the searched range.
#' @param maximum_hypotheses `[integer(1)]` Maximum hypotheses to
#'   test. Must be positive.
#' @param time_budget_ms `[integer(1)]` Seed search time budget in
#'   milliseconds. Must be positive.
#' @param generators `[character]` Generators to search, using the
#'   upstream names such as `"python_random"`, `"numpy_pcg64"` and
#'   `"r_mersenne_twister"`.
#' @param config `[list]` A BioTrace configuration list.
#' @param integrity An integrity section from
#'   [biotrace_integrity_config()], or a plain list with the same
#'   fields. Unknown fields in a plain list are preserved.
#' @param overwrite `[logical(1)]` Replace an existing `integrity`
#'   section. Defaults to `FALSE`.
#' @param x An integrity configuration object.
#' @param ... Unused.
#'
#' @return
#'   - The constructors return a list with an S3 class, ready to
#'     write as YAML. Printing shows the section as YAML.
#'   - `add_biotrace_integrity()` returns the updated configuration
#'     list.
#'   - `use_biotrace_integrity()` returns the absolute path to the
#'     written file, invisibly.
#'
#' @examples
#' integrity <- biotrace_integrity_config(
#'   enabled = TRUE,
#'   mode = "advisory",
#'   declared_origin = "measured",
#'   datasets = list(
#'     biotrace_integrity_dataset(
#'       id = "assay-results",
#'       path = "data/assay_results.csv",
#'       columns = list(include = "concentration")
#'     )
#'   )
#' )
#' print(integrity)
#'
#' config_file <- tempfile(fileext = ".yml")
#' use_biotrace_integrity(integrity, path = config_file)
#' validate_biotrace_config(config_file)
#'
#' @name biotrace_integrity_config
NULL

# Enum values from the upstream configuration schema. A test compares
# each of these with the shipped schema copy so the constructors and
# the schema cannot drift apart silently.
.integrity_enums <- list(
  mode = c("advisory", "warning", "error"),
  declared_origin = c("measured", "simulated", "synthetic", "derived",
                      "mixed", "unknown"),
  format = c("auto", "csv", "tsv", "semicolon", "pipe", "whitespace",
             "text_table", "json", "json_lines", "xlsx", "ods",
             "parquet", "npy", "npz", "xml", "yaml", "fasta", "fastq",
             "vcf", "bed", "gff3", "gtf", "xls", "arrow", "feather",
             "hdf5", "h5", "h5ad", "rds", "rdata", "sav", "dta",
             "xport", "xpt", "mat", "sqlite", "db", "docx"),
  profile = c("counts", "qpcr", "plate_assay", "percentage", "likert",
              "survival", "sequence"),
  column_type = c("continuous", "integer", "count", "percentage",
                  "proportion", "likert", "binary", "categorical",
                  "date", "identifier"),
  transformations = c("rounded", "averaged", "normalised",
                      "log_transformed", "imputed", "censored",
                      "winsorised", "percentage", "compositional",
                      "calibrated"),
  figure_type = c("auto", "scatter", "bar", "line", "box", "histogram",
                  "heatmap", "volcano", "kaplan_meier"),
  axis_scale = c("linear", "log10", "log2", "ln"),
  generators = c("python_random", "numpy_legacy_randomstate",
                 "numpy_pcg64", "numpy_pcg64dxsm",
                 "r_mersenne_twister", "mulberry32", "splitmix32",
                 "xoshiro128", "xoshiro256", "sfc32", "jsf32",
                 "lcg_glibc", "lcg_msvc", "java_random")
)

.integrity_arg_error <- function(arg, reason) {
  abort_msg(
    paste0("`", arg, "` ", reason),
    class = c("biotrace_integrity_arg", "biotrace_error")
  )
}

.check_enum <- function(value, arg, allowed) {
  if (is.null(value)) return(NULL)
  if (!is.character(value) || length(value) != 1L || is.na(value) ||
      !value %in% allowed) {
    .integrity_arg_error(
      arg,
      paste0("must be one of ", paste(allowed, collapse = ", "),
             "; got: ", paste(deparse(value), collapse = " "))
    )
  }
  value
}

.check_enum_vector <- function(value, arg, allowed) {
  if (is.null(value)) return(NULL)
  if (!is.character(value) || length(value) == 0L || anyNA(value) ||
      !all(value %in% allowed)) {
    .integrity_arg_error(
      arg,
      paste0("must contain only: ", paste(allowed, collapse = ", "),
             "; got: ", paste(deparse(value), collapse = " "))
    )
  }
  as.list(value)
}

.check_string <- function(value, arg) {
  if (is.null(value)) return(NULL)
  if (!is.character(value) || length(value) != 1L || is.na(value) ||
      !nzchar(value)) {
    .integrity_arg_error(arg, "must be a non-empty single string.")
  }
  value
}

# Paths are stored with forward slashes so a config written on
# Windows still names the repository path the Action expects.
.check_path_string <- function(value, arg) {
  value <- .check_string(value, arg)
  if (is.null(value)) return(NULL)
  gsub("\\\\", "/", value)
}

.check_string_vector <- function(value, arg, paths = FALSE) {
  if (is.null(value)) return(NULL)
  if (!is.character(value) || length(value) == 0L || anyNA(value) ||
      !all(nzchar(value))) {
    .integrity_arg_error(arg, "must be a non-empty character vector.")
  }
  if (paths) value <- gsub("\\\\", "/", value)
  as.list(value)
}

.check_logical <- function(value, arg) {
  if (is.null(value)) return(NULL)
  if (!is.logical(value) || length(value) != 1L || is.na(value)) {
    .integrity_arg_error(arg, "must be TRUE or FALSE.")
  }
  value
}

.check_whole <- function(value, arg, minimum = NULL, positive = FALSE) {
  if (is.null(value)) return(NULL)
  if (!is.numeric(value) || length(value) != 1L || is.na(value) ||
      !is.finite(value) || value != floor(value)) {
    .integrity_arg_error(arg, "must be a whole number.")
  }
  if (positive && value <= 0) {
    .integrity_arg_error(arg, "must be positive.")
  }
  if (!is.null(minimum) && value < minimum) {
    .integrity_arg_error(arg, paste0("must be at least ", minimum, "."))
  }
  if (abs(value) <= .Machine$integer.max) as.integer(value) else value
}

.check_number <- function(value, arg, minimum = NULL) {
  if (is.null(value)) return(NULL)
  if (!is.numeric(value) || length(value) != 1L || is.na(value) ||
      !is.finite(value)) {
    .integrity_arg_error(arg, "must be a single finite number.")
  }
  if (!is.null(minimum) && value < minimum) {
    .integrity_arg_error(arg, paste0("must be at least ", minimum, "."))
  }
  value
}

# Drop NULL entries so omitted keys stay out of the YAML output.
.drop_nulls <- function(x) {
  x[!vapply(x, is.null, logical(1))]
}

.integrity_component <- function(fields, class) {
  structure(.drop_nulls(fields),
            class = c(class, "biotrace_integrity_component", "list"))
}

#' @rdname biotrace_integrity_config
#' @export
biotrace_integrity_axis <- function(scale = NULL, minimum = NULL,
                                    maximum = NULL, label = NULL,
                                    pixel_minimum = NULL,
                                    pixel_maximum = NULL) {
  scale <- .check_enum(scale, "scale", .integrity_enums$axis_scale)
  minimum <- .check_number(minimum, "minimum")
  maximum <- .check_number(maximum, "maximum")
  if (!is.null(minimum) && !is.null(maximum) && minimum >= maximum) {
    .integrity_arg_error("minimum", "must be below `maximum`.")
  }
  if (!is.null(scale) && scale != "linear" &&
      !is.null(minimum) && minimum <= 0) {
    .integrity_arg_error(
      "minimum", "must be above zero for a log axis scale.")
  }
  .integrity_component(
    list(
      scale = scale,
      minimum = minimum,
      maximum = maximum,
      label = .check_string(label, "label"),
      pixel_minimum = .check_number(pixel_minimum, "pixel_minimum"),
      pixel_maximum = .check_number(pixel_maximum, "pixel_maximum")
    ),
    "biotrace_integrity_axis"
  )
}

.check_column_rules <- function(column_rules) {
  if (is.null(column_rules)) return(NULL)
  if (!is.list(column_rules) || length(column_rules) == 0L ||
      is.null(names(column_rules)) || !all(nzchar(names(column_rules)))) {
    .integrity_arg_error(
      "column_rules", "must be a named list of per-column rules.")
  }
  allowed <- c("type", "minimum", "maximum", "resolution",
               "integer_step", "scale_minimum", "scale_maximum", "unit")
  out <- list()
  for (nm in names(column_rules)) {
    rule <- column_rules[[nm]]
    if (!is.list(rule) || length(rule) == 0L) {
      .integrity_arg_error(
        "column_rules",
        paste0("rule for column \"", nm, "\" must be a non-empty list."))
    }
    unknown <- setdiff(names(rule), allowed)
    if (length(unknown) > 0L) {
      .integrity_arg_error(
        "column_rules",
        paste0("rule for column \"", nm, "\" has unknown field(s): ",
               paste(unknown, collapse = ", "), "."))
    }
    checked <- .drop_nulls(list(
      type = .check_enum(rule$type, "column_rules$type",
                         .integrity_enums$column_type),
      minimum = .check_number(rule$minimum, "column_rules$minimum"),
      maximum = .check_number(rule$maximum, "column_rules$maximum"),
      resolution = .check_number(rule$resolution,
                                 "column_rules$resolution", minimum = 0),
      integer_step = .check_number(rule$integer_step,
                                   "column_rules$integer_step",
                                   minimum = 0),
      scale_minimum = .check_number(rule$scale_minimum,
                                    "column_rules$scale_minimum"),
      scale_maximum = .check_number(rule$scale_maximum,
                                    "column_rules$scale_maximum"),
      unit = .check_string(rule$unit, "column_rules$unit")
    ))
    if (!is.null(checked$minimum) && !is.null(checked$maximum) &&
        checked$minimum > checked$maximum) {
      .integrity_arg_error(
        "column_rules",
        paste0("rule for column \"", nm,
               "\" has `minimum` above `maximum`."))
    }
    if (!is.null(checked$scale_minimum) &&
        !is.null(checked$scale_maximum) &&
        checked$scale_minimum > checked$scale_maximum) {
      .integrity_arg_error(
        "column_rules",
        paste0("rule for column \"", nm,
               "\" has `scale_minimum` above `scale_maximum`."))
    }
    out[[nm]] <- checked
  }
  out
}

.check_columns <- function(columns) {
  if (is.null(columns)) return(NULL)
  if (!is.list(columns) || length(columns) == 0L) {
    .integrity_arg_error(
      "columns", "must be a list with `include` and/or `exclude`.")
  }
  unknown <- setdiff(names(columns), c("include", "exclude"))
  if (length(unknown) > 0L) {
    .integrity_arg_error(
      "columns",
      paste0("has unknown field(s): ", paste(unknown, collapse = ", "),
             "."))
  }
  .drop_nulls(list(
    include = .check_string_vector(columns$include, "columns$include"),
    exclude = .check_string_vector(columns$exclude, "columns$exclude")
  ))
}

#' @rdname biotrace_integrity_config
#' @export
biotrace_integrity_dataset <- function(id = NULL, path = NULL,
                                       glob = NULL, format = NULL,
                                       sheet = NULL, id_column = NULL,
                                       group_by = NULL, profile = NULL,
                                       declared_origin = NULL,
                                       columns = NULL,
                                       column_rules = NULL,
                                       transformations = NULL,
                                       expected_rows = NULL) {
  if (!is.null(path) && !is.null(glob)) {
    .integrity_arg_error("path", "and `glob` cannot both be set.")
  }
  .integrity_component(
    list(
      id = .check_string(id, "id"),
      path = .check_path_string(path, "path"),
      glob = .check_path_string(glob, "glob"),
      format = .check_enum(format, "format", .integrity_enums$format),
      sheet = .check_string(sheet, "sheet"),
      id_column = .check_string(id_column, "id_column"),
      group_by = .check_string_vector(group_by, "group_by"),
      profile = .check_enum(profile, "profile",
                            .integrity_enums$profile),
      declared_origin = .check_enum(declared_origin, "declared_origin",
                                    .integrity_enums$declared_origin),
      columns = .check_columns(columns),
      column_rules = .check_column_rules(column_rules),
      transformations = .check_enum_vector(
        transformations, "transformations",
        .integrity_enums$transformations),
      expected_rows = .check_whole(expected_rows, "expected_rows",
                                   minimum = 0)
    ),
    "biotrace_integrity_dataset"
  )
}

.as_axis <- function(axis, arg) {
  if (is.null(axis)) return(NULL)
  if (inherits(axis, "biotrace_integrity_axis")) return(axis)
  if (is.list(axis)) {
    unknown <- setdiff(names(axis),
                       c("scale", "minimum", "maximum", "label",
                         "pixel_minimum", "pixel_maximum"))
    if (length(unknown) > 0L) {
      .integrity_arg_error(
        arg, paste0("has unknown field(s): ",
                    paste(unknown, collapse = ", "), "."))
    }
    return(do.call(biotrace_integrity_axis, axis))
  }
  .integrity_arg_error(
    arg, "must come from biotrace_integrity_axis() or be a list.")
}

.check_compare_to <- function(compare_to) {
  if (is.null(compare_to)) return(NULL)
  if (!is.list(compare_to) || length(compare_to) == 0L) {
    .integrity_arg_error("compare_to", "must be a non-empty list.")
  }
  unknown <- setdiff(names(compare_to),
                     c("dataset", "x_column", "y_column", "group_column"))
  if (length(unknown) > 0L) {
    .integrity_arg_error(
      "compare_to",
      paste0("has unknown field(s): ", paste(unknown, collapse = ", "),
             "."))
  }
  if (is.null(compare_to$dataset)) {
    .integrity_arg_error("compare_to$dataset", "is required.")
  }
  .drop_nulls(list(
    dataset = .check_string(compare_to$dataset, "compare_to$dataset"),
    x_column = .check_string(compare_to$x_column, "compare_to$x_column"),
    y_column = .check_string(compare_to$y_column, "compare_to$y_column"),
    group_column = .check_string(compare_to$group_column,
                                 "compare_to$group_column")
  ))
}

#' @rdname biotrace_integrity_config
#' @export
biotrace_integrity_figure <- function(id = NULL, path = NULL,
                                      glob = NULL, type = NULL,
                                      declared_origin = NULL,
                                      panels = NULL, compare_to = NULL,
                                      x_axis = NULL, y_axis = NULL) {
  if (!is.null(path) && !is.null(glob)) {
    .integrity_arg_error("path", "and `glob` cannot both be set.")
  }
  .integrity_component(
    list(
      id = .check_string(id, "id"),
      path = .check_path_string(path, "path"),
      glob = .check_path_string(glob, "glob"),
      type = .check_enum(type, "type", .integrity_enums$figure_type),
      declared_origin = .check_enum(declared_origin, "declared_origin",
                                    .integrity_enums$declared_origin),
      panels = .check_string_vector(panels, "panels"),
      compare_to = .check_compare_to(compare_to),
      x_axis = .as_axis(x_axis, "x_axis"),
      y_axis = .as_axis(y_axis, "y_axis")
    ),
    "biotrace_integrity_figure"
  )
}

#' @rdname biotrace_integrity_config
#' @export
biotrace_integrity_seed_replay <- function(enabled = NULL,
                                           declared_seeds = NULL,
                                           common_seeds = NULL,
                                           search_from = NULL,
                                           search_to = NULL,
                                           maximum_hypotheses = NULL,
                                           time_budget_ms = NULL,
                                           generators = NULL) {
  seeds <- NULL
  if (!is.null(declared_seeds)) {
    if (!is.numeric(declared_seeds) || length(declared_seeds) == 0L ||
        anyNA(declared_seeds) ||
        any(declared_seeds != floor(declared_seeds))) {
      .integrity_arg_error("declared_seeds",
                           "must be whole numbers.")
    }
    seeds <- as.list(as.integer(declared_seeds))
  }
  search_from <- .check_whole(search_from, "search_from")
  search_to <- .check_whole(search_to, "search_to")
  if (!is.null(search_from) && !is.null(search_to) &&
      search_from > search_to) {
    .integrity_arg_error("search_from", "must not exceed `search_to`.")
  }
  .integrity_component(
    list(
      enabled = .check_logical(enabled, "enabled"),
      declared_seeds = seeds,
      common_seeds = .check_logical(common_seeds, "common_seeds"),
      search_from = search_from,
      search_to = search_to,
      maximum_hypotheses = .check_whole(maximum_hypotheses,
                                        "maximum_hypotheses",
                                        positive = TRUE),
      time_budget_ms = .check_whole(time_budget_ms, "time_budget_ms",
                                    positive = TRUE),
      generators = .check_enum_vector(generators, "generators",
                                      .integrity_enums$generators)
    ),
    "biotrace_integrity_seed_replay"
  )
}

.as_seed_replay <- function(seed_replay) {
  if (is.null(seed_replay)) return(NULL)
  if (inherits(seed_replay, "biotrace_integrity_seed_replay")) {
    return(seed_replay)
  }
  if (is.list(seed_replay)) {
    allowed <- c("enabled", "declared_seeds", "common_seeds",
                 "search_from", "search_to", "maximum_hypotheses",
                 "time_budget_ms", "generators")
    unknown <- setdiff(names(seed_replay), allowed)
    if (length(unknown) > 0L) {
      .integrity_arg_error(
        "seed_replay",
        paste0("has unknown field(s): ",
               paste(unknown, collapse = ", "), "."))
    }
    # Plain lists read back from YAML hold arrays as lists; flatten
    # the vector fields before the strict constructor checks them.
    for (nm in c("declared_seeds", "generators")) {
      if (is.list(seed_replay[[nm]])) {
        seed_replay[[nm]] <- unlist(seed_replay[[nm]])
      }
    }
    return(do.call(biotrace_integrity_seed_replay, seed_replay))
  }
  .integrity_arg_error(
    "seed_replay",
    "must come from biotrace_integrity_seed_replay() or be a list.")
}

# Manuscript and code entries: a character vector of paths, or a list
# of lists each holding exactly one of `path` and `glob`.
.as_path_entries <- function(entries, arg) {
  if (is.null(entries)) return(NULL)
  if (is.character(entries)) {
    if (length(entries) == 0L || anyNA(entries) ||
        !all(nzchar(entries))) {
      .integrity_arg_error(arg, "must be non-empty paths.")
    }
    return(lapply(gsub("\\\\", "/", entries),
                  function(p) list(path = p)))
  }
  if (is.list(entries) && length(entries) > 0L) {
    return(lapply(entries, function(entry) {
      if (!is.list(entry) ||
          !identical(sort(names(entry)), "glob") &&
          !identical(sort(names(entry)), "path")) {
        .integrity_arg_error(
          arg, "entries must each hold exactly one of `path` and `glob`.")
      }
      nm <- names(entry)[[1L]]
      out <- list()
      out[[nm]] <- .check_path_string(entry[[nm]], paste0(arg, "$", nm))
      out
    }))
  }
  .integrity_arg_error(
    arg, "must be a character vector of paths or a list of entries.")
}

.check_limits <- function(limits) {
  if (is.null(limits)) return(NULL)
  allowed <- c("maximum_file_bytes", "maximum_rows", "maximum_columns",
               "maximum_figure_pixels", "maximum_total_ms",
               "maximum_dataset_ms", "maximum_figure_ms")
  if (!is.list(limits) || length(limits) == 0L) {
    .integrity_arg_error("limits", "must be a non-empty list.")
  }
  unknown <- setdiff(names(limits), allowed)
  if (length(unknown) > 0L) {
    .integrity_arg_error(
      "limits",
      paste0("has unknown field(s): ", paste(unknown, collapse = ", "),
             "."))
  }
  out <- list()
  for (nm in names(limits)) {
    out[[nm]] <- .check_whole(limits[[nm]], paste0("limits$", nm),
                              positive = TRUE)
  }
  out
}

.check_report_options <- function(report) {
  if (is.null(report)) return(NULL)
  allowed <- c("include_extracted_points", "include_example_values")
  if (!is.list(report) || length(report) == 0L) {
    .integrity_arg_error("report", "must be a non-empty list.")
  }
  unknown <- setdiff(names(report), allowed)
  if (length(unknown) > 0L) {
    .integrity_arg_error(
      "report",
      paste0("has unknown field(s): ", paste(unknown, collapse = ", "),
             "."))
  }
  out <- list()
  for (nm in names(report)) {
    out[[nm]] <- .check_logical(report[[nm]], paste0("report$", nm))
  }
  .drop_nulls(out)
}

# Plain-list dataset and figure entries go through the strict
# constructors. Arrays read back from YAML arrive as lists, so the
# vector fields are flattened first.
.flatten_list_fields <- function(entry, fields) {
  for (nm in fields) {
    if (is.list(entry[[nm]]) && !is.null(entry[[nm]])) {
      entry[[nm]] <- unlist(entry[[nm]])
    }
  }
  if (is.list(entry$columns)) {
    for (nm in c("include", "exclude")) {
      if (is.list(entry$columns[[nm]])) {
        entry$columns[[nm]] <- unlist(entry$columns[[nm]])
      }
    }
  }
  entry
}

.as_datasets <- function(datasets) {
  if (is.null(datasets)) return(NULL)
  if (inherits(datasets, "biotrace_integrity_dataset")) {
    datasets <- list(datasets)
  }
  if (!is.list(datasets) || length(datasets) == 0L) {
    .integrity_arg_error(
      "datasets",
      "must be a list of biotrace_integrity_dataset() entries.")
  }
  lapply(datasets, function(entry) {
    if (inherits(entry, "biotrace_integrity_dataset")) return(entry)
    if (is.list(entry)) {
      entry <- .flatten_list_fields(
        entry, c("group_by", "transformations"))
      return(do.call(biotrace_integrity_dataset, entry))
    }
    .integrity_arg_error(
      "datasets",
      "entries must come from biotrace_integrity_dataset() or be lists.")
  })
}

.as_figures <- function(figures) {
  if (is.null(figures)) return(NULL)
  if (inherits(figures, "biotrace_integrity_figure")) {
    figures <- list(figures)
  }
  if (!is.list(figures) || length(figures) == 0L) {
    .integrity_arg_error(
      "figures",
      "must be a list of biotrace_integrity_figure() entries.")
  }
  lapply(figures, function(entry) {
    if (inherits(entry, "biotrace_integrity_figure")) return(entry)
    if (is.list(entry)) {
      entry <- .flatten_list_fields(entry, "panels")
      return(do.call(biotrace_integrity_figure, entry))
    }
    .integrity_arg_error(
      "figures",
      "entries must come from biotrace_integrity_figure() or be lists.")
  })
}

.check_duplicate_ids <- function(entries, arg) {
  ids <- vapply(entries, function(e) e$id %||% NA_character_,
                character(1))
  ids <- ids[!is.na(ids)]
  if (anyDuplicated(ids)) {
    .integrity_arg_error(
      arg,
      paste0("has duplicate id(s): ",
             paste(unique(ids[duplicated(ids)]), collapse = ", "), "."))
  }
  ids
}

#' @rdname biotrace_integrity_config
#' @export
biotrace_integrity_config <- function(enabled = TRUE, mode = "advisory",
                                      declared_origin = NULL,
                                      datasets = NULL, figures = NULL,
                                      manuscripts = NULL, code = NULL,
                                      seed_replay = NULL, limits = NULL,
                                      report = NULL, forensics = NULL) {
  datasets <- .as_datasets(datasets)
  figures <- .as_figures(figures)
  dataset_ids <- character(0)
  if (!is.null(datasets)) {
    dataset_ids <- .check_duplicate_ids(datasets, "datasets")
  }
  if (!is.null(figures)) {
    .check_duplicate_ids(figures, "figures")
    if (!is.null(datasets)) {
      for (figure in figures) {
        ref <- figure$compare_to$dataset
        if (!is.null(ref) && !ref %in% dataset_ids) {
          .integrity_arg_error(
            "figures",
            paste0("compare_to references unknown dataset id \"", ref,
                   "\"."))
        }
      }
    }
  }
  structure(
    .drop_nulls(list(
      enabled = .check_logical(enabled, "enabled"),
      mode = .check_enum(mode, "mode", .integrity_enums$mode),
      declared_origin = .check_enum(declared_origin, "declared_origin",
                                    .integrity_enums$declared_origin),
      datasets = datasets,
      figures = figures,
      manuscripts = .as_path_entries(manuscripts, "manuscripts"),
      code = .as_path_entries(code, "code"),
      seed_replay = .as_seed_replay(seed_replay),
      limits = .check_limits(limits),
      report = .check_report_options(report),
      forensics = if (is.null(forensics)) NULL else unclass(forensics)
    )),
    class = c("biotrace_integrity_config", "list")
  )
}

# Strip S3 classes (and NULLs inside the integrity section) so the
# YAML writer and the schema validator see plain lists. Unknown
# fields elsewhere in a configuration are left as they are.
.prepare_config_for_yaml <- function(config) {
  strip <- function(x) {
    if (is.list(x)) {
      x <- unclass(x)
      x[] <- lapply(x, strip)
    }
    x
  }
  config <- strip(config)
  if (is.list(config$integrity)) {
    drop_deep <- function(x) {
      if (is.list(x)) {
        x <- .drop_nulls(x)
        x[] <- lapply(x, drop_deep)
      }
      x
    }
    config$integrity <- drop_deep(config$integrity)
  }
  config
}

# YAML text for a configuration list. Booleans are written as true
# and false, which is the form the upstream parser reads; the yaml
# package writes yes and no by default.
.config_yaml_text <- function(config) {
  yaml::as.yaml(
    .prepare_config_for_yaml(config),
    indent.mapping.sequence = TRUE,
    handlers = list(
      logical = function(x) {
        result <- ifelse(x, "true", "false")
        class(result) <- "verbatim"
        result
      }
    )
  )
}

#' @rdname biotrace_integrity_config
#' @export
print.biotrace_integrity_config <- function(x, ...) {
  cat(.config_yaml_text(list(integrity = x)), sep = "")
  invisible(x)
}

.print_integrity_component <- function(x) {
  cat(yaml::as.yaml(
    .prepare_config_for_yaml(list(component = x))$component,
    indent.mapping.sequence = TRUE,
    handlers = list(
      logical = function(v) {
        result <- ifelse(v, "true", "false")
        class(result) <- "verbatim"
        result
      }
    )
  ), sep = "")
  invisible(x)
}

#' @rdname biotrace_integrity_config
#' @export
print.biotrace_integrity_dataset <- function(x, ...) {
  .print_integrity_component(x)
}

#' @rdname biotrace_integrity_config
#' @export
print.biotrace_integrity_figure <- function(x, ...) {
  .print_integrity_component(x)
}

#' @rdname biotrace_integrity_config
#' @export
print.biotrace_integrity_axis <- function(x, ...) {
  .print_integrity_component(x)
}

#' @rdname biotrace_integrity_config
#' @export
print.biotrace_integrity_seed_replay <- function(x, ...) {
  .print_integrity_component(x)
}

# Accept an integrity object or a plain list. A plain list is kept
# as supplied, unknown fields included, because it may come from a
# newer upstream version than the shipped schema copy.
.as_integrity_section <- function(integrity) {
  if (isTRUE(integrity) || identical(integrity, FALSE)) {
    .integrity_arg_error(
      "integrity",
      paste0("must be built with biotrace_integrity_config(), naming ",
             "the datasets or figures to examine; TRUE and FALSE are ",
             "not placeholders."))
  }
  if (inherits(integrity, "biotrace_integrity_config")) {
    return(integrity)
  }
  if (is.list(integrity) && length(integrity) > 0L &&
      !is.null(names(integrity)) && all(nzchar(names(integrity)))) {
    return(integrity)
  }
  .integrity_arg_error(
    "integrity",
    "must come from biotrace_integrity_config() or be a named list.")
}

#' @rdname biotrace_integrity_config
#' @export
add_biotrace_integrity <- function(config, integrity,
                                   overwrite = FALSE) {
  if (!is.list(config)) {
    .integrity_arg_error("config", "must be a configuration list.")
  }
  overwrite <- .check_logical(overwrite, "overwrite") %||% FALSE
  integrity <- .as_integrity_section(integrity)
  if (!is.null(config$integrity) && !overwrite) {
    abort_msg(
      paste0("The configuration already has an `integrity` section. ",
             "Pass overwrite = TRUE to replace it."),
      class = c("biotrace_refuse_overwrite", "biotrace_error")
    )
  }
  config$integrity <- integrity
  config
}

#' @rdname biotrace_integrity_config
#' @export
use_biotrace_integrity <- function(integrity,
                                   path = ".github/biotrace.yml",
                                   overwrite = FALSE) {
  if (!is.character(path) || length(path) != 1L || !nzchar(path)) {
    abort_msg(
      "`path` must be a non-empty single string.",
      class = c("biotrace_path_arg", "biotrace_error")
    )
  }
  overwrite <- .check_logical(overwrite, "overwrite") %||% FALSE
  integrity <- .as_integrity_section(integrity)

  if (.exists_file(path)) {
    config <- read_biotrace_config(path)
    rlang::warn(
      paste0("Rewriting ", path, " with the integrity section. ",
             "YAML comments and formatting in the existing file are ",
             "not preserved."),
      class = c("biotrace_yaml_comments_lost", "biotrace_warning")
    )
  } else {
    config <- default_biotrace_config()
  }
  config <- add_biotrace_integrity(config, integrity,
                                   overwrite = overwrite)
  # write_biotrace_config() validates against the shipped schema
  # before writing, so an invalid section never reaches the file.
  write_biotrace_config(path, config = config, overwrite = TRUE)
}
