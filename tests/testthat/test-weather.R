test_that("a day's own weather doesn't count", {
  con <- new_database()
  dbWriteTable(con, "raw_weather", tibble(
    DATE = c("2024-03-01", "2024-03-02", "2024-03-03"),
    PRCP = c("10.0", "5.0", "99.0"),
    SNOW = c("0.0", "20.0", "99.0"),
    TMAX = c("4.0", "-1.0", "30.0"),
    TMIN = c("-4.0", "-5.0", "-20.0")
  ))
  run_sql_files(con, 6)
  last_day <- dbGetQuery(
    con, "SELECT * FROM weather_days WHERE day = DATE '2024-03-03'"
  )
  dbDisconnect(con)

  expect_equal(last_day$precipitation_mm, 15)
  expect_equal(last_day$snow_mm, 20)
  expect_equal(last_day$freeze_days, 1)
  expect_equal(last_day$mean_temp, -1.5)
})
