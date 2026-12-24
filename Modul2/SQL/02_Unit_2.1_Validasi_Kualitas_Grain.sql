BEGIN TRANSACTION READ ONLY;

WITH missing_keys AS (
    SELECT 'KRS' AS proses, COUNT(*) AS jumlah
    FROM src.krs
    WHERE NULLIF(TRIM(nim), '') IS NULL
       OR NULLIF(TRIM(kode_mk), '') IS NULL
       OR NULLIF(TRIM(semester_id), '') IS NULL

    UNION ALL

    SELECT 'Penilaian', COUNT(*)
    FROM src.nilai
    WHERE NULLIF(TRIM(nim), '') IS NULL
       OR NULLIF(TRIM(kode_mk), '') IS NULL
       OR NULLIF(TRIM(semester_id), '') IS NULL

    UNION ALL

    SELECT 'Aktivitas LMS', COUNT(*)
    FROM src.aktivitas_lms
    WHERE NULLIF(TRIM(lms_event_id), '') IS NULL

    UNION ALL

    SELECT 'Kelulusan', COUNT(*)
    FROM src.kelulusan
    WHERE NULLIF(TRIM(nim), '') IS NULL
),
duplicates AS (
    SELECT 'KRS' AS proses,
        COUNT(DISTINCT (
            kelas, status_krs,
            tanggal_ambil_raw, sumber_sistem
        )) AS variasi
    FROM src.krs
    GROUP BY nim, kode_mk, semester_id
    HAVING COUNT(*) > 1

    UNION ALL

    SELECT 'Penilaian',
        COUNT(DISTINCT (
            nilai_angka, nilai_huruf,
            status_lulus, tanggal_input_raw
        ))
    FROM src.nilai
    GROUP BY nim, kode_mk, semester_id
    HAVING COUNT(*) > 1

    UNION ALL

    SELECT 'Aktivitas LMS',
        COUNT(DISTINCT (
            nim, kode_mk, semester_id,
            waktu_event, tipe_event,
            durasi_menit, skor_kuis, platform
        ))
    FROM src.aktivitas_lms
    GROUP BY lms_event_id
    HAVING COUNT(*) > 1

    UNION ALL

    SELECT 'Kelulusan',
        COUNT(DISTINCT (
            tanggal_lulus_raw, ipk_final,
            masa_studi_bulan, predikat,
            status_tepat_waktu
        ))
    FROM src.kelulusan
    GROUP BY nim
    HAVING COUNT(*) > 1
)
SELECT
    m.proses,
    m.jumlah AS grain_kosong,
    COUNT(d.variasi) FILTER (
        WHERE d.variasi = 1
    ) AS grup_atribut_identik,
    COUNT(d.variasi) FILTER (
        WHERE d.variasi > 1
    ) AS grup_atribut_berbeda
FROM missing_keys m
LEFT JOIN duplicates d ON m.proses = d.proses
GROUP BY m.proses, m.jumlah
ORDER BY m.proses;

COMMIT;
