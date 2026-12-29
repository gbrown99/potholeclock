# A random forest for the same question

#' Fit the forest
#'
#' @param train Past reports.
#' @param inputs Names of the columns to learn from.
fit_forest <- function(train, inputs) {
  train$fixed_in_week <- factor(train$fixed_in_week)
  ranger::ranger(
    reformulate(inputs, response = "fixed_in_week"),
    data = train,
    num.trees = 300,
    min.node.size = 50,
    probability = TRUE,
    num.threads = 0, # use every core
    seed = 1
  )
}

#' Predict a chance for each report
#'
#' @param model The result of `fit_forest()`.
#' @param reports Reports to predict.
predict_forest <- function(model, reports) {
  unname(predict(model, data = reports)$predictions[, "TRUE"])
}
