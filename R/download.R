# Where the data comes from and how to download it

city_api <- "https://data.cityofchicago.org/resource/"

#' Build the address for one year of pothole reports
#'
#' @param year A year, such as 2024.
#' @return A web address.
build_reports_url <- function(year) {
  query <- paste0(
    "$select=sr_number,created_date,closed_date,status,duplicate,",
    "origin,street_address,latitude,longitude",
    "&$where=sr_type='Pothole in Street Complaint'",
    " and created_date>='", year, "-01-01'",
    " and created_date<'", year + 1, "-01-01'",
    "&$limit=200000"
  )
  URLencode(paste0(city_api, "v6vf-nfxy.csv?", query))
}

#' Build the address for every finished repair
build_repairs_url <- function() {
  paste0(
    city_api, "wqdh-9gek.csv",
    "?$select=address,request_date&$limit=400000"
  )
}

#' Build the address for daily weather at O'Hare airport
build_weather_url <- function() {
  paste0(
    "https://www.ncei.noaa.gov/access/services/data/v1",
    "?dataset=daily-summaries&stations=USW00094846",
    "&startDate=2019-01-01&endDate=2026-12-31",
    "&dataTypes=TMAX,TMIN,PRCP,SNOW&units=metric&format=csv"
  )
}

#' Download a file unless it's already there
#'
#' The download goes to a temporary name first, so a broken connection
#' can't leave half a file behind.
#'
#' @param url Where to download from.
#' @param path Where to save the file.
#' @return The path, invisibly.
download_once <- function(url, path) {
  if (file.exists(path)) {
    message("Already have ", path)
    return(invisible(path))
  }
  partial <- paste0(path, ".part")
  download.file(url, partial, mode = "wb", quiet = TRUE)
  file.rename(partial, path)
  message("Saved ", path)
  invisible(path)
}
