#' Data authenticity report accessors
#'
#' BioTrace 1.2.0 added an opt-in data authenticity check to the
#' GitHub Action. The JSON report gains an `authenticity` object.
#' These functions read that object from a report parsed by
#' [read_biotrace_report()]. They do not examine data locally.
#'
#' Three report states occur:
#'
#' - Absent: a report from before BioTrace 1.2.0 has no
#'   `authenticity` object. `biotrace_authenticity()` returns
#'   `NULL`, the data frame accessors return zero rows, and
#'   `biotrace_authenticity_label()` returns `NA_character_`.
#' - Disabled: the object is present with `enabled: false`.
#'   `biotrace_authenticity()` returns an object with `enabled`
#'   `FALSE`, verdict `NA` and evidence score `NA`, whatever
#'   placeholder values the JSON carries. No authenticity label is
#'   applied upstream when the check is disabled.
#' - Enabled: the object is present with `enabled: true` and the
#'   full result is parsed.
#'
#' The evidence score runs from 0 to 100. It is an evidence index,
#' not a probability, and it is separate from the reproducibility
#' score. A verdict of `no_concern_detected` means the checks that
#' could run found nothing; it does not mean the data are genuine.
#' A seed match shows generation under a stated hypothesis, not
#' intent, and setting a seed such as 42 is normal practice.
#' Optional AI observations in a report are advisory and separate;
#' they are not authenticity evidence and do not change the verdict.
#'
#' Unknown fields from a newer upstream version are kept in the
#' `raw` element and ignored by print and summary methods.
#'
#' @param report A `biotrace_report` object from
#'   [read_biotrace_report()], or a `biotrace_authenticity` object.
#' @param outputs `[list]` GitHub Action outputs, as a named list or
#'   named character vector. Names may use the Action spelling
#'   (`authenticity-verdict`, `authenticity-score`) or the R
#'   spelling (`authenticity_verdict`, `authenticity_score`).
#' @param x A `biotrace_authenticity` object.
#' @param object A `biotrace_authenticity` object.
#' @param ... Unused.
#'
#' @return
#'   - `biotrace_authenticity()`: a `biotrace_authenticity` object,
#'     or `NULL` for a report with no authenticity object. Fields
#'     keep their upstream snake_case names: `schema_version`,
#'     `enabled`, `mode`, `declared_origin`, `verdict`,
#'     `evidence_score`, `score_label`, `calibrated_probability`,
#'     `stability`, `label`, `datasets`, `figures`, `seed_replay`,
#'     `evidence`, `evidence_total`, `evidence_truncated`,
#'     `findings`, `code_evidence`, `manuscript_statistics`,
#'     `confounders_checked`, `confounders_not_checked`,
#'     `recommended_next_evidence`, `limits_hit`, `checks_skipped`,
#'     `extracted_points_path`, `note` and `raw`.
#'   - `biotrace_authenticity_evidence()`: a data frame with one row
#'     per evidence record and columns `code`, `module`, `family`,
#'     `dataset_id`, `figure_id`, `column`, `series`, `test`,
#'     `sample_size`, `statistic`, `p_value`, `q_value`,
#'     `effect_size`, `direction`, `contribution`, `explanation`,
#'     `confounders_checked` (a list column), `explained_by` and
#'     `details` (a list column). Seed replay details give the
#'     generator, seed, offset, subsequence, fitted `mu` and
#'     `sigma`, rounding unit, residuals and exact-match status.
#'     `statistic` is `NA` when the evidence has no statistic, as
#'     with metadata evidence. Example values are not included; they
#'     stay in `raw`.
#'   - `biotrace_authenticity_datasets()`: a data frame with columns
#'     `id`, `path`, `format`, `sheet`, `rows`, `columns`,
#'     `file_columns`, `selected_columns`, `values_used`,
#'     `declared_origin`, `sampled` and `parse_warnings` (a list
#'     column). `columns` and `selected_columns` count the columns
#'     selected for checking; `file_columns` counts the columns in
#'     the file. Both are `NA` in reports from before they were
#'     added.
#'   - `biotrace_authenticity_figures()`: a data frame with columns
#'     `id`, `path`, `format`, `type`, `panels`, `series` (a list
#'     column), `points_extracted`,
#'     `median_extraction_uncertainty`, `calibration_source`,
#'     `absolute_values`, `declared_origin` and `parse_warnings`.
#'     `median_extraction_uncertainty` is in axis units when
#'     `absolute_values` is true, and in normalised 0 to 1
#'     axis fractions when it is false. It is a nominal
#'     pixel-conversion interval, not a measured error
#'     (a list column). Extracted points are not included.
#'   - `biotrace_authenticity_label()`: the upstream label for the
#'     verdict, one of `authenticity:no-concern`,
#'     `authenticity:manual-review`,
#'     `authenticity:synthetic-pattern`, `authenticity:inconsistent`
#'     and `authenticity:insufficient-evidence`, or `NA_character_`
#'     for absent and disabled reports.
#'   - `biotrace_authenticity_outputs()`: a list with
#'     `authenticity_verdict` (character, including `"disabled"`)
#'     and `authenticity_score` (integer, or `NA_integer_` when the
#'     check was disabled or the output is missing). The Action
#'     emits score `0` when the check is off; that placeholder
#'     becomes `NA_integer_` here.
#'
#' @examples
#' report <- read_biotrace_report(system.file(
#'   "extdata", "example-authenticity-synthetic-report.json",
#'   package = "biotrace"
#' ))
#' authenticity <- biotrace_authenticity(report)
#' print(authenticity)
#' biotrace_authenticity_evidence(report)
#' biotrace_authenticity_label(report)
#'
#' # A report from before BioTrace 1.2.0 has no authenticity object.
#' old <- read_biotrace_report(system.file(
#'   "extdata", "example-report.json", package = "biotrace"
#' ))
#' biotrace_authenticity(old)
#'
#' biotrace_authenticity_outputs(list(
#'   "authenticity-verdict" = "disabled",
#'   "authenticity-score" = "0"
#' ))
#'
#' @name biotrace_authenticity
NULL

