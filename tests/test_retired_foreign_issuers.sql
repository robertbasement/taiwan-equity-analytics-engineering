WITH history AS (
  SELECT *, COUNT(*) OVER (PARTITION BY ticker) AS copies
  FROM {{ ref('retired_foreign_issuers') }}
)
SELECT h.ticker
FROM history h
LEFT JOIN {{ ref('dim_security_master') }} current_ref USING (ticker)
LEFT JOIN {{ ref('int_v1_fundamental_eligibility') }} e ON e.ticker = h.ticker
WHERE h.copies != 1 OR h.ticker IS NULL OR h.source_as_of_date IS NULL
   OR NOT COALESCE(REGEXP_CONTAINS(h.source_sha256, r'^[0-9a-f]{64}$'), FALSE)
   OR (current_ref.ticker IS NULL AND e.ticker IS NOT NULL AND
       (e.is_v1_fundamental_eligible IS DISTINCT FROM FALSE
        OR e.issuer_origin IS DISTINCT FROM 'FOREIGN_REGISTERED'
        OR e.ineligibility_reason IS DISTINCT FROM 'FOREIGN_REGISTERED'))
