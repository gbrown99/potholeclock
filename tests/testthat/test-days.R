test_that("a good record nearby means fewer days", {
  inputs <- c("nearby_fast_share", "nearby_waiting")
  model <- fit_days(made_up_reports(), inputs)
  days <- predict_days(model, bad_then_good)

  expect_gt(days[1], days[2])
  # Every made-up repair took 3 or 30 days
  expect_true(all(days > 3 & days < 30))
})

test_that("the average miss ignores direction", {
  expect_equal(average_miss(c(1, 9), c(3, 5)), 3)
})