.authenticity_verdicts <- c(
  "insufficient_evidence", "no_concern_detected",
  "consistent_with_declared_origin", "synthetic_pattern_detected",
  "inconsistent_with_declared_origin", "manual_review_recommended"
)

.authenticity_families <- c(
  "seed_replay", "arithmetic_feasibility", "duplication",
  "distribution", "digits_rounding", "biological_plausibility",
  "figure_consistency", "metadata", "code_declaration",
  "image_forensics", "ai_generation"
)

.authenticity_directions <- c(
  "supports_generated", "supports_declared", "inconsistent", "neutral"
)

.authenticity_labels <- c(
  insufficient_evidence = "authenticity:insufficient-evidence",
  no_concern_detected = "authenticity:no-concern",
  consistent_with_declared_origin = "authenticity:no-concern",
  synthetic_pattern_detected = "authenticity:synthetic-pattern",
  inconsistent_with_declared_origin = "authenticity:inconsistent",
  manual_review_recommended = "authenticity:manual-review"
)

.malformed_authenticity <- function(reason) {
  abort_msg(
    paste0("Malformed authenticity object in BioTrace report: ",
           reason),
    class = c("biotrace_authenticity_malformed", "biotrace_error")
  )
}

# Scalar field readers. Each returns a typed NA when the field is
# absent or null, and aborts when a present field has the wrong type.
.auth_string <- function(raw, name, allowed = NULL, required = FALSE) {
  value <- raw[[name]]
  if (is.null(value)) {
    if (required) {
      .malformed_authenticity(paste0("missing `", name, "`."))
    }
    return(NA_character_)
  }
  if (!is.character(value) || length(value) != 1L || is.na(value)) {
    .malformed_authenticity(paste0("`", name, "` must be a string."))
  }
  if (!is.null(allowed) && !value %in% allowed) {
    .malformed_authenticity(
      paste0("`", name, "` must be one of ",
             paste(allowed, collapse = ", "), "; got \"", value, "\"."))
  }
  value
}

