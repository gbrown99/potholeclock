test_that("each report gets one row, with gaps filled from the city", {
  con <- new_database()
  dbWriteTable(con, "raw_reports", bind_rows(
    raw_report("A", "2024-03-01T08:00:00", "2024-03-02T08:00:00"),
    raw_report("B", "2024-03-05T08:00:00", latitude = "41.981"),
    raw_report("C", "2024-03-20T08:00:00")
  ))
  dbWriteTable(con, "raw_repairs", tibble(
    address = "100 N MAIN ST", request_date = "2024-03-01T08:00:01"
  ))
  dbWriteTable(con, "raw_weather", tibble(
    DATE = "2024-03-01", PRCP = "0.0", SNOW = "0.0", TMAX = "4.0", TMIN = "1.0"
  ))
  run_sql_files(con, 1:7)
  rows <- dbGetQuery(con, "SELECT * FROM model_table ORDER BY sr_number")
  dbDisconnect(con)

  expect_equal(rows$sr_number, c("A", "B", "C"))
  expect_equal(rows$has_repair, c(TRUE, FALSE, FALSE))
  # B has no earlier repairs on its square, so it uses the citywide share
  expect_equal(rows$nearby_fast_share, c(NA, 1, 1))
})
