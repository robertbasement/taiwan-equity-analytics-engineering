{{ config(severity='warn') }}

-- Include newly traded stocks even before their first financial statements.
WITH prices AS (
  SELECT date, ticker
  FROM {{ ref('mart_factor_research_daily') }}
)
SELECT DISTINCT p.date, p.ticker
FROM prices p
LEFT JOIN {{ ref('dim_security_master') }} s USING (ticker)
WHERE p.date = (SELECT MAX(date) FROM prices)
  AND REGEXP_CONTAINS(p.ticker, r'^[1-9][0-9]{3}$')
  AND s.ticker IS NULL
