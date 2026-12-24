BEGIN TRANSACTION READ ONLY;

WITH raw_measures AS (
    SELECT
        'nilai_angka' AS measure,
        nilai_angka::text AS raw_value,
        0::numeric AS min_valid,
        100::numeric AS max_valid
    FROM src.nilai

    UNION ALL

    SELECT
        'durasi_menit',
        durasi_menit::text,
        0::numeric,
        NULL::numeric
    FROM src.aktivitas_lms

    UNION ALL

    SELECT
        'ipk_final',
        ipk_final::text,
        0::numeric,
        4::numeric
    FROM src.kelulusan

    UNION ALL

    SELECT
        'masa_studi_bulan',
        masa_studi_bulan::text,
        1::numeric,
        NULL::numeric
    FROM src.kelulusan
),
parsed AS (
    SELECT *,
        CASE
            WHEN TRIM(raw_value)
                ~ '^[+-]?[0-9]+([.][0-9]+)?$'
            THEN TRIM(raw_value)::numeric
            ELSE NULL
        END AS numeric_value
    FROM raw_measures
)
SELECT
    measure,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(raw_value), '') IS NULL
    ) AS missing,
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(raw_value), '') IS NOT NULL
          AND numeric_value IS NULL
    ) AS non_numeric,
    COUNT(*) FILTER (
        WHERE numeric_value < min_valid
           OR numeric_value > max_valid
    ) AS invalid_domain,
    COUNT(*) FILTER (
        WHERE numeric_value >= min_valid
          AND (
              max_valid IS NULL
              OR numeric_value <= max_valid
          )
    ) AS valid_domain,
    MIN(numeric_value) AS minimum,
    MAX(numeric_value) AS maksimum,
    ROUND(AVG(numeric_value) FILTER (
        WHERE numeric_value >= min_valid
          AND (
              max_valid IS NULL
              OR numeric_value <= max_valid
          )
    ), 4) AS rata_rata_valid
FROM parsed
GROUP BY measure
ORDER BY measure;

COMMIT;
