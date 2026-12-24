BEGIN TRANSACTION READ ONLY;

WITH events AS (
    SELECT
        'KRS' AS fact,
        nim,
        kode_mk,
        semester_id
    FROM src.krs

    UNION ALL

    SELECT
        'Penilaian',
        nim,
        kode_mk,
        semester_id
    FROM src.nilai

    UNION ALL

    SELECT
        'Aktivitas LMS',
        nim,
        kode_mk,
        semester_id
    FROM src.aktivitas_lms

    UNION ALL

    SELECT
        'Kelulusan',
        nim,
        NULL,
        NULL
    FROM src.kelulusan
)
SELECT
    e.fact,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE NOT EXISTS (
            SELECT 1
            FROM src.mahasiswa m
            WHERE TRIM(m.nim) = TRIM(e.nim)
        )
    ) AS mahasiswa_tidak_match,
    COUNT(*) FILTER (
        WHERE e.fact <> 'Kelulusan'
          AND NOT EXISTS (
              SELECT 1
              FROM src.mata_kuliah mk
              WHERE TRIM(mk.kode_mk)
                    = TRIM(e.kode_mk)
          )
    ) AS mk_tidak_match,
    COUNT(*) FILTER (
        WHERE e.fact <> 'Kelulusan'
          AND NOT EXISTS (
              SELECT 1
              FROM src.semester s
              WHERE TRIM(s.semester_id)
                    = TRIM(e.semester_id)
          )
    ) AS semester_tidak_match
FROM events e
GROUP BY e.fact
ORDER BY e.fact;

COMMIT;
