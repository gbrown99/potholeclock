# Simple guesses that a useful model has to beat

#' Learn the simple guesses from past reports
#'
#' @param train Past reports.
#' @return One row per month: the share fixed within a week, the middle
#'   number of days, and the share for all months together.
fit_guess <- function(train) {
  train |>
    group_by(month) |>
    summarise(
      chance = mean(fixed_in_week),
      days = median(days_to_close, na.rm = TRUE)
    ) |>
    mutate(overall = mean(train$fixed_in_week))
}

#' Look up the guess for each report's month
#'
#' @param guess The result of `fit_guess()`.
#' @param reports Reports to make a guess for.
predict_guess <- function(guess, reports) {
  guess[match(reports$month, guess$month), ]
}
