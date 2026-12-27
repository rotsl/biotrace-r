# 0.5.0

- Image forensics and batch accessors: `biotrace_authenticity_forensics()`, `biotrace_integrity_forensics()`, `biotrace_batch_summary()` and `biotrace_batch_duplicates()`. The package targets BioTrace 1.5.0 or a `v1` tag containing it.
- `biotrace_batch_image_overlaps()` reads cross-paper region matches and description differences from a batch summary.

# biotrace 0.4.0

- Seed replay coverage fraction and series counts are read and printed. `biotrace_compare_reports()` compares two reports. `biotrace_version()` states the report schema version. The package targets BioTrace 1.4.0 or a `v1` tag containing it.

# biotrace 0.3.0

- Added coverage metadata, legacy report compatibility and updated authenticity documentation.

- The shipped report schema now allows a null evidence `statistic`, matching `p_value`, `q_value` and `effect_size`, and names the seed replay searched space `searched_space` with a `coverage_complete` field. Metadata evidence with a null statistic validates, reads, and exports through the CLI.
- `biotrace_authenticity_evidence()` gained a `details` list column with seed replay generator, seed, subsequence, fitted parameters and residuals. `biotrace_authenticity_datasets()` gained `file_columns` and `selected_columns`.
- Documentation now covers affine standardised-sequence seed replay, group and parity subsequence search, coverage reporting, resolution heterogeneity evidence, and `report.include_extracted_points`.

# biotrace 0.2.0

## Data authenticity check

- Added config helpers for the opt-in `integrity` section from BioTrace 1.2.0: `biotrace_integrity_config()`, `biotrace_integrity_dataset()`, `biotrace_integrity_figure()`, `biotrace_integrity_axis()`, `biotrace_integrity_seed_replay()`, `add_biotrace_integrity()` and `use_biotrace_integrity()`. `use_biotrace()` gained an optional `integrity` argument.
- `read_biotrace_report()` parses the `authenticity` report object. New accessors are `biotrace_authenticity()`, `biotrace_authenticity_evidence()`, `biotrace_authenticity_datasets()`, `biotrace_authenticity_figures()`, `biotrace_authenticity_label()` and `biotrace_authenticity_outputs()`. Reports with no authenticity object and reports with the check disabled keep their previous print output.
- The CLI gained `biotrace report --authenticity` and `biotrace report --authenticity-evidence-csv`. Authenticity checks run in the GitHub Action. The CLI reads the report.
- The shipped schema copies now match BioTrace 1.2.0. The check needs BioTrace 1.2.0 or a `v1` tag containing it.

# biotrace 0.1.0

First production release of the R integration package for the BioTrace GitHub Action.

## R API

The public R API includes:

- `use_biotrace()` writes `.github/biotrace.yml` and `.github/workflows/biotrace.yml` and refuses to overwrite existing files unless `overwrite = TRUE`.
- `write_biotrace_config()`, `read_biotrace_config()`, `validate_biotrace_config()` write, read, and validate the BioTrace YAML configuration against the upstream JSON Schema.
- `write_biotrace_workflow()`, `biotrace_workflow_text()` generate a GitHub Actions workflow that references `rotsl/biotrace@v1`.
- `read_biotrace_report()`, `validate_biotrace_report()`, `summary.biotrace_report()`, `print.biotrace_report()` read and summarise the JSON report produced by the Action.
- `run_biotrace_github()` triggers or inspects a BioTrace workflow through the GitHub REST API. Tokens are read from environment variables only.
- `biotrace_version()` reports the package version and the upstream Action tag the package was designed against.
- `default_biotrace_config()` and `default_biotrace_config_text()` return the smallest valid configuration.

## CLI

The installed `biotrace` executable provides `init`, `config print`, `config validate`, `workflow print`, `workflow write`, `report`, and `github run`. Exit codes are 0 for success, 1 for user errors, and 2 for unexpected internal errors.

## Schemas

Verbatim copies of `biotrace-config.schema.json` and `biotrace-report.schema.json` from `rotsl/biotrace` are stored under `inst/extdata/schemas/`. The local validator implements the subset of JSON Schema draft-7 used by those schemas.

## Testing

The testthat suite covers configuration, workflows, reports, the CLI, path handling, and GitHub request construction. Tests use temporary directories and local HTTP doubles, so they do not require network access or credentials.

## Repository workflow

The `biotrace-r` repository tests the upstream Action against its own source. The `.github/biotrace.yml` file is a minimal valid configuration, and `.github/workflows/biotrace.yml` runs `rotsl/biotrace@v1` on every pull request.
