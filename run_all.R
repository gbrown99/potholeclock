# Runs every step in order, from the download to the final test
for (script in list.files("scripts", full.names = TRUE)) {
  message("Running ", script)
  source(script)
}
