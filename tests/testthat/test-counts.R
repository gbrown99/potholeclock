# Five reports, worked out by hand. D and E are on a different map square.
#   A: Mar 1 to Mar 2      B: Mar 1 to Mar 20     C: Mar 3, still open
#   D: Mar 10, same day    E: Mar 25 to Mar 26
example_database <- function() {
  con <- new_database()
  dbWriteTable(con, "raw_reports", bind_rows(
    raw_report("A", "2024-03-01T08:00:00", "2024-03-02T08:00:00"),
    raw_report("B", "2024-03-01T09:00:00", "2024-03-20T09:00:00"),
    raw_report("C", "2024-03-03T08:00:00"),
    raw_report(
      "D", "2024-03-10T08:00:00", "2024-03-10T15:00:00",
      latitude = "41.981"
    ),
    raw_report(
      "E", "2024-03-25T08:00:00", "2024-03-26T08:00:00",
      latitude = "41.981"
    )
  ))
  run_sql_files(con, 1)
  con
}

test_that("citywide counts match the example", {
  con <- example_database()
  run_sql_files(con, 3:4)
  days <- dbGetQuery(con, "SELECT * FROM city_days ORDER BY day")
  dbDisconnect(con)

  # The mornings of March 1, 2, 3, 10, 20, 25 and 26
  expect_equal(days$city_waiting, c(0, 2, 1, 2, 2, 1, 2))
  expect_equal(days$city_fast_share, c(NA, NA, 1, 1, 1, 2 / 3, 2 / 3))
})

test_that("nearby counts ignore other map squares", {
  con <- example_database()
  run_sql_files(con, c(3, 5))
  days <- dbGetQuery(con, "
    SELECT n.* FROM nearby_days AS n
    JOIN reports AS r
      ON r.report_day = n.day
      AND r.square_row = n.square_row
      AND r.square_col = n.square_col
    WHERE r.sr_number IN ('C', 'D', 'E')
    ORDER BY n.day
  ")
  dbDisconnect(con)

  expect_equal(days$nearby_waiting, c(1, 0, 0))
  expect_equal(days$nearby_fast_share, c(1, NA, 1))
})
