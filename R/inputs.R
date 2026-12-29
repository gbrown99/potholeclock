# Turning the model table into columns a model can use

main_origins <- c("Phone Call", "Mobile Device", "Internet")

# Every model starts from these three inputs
base_inputs <- c("month", "nearby_waiting", "nearby_fast_share")

#' Read the model table, always in the same order
#'
#' A random forest picks reports by their position, so a new order would
#' change its results a little.
#'
#' @param con A database connection.
read_model_table <- function(con) {
  dbGetQuery(con, "SELECT * FROM model_table ORDER BY sr_number")
}

#' Add the columns the models use
#'
#' The waiting counts go on a log scale, because the step from 1 report to 2
#' matters more than the step from 101 to 102.
#'
#' @param reports Rows from `model_table`.
#' @return The same rows with the date split up and the counts rescaled.
prepare_inputs <- function(reports) {
  reports |>
    mutate(
      year = year(report_day),
      month = factor(month(report_day), levels = 1:12),
      weekday = factor(wday(report_day, week_start = 1), levels = 1:7),
      origin = if_else(origin %in% main_origins, origin, "Other"),
      origin = factor(origin, levels = c(main_origins, "Other")),
      across(c(nearby_waiting, city_waiting), log1p)
    )
}
