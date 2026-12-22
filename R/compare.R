#' Compare two BioTrace reports
#'
#' Reads two reports and states what changed between them: status,
#' reproducibility score, authenticity verdict and evidence score,
#' seed replay coverage, and evidence codes added or removed. The
#' comparison reads report files only. It does not run the check.
#' Reports without an authenticity object have an `NA` verdict;
#' reports with the check disabled have a `"disabled"` verdict.
#'
#' @param before Path to the earlier report, or a report object from
#'   [read_biotrace_report()].
#' @param after Path to the later report, or a report object.
#' @return A list with `before` and `after` summaries, `changed`
#'   field names, and evidence codes added and removed.
#' @export
#' @examples
#' path <- system.file(
#'   "extdata", "example-authenticity-synthetic-report.json",
#'   package = "biotrace")
#' biotrace_compare_reports(path, path)$changed
biotrace_compare_reports <- function(before, after) {
  summarise <- function(report) {
    if (is.character(report)) report <- read_biotrace_report(report)
    auth <- biotrace_authenticity(report)
    list(
      status = report$status,
      reproducibility = report$score$reproducibility,
      verdict = if (is.null(auth)) NA_character_ else if (isTRUE(auth$enabled)) {
        auth$verdict
      } else {
        "disabled"
      },
      evidence_score = if (isTRUE(auth$enabled)) auth$evidence_score else NA,
      coverage_fraction = auth$seed_replay$coverage_fraction,
      stop_reason = auth$seed_replay$stop_reason,
      evidence_codes = sort(unique(
        biotrace_authenticity_evidence(report)$code)),
      attestation = report$attestation
    )
  }
  b <- summarise(before)
  a <- summarise(after)
  fields <- c("status", "reproducibility", "verdict", "evidence_score",
              "coverage_fraction", "stop_reason")
  changed <- fields[!vapply(fields, function(field) {
    identical(b[[field]], a[[field]])
  }, logical(1))]
  list(
    before = b,
    after = a,
    changed = changed,
    evidence_added = setdiff(a$evidence_codes, b$evidence_codes),
    evidence_removed = setdiff(b$evidence_codes, a$evidence_codes)
  )
}
