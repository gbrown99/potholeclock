# Four reports, worked out by hand
chance <- c(0.9, 0.6, 0.4, 0.2)
happened <- c(TRUE, FALSE, TRUE, FALSE)

test_that("scores match the example", {
  expect_equal(share_right(chance, happened), 0.5)
  # (0.01 + 0.36 + 0.36 + 0.04) / 4
  expect_equal(brier_score(chance, happened), 0.1925)
  # The fixed report has the higher chance in 3 of the 4 pairs
  expect_equal(area_under_curve(chance, happened), 0.75)
})

test_that("only a chance above 50% counts as a yes", {
  expect_equal(share_right(c(0.51, 0.5, 0.2), c(TRUE, TRUE, FALSE)), 2 / 3)
})

test_that("the same chance for everyone is a coin flip", {
  expect_equal(area_under_curve(rep(0.3, 4), happened), 0.5)
})
