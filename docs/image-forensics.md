# Image forensics and batch runs

Image forensics is off unless the config turns it on:

```yaml
integrity:
  enabled: true
  declared_origin: measured
  figures:
    - id: fig1
      path: figures/fig1.png
  forensics:
    enabled: true
    mode: advisory
```

Detectors read the figure file and its pixels on the runner. No
network call is made. The detectors are metadata and generator
fingerprints, JPEG quantisation, colour palette, geometry, noise,
resampling, copy-move, spectral peaks, and an advisory
AI-generation ensemble. Error-level analysis is listed as
skipped. This build has no JPEG re-encoder, and the report says
so instead of guessing.

Signals enter the evidence pipeline as two families,
`image_forensics` with a cap of 55 and `ai_generation` with a cap
of 40. Forensics alone cannot produce the strongest verdict. A
generator fingerprint on a figure declared as simulated is
recorded as neutral. The ensemble score does not prove an image
was generated. It is a reason to ask for the source file.

## Batch runs

A batch manifest lists one item per paper:

```yaml
version: 1
items:
  - id: paper-a
    config: papers/a/.github/biotrace.yml
    report-path: biotrace-reports/a/report.json
  - id: paper-b
    config: papers/b/.github/biotrace.yml
    report-path: biotrace-reports/b/report.json
```

Set `batch-manifest` to the manifest path. Each item gets its own
report. The run writes `biotrace-batch-summary.json` with per-item
status, verdict, score, seconds, total usage, and cross-paper
duplicate figures. Identical figure hashes across items, and
perceptual hashes within four bits, are listed as duplicates.
Labels and pull request comments stay off in batch mode.

For hundreds of papers, slice the manifest across matrix jobs
with `batch-shard-index` and `batch-shard-count`, upload each
shard's reports as an artifact, then run a merge job with
`batch-merge: true` and the same manifest. Cost is shard count
times parallel jobs, so bound both. A self-hosted runner removes
the per-minute charge.

## Read image-region matches

The Action can compare image regions across papers when
`batch-image-overlap` is enabled. It needs Python, OpenCV, NumPy
and access to the original images on the runner. For a matrix run,
enable the comparison on the merge job after gathering item reports.
The R package reads the resulting summary:

```r
matches <- biotrace_batch_image_overlaps("biotrace-batch-summary.json")
matches[, c("item_1", "item_2", "figure_1", "figure_2", "inliers")]
```

The result includes pixel-coordinate regions, captions and differences
in supplied descriptions or extracted cell-line names. A caption may
describe several panels. Compare each match with the source figures;
neither a match nor a missing match establishes intent or authenticity.
The Action guide describes the manifest fields, 50,000-pair limit
and 30-minute time limit.
