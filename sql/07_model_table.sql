-- One row per report since 2020: what was known that morning, and what
-- happened next. has_repair is only for checking, never for predicting.
CREATE OR REPLACE TABLE model_table AS
SELECT
  r.sr_number,
  r.report_day,
  r.origin,
  c.city_waiting,
  c.city_fast_share,
  n.nearby_waiting,
  coalesce(n.nearby_fast_share, c.city_fast_share) AS nearby_fast_share,
  w.freeze_days,
  w.precipitation_mm,
  w.snow_mm,
  w.mean_temp,
  p.address IS NOT NULL AS has_repair,
  r.days_to_close,
  r.fixed_in_week
FROM reports AS r
JOIN city_days AS c
  ON c.day = r.report_day
JOIN nearby_days AS n
  ON n.day = r.report_day
  AND n.square_row = r.square_row
  AND n.square_col = r.square_col
LEFT JOIN weather_days AS w
  ON w.day = r.report_day
LEFT JOIN repairs AS p
  ON p.address = r.address
  AND p.report_day = r.report_day
WHERE r.report_day >= DATE '2020-01-01';
