-- PRAKTIKUM MODUL 2 DATA WAREHOUSE
-- Nama    : Muh Diky Assidiqi
-- NIM     : 240306052
-- Kelas   : B
-- Kelompok: 4
-- Database: uadw_lab
-- DBMS    : PostgreSQL
-- Fase    : DESIGN
-- Seluruh query bersifat read-only.

-- ========================================
-- 01_Unit_2.1_Validasi_Grain.sql
-- ========================================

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


-- ========================================
-- 02_Unit_2.1_Validasi_Kualitas_Grain.sql
-- ========================================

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


-- ========================================
-- 03_Unit_2.3_Validasi_Natural_Key.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

WITH source_keys AS (
    SELECT 'Mahasiswa' AS dimensi, nim AS nk
    FROM src.mahasiswa

    UNION ALL

    SELECT 'Mata Kuliah', kode_mk
    FROM src.mata_kuliah

    UNION ALL

    SELECT 'Program Studi', kode_prodi
    FROM src.program_studi

    UNION ALL

    SELECT 'Semester', semester_id
    FROM src.semester
),
normalized AS (
    SELECT
        dimensi,
        NULLIF(TRIM(nk), '') AS nk
    FROM source_keys
)
SELECT
    dimensi,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE nk IS NULL
    ) AS key_kosong,
    COUNT(DISTINCT nk) AS key_unik,
    COUNT(nk) - COUNT(DISTINCT nk)
        AS kelebihan_key
FROM normalized
GROUP BY dimensi
ORDER BY dimensi;

COMMIT;


-- ========================================
-- 04_Unit_2.3_Attribute_Profiling.sql
-- ========================================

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



-- ========================================
-- 05_Unit_2.3_Domain_Profiling.sql
-- ========================================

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



-- ========================================
-- 06_Unit_2.3_Validasi_Duplikasi_Mahasiswa.sql
-- ========================================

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


-- ========================================
-- 07_Unit_2.4_Measure_Profiling.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

WITH raw_measures AS (
    SELECT
        'nilai_angka' AS measure,
        nilai_angka::text AS raw_value,
        0::numeric AS min_valid,
        100::numeric AS max_valid
    FROM src.nilai

    UNION ALL

    SELECT
        'durasi_menit',
        durasi_menit::text,
        0::numeric,
        NULL::numeric
    FROM src.aktivitas_lms

    UNION ALL

    SELECT
        'ipk_final',
        ipk_final::text,
        0::numeric,
        4::numeric
    FROM src.kelulusan

    UNION ALL

    SELECT
        'masa_studi_bulan',
        masa_studi_bulan::text,
        1::numeric,
        NULL::numeric
    FROM src.kelulusan
),
parsed AS (
    SELECT *,
        CASE
            WHEN TRIM(raw_value)
                ~ '^[+-]?[0-9]+([.][0-9]+)?$'
            THEN TRIM(raw_value)::numeric
            ELSE NULL
        END AS numeric_value
    FROM raw_measures
)
SELECT
    measure,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(raw_value), '') IS NULL
    ) AS missing,
    COUNT(*) FILTER (
        WHERE NULLIF(TRIM(raw_value), '') IS NOT NULL
          AND numeric_value IS NULL
    ) AS non_numeric,
    COUNT(*) FILTER (
        WHERE numeric_value < min_valid
           OR numeric_value > max_valid
    ) AS invalid_domain,
    COUNT(*) FILTER (
        WHERE numeric_value >= min_valid
          AND (
              max_valid IS NULL
              OR numeric_value <= max_valid
          )
    ) AS valid_domain,
    MIN(numeric_value) AS minimum,
    MAX(numeric_value) AS maksimum,
    ROUND(AVG(numeric_value) FILTER (
        WHERE numeric_value >= min_valid
          AND (
              max_valid IS NULL
              OR numeric_value <= max_valid
          )
    ), 4) AS rata_rata_valid
FROM parsed
GROUP BY measure
ORDER BY measure;

COMMIT;


-- ========================================
-- 08_Unit_2.4_Derived_Measure.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

WITH parsed AS (
    SELECT
        CASE
            WHEN TRIM(nilai_angka::text)
                ~ '^[+-]?[0-9]+([.][0-9]+)?$'
            THEN TRIM(nilai_angka::text)::numeric
            ELSE NULL
        END AS skor
    FROM src.nilai
)
SELECT
    COUNT(*) AS total_nilai,
    COUNT(*) FILTER (
        WHERE skor BETWEEN 0 AND 100
    ) AS nilai_valid,
    COUNT(*) FILTER (
        WHERE skor IS NULL
           OR skor < 0 OR skor > 100
    ) AS nilai_invalid,
    COUNT(*) FILTER (
        WHERE skor >= 0 AND skor < 60
    ) AS nilai_gagal,
    COUNT(*) FILTER (
        WHERE skor BETWEEN 60 AND 100
    ) AS nilai_lulus,
    ROUND(
        100.0 * COUNT(*) FILTER (
            WHERE skor >= 0 AND skor < 60
        )
        / NULLIF(COUNT(*) FILTER (
            WHERE skor BETWEEN 0 AND 100
        ), 0),
        4
    ) AS failure_rate_pct,
    ROUND(AVG(skor) FILTER (
        WHERE skor BETWEEN 0 AND 100
    ), 4) AS mean_valid_score
