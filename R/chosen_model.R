# The model chosen on 2025, before the final test on 2026

chosen_inputs <- c("month", "nearby_waiting", "nearby_fast_share")

#' Fit the chosen model
#'
#' @param train Past reports.
fit_chosen <- function(train) {
  fit_regression(train, chosen_inputs)
}

#' Predict with the chosen model
#'
#' @param model The result of `fit_chosen()`.
#' @param reports Reports to predict.
predict_chosen <- function(model, reports) {
  predict_regression(model, reports)
}
