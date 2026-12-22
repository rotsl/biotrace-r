# Data authenticity check

BioTrace 1.2.0 added an opt-in data authenticity check to the
GitHub Action. The check examines datasets, figures, reported
summary statistics and analysis code named in the config, and
compares the evidence with the origin the authors declared. It
runs in GitHub Actions through `uses: rotsl/biotrace@v1`. The R
package builds the config section, validates it, scaffolds the
workflow and reads the report. It does not examine data locally.

For the features described here, use BioTrace 1.4.0 or a `v1`
tag containing it.

## Configuration

```r
library(biotrace)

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

That writes this section into `.github/biotrace.yml`:

```yaml
version: 1
integrity:
  enabled: true
  mode: advisory
  declared_origin: measured
  datasets:
    - id: assay-results
      path: data/assay_results.csv
      columns:
        include:
          - concentration
```

`mode` is `advisory`, `warning` or `error`. `advisory` is the
default and reports findings as informational. The Action
`fail-on` input decides whether a finding fails the run.
`declared_origin` is `measured`, `simulated`, `synthetic`,
`derived`, `mixed` or `unknown`, set for the whole section, per
dataset or per figure.

`biotrace_integrity_figure()`, `biotrace_integrity_axis()` and
`biotrace_integrity_seed_replay()` build the nested entries.
`add_biotrace_integrity()` adds a section to a config list.
`use_biotrace(integrity = integrity)` writes the section during
initial scaffolding.

A declared simulation names its seed. Setting a seed such as 42 is
normal practice, and a declared simulation that replays from its
seed is reported as `consistent_with_declared_origin`.

## Workflow outputs

The generated workflow gives the BioTrace step the id `biotrace`.
Later steps can read `steps.biotrace.outputs.authenticity-verdict`
and `steps.biotrace.outputs.authenticity-score`. The verdict
output is the verdict, or the string `disabled` when the check is
off. The score output is the evidence score from 0 to 100, or `0`
when the check is off.

## Reading a report

```r
report <- read_biotrace_report("biotrace-report.json")
print(report)
biotrace_authenticity(report)
biotrace_authenticity_evidence(report)
biotrace_authenticity_datasets(report)
biotrace_authenticity_figures(report)
biotrace_authenticity_label(report)
```

A report from before BioTrace 1.2.0 has no authenticity object.
`biotrace_authenticity()` returns `NULL` for it, the data frame
accessors return zero rows, and the label accessor returns `NA`.
A disabled check carries the object with `enabled: false`. The
accessor returns `enabled` `FALSE` with verdict and score `NA`,
and no authenticity label is applied.

The command line interface reads the same report:

```text
biotrace report biotrace-report.json --authenticity
biotrace report biotrace-report.json --authenticity-evidence-csv evidence.csv
```

## Verdicts and labels

| Verdict | Label |
| --- | --- |
| `insufficient_evidence` | `authenticity:insufficient-evidence` |
| `no_concern_detected` | `authenticity:no-concern` |
| `consistent_with_declared_origin` | `authenticity:no-concern` |
| `synthetic_pattern_detected` | `authenticity:synthetic-pattern` |
| `inconsistent_with_declared_origin` | `authenticity:inconsistent` |
| `manual_review_recommended` | `authenticity:manual-review` |

`no_concern_detected` means the checks that could run found
nothing. It does not mean the data are genuine. The evidence
score is an index from 0 to 100, not a probability, and it is
separate from the reproducibility score.

Evidence is grouped by family, and each family has a cap. The
families are seed replay, arithmetic feasibility, duplication,
distribution, digits and rounding, biological plausibility,
figure consistency, metadata and code declaration. The upstream
guide at
<https://github.com/rotsl/biotrace/blob/main/docs/authenticity.md>
gives the caps, the scoring bands and the full config reference.

Optional AI observations in a report are advisory and separate.
They are not authenticity evidence.

## Seed replay, subsequences and coverage

Normal, uniform, exponential and lognormal values are searched by
affine standardised-sequence replay in the Action. For each
generator and seed, values are fitted as `x = mu + sigma * z`, the
fitted parameters are rounded, and the sequence is regenerated and
checked against the observed rounding. Parameters do not need to
sit on a round grid. The search covers whole columns, group
subsequences from low-cardinality categorical columns, and odd and
even row-position subsequences. Evidence details name the
subsequence, fitted `mu` and `sigma`, residuals and exact-match
status, and `biotrace_authenticity_evidence()` carries them in the
`details` list column.

Declared seeds run first, then common seeds, then the configured
range at offset 0. The report states the searched space and
`coverage_complete`. When a budget stops the search before the
defined coverage completes, the report carries
incomplete-coverage evidence and the verdict is
`insufficient_evidence` unless other evidence is stronger.

Evidence `statistic` can be null, as with metadata evidence. It
reads as `NA` in the evidence data frame. Dataset summaries give
`file_columns` for the columns in the file and `selected_columns`
for the columns selected for checking.

Extracted figure points are written to a CSV next to the report
only when `report.include_extracted_points` is true in the config.
The default is false. In R, set it through the `report` argument of
`biotrace_integrity_config()`, for example
`report = list(include_extracted_points = TRUE)`.

## Native replay, transform hypotheses and coverage

Exact replay is claimed only for stated native forms: Python
`random.gauss`, `random.expovariate` and `random.random`; NumPy
legacy normal, uniform, exponential and lognormal; NumPy PCG
normal, uniform and lognormal; R `rnorm`, `runif` and `rlnorm`;
Java `nextGaussian` and `nextDouble`. NumPy PCG exponential
(ziggurat) and R `rexp` (Ahrens-Dieter) are not native exact
replay. Exponential values for those generators, Java and the
seeded JavaScript generators are tested as `-log(1-U)` and
`-log(U)` transform hypotheses, and the report lists the
combinations in `unsupported_combinations`. Discrete and shape
distributions are parameter-grid transform hypotheses, apart from
Python and R sample permutation forms for declared seeds.

The seed replay object gives `stop_reason` (`complete`,
`decisive_match`, `budget_exhausted`, `series_limit` or `not_run`) beside
`coverage_complete`. Older reports without `searched_space`,
`coverage_complete` or `stop_reason` still read; the fields are
absent or `NA` in summaries.

Figure `median_extraction_uncertainty` is in axis units when
`absolute_values` is true, and in normalised 0 to 1 axis
fractions when it is false. It is a nominal pixel-conversion
interval, not a measured extraction error.


Near-match evidence is weak evidence. A near match is never exact
and never stops the search decisively. Thresholds: maximum
residual at most `max(2 * max(tolerance), 0.02 * abs(sigmaFit))`
and RMSE at most `max(2 * max(tolerance), 0.005 * abs(sigmaFit))`
for normal, uniform and exponential forms; in log space for
lognormal forms, `max(1e-6, 0.02 * abs(sigmaFit))` and
`max(1e-6, 0.005 * abs(sigmaFit))`. Reversed and sorted orders are
not searched. Affine replay and legacy parameter-grid replay both
search values as supplied.

`median_extraction_uncertainty` is the median per-point nominal y
uncertainty, a nominal 1.5-pixel conversion interval in axis
units when `absolute_values` is true and in normalised 0 to 1
axis fractions when it is false. It is not a measured extraction
error and does not include plot-area detection error.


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
To check the report content hash, remove the top-level `generated_at`
and `attestation` fields and hash the UTF-8 bytes of compact
`JSON.stringify()` output. Property order affects the hash.

The check does not prove data are real, and it does not prove a
paper is wrong. Exact seed replay shows values follow a stated
generator hypothesis. Arithmetic feasibility evidence can identify
reported numbers that cannot all hold. A missing lineage link can
leave an output or claim untraceable to its inputs. Limited evidence
may lead to `insufficient_evidence` or `manual_review_recommended`.

## Supported formats

Dataset formats are CSV, TSV, semicolon separated, pipe separated
and whitespace separated text, plain text tables, JSON, JSON
Lines, XLSX, ODS, Parquet, NumPy `.npy` and `.npz`, XML tables,
YAML tables, FASTA, FASTQ, VCF, BED and GFF3 or GTF. Figure
formats are PNG, JPEG, TIFF, SVG and PDF, with figure types
`scatter`, `bar`, `line`, `box`, `histogram`, `heatmap`,
`volcano` and `kaplan_meier`, or `auto`.

## Limits

The report cannot prove data are real. A seed match shows
generation under a stated hypothesis, not intent. The R package
cannot check data locally.