FROM parsed;

COMMIT;


-- ========================================
-- 09_Unit_2.4_Graduation_Status.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

SELECT
    COALESCE(
        NULLIF(TRIM(status_tepat_waktu::text), ''),
        '[MISSING]'
    ) AS status_raw,
    COUNT(*) AS total_baris,
    COUNT(DISTINCT TRIM(nim)) AS mahasiswa_unik
FROM src.kelulusan
GROUP BY 1
ORDER BY total_baris DESC;

COMMIT;


-- ========================================
-- 10_Unit_2.4_Degenerate_Dimension.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

WITH identifiers AS (
    SELECT 'KRS' AS fact,
           krs_id::text AS identifier
    FROM src.krs

    UNION ALL

    SELECT 'Penilaian', nilai_id::text
    FROM src.nilai

    UNION ALL

    SELECT 'Aktivitas LMS', lms_event_id::text
    FROM src.aktivitas_lms

    UNION ALL

    SELECT 'Kelulusan', kelulusan_id::text
    FROM src.kelulusan
),
normalized AS (
    SELECT
        fact,
        NULLIF(TRIM(identifier), '') AS identifier
    FROM identifiers
)
SELECT
    fact,
    COUNT(*) AS total_baris,
    COUNT(*) FILTER (
        WHERE identifier IS NULL
    ) AS identifier_kosong,
    COUNT(DISTINCT identifier) AS identifier_unik,
    COUNT(identifier)
        - COUNT(DISTINCT identifier)
        AS kelebihan_identifier
FROM normalized
GROUP BY fact
ORDER BY fact;

COMMIT;


-- ========================================
-- 11_Unit_2.4_Dimension_Reference.sql
-- ========================================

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


-- ========================================
-- 12_Unit_2.5_Referensi_Prodi.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

WITH reference AS (
    SELECT DISTINCT
        UPPER(TRIM(kode_prodi::text)) AS kode,
        nama_prodi
    FROM src.program_studi
),
students AS (
    SELECT DISTINCT
        TRIM(nim::text) AS nim,
        UPPER(TRIM(kode_prodi_raw::text)) AS kode,
        prodi_raw
    FROM src.mahasiswa
)
SELECT
    COUNT(*) AS total_record_unik,
    COUNT(*) FILTER (
        WHERE NULLIF(s.kode, '') IS NULL
    ) AS kode_kosong,
    COUNT(*) FILTER (
        WHERE EXISTS (
            SELECT 1 FROM reference r
            WHERE r.kode = s.kode
        )
    ) AS kode_match,
    COUNT(*) FILTER (
        WHERE NOT EXISTS (
            SELECT 1 FROM reference r
            WHERE r.kode = s.kode
        )
    ) AS kode_tidak_match
FROM students s;

COMMIT;


-- ========================================
-- 13_Unit_2.5_Canonical_Prodi.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

WITH students AS (
    SELECT DISTINCT
        TRIM(nim::text) AS nim,
        TRIM(prodi_raw::text) AS prodi_raw,
        UPPER(TRIM(kode_prodi_raw::text)) AS kode
    FROM src.mahasiswa
)
SELECT
    s.prodi_raw,
    s.kode AS kode_normalisasi,
    r.nama_prodi AS canonical_prodi,
    COUNT(*) AS frekuensi
FROM students s
LEFT JOIN src.program_studi r
    ON s.kode = UPPER(TRIM(r.kode_prodi::text))
GROUP BY 1, 2, 3
ORDER BY 3, 1, 2;

COMMIT;


-- ========================================
-- 14_Unit_2.5_Konsistensi_Nilai.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

WITH grades AS (
    SELECT
        CASE
            WHEN TRIM(nilai_angka::text)
                ~ '^[+-]?[0-9]+([.][0-9]+)?$'
            THEN TRIM(nilai_angka::text)::numeric
        END AS skor,
        COALESCE(
            NULLIF(TRIM(status_lulus::text), ''),
            '[MISSING]'
        ) AS status_raw
    FROM src.nilai
),
classified AS (
    SELECT
        status_raw,
        CASE
            WHEN skor IS NULL
                THEN 'Missing or nonnumeric'
            WHEN skor < 0 OR skor > 100
                THEN 'Invalid domain'
            WHEN skor < 60
                THEN 'Gagal'
            ELSE 'Lulus'
        END AS status_derived
    FROM grades
)
SELECT
    status_raw,
    status_derived,
    COUNT(*) AS jumlah
FROM classified
GROUP BY 1, 2
ORDER BY 1, 2;

COMMIT;


-- ========================================
-- 15_Unit_2.5_Integrasi_Fact.sql
-- ========================================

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


-- ========================================
-- 16_Unit_2.5_Format_Tanggal.sql
-- ========================================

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


-- ========================================
-- 17_Unit_2.5_Master_Prodi.sql
-- ========================================

BEGIN TRANSACTION READ ONLY;

SELECT
    kode_prodi,
    nama_prodi,
    fakultas,
    status
FROM src.program_studi
ORDER BY kode_prodi;

COMMIT;


