# Logistic regression for the chance of a fix within a week

#' Fit the regression
#'
#' @param train Past reports.
#' @param inputs Names of the columns to learn from.
fit_regression <- function(train, inputs) {
  glm(
    reformulate(inputs, response = "fixed_in_week"),
    family = binomial,
    data = train
  )
}

#' Predict a chance for each report
#'
#' @param model The result of `fit_regression()`.
#' @param reports Reports to predict.
predict_regression <- function(model, reports) {
  unname(predict(model, reports, type = "response"))
}
