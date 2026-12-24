-- FINAL PROJECT DATA WAREHOUSE
-- Nama : Muh Diky Assidiqi
-- NIM  : 240306052
-- Unit 3.3 Data Cleaning & Transformation
-- Adaptasi script SQL dosen.
-- Data sumber pada schema src tidak diubah.

BEGIN;

CREATE OR REPLACE FUNCTION stg.parse_uadw_date(v text)
RETURNS date
LANGUAGE plpgsql
IMMUTABLE
AS $$
BEGIN
    IF v IS NULL OR btrim(v) = '' THEN
        RETURN NULL;
    ELSIF btrim(v) ~ '^\d{4}-\d{2}-\d{2}$' THEN
        RETURN to_date(btrim(v), 'YYYY-MM-DD');
    ELSIF btrim(v) ~ '^\d{2}/\d{2}/\d{4}$' THEN
        RETURN to_date(btrim(v), 'DD/MM/YYYY');
    ELSIF btrim(v) ~ '^\d{2}-\d{2}-\d{4}$' THEN
        RETURN to_date(btrim(v), 'DD-MM-YYYY');
    ELSIF btrim(v) ~ '^\d{2}-[A-Za-z]{3}-\d{4}$' THEN
        RETURN to_date(btrim(v), 'DD-Mon-YYYY');
    ELSE
        RETURN NULL;
    END IF;
EXCEPTION WHEN datetime_field_overflow OR invalid_datetime_format OR invalid_text_representation THEN RETURN NULL;
END;
$$;


-- 4. Cleaning mahasiswa
-- Cek jumlah data duplikat pada tabel mahasiswa
SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT nim) AS distinct_nim,
    COUNT(*) - COUNT(DISTINCT nim) AS duplicate_excess
FROM src.mahasiswa;

-- isinya 1965 | 1950 | 15


-- memriksa data duplikat sekaligus memeriksa apakah nilainya sama atau berbeda
WITH x AS (
    SELECT
        nim,
        md5(concat_ws('|',
            coalesce(nama,''),
            coalesce(jk_raw,''),
            coalesce(tanggal_lahir_raw,''),
            coalesce(kota_asal_raw,''),
            coalesce(kode_prodi_raw,''),
            coalesce(prodi_raw,''),
            coalesce(angkatan::text,''),
            coalesce(tanggal_masuk_raw,''),
            coalesce(status_raw,''),
            coalesce(email_kampus,'')
        )) AS sig
    FROM src.mahasiswa
)
SELECT nim, COUNT(*) AS rows_per_nim, COUNT(DISTINCT sig) AS versions
FROM x
GROUP BY nim
HAVING COUNT(*) > 1;

-- jika ada version = 2 artinya data mahasiswa tersebut memiliki 2 riwayat (isi berbeda)


/*menghitung jumlah baris data mahasiswa di tabel staging (src.mahasiswa) yang 
program studinya (prodi_raw) tidak dikenali atau belum terdaftar di dalam tabel
referensi pemetaan (ref.mapping_prodi) 
*/

-- Tahap 1 Periksa data mahasiswa awal
SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT btrim(nim)) AS distinct_nim,
    COUNT(*) - COUNT(DISTINCT btrim(nim)) AS duplicate_excess
FROM src.mahasiswa;

-- Tahap 2 Buat mahasiswa tanpa duplikat
-- buat view sementara khusus deduplikasi 
CREATE OR REPLACE VIEW stg.v_mahasiswa_dedup AS
WITH ranked AS (
    SELECT
        m.*,
        row_number() OVER (
            PARTITION BY btrim(nim)
            ORDER BY btrim(nim), email_kampus
        ) AS rn
    FROM src.mahasiswa m
)
SELECT *
FROM ranked
WHERE rn = 1;

-- validasi 
SELECT
    COUNT(*) AS rows,
    COUNT(DISTINCT btrim(nim)) AS distinct_nim
FROM stg.v_mahasiswa_dedup;

