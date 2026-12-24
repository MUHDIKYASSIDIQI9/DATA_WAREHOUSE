BEGIN TRANSACTION READ ONLY;

WITH source_keys AS (
    SELECT 'Mahasiswa' AS dimensi, nim AS nk
    FROM src.mahasiswa

    UNION ALL

    SELECT 'Mata Kuliah', kode_mk
    FROM src.mata_kuliah

    UNION ALL

    SELECT 'Program Studi', kode_prodi
    FROM src.program_studi

    UNION ALL

    SELECT 'Semester', semester_id
    FROM src.semester
),
normalized AS (
    SELECT
        dimensi,
        NULLIF(TRIM(nk), '') AS nk
    FROM source_keys
)
SELECT
    dimensi,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE nk IS NULL
    ) AS key_kosong,
    COUNT(DISTINCT nk) AS key_unik,
    COUNT(nk) - COUNT(DISTINCT nk)
        AS kelebihan_key
FROM normalized
GROUP BY dimensi
ORDER BY dimensi;

COMMIT;