.auth_number <- function(raw, name, required = FALSE) {
  value <- raw[[name]]
  if (is.null(value)) {
    if (required) {
      .malformed_authenticity(paste0("missing `", name, "`."))
    }
    return(NA_real_)
  }
  if (!is.numeric(value) || length(value) != 1L) {
    .malformed_authenticity(paste0("`", name, "` must be a number."))
  }
  as.numeric(value)
}

.auth_integer <- function(raw, name, required = FALSE) {
  value <- .auth_number(raw, name, required = required)
  if (is.na(value)) return(NA_integer_)
  if (value != floor(value)) {
    .malformed_authenticity(
      paste0("`", name, "` must be a whole number."))
  }
  if (abs(value) <= .Machine$integer.max) {
    as.integer(value)
  } else {
    value
  }
}

.auth_logical <- function(raw, name, required = FALSE) {
  value <- raw[[name]]
  if (is.null(value)) {
    if (required) {
      .malformed_authenticity(paste0("missing `", name, "`."))
    }
    return(NA)
  }
  if (!is.logical(value) || length(value) != 1L || is.na(value)) {
    .malformed_authenticity(paste0("`", name, "` must be true or false."))
  }
  value
}

.auth_string_vector <- function(raw, name) {
  value <- raw[[name]]
  if (is.null(value)) return(character(0))
  if (is.character(value)) return(value)
  if (is.list(value) &&
      all(vapply(value, function(v) {
        is.character(v) && length(v) == 1L
      }, logical(1)))) {
    return(as.character(unlist(value)))
  }
  .malformed_authenticity(
    paste0("`", name, "` must be an array of strings."))
}

.auth_records <- function(raw, name) {
  value <- raw[[name]]
  if (is.null(value)) return(list())
  if (!is.list(value) ||
      !all(vapply(value, is.list, logical(1)))) {
    .malformed_authenticity(
      paste0("`", name, "` must be an array of objects."))
  }
  value
}

