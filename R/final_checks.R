# Looking closer at the final test

#' Compare the predicted chances with what happened, in ten bands
#'
#' @inheritParams share_right
#' @return One row per band, such as every report given 70% to 80%.
compare_bands <- function(chance, happened) {
  tibble(chance, happened) |>
    mutate(band = cut(chance, seq(0, 1, by = 0.1), include.lowest = TRUE)) |>
    group_by(band) |>
    summarise(
      reports = n(),
      predicted = mean(chance),
      actual = mean(happened)
    )
}

#' Score the model separately for each group of reports
#'
#' @param results Tested reports with their `guess` and `chance`.
#' @param column The column to group by, such as "month".
score_groups <- function(results, column) {
  results |>
    group_by(group = .data[[column]]) |>
    summarise(
      reports = n(),
      share_fixed = mean(fixed_in_week),
      guess_right = share_right(guess, fixed_in_week),
      model_right = share_right(chance, fixed_in_week)
    ) |>
    # Turned into text last, so the months stay in calendar order
    mutate(split_by = column, group = as.character(group), .before = 1)
}
