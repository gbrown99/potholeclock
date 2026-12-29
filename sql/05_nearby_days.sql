-- The same as city_days, inside map squares about 2 km wide.
CREATE OR REPLACE TABLE nearby_days AS
WITH daily AS (
  SELECT
    square_row,
    square_col,
    day,
    sum(change) AS change,
    sum(closed) AS closed,
    sum(fast) AS fast
  FROM changes
  GROUP BY square_row, square_col, day
)
SELECT
  square_row,
  square_col,
  day,
  coalesce(sum(change) OVER earlier, 0) AS nearby_waiting,
  sum(fast) OVER last_60 / nullif(sum(closed) OVER last_60, 0)
    AS nearby_fast_share
FROM daily
WINDOW
  earlier AS (
    PARTITION BY square_row, square_col
    ORDER BY day
    ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING
  ),
  last_60 AS (
    PARTITION BY square_row, square_col
    ORDER BY day
    RANGE BETWEEN INTERVAL 60 DAYS PRECEDING AND INTERVAL 1 DAYS PRECEDING
  );
