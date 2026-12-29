test_that("a year's address asks for that year only", {
  url <- URLdecode(build_reports_url(2024))
  expect_match(url, "created_date>='2024-01-01'", fixed = TRUE)
  expect_match(url, "created_date<'2025-01-01'", fixed = TRUE)
})

test_that("a file that's already there isn't downloaded again", {
  path <- tempfile()
  writeLines("first copy", path)
  suppressMessages(download_once("https://example.invalid", path))
  expect_equal(readLines(path), "first copy")
})
