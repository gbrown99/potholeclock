# testthat runs this file before the tests

library(tidyverse)

for (file in list.files("../../R", full.names = TRUE)) {
  source(file)
}
