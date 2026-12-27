test_that("image forensics accessor reads detector signals from reports", {
  path <- tempfile(fileext = ".json")
  writeLines(
    paste0(
      '{"schema_version":"1.0","status":"passed","authenticity":',
      '{"enabled":true,"verdict":"no_concern_detected","evidence_score":0,',
      '"image_forensics":{"figures":[{"figure_id":"fig1",',
      '"path":"figures/fig1.png","signals":[{"detector":"geometry",',
      '"verdict":"suspicious","confidence":0.65,"explanation":"test"}]}]}}}'
    ),
    path
  )

  signals <- biotrace_authenticity_forensics(read_biotrace_report(path))
  expect_equal(nrow(signals), 1L)
  expect_equal(signals$figure_id, "fig1")
  expect_equal(signals$detector, "geometry")
  expect_equal(signals$verdict, "suspicious")
  expect_equal(signals$confidence, 0.65)
  expect_equal(signals$explanation, "test")
})

test_that("reports without image forensics return the typed empty result", {
  report <- read_biotrace_report(system.file(
    "extdata", "example-authenticity-synthetic-report.json",
    package = "biotrace"
  ))
  signals <- biotrace_authenticity_forensics(report)
  expect_equal(nrow(signals), 0L)
  expect_named(
    signals,
    c("figure_id", "path", "detector", "verdict", "confidence", "explanation")
  )
})

test_that("image overlap accessor exposes regions and description differences", {
  path <- tempfile(fileext = ".json")
  writeLines(paste0(
    '{"cross_paper_duplicates":[{"kind":"image_overlap",',
    '"items":["a","b"],"figures":["f1","f2"],"inliers":20,',
    '"candidate_matches":25,"reflected":true,"regions_xyxy":[[1,2,3,4],[5,6,7,8]],',
    '"captions":["first","second"],"description_differences":',
    '[{"field":"cell_line","values":["MG63","SW480"],',
    '"source":"figure_caption"}]}]}'
  ), path)
  matches <- biotrace_batch_image_overlaps(path)
  expect_equal(nrow(matches), 1L)
  expect_equal(matches$item_1, "a")
  expect_equal(matches$figure_2, "f2")
  expect_equal(matches$inliers, 20L)
  expect_true(matches$reflected)
  expect_equal(matches$region_2, "5,6,7,8")
  expect_match(matches$description_differences, "MG63")
  expect_equal(biotrace_batch_duplicates(path)$kind, "image_overlap")
})
