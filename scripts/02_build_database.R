# Builds the database from the raw files. Safe to run again at any time.

library(DBI)
source("R/database.R")

con <- open_database()

load_csv(con, "raw_reports", "data-raw/reports_*.csv")
load_csv(con, "raw_repairs", "data-raw/repairs.csv")
load_csv(con, "raw_weather", "data-raw/weather.csv")

# Each file in sql/ makes one table. The number in its name sets the order.
for (path in list.files("sql", full.names = TRUE)) {
  run_sql_file(con, path)
}

# Stop if the cleaned table breaks a rule
checks <- dbGetQuery(con, "
  SELECT
    count(*) - count(DISTINCT sr_number) AS repeated,
    count(*) FILTER (WHERE days_to_close <= 1.0 / 24) AS too_quick
  FROM reports
")
stopifnot(checks$repeated == 0, checks$too_quick == 0)

# Show how many rows each table has
for (table in sort(dbListTables(con))) {
  rows <- dbGetQuery(con, paste("SELECT count(*) AS n FROM", table))$n
  message(table, ": ", format(rows, big.mark = ","), " rows")
}

dbDisconnect(con)