# Parse the raw authenticity object. Returns a biotrace_authenticity
# object. The disabled state normalises verdict and score to NA and
# empties the record lists; the raw object is kept either way.
.parse_authenticity <- function(raw) {
  if (!is.list(raw) || is.data.frame(raw) ||
      (length(raw) > 0L &&
       (is.null(names(raw)) || !all(nzchar(names(raw)))))) {
    .malformed_authenticity("the object must be a JSON object.")
  }
  enabled <- .auth_logical(raw, "enabled", required = TRUE)

  if (!enabled) {
    return(structure(
      list(
        schema_version = .auth_string(raw, "schema_version"),
        enabled = FALSE,
        mode = .auth_string(raw, "mode",
                            allowed = .integrity_enums$mode),
        declared_origin = .auth_string(
          raw, "declared_origin",
          allowed = .integrity_enums$declared_origin),
        verdict = NA_character_,
        evidence_score = NA_integer_,
        score_label = .auth_string(raw, "score_label"),
        calibrated_probability = NA_real_,
        stability = .auth_string(
          raw, "stability",
          allowed = c("stable", "unstable", "not_applicable")),
        label = NA_character_,
        datasets = list(),
        figures = list(),
        seed_replay = list(),
        evidence = list(),
        evidence_total = 0L,
        evidence_truncated = FALSE,
        findings = list(),
        code_evidence = list(),
        manuscript_statistics = list(),
        confounders_checked = character(0),
        confounders_not_checked = character(0),
        recommended_next_evidence = character(0),
        limits_hit = character(0),
        checks_skipped = .auth_records(raw, "checks_skipped"),
        extracted_points_path = NA_character_,
        note = .auth_string(raw, "note"),
        raw = raw
      ),
      class = "biotrace_authenticity"
    ))
  }

  verdict <- .auth_string(raw, "verdict",
                          allowed = .authenticity_verdicts,
                          required = TRUE)
  score <- .auth_integer(raw, "evidence_score", required = TRUE)
  if (is.na(score) || score < 0 || score > 100) {
    .malformed_authenticity(
      "`evidence_score` must be a whole number from 0 to 100.")
  }
  evidence <- .auth_records(raw, "evidence")
  for (record in evidence) {
    .auth_string(record, "family", allowed = .authenticity_families)
    .auth_string(record, "direction",
                 allowed = .authenticity_directions)
  }

  seed_replay <- raw[["seed_replay"]]
  if (is.null(seed_replay)) seed_replay <- list()
  if (!is.list(seed_replay)) {
    .malformed_authenticity("`seed_replay` must be an object.")
  }
  # The report schema names this field `space_searched`; the engine
  # emits `searched_space`. Accept both and use the emitted name.
  if (is.null(seed_replay$searched_space) &&
      !is.null(seed_replay$space_searched)) {
    seed_replay$searched_space <- seed_replay$space_searched
  }

  structure(
    list(
      schema_version = .auth_string(raw, "schema_version"),
      enabled = TRUE,
      mode = .auth_string(raw, "mode",
                          allowed = .integrity_enums$mode),
      declared_origin = .auth_string(
        raw, "declared_origin",
        allowed = .integrity_enums$declared_origin),
      verdict = verdict,
      evidence_score = score,
      score_label = .auth_string(raw, "score_label"),
      calibrated_probability = .auth_number(
        raw, "calibrated_probability"),
      stability = .auth_string(
        raw, "stability",
        allowed = c("stable", "unstable", "not_applicable")),
      label = .auth_string(raw, "label"),
      datasets = .auth_records(raw, "datasets"),
      figures = .auth_records(raw, "figures"),
      seed_replay = seed_replay,
      evidence = evidence,
      evidence_total = .auth_integer(raw, "evidence_total"),
      evidence_truncated = .auth_logical(raw, "evidence_truncated"),
      findings = .auth_records(raw, "findings"),
      code_evidence = .auth_records(raw, "code_evidence"),
      manuscript_statistics = .auth_records(
        raw, "manuscript_statistics"),
      confounders_checked = .auth_string_vector(
        raw, "confounders_checked"),
      confounders_not_checked = .auth_string_vector(
        raw, "confounders_not_checked"),
      recommended_next_evidence = .auth_string_vector(
        raw, "recommended_next_evidence"),
      limits_hit = .auth_string_vector(raw, "limits_hit"),
      checks_skipped = .auth_records(raw, "checks_skipped"),
      extracted_points_path = .auth_string(
        raw, "extracted_points_path"),
      note = .auth_string(raw, "note"),
      raw = raw
    ),
    class = "biotrace_authenticity"
  )
}

# Resolve an accessor argument to a biotrace_authenticity object or
# NULL (absent state).
.as_authenticity <- function(report) {
  if (inherits(report, "biotrace_authenticity")) return(report)
  if (inherits(report, "biotrace_report")) {
    if (!"authenticity" %in% names(report)) return(NULL)
    auth <- report[["authenticity"]]
    if (inherits(auth, "biotrace_authenticity")) return(auth)
    return(.parse_authenticity(auth))
  }
  abort_msg(
    paste0("`report` must be a biotrace_report object from ",
           "read_biotrace_report()."),
    class = c("biotrace_report_arg", "biotrace_error")
  )
}

#' @rdname biotrace_authenticity
#' @export
biotrace_authenticity <- function(report) {
  .as_authenticity(report)
}

.record_string <- function(record, name) {
  value <- record[[name]]
  if (is.null(value) || length(value) == 0L) return(NA_character_)
  as.character(value[[1L]])
}

.record_number <- function(record, name) {
  value <- record[[name]]
  if (is.null(value) || length(value) == 0L) return(NA_real_)
  as.numeric(value[[1L]])
}

.record_integer <- function(record, name) {
  value <- .record_number(record, name)
  if (is.na(value)) return(NA_integer_)
  if (abs(value) <= .Machine$integer.max) {
    as.integer(value)
  } else {
    value
  }
}

