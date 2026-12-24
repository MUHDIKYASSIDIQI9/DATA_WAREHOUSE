BEGIN TRANSACTION READ ONLY;

WITH krs AS (
    SELECT DISTINCT
        TRIM(nim::text) AS nim,
        TRIM(kode_mk::text) AS kode_mk,
        TRIM(semester_id::text) AS semester_id
    FROM src.krs
),
nilai AS (
    SELECT DISTINCT
        TRIM(nim::text) AS nim,
        TRIM(kode_mk::text) AS kode_mk,
        TRIM(semester_id::text) AS semester_id
    FROM src.nilai
),
lms AS (
    SELECT DISTINCT
        TRIM(nim::text) AS nim,
        TRIM(kode_mk::text) AS kode_mk,
        TRIM(semester_id::text) AS semester_id
    FROM src.aktivitas_lms
)
SELECT
    'KRS tanpa nilai' AS pemeriksaan,
    COUNT(*) AS jumlah
FROM krs k
WHERE NOT EXISTS (
    SELECT 1 FROM nilai n
    WHERE n.nim = k.nim
      AND n.kode_mk = k.kode_mk
      AND n.semester_id = k.semester_id
)

UNION ALL

SELECT 'Nilai tanpa KRS', COUNT(*)
FROM nilai n
WHERE NOT EXISTS (
    SELECT 1 FROM krs k
    WHERE k.nim = n.nim
      AND k.kode_mk = n.kode_mk
      AND k.semester_id = n.semester_id
)

UNION ALL

SELECT 'LMS grain tanpa KRS', COUNT(*)
FROM lms l
WHERE NOT EXISTS (
    SELECT 1 FROM krs k
    WHERE k.nim = l.nim
      AND k.kode_mk = l.kode_mk
      AND k.semester_id = l.semester_id
)

UNION ALL

SELECT 'Nilai tanpa aktivitas LMS', COUNT(*)
FROM nilai n
WHERE NOT EXISTS (
    SELECT 1 FROM lms l
    WHERE l.nim = n.nim
      AND l.kode_mk = n.kode_mk
      AND l.semester_id = n.semester_id
)

UNION ALL

SELECT 'LMS grain tanpa nilai', COUNT(*)
FROM lms l
WHERE NOT EXISTS (
    SELECT 1 FROM nilai n
    WHERE n.nim = l.nim
      AND n.kode_mk = l.kode_mk
      AND n.semester_id = l.semester_id
);

COMMIT;
