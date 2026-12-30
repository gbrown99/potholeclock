test_that("bands compare the average chance with what happened", {
  bands <- compare_bands(
    chance = c(0, 0.65, 0.72, 0.78),
    happened = c(FALSE, TRUE, TRUE, FALSE)
  )
  expect_equal(bands$reports, c(1, 1, 2))
  expect_equal(bands$predicted, c(0, 0.65, 0.75))
  expect_equal(bands$actual, c(0, 1, 0.5))
})

test_that("each group gets its own scores", {
  results <- tibble(
    month = factor(c(10, 2, 2), levels = 1:12),
    fixed_in_week = c(FALSE, TRUE, FALSE),
    guess = c(0.1, 0.9, 0.9),
    chance = c(0.7, 0.9, 0.2)
  )
  groups <- score_groups(results, "month")

  expect_equal(groups$split_by, c("month", "month"))
  expect_equal(groups$group, c("2", "10"))
  expect_equal(groups$reports, c(2, 1))
  expect_equal(groups$share_fixed, c(0.5, 0))
  expect_equal(groups$guess_right, c(0.5, 1))
  expect_equal(groups$model_right, c(1, 0))
})
