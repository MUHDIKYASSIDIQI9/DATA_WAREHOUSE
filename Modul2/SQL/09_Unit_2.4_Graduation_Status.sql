BEGIN TRANSACTION READ ONLY;

SELECT
    COALESCE(
        NULLIF(TRIM(status_tepat_waktu::text), ''),
        '[MISSING]'
    ) AS status_raw,
    COUNT(*) AS total_baris,
    COUNT(DISTINCT TRIM(nim)) AS mahasiswa_unik
FROM src.kelulusan
GROUP BY 1
ORDER BY total_baris DESC;

COMMIT;
