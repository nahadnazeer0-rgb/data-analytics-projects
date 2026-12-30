-- Keep rows where group and page match, then the first visit per user
DROP TABLE IF EXISTS ab_clean;
CREATE TABLE ab_clean AS
WITH ranked AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY user_id ORDER BY timestamp) AS rn
  FROM ab_data
  WHERE ("group" = 'control'   AND landing_page = 'old_page')
     OR ("group" = 'treatment' AND landing_page = 'new_page')
)
SELECT user_id, timestamp, "group", landing_page, converted
FROM ranked
WHERE rn = 1;
