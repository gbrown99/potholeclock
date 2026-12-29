# Downloads the raw data into data-raw/. Takes a minute or two.

source("R/download.R")

options(timeout = 600) # R gives up after 60 seconds unless told otherwise

for (year in 2019:2026) {
  download_once(
    build_reports_url(year),
    paste0("data-raw/reports_", year, ".csv")
  )
}
download_once(build_repairs_url(), "data-raw/repairs.csv")
download_once(build_weather_url(), "data-raw/weather.csv")
