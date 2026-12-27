#' Read image forensics signals from a report
#'
#' Returns one row per detector signal. Reports without forensics,
#' including older reports, return a zero-row data frame with the
#' same columns.
#'
#' @param report A report object or path.
#' @return A data frame with figure, detector, verdict, confidence
#'   and explanation columns.
#' @export
biotrace_authenticity_forensics <- function(report) {
  if (is.character(report)) report <- read_biotrace_report(report)
  empty <- data.frame(
    figure_id = character(), path = character(), detector = character(),
    verdict = character(), confidence = numeric(),
    explanation = character(), stringsAsFactors = FALSE)
  figures <- report$authenticity$raw$image_forensics$figures
  if (!length(figures)) return(empty)
  rows <- do.call(rbind, lapply(figures, function(fig) {
    if (!length(fig$signals)) return(NULL)
    do.call(rbind, lapply(fig$signals, function(sig) {
      data.frame(
        figure_id = fig$figure_id %||% NA_character_,
        path = fig$path %||% NA_character_,
        detector = sig$detector %||% NA_character_,
        verdict = sig$verdict %||% NA_character_,
        confidence = as.numeric(sig$confidence %||% NA),
        explanation = sig$explanation %||% NA_character_,
        stringsAsFactors = FALSE)
    }))
  }))
  if (is.null(rows)) empty else rows
}

#' Build an image forensics config block
#'
#' @param enabled Turn forensics on. Default `FALSE`.
#' @param mode Advisory, warning or error.
#' @param detectors Detector names to run, or `NULL` for all.
#' @param maximum_ms_per_figure Per-figure budget in milliseconds.
#' @param maximum_forensics_ms_per_run Per-run budget in milliseconds.
#' @param reference_hashes Known-good figure hashes.
#' @return A list for the `forensics` argument of
#'   [biotrace_integrity_config()].
#' @export
biotrace_integrity_forensics <- function(
    enabled = FALSE,
    mode = c("advisory", "warning", "error"),
    detectors = NULL,
    maximum_ms_per_figure = 1500L,
    maximum_forensics_ms_per_run = 60000L,
    reference_hashes = character()) {
  mode <- match.arg(mode)
  out <- list(
    enabled = isTRUE(enabled), mode = mode,
    maximum_ms_per_figure = as.integer(maximum_ms_per_figure),
    maximum_forensics_ms_per_run = as.integer(maximum_forensics_ms_per_run))
  if (length(detectors)) out$detectors <- as.character(detectors)
  if (length(reference_hashes)) out$reference_hashes <- as.character(reference_hashes)
  out
}

#' Read a batch summary
#'
#' @param path Path to `biotrace-batch-summary.json`.
#' @return A data frame with one row per batch item.
#' @export
biotrace_batch_summary <- function(path) {
  summary <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  if (!length(summary$items)) {
    return(data.frame(
      id = character(), status = character(), verdict = character(),
      evidence_score = numeric(), findings = integer(),
      figures_flagged = integer(), seconds = numeric(),
      stringsAsFactors = FALSE))
  }
  do.call(rbind, lapply(summary$items, function(item) {
    data.frame(
      id = item$id, status = item$status, verdict = item$verdict,
      evidence_score = as.numeric(item$evidence_score),
      findings = as.integer(item$findings),
      figures_flagged = as.integer(item$figures_flagged),
      seconds = as.numeric(item$seconds),
      stringsAsFactors = FALSE)
  }))
}

#' Read cross-paper duplicate figures from a batch summary
#'
#' @param path Path to `biotrace-batch-summary.json`.
#' @return A data frame with one row per duplicate finding.
#' @export
biotrace_batch_duplicates <- function(path) {
  summary <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  dups <- summary$cross_paper_duplicates
  if (!length(dups)) {
    return(data.frame(
      kind = character(), items = character(), figures = character(),
      stringsAsFactors = FALSE))
  }

  do.call(rbind, lapply(dups, function(dup) {
    data.frame(
      kind = dup$kind,
      items = paste(dup$items, collapse = ","),
      figures = paste(dup$figures, collapse = ","),
      stringsAsFactors = FALSE)
  }))
}

#' Read geometric image overlaps from a batch summary
#'
#' @param path Path to `biotrace-batch-summary.json`.
#' @return A data frame with item IDs, figure IDs, match counts,
#'   regions and description differences. Matches require human review.
#' @export
biotrace_batch_image_overlaps <- function(path) {
  summary <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  matches <- Filter(function(x) identical(x$kind, "image_overlap"),
                    summary$cross_paper_duplicates %||% list())
  empty <- data.frame(
    item_1 = character(), item_2 = character(),
    figure_1 = character(), figure_2 = character(),
    inliers = integer(), candidate_matches = integer(),
    reflected = logical(),
    region_1 = character(), region_2 = character(),
    caption_1 = character(), caption_2 = character(),
    description_differences = character(), stringsAsFactors = FALSE)
  if (!length(matches)) return(empty)
  do.call(rbind, lapply(matches, function(match) {
    data.frame(
      item_1 = match$items[[1]], item_2 = match$items[[2]],
      figure_1 = match$figures[[1]], figure_2 = match$figures[[2]],
      inliers = as.integer(match$inliers),
      candidate_matches = as.integer(match$candidate_matches),
      reflected = isTRUE(match$reflected),
      region_1 = paste(unlist(match$regions_xyxy[[1]]), collapse = ","),
      region_2 = paste(unlist(match$regions_xyxy[[2]]), collapse = ","),
      caption_1 = match$captions[[1]], caption_2 = match$captions[[2]],
      description_differences = jsonlite::toJSON(
        match$description_differences, auto_unbox = TRUE),
      stringsAsFactors = FALSE)
  }))
}