-- Tahap 3 Periksa mapping_prodi
-- sebelum melakukan join, periksa terlebih dahulu tabel mapping_prodi
SELECT COUNT(*) AS mapping_rows
FROM ref.mapping_prodi;

select * from ref.mapping_prodi mp ;

-- lihat apakah setelah normalisasi terdapat duplikat
SELECT
    upper(btrim(nilai_raw)) AS nilai_raw_normalized,
    COUNT(*) AS jumlah
FROM ref.mapping_prodi
GROUP BY upper(btrim(nilai_raw))
HAVING COUNT(*) > 1
ORDER BY jumlah DESC;

-- Tahap 4 Periksa apakah ada mapping ada ambigu
SELECT
    upper(btrim(nilai_raw)) AS nilai_raw_normalized,
    COUNT(DISTINCT kode_prodi_standar) AS jumlah_target,
    string_agg(
        DISTINCT kode_prodi_standar,
        ' | '
    ) AS target_codes
FROM ref.mapping_prodi
GROUP BY upper(btrim(nilai_raw))
HAVING COUNT(DISTINCT kode_prodi_standar) > 1;

-- Tahap 5 Buat mapping yang sudah dinormalisasi
CREATE OR REPLACE VIEW ref.v_mapping_prodi_normalized AS
SELECT
    upper(btrim(nilai_raw)) AS nilai_raw_normalized,
    MIN(kode_prodi_standar) AS kode_prodi_standar,
    MIN(nama_prodi_standar) AS nama_prodi_standar
FROM ref.mapping_prodi
GROUP BY upper(btrim(nilai_raw))
HAVING
    COUNT(DISTINCT kode_prodi_standar) = 1
    AND
    COUNT(DISTINCT nama_prodi_standar) = 1;

-- cek 
SELECT *
FROM ref.v_mapping_prodi_normalized
ORDER BY nilai_raw_normalized;


SELECT COUNT(*)
FROM ref.v_mapping_prodi_normalized;

-- Tahap 6 Uji mapping tanpa membuat view dulu
SELECT
    m.nim,
    m.prodi_raw,
    p.kode_prodi_standar,
    p.nama_prodi_standar
FROM stg.v_mahasiswa_dedup m
LEFT JOIN ref.v_mapping_prodi_normalized p
    ON upper(btrim(m.prodi_raw))
       = p.nilai_raw_normalized;


-- cek row count
SELECT COUNT(*)
FROM stg.v_mahasiswa_dedup m
LEFT JOIN ref.v_mapping_prodi_normalized p
    ON upper(btrim(m.prodi_raw))
       = p.nilai_raw_normalized;


-- Tahap 7 Periksa prodi yang tidak berhasil di mapping
SELECT
    m.prodi_raw,
    COUNT(*) AS jumlah
FROM stg.v_mahasiswa_dedup m
LEFT JOIN ref.v_mapping_prodi_normalized p
    ON upper(btrim(m.prodi_raw))
       = p.nilai_raw_normalized
WHERE p.kode_prodi_standar IS NULL
GROUP BY m.prodi_raw
ORDER BY jumlah DESC;

-- Tahap 8 Uji join ke table program_studi
SELECT
    m.nim,
    p.kode_prodi_standar,
    p.nama_prodi_standar,
    ps.fakultas
FROM stg.v_mahasiswa_dedup m
LEFT JOIN ref.v_mapping_prodi_normalized p
    ON upper(btrim(m.prodi_raw))
       = p.nilai_raw_normalized
LEFT JOIN src.program_studi ps
    ON ps.kode_prodi = p.kode_prodi_standar;

-- cek jumlahnya 
SELECT COUNT(*)
FROM stg.v_mahasiswa_dedup m
LEFT JOIN ref.v_mapping_prodi_normalized p
    ON upper(btrim(m.prodi_raw))
       = p.nilai_raw_normalized
LEFT JOIN src.program_studi ps
    ON ps.kode_prodi = p.kode_prodi_standar;


