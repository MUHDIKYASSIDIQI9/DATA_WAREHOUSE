BEGIN TRANSACTION READ ONLY;

WITH duplicate_groups AS (
    SELECT
        TRIM(nim) AS nim,
        COUNT(*) AS jumlah,
        COUNT(DISTINCT ROW(
            nama,
            jk_raw,
            tanggal_lahir_raw,
            kota_asal_raw,
            kode_prodi_raw,
            prodi_raw,
            angkatan,
            tanggal_masuk_raw,
            status_raw,
            email_kampus
        )) AS variasi_atribut
    FROM src.mahasiswa
    WHERE NULLIF(TRIM(nim), '') IS NOT NULL
    GROUP BY TRIM(nim)
    HAVING COUNT(*) > 1
)
SELECT
    COUNT(*) AS grup_duplikat,
    COALESCE(SUM(jumlah - 1), 0) AS kelebihan_baris,
    COUNT(*) FILTER (
        WHERE variasi_atribut = 1
    ) AS grup_identik,
    COUNT(*) FILTER (
        WHERE variasi_atribut > 1
    ) AS grup_berbeda,
    MAX(jumlah) AS maksimum_baris_per_nim
FROM duplicate_groups;

COMMIT;
