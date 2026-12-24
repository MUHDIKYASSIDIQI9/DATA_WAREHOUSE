BEGIN TRANSACTION READ ONLY;

WITH identifiers AS (
    SELECT 'KRS' AS fact,
           krs_id::text AS identifier
    FROM src.krs

    UNION ALL

    SELECT 'Penilaian', nilai_id::text
    FROM src.nilai

    UNION ALL

    SELECT 'Aktivitas LMS', lms_event_id::text
    FROM src.aktivitas_lms

    UNION ALL

    SELECT 'Kelulusan', kelulusan_id::text
    FROM src.kelulusan
),
normalized AS (
    SELECT
        fact,
        NULLIF(TRIM(identifier), '') AS identifier
    FROM identifiers
)
SELECT
    fact,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE identifier IS NULL
    ) AS identifier_kosong,
    COUNT(DISTINCT identifier) AS identifier_unik,
    COUNT(identifier)
        - COUNT(DISTINCT identifier)
        AS kelebihan_identifier
FROM normalized
GROUP BY fact
ORDER BY fact;

COMMIT;
