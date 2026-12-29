test_that("the forest learns that a good record helps", {
  inputs <- c("nearby_fast_share", "nearby_waiting")
  model <- fit_forest(made_up_reports(), inputs)
  chance <- predict_forest(model, bad_then_good)

  expect_lt(chance[1], 0.5)
  expect_gt(chance[2], 0.5)
  expect_true(all(chance >= 0 & chance <= 1))
})