-- Tahap 9 Buat final view mahasiswa clean
-- membuat view
CREATE OR REPLACE VIEW stg.v_mahasiswa_clean as
-- 
select
	-- membersihkan nim dengan menghapus spasi yang berada di teks 'nim'
    btrim(m.nim) AS nim,
    -- membersihkan nama yang terdapat spasi depan nama atau dibelakang nama
    btrim(m.nama) AS nama_mahasiswa,
    -- melakukan standarisasi jenis kelamin
    case
	    -- jika labelnya L,M,LAKI-LAKI dijadikan Laki-laki
        WHEN upper(btrim(m.jk_raw))
             IN ('L','M','LAKI-LAKI')
            THEN 'Laki-laki'
        -- jika labelnya P, F, PEREMPUAN dijadikan Perempuan
        WHEN upper(btrim(m.jk_raw))
             IN ('P','F','PEREMPUAN')
            THEN 'Perempuan'
        -- jika NULL dijadikan Unknown
        ELSE 'Unknown'
    END AS jenis_kelamin,
    -- mengubah tipe data kolom angkatan menjadi integer
    m.angkatan::integer AS angkatan,
    -- membersihkan kota_asal_raw
    COALESCE(
    	-- menghapus spasi dan membandingkan dua nilai, jika NULL ubah jadi Unknown
        NULLIF(btrim(m.kota_asal_raw), ''),
        'Unknown'
    ) AS kota_asal,
    -- mengambil kode prodi standar dari alias p (ref.v_mapping_prodi_normalized p)
    p.kode_prodi_standar
        AS kode_program_studi,
    -- mengambil nama prodi standar dari alias p (ref.v_mapping_prodi_normalized p)
    p.nama_prodi_standar
        AS program_studi,
    -- mengambil nama fakultas dari alias ps (src.program_studi ps)
    ps.fakultas,
    -- standarisasi status mahasiswa menjadi AKtif dan Tidak Aktif
    initcap(
        lower(btrim(m.status_raw))
    ) AS status_mahasiswa,
    -- menggunakan fungsi stg.parse_uadw_date() untuk konversi tanggal masuk
    stg.parse_uadw_date(
        m.tanggal_masuk_raw
    ) AS tanggal_masuk,
    (
    	-- mengubah string kosong menjadi NULL
        NULLIF(
        	-- menghapus spasi
            btrim(m.kota_asal_raw),
            ''
        -- memeriksa apakah hasilnya NULL
        ) IS null
     -- memberikan nama kolom indikator kualitas data
    ) AS dq_missing_kota
-- sumber utama query dari view deduplikasi
FROM stg.v_mahasiswa_dedup m
-- digabungkan dengan view mapping prodi yang dinormalisasi
LEFT JOIN ref.v_mapping_prodi_normalized p
	-- kondisi pencocokannya berdasarkan nim dari data mahasiswa dengan nilai yang dinormalisasi
    ON upper(btrim(m.prodi_raw))
       = p.nilai_raw_normalized
-- digabungkan dengan program studi
LEFT JOIN src.program_studi ps
	-- kondisi pencocokan berdasarkan kode prodi dan kode prodi standar
    ON ps.kode_prodi
       = p.kode_prodi_standar;


-- Validasi 
SELECT COUNT(*) FROM stg.v_mahasiswa_clean;

-- 5. Cleaning Nilai
/* menggunakan aturan berikut ini: 
 * A  : >= 85
AB : >= 80
B  : >= 75
BC : >= 70
C  : >= 60
D  : >= 50
E  : < 50

Lulus        : nilai_angka >= 60
Tidak Lulus  : nilai_angka < 60
 */

-- clean nilai view
-- Tahap 1 Periksa Source 
SELECT
    COUNT(*) AS total_rows,
    COUNT(nilai_angka) AS non_null_nilai,
    COUNT(*) - COUNT(nilai_angka) AS missing_nilai
FROM src.nilai;

/* hasil yang diharapkan :
 * total_rows = 57,000
 * non_null_nilai = 56980
 * missing_nilai = 20
 */

