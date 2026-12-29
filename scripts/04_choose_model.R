# Compares models on 2025, a year none of them has learned from. 2026 is saved
# for the final test.
#
# The rule: take the lowest Brier score, unless a simpler model is within 0.002
# of it.

library(DBI)
library(tidyverse)
for (file in list.files("R", full.names = TRUE)) {
  source(file)
}

con <- open_database()
reports <- prepare_inputs(read_model_table(con))
dbDisconnect(con)

train <- filter(reports, year <= 2024)
check <- filter(reports, year == 2025)
happened <- check$fixed_in_week

# Two simple guesses
guess <- predict_guess(fit_guess(train), check)
scores <- bind_rows(
  score_chances("Same chance for every report", guess$overall, happened),
  score_chances("Usual for that month", guess$chance, happened)
)

# Regressions: three basic inputs, then one extra group at a time
weather <- c("freeze_days", "precipitation_mm", "snow_mm", "mean_temp")
citywide <- c("city_waiting", "city_fast_share")
candidates <- list(
  "Regression: month and nearby" = base_inputs,
  "Regression + weekday and how reported" = c(base_inputs, "weekday", "origin"),
  "Regression + recent weather" = c(base_inputs, weather),
  "Regression + citywide counts" = c(base_inputs, citywide)
)
for (name in names(candidates)) {
  model <- fit_regression(train, candidates[[name]])
  chance <- predict_regression(model, check)
  scores <- bind_rows(scores, score_chances(name, chance, happened))
}

# A random forest with every input
every_input <- unique(unlist(candidates))
forest <- fit_forest(train, every_input)
chance <- predict_forest(forest, check)
scores <- bind_rows(
  scores, score_chances("Random forest: every input", chance, happened)
)

# Save and show the comparison
dir.create("results", showWarnings = FALSE)
write_csv(scores, "results/scores_2025.csv")
print(scores)
