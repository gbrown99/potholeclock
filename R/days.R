# Predicting the number of days

#' Fit a regression on the log of the number of days
#'
#' A few repairs take months. Without the log they would drag every
#' prediction upwards.
#'
#' @param train Past reports that are closed.
#' @param inputs Names of the columns to learn from.
fit_days <- function(train, inputs) {
  lm(
    reformulate(inputs, response = "log1p(days_to_close)"),
    data = train
  )
}

#' Predict the number of days for each report
#'
#' @param model The result of `fit_days()`.
#' @param reports Reports to predict.
predict_days <- function(model, reports) {
  pmax(expm1(unname(predict(model, reports))), 0)
}

#' Average miss, in days
#'
#' @param predicted,actual Numbers of days.
average_miss <- function(predicted, actual) {
  mean(abs(predicted - actual))
}