-- Tahap 2 Lihat Nilai min dan max
SELECT
    MIN(nilai_angka) AS minimum_nilai,
    MAX(nilai_angka) AS maksimum_nilai
FROM src.nilai;

-- hasil yang diharapkan = 0 - 100

-- Tahap 3 Hitung invalid value dari nilai
SELECT COUNT(*) AS invalid_nilai
FROM src.nilai
WHERE nilai_angka < 0
   OR nilai_angka > 100;

-- hasil yang diharapkan 12

-- Tahap 4 hitung missing value
SELECT COUNT(*) AS missing_nilai
FROM src.nilai
WHERE nilai_angka IS NULL;

-- hasil yang diharapkan 20 

-- Tahap 5 Buat clean View baru
-- membuat view baru di schema stg dengan nama v_nilai_clean
CREATE OR REPLACE VIEW stg.v_nilai_clean as
-- membuat Common Table Expression (CTE) dengan nama n berupa query sementara
WITH n AS (
    select
    	-- mengubag tipe data nilai_id menjadi text
        nilai_id::text AS nilai_id,
        -- membersihkan spasi
        btrim(nim::text) AS nim,
        -- membersihkan spasi kode_mk
        btrim(kode_mk::text) AS kode_mk,
        -- membersihkan spasi semester_id
        btrim(semester_id::text) AS semester_id,
        -- membuat kondisi
        case
	        -- jika nilai angka kosong tetap isi NULL
            WHEN nilai_angka IS NULL THEN null
            -- jika tidak ubah tipe datanya menjadi numeric
            ELSE nilai_angka::numeric
        END AS nilai_num,
        -- memberishkan nilai huruf dan jika kosong ubah jadi NULL
        nullif(
        	-- ubah menjadi tipe data text
            btrim(nilai_huruf::text),
            ''
        ) AS nilai_huruf_raw,
        -- memberishkan status dan jika kosong ubah jadi NULL
        nullif(
        	-- ubah status menjadi tipe text
            btrim(status_lulus::text),
            ''
        ) AS status_lulus_raw,
        -- konversi nilai menggunakan fungsi stg.parse_uadw_date
        stg.parse_uadw_date(
            tanggal_input_raw::text
        ) AS tanggal_input
    -- ambil dari tabel nilai di dalam schema src
    FROM src.nilai
)
select
	-- mengambil semua kolom dalam CTE n
    n.*,
    /* ======================================
       DATA QUALITY STATUS NILAI
       ====================================== */
    -- menentukan kualitas nilai angka
    case
	    -- jika nilai_num NULL
        WHEN nilai_num IS null
        	-- ubah menjadi MISSING
            THEN 'MISSING'
        -- jika nilai_num berada diluar rentang 0-100
        WHEN nilai_num < 0
          OR nilai_num > 100
          	-- ubah menjadi INVALID
            THEN 'INVALID'
        -- jika tidak sebut sebagai VALID
        ELSE 'VALID'
    -- simpan sebagai kolom dq_score_status
    END AS dq_score_status,
    /* ======================================
       CANONICAL LETTER GRADE
       ====================================== */
    -- membuat nilai huruf standar
    case
	    -- jika nilai NULL atau dibawah O dan diatas 100
        WHEN nilai_num IS NULL
          OR nilai_num < 0
          OR nilai_num > 100
          	-- ubah menjadi NULL
            THEN null
        -- jika nilai lebih besar dari sama dengan 85 maka A
        WHEN nilai_num >= 85 THEN 'A'
        -- jika nilai lebih besar dari sama dengan 80 maka AB
        WHEN nilai_num >= 80 THEN 'AB'
        -- jika nilai lebih besar dari sama dengan 75 maka B
        WHEN nilai_num >= 75 THEN 'B'
        -- jika nilai lebih besar dari sama dengan 70 maka BC
        WHEN nilai_num >= 70 THEN 'BC'
        -- jika nilai lebih besar dari sama dengan 60 maka C
        WHEN nilai_num >= 60 THEN 'C'
        -- jika nilai lebih besar dari sama dengan 50 maka D
        WHEN nilai_num >= 50 THEN 'D'
        -- jika semua kemungkinan tidak terpenuhi ubah jadi E
        ELSE 'E'
    -- simpan sebagai
    END AS nilai_huruf_canonical,
    /* ======================================
       INDIKATOR LULUS
       ====================================== */
    -- menentukan lulus
    case
	    -- jika diatas 60 dan kurang dari 100
        WHEN nilai_num >= 60
         AND nilai_num <= 100
         	-- ubah is_lulus menjadi 1
            THEN 1
        -- jika diatas 0 dan kurang dari 60
        WHEN nilai_num >= 0
         AND nilai_num < 60
         	-- ubah is_lulus menjadi 0
            THEN 0
        -- jika tidak dalam range 0-100 ubah jadi NULL
        ELSE null
    -- simpan dalam kolom is_lulus
    END AS is_lulus,
    /* ======================================
       INDIKATOR GAGAL
       ====================================== */
    -- menentukan gagal
    case
	    -- jika diatas 60 dan kurang dari 100
        WHEN nilai_num >= 60
         AND nilai_num <= 100
         	-- ubah is_gagal menjadi 0
            THEN 0
        -- jika diatas 0 dan kurang dari 60
        WHEN nilai_num >= 0
         AND nilai_num < 60
         	-- ubah is_gagal menjadi 1
            THEN 1
        -- lainnya (tidak dalam 0-100) ubah jadi NULL 
        ELSE null
    -- simpan dalam kolom is_gagal
    END AS is_gagal,
    /* ======================================
       VALID GRADE RECORD
       ====================================== */
    -- membuat indikator jumlah record nilai yang valid
    case
	    -- jika nilai_num lbh besar dari 0 dan dibawah 100
        WHEN nilai_num >= 0
         AND nilai_num <= 100
         	-- ubah jadi 1
            THEN 1
        -- lainnya ubah jadi 0
        ELSE 0
    -- simpan hasilnya dalam kolom grade_record_count
    END AS grade_record_count,
    /* ======================================
       LETTER-GRADE MISMATCH
       ====================================== */
    -- memeriksa konsistensi nilai_num dan nilai_huruf_raw
    (
    	-- memastikan nilai_num berada pada 0-100
        nilai_num >= 0
        AND nilai_num <= 100
        -- IS DISTICNT akan menghasilkan TRUE/FALSE 
        AND nilai_huruf_raw IS DISTINCT FROM
        case
	        -- menentukan nilai huruf yang seharusnya
            WHEN nilai_num >= 85 THEN 'A'
            WHEN nilai_num >= 80 THEN 'AB'
            WHEN nilai_num >= 75 THEN 'B'
            WHEN nilai_num >= 70 THEN 'BC'
            WHEN nilai_num >= 60 THEN 'C'
            WHEN nilai_num >= 50 THEN 'D'
            ELSE 'E'
        end
      -- simpan hasilnya dalam kolom dengan value TRUE/FALSE
    ) AS dq_letter_mismatch
