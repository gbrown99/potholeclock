# Checks how well the number of days can be predicted, on 2025

library(DBI)
library(tidyverse)
for (file in list.files("R", full.names = TRUE)) {
  source(file)
}

con <- open_database()
reports <- prepare_inputs(read_model_table(con))
dbDisconnect(con)

closed <- filter(reports, !is.na(days_to_close))
train <- filter(closed, year <= 2024)
check <- filter(closed, year == 2025)

usual_days <- predict_guess(fit_guess(train), check)$days
model_days <- predict_days(fit_days(train, base_inputs), check)

days <- tibble(
  model = c("Usual for that month", "Regression: month and nearby"),
  average_miss = c(
    average_miss(usual_days, check$days_to_close),
    average_miss(model_days, check$days_to_close)
  )
)
write_csv(days, "results/days_2025.csv")
print(days)