.record_logical <- function(record, name) {
  value <- record[[name]]
  if (is.null(value) || length(value) == 0L) return(NA)
  as.logical(value[[1L]])
}

.record_strings <- function(record, name) {
  value <- record[[name]]
  if (is.null(value)) return(character(0))
  if (is.character(value)) return(value)
  as.character(unlist(value))
}

.empty_evidence_frame <- function() {
  data.frame(
    code = character(0), module = character(0),
    family = character(0), dataset_id = character(0),
    figure_id = character(0), column = character(0),
    series = character(0), test = character(0),
    sample_size = integer(0), statistic = numeric(0),
    p_value = numeric(0), q_value = numeric(0),
    effect_size = numeric(0), direction = character(0),
    contribution = numeric(0), explanation = character(0),
    confounders_checked = I(list()), explained_by = character(0),
    details = I(list()),
    stringsAsFactors = FALSE
  )
}

#' @rdname biotrace_authenticity
#' @export
biotrace_authenticity_evidence <- function(report) {
  auth <- .as_authenticity(report)
  if (is.null(auth) || !auth$enabled || length(auth$evidence) == 0L) {
    return(.empty_evidence_frame())
  }
  records <- auth$evidence
  chr <- function(name) {
    vapply(records, .record_string, character(1), name = name)
  }
  num <- function(name) {
    vapply(records, .record_number, numeric(1), name = name)
  }
  frame <- data.frame(
    code = chr("code"), module = chr("module"),
    family = chr("family"), dataset_id = chr("dataset_id"),
    figure_id = chr("figure_id"), column = chr("column"),
    series = chr("series"), test = chr("test"),
    sample_size = vapply(records, .record_integer, integer(1),
                         name = "sample_size"),
    statistic = num("statistic"), p_value = num("p_value"),
    q_value = num("q_value"), effect_size = num("effect_size"),
    direction = chr("direction"), contribution = num("contribution"),
    explanation = chr("explanation"),
    stringsAsFactors = FALSE
  )
  frame$confounders_checked <- lapply(
    records, .record_strings, name = "confounders_checked")
  frame$explained_by <- chr("explained_by")
  frame$details <- lapply(records, function(record) record$details)
  frame
}

.empty_datasets_frame <- function() {
  data.frame(
    id = character(0), path = character(0), format = character(0),
    sheet = character(0), rows = integer(0), columns = integer(0),
    file_columns = integer(0), selected_columns = integer(0),
    values_used = integer(0), declared_origin = character(0),
    sampled = logical(0), parse_warnings = I(list()),
    stringsAsFactors = FALSE
  )
}

#' @rdname biotrace_authenticity
#' @export
biotrace_authenticity_datasets <- function(report) {
  auth <- .as_authenticity(report)
  if (is.null(auth) || !auth$enabled || length(auth$datasets) == 0L) {
    return(.empty_datasets_frame())
  }
  records <- auth$datasets
  chr <- function(name) {
    vapply(records, .record_string, character(1), name = name)
  }
  int <- function(name) {
    vapply(records, .record_integer, integer(1), name = name)
  }
  frame <- data.frame(
    id = chr("id"), path = chr("path"), format = chr("format"),
    sheet = chr("sheet"), rows = int("rows"), columns = int("columns"),
    file_columns = int("file_columns"),
    selected_columns = int("selected_columns"),
    values_used = int("values_used"),
    declared_origin = chr("declared_origin"),
    sampled = vapply(records, .record_logical, logical(1),
                     name = "sampled"),
    stringsAsFactors = FALSE
  )
  frame$parse_warnings <- lapply(records, .record_strings,
                                 name = "parse_warnings")
  frame
}

.empty_figures_frame <- function() {
  data.frame(
    id = character(0), path = character(0), format = character(0),
    type = character(0), panels = integer(0), series = I(list()),
    points_extracted = integer(0),
    median_extraction_uncertainty = numeric(0),
    calibration_source = character(0), absolute_values = logical(0),
    declared_origin = character(0), parse_warnings = I(list()),
    stringsAsFactors = FALSE
  )
}