-- sumber data akhir
FROM n;

-- Validasi hasil view yang dibuat

SELECT
    dq_score_status,
    COUNT(*) AS jumlah
FROM stg.v_nilai_clean
GROUP BY dq_score_status
ORDER BY dq_score_status;

/* Hasil yang diharapkan
 * INVALID = 12
 * MISSING = 20
 * VALID = 56,968
 */

-- validasi grade_record_count
SELECT
    SUM(grade_record_count) AS valid_grade_records
FROM stg.v_nilai_clean;

-- validasi mismatch nilai_huruf
SELECT COUNT(*) AS letter_mismatch
FROM stg.v_nilai_clean
WHERE dq_letter_mismatch = true;

-- 6. Karantina Invalid dan Missing Nilai
/*
 * Secara umum jumlah
 * INVALID = 12
 * MISSING = 20
 */

-- 1. membuat tabel karantina dalam schema audit
/* Keterangan kolom dalam tabel
 * quarantine_id = sebagai identitas unik setiap record karantina
 * batch_id = menyimpan identitas batch ETL, mis. UADW_BASE_3_3
 * process_name = menghasilkan proses ETL yang bermasalah
 * source_tabel = mencatat asal data yang bermasalah
 * source_key = menyimpan identitas record dari table sumber
 * rule_id = menyimpan identitas aturan data quality yang dilanggar
 * reason = menyimpan penjelasan mengapa satu record masuk karantina
 * raw_payload = menyimpan data json record yang bermasalah
 * quarantined_at = mencatat waktu suatu record masuk karantina
 */
