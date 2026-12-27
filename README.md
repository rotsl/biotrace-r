# biotrace

[![R-universe status](https://rotsl.r-universe.dev/badges/biotrace)](https://rotsl.r-universe.dev/biotrace)
[![R CMD check](https://github.com/rotsl/biotrace-r/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/rotsl/biotrace-r/actions/workflows/R-CMD-check.yaml)
[![Documentation](https://github.com/rotsl/biotrace-r/actions/workflows/pages.yml/badge.svg)](https://rotsl.automatorpi.uk/biotrace-r/)

`biotrace` is the R integration package for the BioTrace GitHub Action. BioTrace traces biological results from data and code to figures and scientific claims. It runs as a GitHub Action, referenced by `uses: rotsl/biotrace@v1` in a workflow file.

This package does not ship or run the upstream TypeScript engine. The engine runs only through GitHub. The R package provides configuration and authenticity helpers, workflow scaffolding, report readers, a GitHub workflow helper, and a command line interface.


## Reviewer use

A reviewer can run BioTrace against a public repository or
supplementary files without changing them. Point the config at the
datasets, figures, manuscript and code supplied with the paper,
set `integrity.enabled: true`, and read the report. The report
states the verdict, the evidence, the seed replay coverage
fraction and stop reason, and an attestation object with the
config hash, commit SHA, report content hash and lineage output
hashes. These hashes help compare the report with the stated config
and outputs; they do not authenticate the report or verify the commit.
The search covers at most 16 series. If more are available, the report
marks coverage incomplete and states how many series were searched.

The check does not prove data are real, and it does not prove a
paper is wrong. Exact seed replay shows values follow a stated
generator hypothesis. Arithmetic feasibility evidence can identify
reported numbers that cannot all hold. A missing lineage link can
leave an output or claim untraceable to its inputs. Limited evidence
may lead to `insufficient_evidence` or `manual_review_recommended`.

## Package structure

```
rotsl/biotrace       upstream GitHub Action, unchanged
        |
        v   uses: rotsl/biotrace@v1
        |
rotsl/biotrace-r     R package: R API + CLI + integration helpers
        |
        v
        |
rotsl/rotsl.r-universe.dev    R-universe registry
```

The package is split into four layers:

- Configuration helpers write and validate the BioTrace YAML config file, including the opt-in authenticity settings.
- Workflow scaffolding writes the GitHub workflow YAML that calls the upstream Action.
- Report readers parse the JSON report, including authenticity results, evidence, datasets, and figures.
- A GitHub helper can trigger or inspect an existing BioTrace workflow.

The upstream BioTrace Action is an external dependency. The package does not modify it, vendor its source code, or run it locally.

## Installation

Install the production version from R-universe:

```r
install.packages(
  "biotrace",
  repos = c(
    "https://rotsl.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```

To install the GitHub source at v0.5.0:

```r
# install.packages("pak")
pak::pak("rotsl/biotrace-r@v0.5.0")
```

## Quick start

```r
library(biotrace)

# Initialise .github/biotrace.yml and .github/workflows/biotrace.yml
use_biotrace()

# Validate a configuration file
validate_biotrace_config(".github/biotrace.yml")

# Read a BioTrace JSON report
report <- read_biotrace_report(
  system.file("extdata", "example-report.json", package = "biotrace")
)
print(report)
summary(report)
```

## Command line interface

After installation, the `biotrace` command is on `PATH`:

```sh
biotrace --help
biotrace --version
biotrace init
biotrace config validate .github/biotrace.yml
biotrace report biotrace-report.json
biotrace github run --repo rotsl/biotrace-r --action trigger --dry-run
```

The CLI does not provide a `biotrace check` subcommand. There is no local execution of the upstream TypeScript engine in this package, so a `check` command would be misleading. The closest equivalent is `biotrace github run`, which talks to GitHub.

## Data authenticity check

BioTrace 1.2.0 added an opt-in data authenticity check to the Action. It examines datasets, figures, reported summary statistics and analysis code named in the config, and compares the evidence with the origin the authors declared. The check runs in GitHub Actions. The R package builds the config section and reads the report.

```r
integrity <- biotrace_integrity_config(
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
use_biotrace_integrity(integrity)
validate_biotrace_config(".github/biotrace.yml")
```

After a run, `biotrace_authenticity()` and its evidence, dataset, figure, and label accessors read the report. `biotrace_authenticity_outputs()` converts the Action's output strings to R values. The CLI can print authenticity results with `biotrace report biotrace-report.json --authenticity` or export evidence with `--authenticity-evidence-csv`. The evidence score is an index from 0 to 100, not a probability. A verdict of `no_concern_detected` means the checks that could run found nothing. It does not mean the data are genuine.

## Scope

- The data authenticity check runs in the Action. For the latest features, use BioTrace 1.5.0 or a `v1` tag containing it.
- The package does not run the upstream BioTrace TypeScript engine locally.
- The package does not modify `rotsl/biotrace`.
- Generated workflows do not contain GitHub tokens. The default workflow uses `${{ github.token }}`, which GitHub Actions substitutes at run time.
- Package functions do not push commits, open pull requests, or create GitHub repositories.

## Upstream

The upstream BioTrace Action lives at <https://github.com/rotsl/biotrace>.

The R integration package lives at <https://github.com/rotsl/biotrace-r>.

## License

Apache License (>= 2). See `LICENSE` for the full text. The upstream BioTrace Action is also Apache 2.0.

## Image forensics and batch runs

Image forensics is opt-in under `integrity.forensics`. It checks
figure files for generator fingerprints, re-compression, palette
and geometry traces, spliced noise, resampling, copied blocks and
spectral peaks, with an advisory AI-generation ensemble. Batch
mode analyses many papers in one workflow run from a manifest,
with per-item reports, usage accounting and cross-paper duplicate
figure detection. See `docs/image-forensics.md`.

For batches run with the Action's optional image-region comparison,
`biotrace_batch_image_overlaps()` reads matched regions, captions and
description differences from the summary. Review matches against the
source figures. The R package reads results; it does not run OpenCV.
