# Raw data

`scripts/01_download.R` saves these files here. Git ignores them because they
are large and anyone can download them again.

- `reports_2019.csv` to `reports_2026.csv`: pothole reports from
  [Chicago 311 requests][reports]
- `repairs.csv`: finished repairs from [Potholes Patched][repairs]
- `weather.csv`: daily weather at O'Hare airport (station USW00094846) from
  [NOAA][weather]

Downloaded on December 29, 2026. The city updates its data every day, so a
later download will give slightly different numbers.

[reports]: https://data.cityofchicago.org/d/v6vf-nfxy
[repairs]: https://data.cityofchicago.org/d/wqdh-9gek
[weather]: https://doi.org/10.7289/V5D21VHZ
