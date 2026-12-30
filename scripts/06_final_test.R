# The final test, on 2026. Changing the model after seeing these results would
# spoil the test.

library(DBI)
library(tidyverse)
for (file in list.files("R", full.names = TRUE)) {
  source(file)
}

con <- open_database()
reports <- prepare_inputs(read_model_table(con))
dbDisconnect(con)

# Reports from the last 7 days have no answer yet, so they're left out
train <- filter(reports, year <= 2025)
test <- filter(reports, year == 2026, !is.na(fixed_in_week))
happened <- test$fixed_in_week

# The chance of a fix within a week
guess <- predict_guess(fit_guess(train), test)
chance <- predict_chosen(fit_chosen(train), test)
scores <- bind_rows(
  score_chances("Same chance for every report", guess$overall, happened),
  score_chances("Usual for that month", guess$chance, happened),
  score_chances("Chosen model", chance, happened)
)

# Do the chances come true, and where does the model do worst?
bands <- compare_bands(chance, happened)
results <- mutate(test, guess = guess$chance, chance = chance)
groups <- bind_rows(
  score_groups(results, "month"),
  score_groups(results, "origin"),
  score_groups(results, "has_repair")
)

# The number of days, for January to June. Slow repairs from later months
# may not be finished yet.
early <- filter(test, report_day < as.Date("2026-07-01"))
closed <- filter(early, !is.na(days_to_close))
usual_days <- predict_guess(fit_guess(train), closed)$days
days_model <- fit_days(filter(train, !is.na(days_to_close)), base_inputs)
model_days <- predict_days(days_model, closed)
days <- tibble(
  model = c("Usual for that month", "Regression: month and nearby"),
  average_miss = c(
    average_miss(usual_days, closed$days_to_close),
    average_miss(model_days, closed$days_to_close)
  ),
  still_open = nrow(early) - nrow(closed)
)

# Save and show the results
write_csv(scores, "results/final_scores.csv")
write_csv(bands, "results/final_bands.csv")
write_csv(groups, "results/final_groups.csv")
write_csv(days, "results/final_days.csv")
ggsave(
  "figures/calibration.png", calibration_chart(bands),
  width = 6, height = 5, dpi = 200, create.dir = TRUE
)
message("Tested on ", format(nrow(test), big.mark = ","), " reports")
print(scores)
print(days)
