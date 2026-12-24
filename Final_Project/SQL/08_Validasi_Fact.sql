-- 1. Rekonsiliasi jumlah record

SELECT
    'Fact KRS' AS fact_table,
    (SELECT COUNT(*) FROM stg.v_krs_clean) AS staging_rows,
    (SELECT COUNT(*) FROM dw.fact_krs) AS fact_rows

UNION ALL

SELECT
    'Fact Nilai',
    (SELECT COUNT(*) FROM stg.v_nilai_clean),
    (SELECT COUNT(*) FROM dw.fact_nilai);


-- 2. Validasi grain

SELECT
    'Fact KRS' AS fact_table,
    COUNT(*) AS total_rows,
    COUNT(DISTINCT (
        mahasiswa_key,
        mata_kuliah_key,
        semester_key
    )) AS distinct_grain
FROM dw.fact_krs

UNION ALL

SELECT
    'Fact Nilai',
    COUNT(*),
    COUNT(DISTINCT (
        mahasiswa_key,
        mata_kuliah_key,
        semester_key
    ))
FROM dw.fact_nilai;


-- 3. Validasi unknown member

SELECT
    'Fact KRS' AS fact_table,
    COUNT(*) FILTER (
        WHERE mahasiswa_key = 0
    ) AS unknown_mahasiswa,
    COUNT(*) FILTER (
        WHERE mata_kuliah_key = 0
    ) AS unknown_mata_kuliah,
    COUNT(*) FILTER (
        WHERE semester_key = 0
    ) AS unknown_semester,
    NULL::bigint AS unknown_date
FROM dw.fact_krs

UNION ALL

SELECT
    'Fact Nilai',
    COUNT(*) FILTER (WHERE mahasiswa_key = 0),
    COUNT(*) FILTER (WHERE mata_kuliah_key = 0),
    COUNT(*) FILTER (WHERE semester_key = 0),
    COUNT(*) FILTER (WHERE date_key = 0)
FROM dw.fact_nilai;


-- 4. Validasi measure KRS

SELECT
    COUNT(*) AS total_rows,
    SUM(enrollment_count) AS total_enrollment,
    SUM(sks) AS total_sks
FROM dw.fact_krs;


-- 5. Validasi measure nilai

SELECT
    COUNT(*) AS total_rows,
    SUM(grade_record_count) AS nilai_valid,
    SUM(is_lulus) AS nilai_lulus,
    SUM(is_gagal) AS nilai_gagal,
    ROUND(AVG(nilai_num), 4) AS mean_valid_score,
    ROUND(
        100.0 * SUM(is_gagal)
        / NULLIF(SUM(grade_record_count), 0),
        4
    ) AS failure_rate_pct
FROM dw.fact_nilai;


-- 6. Distribusi kualitas nilai

SELECT
    dq_score_status,
    COUNT(*) AS jumlah
FROM dw.fact_nilai
GROUP BY dq_score_status
ORDER BY dq_score_status;


-- 7. Validasi kesesuaian grain KRS dan Nilai

SELECT
    'KRS tanpa Nilai' AS pengujian,
    COUNT(*) AS jumlah
FROM dw.fact_krs k
WHERE NOT EXISTS (
    SELECT 1
    FROM dw.fact_nilai n
    WHERE n.mahasiswa_key = k.mahasiswa_key
      AND n.mata_kuliah_key = k.mata_kuliah_key
      AND n.semester_key = k.semester_key
)

UNION ALL

SELECT
    'Nilai tanpa KRS',
    COUNT(*)
FROM dw.fact_nilai n
WHERE NOT EXISTS (
    SELECT 1
    FROM dw.fact_krs k
    WHERE k.mahasiswa_key = n.mahasiswa_key
      AND k.mata_kuliah_key = n.mata_kuliah_key
      AND k.semester_key = n.semester_key
);


-- 8. Daftar tabel fisik Data Warehouse

SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'dw'
ORDER BY table_name;