CREATE TABLE IF NOT EXISTS audit.quarantine (
    quarantine_id bigserial PRIMARY KEY,
    batch_id text NOT NULL,
    process_name text NOT NULL,
    source_table text NOT NULL,
    source_key text,
    rule_id text NOT NULL,
    reason text NOT NULL,
    raw_payload jsonb,
    quarantined_at timestamptz NOT NULL DEFAULT now()
);

-- 2. Memasukkan data yang invalid/missing ke dalam tabel karanitna 
/*
 * Aturan rule_id : 	
 * 	DQ01 = NIM kosong
	DQ02 = NIM duplikat
	DQ03 = Program studi tidak terpetakan
	DQ04 = Tanggal masuk tidak valid
	DQ05 = Nilai angka di luar rentang
	DQ06 = Nilai angka missing
 */

DELETE FROM audit.quarantine WHERE batch_id = 'UADW_BASE_3_3' AND process_name = 'clean_nilai';

INSERT INTO audit.quarantine
-- kolom yang akan diisi datanya pada tabel audit.quarantine
(batch_id, process_name, source_table, source_key, rule_id, reason, raw_payload)

select
	-- isi kolom batch_id
    'UADW_BASE_3_3',
    -- isi kolom process_name
    'clean_nilai',
    -- isi kolom_source_table
    'src.nilai',
    -- isi kolom source_key
    nilai_id,
    -- mengisi kolom rule_id
    case
	    -- jika kolom dq_score_status INVALID maka isi DQ05
        WHEN dq_score_status = 'INVALID' THEN 'DQ05'
        -- jika tidak isi DQ06
        ELSE 'DQ06'
    END,
    -- isi kolom reason
    case
	    -- jika kolom dq_score_status INVALID 
        WHEN dq_score_status = 'INVALID' THEN 'nilai_angka di luar 0-100'
        -- jika tidak
        ELSE 'nilai_angka missing'
    END,
    -- isi kolom raw_payload
    jsonb_build_object(
        'nim', nim,
        'kode_mk', kode_mk,
        'semester_id', semester_id,
        'nilai_angka', nilai_num
    )
-- diambil dari view di schema stg
FROM stg.v_nilai_clean
-- dengan kondisi 
WHERE dq_score_status IN ('INVALID','MISSING');

-- 7. Cleaning KRS
/*
 * membuat view KRS yang sudah dibersihkan dan dideduplikasi 
 * dari tabel src.krs.
 * Ada dua proses yang akan dilakukan: 
 * 1. deduplikasi, untuk identifikasi data KRS yang berulang
 * berdasarkan kombinasi NIM, kode mata kuliah, dan semester
 * 2. Pembersihan data, membersihkan spasi, mengubah tanggal 
 * pengambilan KRS menjadi format date
 * 
 * urutan kerjanya dimulai dari point 2 dulu baru mengerjakan
 * point 1, agar data dibersihkan dulu baru dideduplikasi
 */