#' @rdname biotrace_authenticity
#' @export
biotrace_authenticity_figures <- function(report) {
  auth <- .as_authenticity(report)
  if (is.null(auth) || !auth$enabled || length(auth$figures) == 0L) {
    return(.empty_figures_frame())
  }
  records <- auth$figures
  chr <- function(name) {
    vapply(records, .record_string, character(1), name = name)
  }
  int <- function(name) {
    vapply(records, .record_integer, integer(1), name = name)
  }
  frame <- data.frame(
    id = chr("id"), path = chr("path"), format = chr("format"),
    type = chr("type"), panels = int("panels"),
    stringsAsFactors = FALSE
  )
  frame$series <- lapply(records, .record_strings, name = "series")
  frame$points_extracted <- int("points_extracted")
  frame$median_extraction_uncertainty <- vapply(
    records, .record_number, numeric(1),
    name = "median_extraction_uncertainty")
  frame$calibration_source <- chr("calibration_source")
  frame$absolute_values <- vapply(records, .record_logical, logical(1),
                                  name = "absolute_values")
  frame$declared_origin <- chr("declared_origin")
  frame$parse_warnings <- lapply(records, .record_strings,
                                 name = "parse_warnings")
  frame
}

#' @rdname biotrace_authenticity
#' @export
biotrace_authenticity_label <- function(report) {
  auth <- .as_authenticity(report)
  if (is.null(auth) || !auth$enabled || is.na(auth$verdict)) {
    return(NA_character_)
  }
  unname(.authenticity_labels[[auth$verdict]])
}

#' @rdname biotrace_authenticity
#' @export
biotrace_authenticity_outputs <- function(outputs) {
  if (is.null(outputs)) outputs <- list()
  if (!is.list(outputs) && !is.character(outputs)) {
    abort_msg(
      "`outputs` must be a named list or named character vector.",
      class = c("biotrace_outputs_arg", "biotrace_error")
    )
  }
  get_output <- function(names) {
    for (nm in names) {
      if (!nm %in% names(outputs)) next
      value <- outputs[[nm]]
      if (!is.null(value) && length(value) >= 1L &&
          !is.na(value[[1L]]) && nzchar(as.character(value[[1L]]))) {
        return(as.character(value[[1L]]))
      }
    }
    NA_character_
  }
  verdict <- get_output(c("authenticity-verdict",
                          "authenticity_verdict"))
  score_text <- get_output(c("authenticity-score",
                             "authenticity_score"))
  score <- NA_integer_
  # The Action emits score 0 when the check is off. That value is a
  # placeholder, so it becomes NA here; an enabled score of 0 with a
  # real verdict stays 0.
  if (!is.na(score_text) && !identical(verdict, "disabled")) {
    parsed <- suppressWarnings(as.numeric(score_text))
    if (!is.na(parsed) && parsed == floor(parsed) &&
        parsed >= 0 && parsed <= 100) {
      score <- as.integer(parsed)
    }
  }
  list(authenticity_verdict = verdict, authenticity_score = score)
}

