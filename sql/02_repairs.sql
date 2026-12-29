-- One row per address and day with a listed repair.
-- The two sources disagree by about a second, so times can't be matched.
CREATE OR REPLACE TABLE repairs AS
SELECT DISTINCT
  upper(trim(address)) AS address,
  CAST(request_date AS DATE) AS report_day
FROM raw_repairs;
