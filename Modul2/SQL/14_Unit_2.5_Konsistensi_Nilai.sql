BEGIN TRANSACTION READ ONLY;

WITH grades AS (
    SELECT
        CASE
            WHEN TRIM(nilai_angka::text)
                ~ '^[+-]?[0-9]+([.][0-9]+)?$'
            THEN TRIM(nilai_angka::text)::numeric
        END AS skor,
        COALESCE(
            NULLIF(TRIM(status_lulus::text), ''),
            '[MISSING]'
        ) AS status_raw
    FROM src.nilai
),
classified AS (
    SELECT
        status_raw,
        CASE
            WHEN skor IS NULL
                THEN 'Missing or nonnumeric'
            WHEN skor < 0 OR skor > 100
                THEN 'Invalid domain'
            WHEN skor < 60
                THEN 'Gagal'
            ELSE 'Lulus'
        END AS status_derived
    FROM grades
)
SELECT
    status_raw,
    status_derived,
    COUNT(*) AS jumlah
FROM classified
GROUP BY 1, 2
ORDER BY 1, 2;

COMMIT;