-- membuat atau mengganti View
CREATE OR REPLACE VIEW stg.v_krs_clean as
-- CTE dengan nama normalized dari tabel src.krs
WITH normalized AS (
    select
    	-- hapus spasi awal dan akhir krs_id
        btrim(krs_id) AS krs_id,
        -- hapus spasi awal dan akhir nim
        btrim(nim) AS nim,
        -- hapus spasi awal dan akhir kode_mk
        btrim(kode_mk) AS kode_mk,
        -- hapus spasi awal dan akhir semester_id
        btrim(semester_id) AS semester_id,
        -- hapus spasi awal dan akhir kelas
        btrim(kelas) AS kelas,
        -- hapus spasi awal dan akhir status_krs
        btrim(status_krs) AS status_krs,
        -- konversi kolom tanggal_ambil_raw menjadi tipe date
        stg.parse_uadw_date(tanggal_ambil_raw) AS tanggal_ambil,
        -- hapus spasi awal dan akhir sumber_sistem
        btrim(sumber_sistem) AS sumber_sistem
    -- sumber utama tabel dalam schema src
    FROM src.krs
),
-- buat CTE ranked untuk melakukan deduplikasi hasil clean CTE nomalized
ranked AS (
	-- ambil semua kolom dalam CTE normalized
    SELECT
        *,
        -- memberikan nomor urut dengan fungsi window ROW_NUMBER()
        row_number() OVER (
        	-- menentukan kelompok duplikasi berdasarkan kombinasi 3 kolom
            PARTITION BY nim, kode_mk, semester_id
            -- urutkan berdasarkan krs_id
            ORDER BY krs_id
          -- simpan dalam kolom baru bernama rn 
        ) AS rn
    -- sumber CTE ranked
    FROM normalized
)
-- mengambil kolom hasil akhir 
SELECT
    krs_id,
    nim,
    kode_mk,
    semester_id,
    kelas,
    status_krs,
    tanggal_ambil,
    sumber_sistem
-- sumber CTE 
FROM ranked
-- hanya mengambil baris pertama disetiap kelompok
WHERE rn = 1;

-- validasi 
-- berapa banyak data yang terbuang dari hasil tranformasi 
SELECT COALESCE(SUM(c-1),0) AS duplicate_excess
FROM (
    SELECT nim, kode_mk, semester_id, COUNT(*) c
    FROM src.krs
    GROUP BY nim, kode_mk, semester_id
    HAVING COUNT(*) > 1
) x;

-- cek lebih detail jmlh record dalam satu baris 
-- cek jumlah duplikat
-- cek jumlah kelas apakah lebih dari 1
SELECT
    nim,
    kode_mk,
    semester_id,
    COUNT(*) AS jumlah_record,
    COUNT(*) - 1 AS duplicate_excess,
    COUNT(DISTINCT kelas) AS jumlah_kelas,
    STRING_AGG(DISTINCT kelas, ', ') AS daftar_kelas
FROM src.krs
GROUP BY
    nim,
    kode_mk,
    semester_id
HAVING COUNT(*) > 1
ORDER BY duplicate_excess DESC;


-- cek apakah 25 kelompok tersebut adalah duplikasi identik
SELECT
    krs_id,
    nim,
    kode_mk,
    semester_id,
    kelas,
    status_krs,
    tanggal_ambil_raw,
    sumber_sistem
FROM src.krs
WHERE (nim, kode_mk, semester_id) IN (
    SELECT
        nim,
        kode_mk,
        semester_id
    FROM src.krs
    GROUP BY
        nim,
        kode_mk,
        semester_id
    HAVING COUNT(*) > 1
)
ORDER BY
    nim,
    kode_mk,
    semester_id,
    krs_id;

-- cek duplikasi krs_id
SELECT
    krs_id,
    COUNT(*) AS jumlah_record
FROM src.krs
GROUP BY krs_id
HAVING COUNT(*) > 1
ORDER BY jumlah_record DESC;

-- cek apakah krs_id sama atributnya berbeda?
SELECT
    krs_id,
    COUNT(*) AS jumlah_record,
    COUNT(DISTINCT nim) AS jumlah_nim,
    COUNT(DISTINCT kode_mk) AS jumlah_mk,
    COUNT(DISTINCT semester_id) AS jumlah_semester,
    COUNT(DISTINCT kelas) AS jumlah_kelas,
    COUNT(DISTINCT status_krs) AS jumlah_status
