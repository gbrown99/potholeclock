# One look for every chart

theme_potholes <- function() {
  theme_minimal(base_size = 13) +
    theme(
      plot.title = element_text(face = "bold", colour = "#191919"),
      plot.title.position = "plot",
      plot.subtitle = element_text(
        colour = "#666666", margin = margin(b = 12)
      ),
      axis.text = element_text(colour = "#666666"),
      axis.title = element_text(colour = "#666666"),
      panel.grid.minor = element_blank(),
      panel.grid.major = element_line(colour = "#e7e7e7", linewidth = 0.3)
    )
}

#' Columns for the share fixed within a week, by month
#'
#' @param by_month One row per month, with `month` (1 to 12) and `share`.
month_chart <- function(by_month) {
  # Label only the highest and lowest months
  labelled <- filter(by_month, share %in% range(share))

  ggplot(by_month, aes(month, share)) +
    geom_col(fill = "#257de0", width = 0.5) +
    geom_text(
      aes(label = scales::percent(share, accuracy = 1)),
      data = labelled, colour = "#191919", vjust = -0.6
    ) +
    scale_x_continuous(breaks = 1:12, labels = month.abb) +
    scale_y_continuous(
      breaks = c(0, 0.5, 1), labels = scales::percent,
      limits = c(0, 1), expand = c(0, 0)
    ) +
    labs(
      title = "Potholes reported in winter get fixed faster",
      subtitle = "Share fixed within a week, by month reported, 2020 to 2024",
      x = NULL, y = NULL
    ) +
    theme_potholes() +
    theme(panel.grid.major.x = element_blank())
}

#' Dots for the predicted chance against what happened
#'
#' @param bands The result of `compare_bands()`.
calibration_chart <- function(bands) {
  ggplot(bands, aes(predicted, actual)) +
    geom_abline(linetype = "dashed", colour = "#666666") +
    geom_point(aes(size = reports), colour = "#257de0") +
    scale_size_area(max_size = 7, guide = "none") +
    scale_x_continuous(labels = scales::percent, limits = c(0, 1)) +
    scale_y_continuous(labels = scales::percent, limits = c(0, 1)) +
    labs(
      title = "Do the chances come true?",
      subtitle = paste0(
        "Each dot is a group of reports given a similar chance.\n",
        "Bigger dots have more reports.\n",
        "On the dashed line, the chances are exactly right."
      ),
      x = "Chance the model gave", y = "Share fixed within a week"
    ) +
    theme_potholes()
}
