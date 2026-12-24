BEGIN TRANSACTION READ ONLY;

WITH attributes AS (
    SELECT 'mahasiswa.prodi_raw' AS atribut,
           prodi_raw AS nilai
    FROM src.mahasiswa

    UNION ALL

    SELECT 'mahasiswa.kode_prodi_raw', kode_prodi_raw
    FROM src.mahasiswa

    UNION ALL

    SELECT 'mahasiswa.jk_raw', jk_raw
    FROM src.mahasiswa

    UNION ALL

    SELECT 'mahasiswa.status_raw', status_raw
    FROM src.mahasiswa

    UNION ALL

    SELECT 'mahasiswa.angkatan', angkatan::text
    FROM src.mahasiswa

    UNION ALL

    SELECT 'mahasiswa.kota_asal_raw', kota_asal_raw
    FROM src.mahasiswa

    UNION ALL

    SELECT 'mata_kuliah.sks', sks::text
    FROM src.mata_kuliah

    UNION ALL

    SELECT 'mata_kuliah.kategori', kategori
    FROM src.mata_kuliah

    UNION ALL

    SELECT 'semester.term', term
    FROM src.semester

    UNION ALL

    SELECT 'program_studi.fakultas', fakultas
    FROM src.program_studi
)
SELECT
    atribut,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(nilai), '') IS NULL
    ) AS missing,
    COUNT(DISTINCT NULLIF(TRIM(nilai), ''))
        AS variasi_raw,
    COUNT(DISTINCT NULLIF(LOWER(TRIM(nilai)), ''))
        AS variasi_normalisasi
FROM attributes
GROUP BY atribut
ORDER BY atribut;

COMMIT;

