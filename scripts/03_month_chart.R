# Draws the first chart: the share fixed within a week, by month

library(DBI)
library(tidyverse)
source("R/database.R")
source("R/charts.R")

con <- open_database()
by_month <- dbGetQuery(con, "
  SELECT
    month(report_day) AS month,
    count(*) AS reports,
    avg(CASE WHEN fixed_in_week THEN 1.0 ELSE 0.0 END) AS share
  FROM reports
  WHERE report_day BETWEEN DATE '2020-01-01' AND DATE '2024-12-31'
  GROUP BY month(report_day)
  ORDER BY month(report_day)
")
dbDisconnect(con)

print(by_month)
ggsave(
  "figures/by_month.png", month_chart(by_month),
  width = 7.5, height = 4.2, dpi = 200, create.dir = TRUE
)
