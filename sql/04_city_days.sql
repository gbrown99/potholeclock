-- What was known across the city on the morning of each day.
-- Both windows stop the day before, so nothing from the day itself counts.
CREATE OR REPLACE TABLE city_days AS
WITH daily AS (
  SELECT
    day,
    sum(change) AS change,
    sum(closed) AS closed,
    sum(fast) AS fast
  FROM changes
  GROUP BY day
)
SELECT
  day,
  coalesce(sum(change) OVER earlier, 0) AS city_waiting,
  sum(fast) OVER last_60 / nullif(sum(closed) OVER last_60, 0)
    AS city_fast_share
FROM daily
WINDOW
  earlier AS (
    ORDER BY day
    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
  ),
  last_60 AS (
    ORDER BY day
    RANGE BETWEEN INTERVAL 60 DAYS PRECEDING AND INTERVAL 1 DAYS PRECEDING
  );
