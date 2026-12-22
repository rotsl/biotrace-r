# Data authenticity check

BioTrace 1.2.0 added an opt-in data authenticity check to the
GitHub Action. The check examines datasets, figures, reported
summary statistics and analysis code named in the config, and
compares the evidence with the origin the authors declared. It
runs in GitHub Actions through `uses: rotsl/biotrace@v1`. The R
package builds the config section, validates it, scaffolds the
workflow and reads the report. It does not examine data locally.

The check needs BioTrace 1.2.0 or a `v1` tag containing it.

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
