test_that("only real reports are kept", {
  con <- new_database()
  dbWriteTable(con, "raw_reports", bind_rows(
    raw_report("real", "2024-03-01T08:00:00", "2024-03-03T08:00:00"),
    raw_report("copy", "2024-03-01T08:00:00", duplicate = "true"),
    raw_report("cancelled", "2024-03-01T08:00:00", status = "Canceled"),
    raw_report("typed in", "2024-03-01T08:00:00", "2024-03-01T08:01:00")
  ))
  run_sql_files(con, 1)
  reports <- dbReadTable(con, "reports")
  dbDisconnect(con)

  expect_equal(reports$sr_number, "real")
  expect_equal(reports$days_to_close, 2)
})

test_that("a week is 7 days, and new reports have no answer yet", {
  con <- new_database()
  dbWriteTable(con, "raw_reports", bind_rows(
    raw_report("1 on time", "2024-03-01T08:00:00", "2024-03-08T08:00:00"),
    raw_report("2 late", "2024-03-01T08:00:00", "2024-03-08T08:00:01"),
    raw_report("3 still open", "2024-03-01T08:00:00"),
    raw_report("4 too new", "2024-03-20T08:00:00")
  ))
  run_sql_files(con, 1)
  answers <- dbGetQuery(
    con, "SELECT fixed_in_week FROM reports ORDER BY sr_number"
  )
  dbDisconnect(con)

  expect_equal(answers$fixed_in_week, c(TRUE, FALSE, FALSE, NA))
})
