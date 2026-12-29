# Opening the database and filling it

#' Open the project's database, creating it the first time
#'
#' @param path Where the database file lives.
#' @return A database connection. Close it with `dbDisconnect()`.
open_database <- function(path = "data/potholes.duckdb") {
  dir.create(dirname(path), showWarnings = FALSE)
  dbConnect(duckdb::duckdb(), dbdir = path)
}

#' Load CSV files into a table
#'
#' Every column stays text. The SQL files decide the types, so a strange
#' value causes an error there and can't slip through unnoticed.
#'
#' @param con A database connection.
#' @param table The name of the table to make.
#' @param files One path. A `*` matches several files.
load_csv <- function(con, table, files) {
  dbExecute(con, paste0(
    "CREATE OR REPLACE TABLE ", table, " AS ",
    "SELECT * FROM read_csv('", files, "', header = true, all_varchar = true)"
  ))
}

#' Run one SQL file
#'
#' @param con A database connection.
#' @param path The SQL file. It should hold one statement.
run_sql_file <- function(con, path) {
  dbExecute(con, readr::read_file(path))
}
