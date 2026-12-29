-- Weather in the days before each day, never the day itself.
CREATE OR REPLACE TABLE weather_days AS
WITH typed AS (
  SELECT
    CAST("DATE" AS DATE) AS day,
    CAST(PRCP AS DOUBLE) AS precipitation,
    CAST(SNOW AS DOUBLE) AS snow,
    CAST(TMAX AS DOUBLE) AS high,
    CAST(TMIN AS DOUBLE) AS low
  FROM raw_weather
)
SELECT
  day,
  sum(CASE WHEN low < 0 AND high > 0 THEN 1 ELSE 0 END) OVER last_28
    AS freeze_days,
  sum(precipitation) OVER last_7 AS precipitation_mm,
  sum(snow) OVER last_7 AS snow_mm,
  avg((low + high) / 2) OVER last_7 AS mean_temp
FROM typed
WINDOW
  last_28 AS (
    ORDER BY day
    RANGE BETWEEN INTERVAL 28 DAYS PRECEDING AND INTERVAL 1 DAYS PRECEDING
  ),
  last_7 AS (
    ORDER BY day
    RANGE BETWEEN INTERVAL 7 DAYS PRECEDING AND INTERVAL 1 DAYS PRECEDING
  );