FROM src.krs
GROUP BY krs_id
HAVING COUNT(*) > 1
   AND (
       COUNT(DISTINCT nim) > 1
       OR COUNT(DISTINCT kode_mk) > 1
       OR COUNT(DISTINCT semester_id) > 1
       OR COUNT(DISTINCT kelas) > 1
       OR COUNT(DISTINCT status_krs) > 1
   );


-- cek validasi kelengkapan data nim,kode_mk,semester_id,kode_mk,krs_id
-- buat view krs normalisasi untuk digunakan sebagai validasi

CREATE OR REPLACE VIEW stg.v_krs_normalized AS
SELECT
    btrim(krs_id) AS krs_id,
    btrim(nim) AS nim,
    btrim(kode_mk) AS kode_mk,
    btrim(semester_id) AS semester_id,
    btrim(kelas) AS kelas,
    btrim(status_krs) AS status_krs,
    stg.parse_uadw_date(tanggal_ambil_raw) AS tanggal_ambil,
    btrim(sumber_sistem) AS sumber_sistem
FROM src.krs;

-- validasi missing value
SELECT
    COUNT(*) FILTER (
        WHERE krs_id IS NULL OR krs_id = ''
    ) AS missing_krs_id,
    COUNT(*) FILTER (
        WHERE nim IS NULL OR nim = ''
    ) AS missing_nim,
    COUNT(*) FILTER (
        WHERE kode_mk IS NULL OR kode_mk = ''
    ) AS missing_kode_mk,
    COUNT(*) FILTER (
        WHERE semester_id IS NULL OR semester_id = ''
    ) AS missing_semester_id
FROM stg.v_krs_normalized;

-- validasi kelas, status_krs, tanggal_ambil
SELECT
    COUNT(*) FILTER (
        WHERE kelas IS NULL OR kelas = ''
    ) AS missing_kelas,
    COUNT(*) FILTER (
        WHERE status_krs IS NULL OR status_krs = ''
    ) AS missing_status_krs,
    COUNT(*) FILTER (
        WHERE tanggal_ambil IS NULL
    ) AS invalid_tanggal_ambil
FROM stg.v_krs_normalized;

-- cek referensi tabel krs dengan mahasiswa, semester, dan mata kuliah
-- validasi nim terhadap mahasiswa
SELECT
    k.nim,
    COUNT(*) AS jumlah_krs
FROM stg.v_krs_normalized k
LEFT JOIN src.mahasiswa m
    ON k.nim = btrim(m.nim)
WHERE m.nim IS NULL
GROUP BY k.nim
ORDER BY k.nim;

-- validasi kode_mk dengan mata_kuliah
SELECT
    k.kode_mk,
    COUNT(*) AS jumlah_krs
FROM stg.v_krs_normalized k
LEFT JOIN src.mata_kuliah mk
    ON k.kode_mk = btrim(mk.kode_mk)
WHERE mk.kode_mk IS NULL
GROUP BY k.kode_mk
ORDER BY k.kode_mk;

-- validasi semester dengan semester
SELECT
    k.semester_id,
    COUNT(*) AS jumlah_krs
FROM stg.v_krs_normalized k
LEFT JOIN src.semester s
    ON k.semester_id = btrim(s.semester_id)
WHERE s.semester_id IS NULL
GROUP BY k.semester_id
ORDER BY k.semester_id;

-- validasi status krs
SELECT
    status_krs,
    COUNT(*) AS jumlah_record
FROM stg.v_krs_normalized
GROUP BY status_krs
ORDER BY status_krs;

-- validasi domain kelas
SELECT
    kelas,
    COUNT(*) AS jumlah_record
FROM stg.v_krs_normalized
GROUP BY kelas
ORDER BY kelas;


-- 8. Cleaning aktivitas_lms 
-- 






-- Validasi 








-- 9. Cleaning Kelulusan







-- validasi

















COMMIT;
