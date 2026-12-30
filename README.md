# potholeclock

When someone in Chicago reports a pothole, how likely is it to be fixed within
a week? This R project answers that with public data and a model that only uses
what was known on the day.

I tested the model on 31,651 reports from 2026 that it had never seen. It was
right 69% of the time. The best simple guess, saying no to every report, was
right 65% of the time.

![Share of potholes fixed within a week by month, from 71% in January to 20% in June](figures/by_month.png)

The [full report](https://gbrown99.github.io/potholeclock/) shows how the model
was chosen, where it does badly and what its limits are.

## How it works

1. `scripts/01_download.R` downloads pothole reports, repairs and weather.
2. `scripts/02_build_database.R` loads them into DuckDB and runs the files in
   `sql/` in order. They clean the reports and count how many were waiting
   nearby each morning.
3. `scripts/03_month_chart.R` draws the chart above.
4. `scripts/04_choose_model.R` trains the models on 2020 to 2024 and compares
   them on 2025.
5. `scripts/05_predict_days.R` checks how well the number of days can be
   predicted.
6. `scripts/06_final_test.R` tests the chosen model on 2026.

The model is a logistic regression with three inputs: the month, how many
reports were waiting nearby, and how quickly recent reports nearby were closed.

The functions are in `R/`, and their tests are in `tests/`. GitHub runs the
tests on every push.

## Run it yourself

You need [R](https://cran.r-project.org/) and less than 1 GB of disk space. I
used R 4.6.1. Open `potholeclock.Rproj` in
[RStudio](https://posit.co/download/rstudio-desktop/) and run this in the
console:

```r
renv::restore()
source("run_all.R")
```

The first line installs the packages. The second downloads the data and runs
every step. To build the report again, open `index.qmd` and click Render.

To run only the tests, use `testthat::test_dir("tests/testthat")`.

The city updates its data every day, so your numbers will be slightly
different.

## Limits

- In 2026 the model was too optimistic. When it gave a chance above 50%, the
  average was 68%, but only 56% of those potholes were fixed within a week.
- Reports closed within an hour are left out, because they look like repairs
  that were already done when someone typed them in.
- Closed doesn't always mean patched.
- The model only knows what earlier years looked like. If the city gets faster
  or slower, the chances will be off.

## Data and earlier work

The data comes from the [City of Chicago][reports] and [NOAA][weather]. The
report has the full sources and the city's notice about its data.

Two earlier projects look at a similar question with reports from 2018 and
before. [One][days] predicts the number of days, and [the other][week] predicts
whether the city responds within a week. This one uses reports from after the
city changed its 311 system in December 2018, and looks at what was happening
near each pothole.

The code is under the [MIT license](LICENSE).

[reports]: https://data.cityofchicago.org/d/v6vf-nfxy
[weather]: https://doi.org/10.7289/V5D21VHZ
[days]: https://github.com/butterpho/Chicago-pothole-repair-prediction
[week]: https://github.com/JiajiaFeng18/Chicago-311-Pothole-Service-Prediction