# Lines shared by the report print method, the authenticity print
# method and the CLI. Example values and extracted points are never
# included.
.render_authenticity <- function(auth) {
  if (!auth$enabled) {
    return("Authenticity check: disabled")
  }
  lines <- character(0)
  add <- function(...) lines <<- c(lines, c(...))
  add(sprintf("Authenticity verdict: %s", auth$verdict))
  add(sprintf(
    "Authenticity evidence score: %d/100 (evidence index, not a probability)",
    as.integer(auth$evidence_score)))
  add(sprintf("Declared origin: %s; mode: %s",
              auth$declared_origin %||% NA_character_,
              auth$mode %||% NA_character_))
  add(sprintf("Authenticity datasets examined: %d; figures examined: %d",
              length(auth$datasets), length(auth$figures)))
  replay <- auth$seed_replay
  if (is.list(replay) && length(replay) > 0L) {
    best <- replay$best_match
    truncated <- if (isTRUE(replay$truncated)) "yes" else "no"
    stop_reason <- replay$stop_reason
    if (!is.null(stop_reason) && length(stop_reason) == 1L &&
        !is.na(stop_reason)) {
      truncated <- sprintf("%s (stop reason: %s)", truncated,
                           stop_reason)
    }
    if (!is.null(replay$coverage_fraction)) {
      truncated <- sprintf("%s; coverage fraction %s", truncated,
                           format(round(replay$coverage_fraction, 3)))
    }
    if (is.list(best) && !is.null(best$net_bits)) {
      add(sprintf(
        "Seed replay: best match net bits %s; search truncated: %s",
        format(best$net_bits), truncated))
    } else {
      add(sprintf("Seed replay: no best match; search truncated: %s",
                  truncated))
    }
  }
  by_sev <- .findings_by_severity(auth$findings)
  add(sprintf(
    "Authenticity findings by severity: info=%d, warning=%d, error=%d",
    by_sev[["info"]], by_sev[["warning"]], by_sev[["error"]]))
  if (length(auth$confounders_not_checked) > 0L) {
    add(sprintf("Confounders not checked: %s",
                paste(auth$confounders_not_checked, collapse = "; ")))
  }
  if (identical(auth$verdict, "no_concern_detected")) {
    add(paste0("no_concern_detected means the checks that could run ",
               "found nothing. It does not mean the data are genuine."))
  }
  add(paste0("A seed match shows generation under a stated ",
             "hypothesis, not intent. Setting a seed is normal ",
             "practice."))
  lines
}

#' @rdname biotrace_authenticity
#' @export
print.biotrace_authenticity <- function(x, ...) {
  cat(.render_authenticity(x), sep = "\n")
  invisible(x)
}

#' @rdname biotrace_authenticity
#' @export
summary.biotrace_authenticity <- function(object, ...) {
  auth <- object
  if (!auth$enabled) {
    return(structure(
      list(enabled = FALSE, verdict = NA_character_,
           evidence_score = NA_integer_,
           declared_origin = auth$declared_origin, mode = auth$mode,
           label = NA_character_),
      class = "biotrace_authenticity_summary"
    ))
  }
  replay <- auth$seed_replay
  best <- if (is.list(replay)) replay$best_match else NULL
  structure(
    list(
      enabled = TRUE,
      verdict = auth$verdict,
      evidence_score = auth$evidence_score,
      declared_origin = auth$declared_origin,
      mode = auth$mode,
      stability = auth$stability,
      label = biotrace_authenticity_label(auth),
      datasets_examined = length(auth$datasets),
      figures_examined = length(auth$figures),
      evidence_records = length(auth$evidence),
      seed_replay_best_net_bits = if (is.list(best)) {
        best$net_bits %||% NA_real_
      } else {
        NA_real_
      },
      seed_replay_truncated = if (is.list(replay)) {
        isTRUE(replay$truncated)
      } else {
        NA
      },
      findings_by_severity = .findings_by_severity(auth$findings),
      confounders_not_checked = auth$confounders_not_checked
    ),
    class = "biotrace_authenticity_summary"
  )
}

#' @rdname biotrace_authenticity
#' @export
print.biotrace_authenticity_summary <- function(x, ...) {
  if (!isTRUE(x$enabled)) {
    cat("Authenticity check: disabled\n")
    return(invisible(x))
  }
  cat(sprintf("Authenticity verdict: %s\n", x$verdict))
  cat(sprintf(
    "Authenticity evidence score: %d/100 (evidence index, not a probability)\n",
    as.integer(x$evidence_score)))
  cat(sprintf("Declared origin: %s; mode: %s\n",
              x$declared_origin, x$mode))
  cat(sprintf("Datasets examined: %d; figures examined: %d\n",
              x$datasets_examined, x$figures_examined))
  invisible(x)
}
