-- 1. Jumlah data setiap dimensi

SELECT
    'dim_date' AS dimensi,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (WHERE date_key <> 0) AS business_rows,
    COUNT(*) FILTER (WHERE date_key = 0) AS unknown_rows
FROM dw.dim_date

UNION ALL

SELECT
    'dim_semester',
    COUNT(*),
    COUNT(*) FILTER (WHERE semester_key <> 0),
    COUNT(*) FILTER (WHERE semester_key = 0)
FROM dw.dim_semester

UNION ALL

SELECT
    'dim_mata_kuliah',
    COUNT(*),
    COUNT(*) FILTER (WHERE mata_kuliah_key <> 0),
    COUNT(*) FILTER (WHERE mata_kuliah_key = 0)
FROM dw.dim_mata_kuliah

UNION ALL

SELECT
    'dim_mahasiswa',
    COUNT(*),
    COUNT(*) FILTER (WHERE mahasiswa_key <> 0),
    COUNT(*) FILTER (WHERE mahasiswa_key = 0)
FROM dw.dim_mahasiswa;


-- 2. Validasi cakupan kalender

SELECT
    MIN(tanggal) FILTER (WHERE date_key <> 0) AS min_date,
    MAX(tanggal) FILTER (WHERE date_key <> 0) AS max_date,
    COUNT(*) FILTER (WHERE date_key <> 0) AS actual_rows,
    (
        SELECT MAX(tanggal_selesai)
             - MIN(tanggal_mulai) + 1
        FROM ref.kalender_akademik
    ) AS expected_rows
FROM dw.dim_date;


-- 3. Validasi natural key

SELECT
    'Mahasiswa' AS dimensi,
    COUNT(*) AS jumlah,
    COUNT(DISTINCT nim) AS distinct_nk
FROM dw.dim_mahasiswa
WHERE mahasiswa_key <> 0 AND is_current

UNION ALL

SELECT
    'Mata Kuliah',
    COUNT(*),
    COUNT(DISTINCT kode_mk)
FROM dw.dim_mata_kuliah
WHERE mata_kuliah_key <> 0

UNION ALL

SELECT
    'Semester',
    COUNT(*),
    COUNT(DISTINCT semester_id)
FROM dw.dim_semester
WHERE semester_key <> 0;


-- 4. Validasi initial SCD

SELECT
    version_number,
    is_current,
    COUNT(*) AS jumlah
FROM dw.dim_mahasiswa
WHERE mahasiswa_key <> 0
GROUP BY version_number, is_current;


-- 5. Validasi multiple current version

SELECT COUNT(*) AS multiple_current_nim
FROM (
    SELECT nim
    FROM dw.dim_mahasiswa
    WHERE mahasiswa_key <> 0
      AND is_current = true
    GROUP BY nim
    HAVING COUNT(*) > 1
) x;


-- 6. Distribusi program studi

SELECT
    kode_program_studi,
    program_studi,
    COUNT(*) AS jumlah_mahasiswa
FROM dw.dim_mahasiswa
WHERE mahasiswa_key <> 0 AND is_current
GROUP BY kode_program_studi, program_studi
ORDER BY kode_program_studi;


-- 7. Validasi date lookup sebelum loading fact

SELECT
    'KRS' AS proses,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE d.date_key IS NULL
    ) AS unresolved_date
FROM stg.v_krs_clean s
LEFT JOIN dw.dim_date d
    ON d.tanggal = s.tanggal_ambil
   AND d.date_key <> 0

UNION ALL

SELECT
    'Nilai',
    COUNT(*),
    COUNT(*) FILTER (
        WHERE d.date_key IS NULL
    )
FROM stg.v_nilai_clean s
LEFT JOIN dw.dim_date d
    ON d.tanggal = s.tanggal_input
   AND d.date_key <> 0;


-- 8. Validasi periode SCD untuk fact

SELECT
    'KRS' AS proses,
    COUNT(*) FILTER (
        WHERE s.tanggal_ambil < d.effective_from
    ) AS before_effective_from
FROM stg.v_krs_clean s
JOIN dw.dim_mahasiswa d
    ON d.nim = s.nim
   AND d.is_current
   AND d.mahasiswa_key <> 0

UNION ALL

SELECT
    'Nilai',
    COUNT(*) FILTER (
        WHERE s.tanggal_input < d.effective_from
    )
FROM stg.v_nilai_clean s
JOIN dw.dim_mahasiswa d
    ON d.nim = s.nim
   AND d.is_current
   AND d.mahasiswa_key <> 0;

