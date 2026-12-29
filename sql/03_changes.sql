-- Two rows per report: +1 on the day it came in, -1 on the day it closed.
CREATE OR REPLACE TABLE changes AS
SELECT
  report_day AS day,
  square_row,
  square_col,
  1 AS change,
  0 AS closed,
  0 AS fast
FROM reports
UNION ALL
SELECT
  closed_day,
  square_row,
  square_col,
  -1,
  1,
  CASE WHEN days_to_close <= 7 THEN 1 ELSE 0 END
FROM reports
WHERE closed_day IS NOT NULL;
