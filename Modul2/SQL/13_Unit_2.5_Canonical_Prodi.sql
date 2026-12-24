BEGIN TRANSACTION READ ONLY;

WITH students AS (
    SELECT DISTINCT
        TRIM(nim::text) AS nim,
        TRIM(prodi_raw::text) AS prodi_raw,
        UPPER(TRIM(kode_prodi_raw::text)) AS kode
    FROM src.mahasiswa
)
SELECT
    s.prodi_raw,
    s.kode AS kode_normalisasi,
    r.nama_prodi AS canonical_prodi,
    COUNT(*) AS frekuensi
FROM students s
LEFT JOIN src.program_studi r
    ON s.kode = UPPER(TRIM(r.kode_prodi::text))
GROUP BY 1, 2, 3
ORDER BY 3, 1, 2;

COMMIT;
