SELECT year_month, ticker
FROM {{ source('stock_data', 'monthly_revenue') }}
WHERE REGEXP_CONTAINS(REPLACE(ticker, ' ', ''), r'合計|總計|小計')
