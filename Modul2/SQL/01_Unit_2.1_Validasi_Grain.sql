-- UNIT 2.1 - BUSINESS PROCESS & GRAIN
-- Nama : Muh Diky Assidiqi
-- NIM  : 240306052
-- Database: uadw_lab

BEGIN TRANSACTION READ ONLY;

WITH grain_groups AS (
    SELECT
        'KRS' AS proses,
        COUNT(*) AS jumlah
    FROM src.krs
    GROUP BY nim, kode_mk, semester_id

    UNION ALL

    SELECT
        'Penilaian',
        COUNT(*)
    FROM src.nilai
    GROUP BY nim, kode_mk, semester_id

    UNION ALL

    SELECT
        'Aktivitas LMS',
        COUNT(*)
    FROM src.aktivitas_lms
    GROUP BY lms_event_id

    UNION ALL

    SELECT
        'Kelulusan',
        COUNT(*)
    FROM src.kelulusan
    GROUP BY nim
)
SELECT
    proses,
    SUM(jumlah) AS total_baris,
    COUNT(*) AS jumlah_grain,
    COUNT(*) FILTER (
        WHERE jumlah > 1
    ) AS grup_duplikat,
    SUM(jumlah - 1) AS kelebihan_baris,
    MAX(jumlah) AS maksimum_baris_per_grain
FROM grain_groups
GROUP BY proses
ORDER BY proses;

COMMIT;
