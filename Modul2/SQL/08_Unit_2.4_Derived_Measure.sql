BEGIN TRANSACTION READ ONLY;

WITH parsed AS (
    SELECT
        CASE
            WHEN TRIM(nilai_angka::text)
                ~ '^[+-]?[0-9]+([.][0-9]+)?$'
            THEN TRIM(nilai_angka::text)::numeric
            ELSE NULL
        END AS skor
    FROM src.nilai
)
SELECT
    COUNT(*) AS total_nilai,
    COUNT(*) FILTER (
        WHERE skor BETWEEN 0 AND 100
    ) AS nilai_valid,
    COUNT(*) FILTER (
        WHERE skor IS NULL
           OR skor < 0 OR skor > 100
    ) AS nilai_invalid,
    COUNT(*) FILTER (
        WHERE skor >= 0 AND skor < 60
    ) AS nilai_gagal,
    COUNT(*) FILTER (
        WHERE skor BETWEEN 60 AND 100
    ) AS nilai_lulus,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE skor >= 0 AND skor < 60
        )
        / NULLIF(COUNT(*) FILTER (
            WHERE skor BETWEEN 0 AND 100
        ), 0),
        4
    ) AS failure_rate_pct,
    ROUND(AVG(skor) FILTER (
        WHERE skor BETWEEN 0 AND 100
    ), 4) AS mean_valid_score
FROM parsed;

COMMIT;
