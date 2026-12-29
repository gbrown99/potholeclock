test_that("the guess is the usual result for the month", {
  train <- tibble(
    month = factor(c(1, 1, 1, 6), levels = 1:12),
    fixed_in_week = c(TRUE, TRUE, FALSE, FALSE),
    days_to_close = c(1, 3, 20, 30)
  )
  june_then_january <- tibble(month = factor(c(6, 1), levels = 1:12))
  guess <- predict_guess(fit_guess(train), june_then_january)

  expect_equal(guess$chance, c(0, 2 / 3))
  expect_equal(guess$days, c(30, 3))
  expect_equal(guess$overall, c(0.5, 0.5))
})
