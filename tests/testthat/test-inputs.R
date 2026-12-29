test_that("reports always come back in the same order", {
  con <- new_database()
  dbWriteTable(con, "model_table", tibble(sr_number = c("B", "C", "A")))
  rows <- read_model_table(con)
  dbDisconnect(con)

  expect_equal(rows$sr_number, c("A", "B", "C"))
})

test_that("dates are split up and rare origins are grouped", {
  ready <- prepare_inputs(tibble(
    report_day = as.Date(c("2024-01-01", "2025-06-08")),
    origin = c("Internet", "Walk-in"),
    nearby_waiting = c(0, 9),
    city_waiting = c(0, 99)
  ))

  expect_equal(ready$year, c(2024, 2025))
  expect_equal(as.character(ready$month), c("1", "6"))
  expect_equal(as.character(ready$weekday), c("1", "7"))
  expect_equal(as.character(ready$origin), c("Internet", "Other"))
  expect_equal(ready$nearby_waiting, log(c(1, 10)))
  expect_equal(ready$city_waiting, log(c(1, 100)))
})
