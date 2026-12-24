BEGIN TRANSACTION READ ONLY;

WITH domains AS (
    SELECT 'prodi_raw' AS atribut,
           prodi_raw AS nilai
    FROM src.mahasiswa

    UNION ALL

    SELECT 'jk_raw', jk_raw
    FROM src.mahasiswa

    UNION ALL

    SELECT 'status_raw', status_raw
    FROM src.mahasiswa

    UNION ALL

    SELECT 'angkatan', angkatan::text
    FROM src.mahasiswa

    UNION ALL

    SELECT 'term', term
    FROM src.semester

    UNION ALL

    SELECT 'sks', sks::text
    FROM src.mata_kuliah
)
SELECT
    atribut,
    COALESCE(nilai, '[NULL]') AS nilai,
    COUNT(*) AS frekuensi
FROM domains
GROUP BY atribut, nilai
ORDER BY atribut, frekuensi DESC, nilai;

COMMIT;

