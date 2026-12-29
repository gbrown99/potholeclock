-- One row per real report, with how long it took to close.
-- Leaves out duplicates, cancelled reports, and reports closed within an
-- hour, which look like finished repairs being typed in afterwards.
CREATE OR REPLACE TABLE reports AS
WITH typed AS (
  SELECT
    sr_number,
    CAST(created_date AS TIMESTAMP) AS created_at,
    CAST(closed_date AS TIMESTAMP) AS closed_at,
    origin,
    upper(trim(street_address)) AS address,
    CAST(floor(CAST(latitude AS DOUBLE) / 0.02) AS INTEGER) AS square_row,
    CAST(floor(CAST(longitude AS DOUBLE) / 0.025) AS INTEGER) AS square_col
  FROM raw_reports
  WHERE duplicate = 'false'
    AND status <> 'Canceled'
),
newest AS (
  SELECT max(created_at) AS newest_report
  FROM typed
)
SELECT
  sr_number,
  CAST(created_at AS DATE) AS report_day,
  CAST(closed_at AS DATE) AS closed_day,
  origin,
  address,
  square_row,
  square_col,
  date_diff('second', created_at, closed_at) / 86400.0 AS days_to_close,
  -- Reports from the last 7 days get no answer yet
  CASE
    WHEN created_at + INTERVAL 7 DAY <= newest_report
      THEN coalesce(closed_at <= created_at + INTERVAL 7 DAY, FALSE)
  END AS fixed_in_week
FROM typed
CROSS JOIN newest
WHERE closed_at IS NULL
  OR closed_at > created_at + INTERVAL 1 HOUR;
