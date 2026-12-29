# Measuring how good a set of predicted chances is

#' Share of reports the model gets right
#'
#' A chance above 50% counts as "yes, within a week".
#'
#' @param chance Predicted chances from 0 to 1.
#' @param happened Whether each pothole was fixed within a week.
share_right <- function(chance, happened) {
  mean((chance > 0.5) == happened)
}

#' Brier score: the average squared gap between chance and result
#'
#' 0 is perfect, and always saying 50% scores 0.25.
#'
#' @inheritParams share_right
brier_score <- function(chance, happened) {
  mean((chance - happened)^2)
}

#' Area under the ROC curve
#'
#' Take one report that was fixed in a week and one that wasn't. This is how
#' often the first one got the higher chance. 0.5 is a coin flip.
#'
#' @inheritParams share_right
area_under_curve <- function(chance, happened) {
  yes <- as.numeric(sum(happened))
  no <- as.numeric(sum(!happened))
  ranks <- rank(chance)
  (sum(ranks[happened]) - yes * (yes + 1) / 2) / (yes * no)
}

#' All three scores in one row
#'
#' @param model A name for the row.
#' @inheritParams share_right
score_chances <- function(model, chance, happened) {
  tibble(
    model = model,
    right = share_right(chance, happened),
    brier = brier_score(chance, happened),
    auc = area_under_curve(chance, happened)
  )
}
