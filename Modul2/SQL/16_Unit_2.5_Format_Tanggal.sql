BEGIN TRANSACTION READ ONLY;

WITH dates AS (
    SELECT
        'mahasiswa.tanggal_lahir_raw' AS atribut,
        tanggal_lahir_raw::text AS raw_value
    FROM src.mahasiswa

    UNION ALL

    SELECT
        'mahasiswa.tanggal_masuk_raw',
        tanggal_masuk_raw::text
    FROM src.mahasiswa

    UNION ALL

    SELECT
        'krs.tanggal_ambil_raw',
        tanggal_ambil_raw::text
    FROM src.krs

    UNION ALL

    SELECT
        'nilai.tanggal_input_raw',
        tanggal_input_raw::text
    FROM src.nilai

    UNION ALL

    SELECT
        'aktivitas_lms.waktu_event',
        waktu_event::text
    FROM src.aktivitas_lms

    UNION ALL

    SELECT
        'kelulusan.tanggal_lulus_raw',
        tanggal_lulus_raw::text
    FROM src.kelulusan

    UNION ALL

    SELECT
        'semester.tanggal_mulai',
        tanggal_mulai::text
    FROM src.semester

    UNION ALL

    SELECT
        'semester.tanggal_selesai',
        tanggal_selesai::text
    FROM src.semester
),
classified AS (
    SELECT
        atribut,
        CASE
            WHEN NULLIF(TRIM(raw_value), '') IS NULL
                THEN 'Missing'
            WHEN TRIM(raw_value)
                ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
                THEN 'YYYY-MM-DD'
            WHEN TRIM(raw_value)
                ~ '^[0-9]{4}-[0-9]{2}-[0-9]{2}[ T]'
                THEN 'ISO timestamp candidate'
            WHEN TRIM(raw_value)
                ~ '^[0-9]{1,2}/[0-9]{1,2}/[0-9]{4}$'
                THEN 'Slash date candidate'
            WHEN TRIM(raw_value)
                ~ '^[0-9]{1,2}-[0-9]{1,2}-[0-9]{4}$'
                THEN 'Dash date candidate'
            ELSE 'Other format'
        END AS format_tanggal
    FROM dates
)
SELECT
    atribut,
    format_tanggal,
    COUNT(*) AS jumlah
FROM classified
GROUP BY 1, 2
ORDER BY 1, 2;

COMMIT;
