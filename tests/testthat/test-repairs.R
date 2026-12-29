test_that("repeat visits to one address on one day count once", {
  con <- new_database()
  dbWriteTable(con, "raw_repairs", tibble(
    address = c("100 N Main St", "100 N MAIN ST ", "200 N MAIN ST"),
    request_date = c(
      "2024-03-01T08:00:00", "2024-03-01T09:30:00", "2024-03-01T08:00:00"
    )
  ))
  run_sql_files(con, 2)
  repairs <- dbReadTable(con, "repairs")
  dbDisconnect(con)

  expect_setequal(repairs$address, c("100 N MAIN ST", "200 N MAIN ST"))
  expect_equal(nrow(repairs), 2)
})
