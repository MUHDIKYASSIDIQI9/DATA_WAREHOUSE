-- FINAL PROJECT DATA WAREHOUSE
-- Nama : Muh Diky Assidiqi
-- NIM  : 240306052
-- Tahap 01: Persiapan Schema dan Referensi

BEGIN;

CREATE SCHEMA IF NOT EXISTS stg;
CREATE SCHEMA IF NOT EXISTS ref;
CREATE SCHEMA IF NOT EXISTS dw;
CREATE SCHEMA IF NOT EXISTS audit;

CREATE TABLE IF NOT EXISTS ref.mapping_prodi (
    nilai_raw TEXT PRIMARY KEY,
    kode_prodi_standar TEXT NOT NULL,
    nama_prodi_standar TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS ref.kalender_akademik (
    semester_id TEXT PRIMARY KEY,
    tahun_akademik TEXT NOT NULL,
    term TEXT NOT NULL,
    urutan_tahun INTEGER NOT NULL,
    tanggal_mulai DATE NOT NULL,
    tanggal_selesai DATE NOT NULL
);

TRUNCATE TABLE ref.mapping_prodi;
TRUNCATE TABLE ref.kalender_akademik;

\copy ref.mapping_prodi FROM 'Final_Project/Dataset/mapping_prodi_202612171352.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

\copy ref.kalender_akademik FROM 'Final_Project/Dataset/kalender_akademik_202612171352.csv' WITH (FORMAT csv, HEADER true, ENCODING 'UTF8')

COMMIT;

SELECT 'mapping_prodi' AS tabel, COUNT(*) AS jumlah
FROM ref.mapping_prodi
UNION ALL
SELECT 'kalender_akademik', COUNT(*)
FROM ref.kalender_akademik;

