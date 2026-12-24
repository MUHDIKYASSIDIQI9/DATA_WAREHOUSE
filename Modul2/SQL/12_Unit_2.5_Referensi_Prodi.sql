BEGIN TRANSACTION READ ONLY;

WITH reference AS (
    SELECT DISTINCT
        UPPER(TRIM(kode_prodi::text)) AS kode,
        nama_prodi
    FROM src.program_studi
),
students AS (
    SELECT DISTINCT
        TRIM(nim::text) AS nim,
        UPPER(TRIM(kode_prodi_raw::text)) AS kode,
        prodi_raw
    FROM src.mahasiswa
)
SELECT
    COUNT(*) AS total_record_unik,
    COUNT(*) FILTER (
        WHERE NULLIF(s.kode, '') IS NULL
    ) AS kode_kosong,
    COUNT(*) FILTER (
        WHERE EXISTS (
            SELECT 1 FROM reference r
            WHERE r.kode = s.kode
        )
    ) AS kode_match,
    COUNT(*) FILTER (
        WHERE NOT EXISTS (
            SELECT 1 FROM reference r
            WHERE r.kode = s.kode
        )
    ) AS kode_tidak_match
FROM students s;

COMMIT;
