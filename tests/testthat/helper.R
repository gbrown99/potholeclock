# testthat runs this file before the tests

library(DBI)
library(tidyverse)

for (file in list.files("../../R", full.names = TRUE)) {
  source(file)
}

# An empty database in memory. It disappears when the connection closes.
new_database <- function() {
  dbConnect(duckdb::duckdb())
}

# Runs SQL files by number, so 3:4 runs 03 and then 04
run_sql_files <- function(con, numbers) {
  for (path in list.files("../../sql", full.names = TRUE)[numbers]) {
    run_sql_file(con, path)
  }
}

# One made-up report. Every column is text, as in the real download.
# Anything in `...` replaces a default, such as status = "Canceled".
raw_report <- function(id, created, closed = NA_character_, ...) {
  tibble(
    sr_number = id,
    created_date = created,
    closed_date = closed,
    status = "Completed",
    duplicate = "false",
    origin = "Phone Call",
    street_address = "100 N Main St",
    latitude = "41.881",
    longitude = "-87.631"
  ) |>
    mutate(...)
}

# Made-up reports where a good record nearby makes a quick fix more likely
made_up_reports <- function() {
  set.seed(1)
  tibble(
    nearby_fast_share = runif(400),
    nearby_waiting = runif(400, 0, 5),
    fixed_in_week = runif(400) < nearby_fast_share,
    days_to_close = if_else(fixed_in_week, 3, 30)
  )
}

# One report with a bad record nearby, then one with a good record
bad_then_good <- tibble(
  nearby_fast_share = c(0.1, 0.9),
  nearby_waiting = 2
)
