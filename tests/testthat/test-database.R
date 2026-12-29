test_that("several files load into one table, all as text", {
  folder <- normalizePath(tempfile(), winslash = "/", mustWork = FALSE)
  dir.create(folder)
  writeLines(c("id,day", "007,2024-01-01"), file.path(folder, "part_1.csv"))
  writeLines(c("id,day", "008,"), file.path(folder, "part_2.csv"))

  con <- new_database()
  load_csv(con, "raw", file.path(folder, "part_*.csv"))
  raw <- dbReadTable(con, "raw")
  dbDisconnect(con)

  # As numbers these would be 7 and 8
  expect_setequal(raw$id, c("007", "008"))
  expect_equal(sum(is.na(raw$day)), 1)
})
