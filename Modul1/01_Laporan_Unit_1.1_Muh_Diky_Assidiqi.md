# LAPORAN MODUL 1 – UNIT 1.1
## Persiapan Source Layer dan Initial Data Profiling

**Studi kasus:** Database Akademik Perguruan Tinggi (UADW v1.0)

## Identitas Laporan
| Identitas | Keterangan |
|---|---|
| Nama | Muh Diky Assidiqi |
| NIM | 240306052 |
| Program Studi | Teknologi Informasi |
| Kelas/Kelompok | Belum dikonfirmasi (isi kelas dan kelompok Data Warehouse) |
| Modul | 1 |
| Tanggal praktikum | Tanggal praktikum belum dikonfirmasi; verifikasi 24 Desember 2026 |
| Dosen/Instruktur | Adam Bachtiar Maulachela, S.Kom., M.MT. |
| DBMS | PostgreSQL 16.15 (DBeaver) |
| Database | uadw_lab |
| User | postgres |
| Schema | src |

## Tujuan Praktikum
Menyiapkan source layer, memuat dataset mentah, memverifikasi struktur dan jumlah tabel, serta memahami karakteristik awal data akademik.

## Ketentuan Praktikum
Gunakan PostgreSQL/schema src; pertahankan raw data; sesuaikan path CSV; dokumentasikan SQL, hasil dan interpretasi; perbedaan hasil aktual harus diperiksa, bukan diubah agar sama dengan acuan.

**Status bukti:** Seluruh hasil di laporan ini berasal dari eksekusi PostgreSQL 16.15 melalui DBeaver pada database `uadw_lab`, user `postgres`, schema `src`, yang diekspor pada 24 Desember 2026. CSV aktual berisi 60 pemeriksaan lengkap (18 Unit 1.1, 41 Unit 1.2, 1 validasi tambahan Unit 1.3). Hasil dibandingkan dengan pemeriksaan independen seluruh 10 CSV asli dosen; nilai profil sesuai. Terdapat perbedaan jenis kolom mahasiswa (VARCHAR/INTEGER pada database lokal dibandingkan TEXT pada DDL acuan). Hasil aktual dipertahankan; tidak dilakukan perubahan raw source dalam pemeriksaan ini. Bukti utama berupa keluaran CSV (bukan 60 screenshot).

## 1. Verifikasi Environment PostgreSQL
### 1.1 Memeriksa versi PostgreSQL
```sql
SELECT version();
```
**Hasil aktual:** PostgreSQL 16.15, compiled by Visual C++ build 1944, 64-bit.

**Interpretasi:** Memastikan koneksi DBMS yang sesuai sebelum praktikum.

### 1.2 Memeriksa database dan user aktif
```sql
SELECT current_database() AS database_aktif, current_user AS user_aktif;
```
**Hasil aktual:** database_aktif = uadw_lab; user_aktif = postgres.

**Interpretasi:** Memastikan query tidak dijalankan pada database atau akun yang salah.

### 1.3 Memastikan schema src tersedia
```sql
SELECT schema_name FROM information_schema.schemata WHERE schema_name = 'src';
```
**Hasil aktual:** schema_name = src. Terdapat 10 tabel sumber pada schema src (dikonfirmasi melalui query inventaris tabel).

**Interpretasi:** Semua tabel raw ditargetkan pada schema src; tidak boleh membersihkan data di schema ini.

## 2. Membuat dan Memverifikasi Source Layer
| No. | Tabel | Peran | Status pemeriksaan |
| --- | --- | --- | --- |
| 1 | src.program_studi | Master/reference program studi | Tersedia pada verifikasi |
| 2 | src.semester | Reference periode akademik | Tersedia pada verifikasi |
| 3 | src.mahasiswa | Master mahasiswa | Tersedia pada verifikasi |
| 4 | src.dosen | Master dosen | Tersedia pada verifikasi |
| 5 | src.mata_kuliah | Master/reference mata kuliah | Tersedia pada verifikasi |
| 6 | src.krs | Transaksi pengambilan mata kuliah | Tersedia pada verifikasi |
| 7 | src.nilai | Hasil penilaian akademik | Tersedia pada verifikasi |
| 8 | src.aktivitas_lms | Aktivitas LMS | Tersedia pada verifikasi |
| 9 | src.pembayaran | Transaksi pembayaran | Tersedia pada verifikasi |
| 10 | src.kelulusan | Outcome kelulusan | Tersedia pada verifikasi |

### 2.1 Membuat schema dan tabel
DDL berikut mengikuti struktur resmi dosen. Jalankan hanya jika database latihan masih kosong; jika tabel telah terisi, jangan menjalankan ulang DDL/impor.

```sql
CREATE SCHEMA IF NOT EXISTS src;

CREATE TABLE src.program_studi (
    kode_prodi TEXT,
    nama_prodi TEXT,
    fakultas TEXT,
    departemen TEXT,
    status TEXT
);

CREATE TABLE src.semester (
    semester_id TEXT,
    tahun_akademik TEXT,
    term TEXT,
    urutan_tahun TEXT,
    tanggal_mulai TEXT,
    tanggal_selesai TEXT
);

CREATE TABLE src.mahasiswa (
    nim TEXT,
    nama TEXT,
    jk_raw TEXT,
    tanggal_lahir_raw TEXT,
    kota_asal_raw TEXT,
    kode_prodi_raw TEXT,
    prodi_raw TEXT,
    angkatan TEXT,
    tanggal_masuk_raw TEXT,
    status_raw TEXT,
    email_kampus TEXT
);

CREATE TABLE src.dosen (
    nidn TEXT,
    nama_dosen TEXT,
    jk_raw TEXT,
    unit_prodi_raw TEXT,
    jabatan_akademik TEXT,
    tanggal_masuk_raw TEXT,
    status TEXT
);

CREATE TABLE src.mata_kuliah (
    kode_mk TEXT,
    nama_mk TEXT,
    kode_prodi TEXT,
    sks TEXT,
    semester_rekomendasi TEXT,
    kategori TEXT,
    aktif TEXT
);

CREATE TABLE src.krs (
    krs_id TEXT,
    nim TEXT,
    kode_mk TEXT,
    semester_id TEXT,
    kelas TEXT,
    status_krs TEXT,
    tanggal_ambil_raw TEXT,
    sumber_sistem TEXT
);

CREATE TABLE src.nilai (
    nilai_id TEXT,
    nim TEXT,
    kode_mk TEXT,
    semester_id TEXT,
    nilai_angka TEXT,
    nilai_huruf TEXT,
    status_lulus TEXT,
    tanggal_input_raw TEXT
);

CREATE TABLE src.aktivitas_lms (
    lms_event_id TEXT,
    nim TEXT,
    kode_mk TEXT,
    semester_id TEXT,
    waktu_event TEXT,
    tipe_event TEXT,
    durasi_menit TEXT,
    skor_kuis TEXT,
    platform TEXT
);

CREATE TABLE src.pembayaran (
    pembayaran_id TEXT,
    nim TEXT,
    semester_id TEXT,
    tanggal_bayar_raw TEXT,
    nominal_tagihan TEXT,
    nominal_bayar TEXT,
    status_pembayaran TEXT,
    kanal TEXT
);

CREATE TABLE src.kelulusan (
    kelulusan_id TEXT,
    nim TEXT,
    tanggal_lulus_raw TEXT,
    ipk_final TEXT,
    masa_studi_bulan TEXT,
    predikat TEXT,
    status_tepat_waktu TEXT
);
```

**Bukti aktual:** Seluruh 10 tabel sudah tersedia dan jumlah/nama kolom yang diperiksa sesuai referensi. DDL di atas adalah acuan persiapan sumber, bukan DDL yang dieksekusi ulang pada laptop. Hasil metadata mahasiswa membuktikan 10 kolom character varying dan 1 kolom integer (angkatan), berbeda dari tipe TEXT pada acuan. Tidak ada perubahan tabel saat verifikasi.

**Interpretasi:** Tipe VARCHAR tetap dapat mempertahankan variasi label, kode dan tanggal mentah; angkatan disimpan sebagai INTEGER. Bukti record berlebih menunjukkan NIM tidak unik pada data sumber. Tidak diperlukan perubahan tipe untuk Modul 1.

## 3. Mengimpor/Mengakses Raw Source
### 3.1 Perintah impor CSV
Gunakan psql untuk perintah berikut (di DBeaver gunakan Import Data > CSV, header aktif, UTF-8, mapping kolom sesuai; jangan mengimpor dua kali).

```sql
\copy src.program_studi FROM '/PATH/UADW_v1.0/01_raw_data/program_studi.csv' CSV HEADER ENCODING 'UTF8';
\copy src.semester FROM '/PATH/UADW_v1.0/01_raw_data/semester.csv' CSV HEADER ENCODING 'UTF8';
\copy src.mahasiswa FROM '/PATH/UADW_v1.0/01_raw_data/mahasiswa.csv' CSV HEADER ENCODING 'UTF8';
\copy src.dosen FROM '/PATH/UADW_v1.0/01_raw_data/dosen.csv' CSV HEADER ENCODING 'UTF8';
\copy src.mata_kuliah FROM '/PATH/UADW_v1.0/01_raw_data/mata_kuliah.csv' CSV HEADER ENCODING 'UTF8';
\copy src.krs FROM '/PATH/UADW_v1.0/01_raw_data/krs.csv' CSV HEADER ENCODING 'UTF8';
\copy src.nilai FROM '/PATH/UADW_v1.0/01_raw_data/nilai.csv' CSV HEADER ENCODING 'UTF8';
\copy src.aktivitas_lms FROM '/PATH/UADW_v1.0/01_raw_data/aktivitas_lms.csv' CSV HEADER ENCODING 'UTF8';
\copy src.pembayaran FROM '/PATH/UADW_v1.0/01_raw_data/pembayaran.csv' CSV HEADER ENCODING 'UTF8';
\copy src.kelulusan FROM '/PATH/UADW_v1.0/01_raw_data/kelulusan.csv' CSV HEADER ENCODING 'UTF8';
```

### 3.2 Catatan proses impor
| File CSV | Tabel tujuan | Status pemeriksaan CSV | Jumlah baris | Catatan |
| --- | --- | --- | --- | --- |
| program_studi.csv | src.program_studi | Terbaca lengkap | 6 | Hash sesuai GitHub |
| semester.csv | src.semester | Terbaca lengkap | 8 | Hash sesuai GitHub |
| mahasiswa.csv | src.mahasiswa | Terbaca lengkap | 1965 | Hash sesuai GitHub |
| dosen.csv | src.dosen | Terbaca lengkap | 96 | Hash sesuai GitHub |
| mata_kuliah.csv | src.mata_kuliah | Terbaca lengkap | 208 | Hash sesuai GitHub |
| krs.csv | src.krs | Terbaca lengkap | 57025 | Hash sesuai GitHub |
| nilai.csv | src.nilai | Terbaca lengkap | 57000 | Hash sesuai GitHub |
| aktivitas_lms.csv | src.aktivitas_lms | Terbaca lengkap | 200356 | Hash sesuai GitHub |
| pembayaran.csv | src.pembayaran | Terbaca lengkap | 9500 | Hash sesuai GitHub |
| kelulusan.csv | src.kelulusan | Terbaca lengkap | 347 | Hash sesuai GitHub |

**Bukti aktual:** 326.511 record di database PostgreSQL, seluruh 10 jumlah tabel sesuai jumlah data raw dosen. Pemeriksaan independen memverifikasi hash 10 berkas CSV asli. Dataset telah tersedia sehingga impor tidak diulang; bukti tindakan impor awal tidak diklaim sebagai screenshot aktual.

**Interpretasi:** Seluruh jumlah tabel dan nilai profiling yang diuji konsisten dengan data RAW acuan. Tidak dilakukan cleaning, deduplikasi, standardisasi atau impor ulang saat verifikasi.

## 4. Menginventarisasi Tabel pada Schema `src`

**Query SQL**

```sql
SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'src'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| table_schema | table_name |
| --- | --- |
| src | aktivitas_lms |
| src | dosen |
| src | kelulusan |
| src | krs |
| src | mahasiswa |
| src | mata_kuliah |
| src | nilai |
| src | pembayaran |
| src | program_studi |
| src | semester |

**Interpretasi**

Terdapat tepat 10 tabel sumber, seluruhnya sesuai daftar praktikum.


## 5. Verifikasi Jumlah Baris Lima Source Awal

**Query SQL**

```sql
SELECT 'program_studi' AS tabel, COUNT(*) AS jumlah_baris
FROM src.program_studi
UNION ALL
SELECT 'semester', COUNT(*) FROM src.semester
UNION ALL
SELECT 'mahasiswa', COUNT(*) FROM src.mahasiswa
UNION ALL
SELECT 'dosen', COUNT(*) FROM src.dosen
UNION ALL
SELECT 'mata_kuliah', COUNT(*) FROM src.mata_kuliah
ORDER BY tabel;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| tabel | jumlah_baris |
| --- | --- |
| dosen | 96 |
| mahasiswa | 1965 |
| mata_kuliah | 208 |
| program_studi | 6 |
| semester | 8 |

**Interpretasi**

Lima master/reference awal berjumlah 6, 8, 1.965, 96, dan 208 sesuai masing-masing tabel. Seluruhnya sesuai acuan.


## 6. Verifikasi Jumlah Baris Seluruh Sepuluh Source

**Query SQL**

```sql
SELECT 'program_studi' AS tabel, COUNT(*) AS jumlah_baris FROM src.program_studi
UNION ALL SELECT 'semester', COUNT(*) FROM src.semester
UNION ALL SELECT 'mahasiswa', COUNT(*) FROM src.mahasiswa
UNION ALL SELECT 'dosen', COUNT(*) FROM src.dosen
UNION ALL SELECT 'mata_kuliah', COUNT(*) FROM src.mata_kuliah
UNION ALL SELECT 'krs', COUNT(*) FROM src.krs
UNION ALL SELECT 'nilai', COUNT(*) FROM src.nilai
UNION ALL SELECT 'aktivitas_lms', COUNT(*) FROM src.aktivitas_lms
UNION ALL SELECT 'pembayaran', COUNT(*) FROM src.pembayaran
UNION ALL SELECT 'kelulusan', COUNT(*) FROM src.kelulusan
ORDER BY tabel;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| tabel | jumlah_baris |
| --- | --- |
| aktivitas_lms | 200356 |
| dosen | 96 |
| kelulusan | 347 |
| krs | 57025 |
| mahasiswa | 1965 |
| mata_kuliah | 208 |
| nilai | 57000 |
| pembayaran | 9500 |
| program_studi | 6 |
| semester | 8 |

**Interpretasi**

Seluruh 10 jumlah baris cocok dengan acuan dosen. Total 326.511 record. Tidak ada perbedaan jumlah pada CSV yang diverifikasi.

| Dataset | Aktual | Acuan | Status |
| --- | --- | --- | --- |
| program_studi | 6 | 6 | Sesuai |
| semester | 8 | 8 | Sesuai |
| mahasiswa | 1965 | 1965 | Sesuai |
| dosen | 96 | 96 | Sesuai |
| mata_kuliah | 208 | 208 | Sesuai |
| krs | 57025 | 57025 | Sesuai |
| nilai | 57000 | 57000 | Sesuai |
| aktivitas_lms | 200356 | 200356 | Sesuai |
| pembayaran | 9500 | 9500 | Sesuai |
| kelulusan | 347 | 347 | Sesuai |

## 7. Verifikasi Jumlah Kolom Seluruh Source

**Query SQL**

```sql
SELECT
    table_name,
    COUNT(*) AS jumlah_kolom
FROM information_schema.columns
WHERE table_schema = 'src'
GROUP BY table_name
ORDER BY table_name;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| table_name | jumlah_kolom |
| --- | --- |
| aktivitas_lms | 9 |
| dosen | 7 |
| kelulusan | 7 |
| krs | 8 |
| mahasiswa | 11 |
| mata_kuliah | 7 |
| nilai | 8 |
| pembayaran | 8 |
| program_studi | 5 |
| semester | 6 |

**Interpretasi**

Jumlah kolom berbeda karena tiap tabel menyimpan jenis informasi berbeda: program_studi paling sedikit (5), mahasiswa paling banyak (11). Jumlah dan nama kolom sesuai CSV dan DDL.


## 8. Verifikasi Struktur Kolom Tabel Mahasiswa

**Query SQL**

```sql
SELECT
    ordinal_position,
    column_name,
    data_type
FROM information_schema.columns
WHERE table_schema = 'src'
  AND table_name = 'mahasiswa'
ORDER BY ordinal_position;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| ordinal_position | column_name | data_type |
| --- | --- | --- |
| 1 | nim | character varying |
| 2 | nama | character varying |
| 3 | jk_raw | character varying |
| 4 | tanggal_lahir_raw | character varying |
| 5 | kota_asal_raw | character varying |
| 6 | kode_prodi_raw | character varying |
| 7 | prodi_raw | character varying |
| 8 | angkatan | integer |
| 9 | tanggal_masuk_raw | character varying |
| 10 | status_raw | character varying |
| 11 | email_kampus | character varying |

**Interpretasi**

Mahasiswa memiliki 11 kolom: 10 bertipe character varying (VARCHAR) dan satu kolom angkatan bertipe integer. DDL acuan awal menggunakan TEXT. Perbedaan tipe dicatat berdasarkan metadata aktual; nilai angkatan 2021–2024 dan seluruh hasil profiling yang diuji tetap sesuai.


## 9. Verifikasi Candidate Key Mahasiswa

**Query SQL**

```sql
SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT nim) AS distinct_nim,
    COUNT(*) - COUNT(DISTINCT nim) AS excess_duplicate_rows
FROM src.mahasiswa;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| raw_rows | distinct_nim | excess_duplicate_rows |
| --- | --- | --- |
| 1965 | 1950 | 15 |

**Interpretasi**

1.965 record dibandingkan 1.950 NIM unik, selisih 15 baris. Jumlah tidak sama, sehingga terdapat indikasi NIM berulang. Belum cukup untuk penghapusan; harus diperiksa atribut dan kemungkinan riwayat.


## 10. Mengetahui Rentang Angkatan Mahasiswa

**Query SQL**

```sql
SELECT
    MIN(CAST(angkatan AS INTEGER)) AS angkatan_min,
    MAX(CAST(angkatan AS INTEGER)) AS angkatan_max
FROM src.mahasiswa;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| angkatan_min | angkatan_max |
| --- | --- |
| 2021 | 2024 |

**Interpretasi**

Rentang angkatan 2021–2024 mencakup empat tahun masuk. Angkatan dapat menjadi konteks perbandingan, setelah tipe data diolah pada tahap berikutnya.


## 11. Memeriksa Data Kota Asal yang Kosong

**Query SQL**

```sql
SELECT COUNT(*) AS missing_kota
FROM src.mahasiswa
WHERE TRIM(COALESCE(kota_asal_raw, '')) = '';
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| missing_kota |
| --- |
| 30 |

**Interpretasi**

30 dari 1.965 record (1,53%) tidak memiliki kota asal. Analisis geografis akan tidak lengkap bila nilai ini tidak ditangani.


## 12. Menghitung Variasi Label Program Studi pada Mahasiswa

**Query SQL**

```sql
SELECT COUNT(DISTINCT prodi_raw) AS distinct_prodi_raw
FROM src.mahasiswa;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| distinct_prodi_raw |
| --- |
| 30 |

**Interpretasi**

Terdapat 30 label mentah, dibandingkan 6 program resmi. Perbedaan ini mengindikasikan variasi penulisan, singkatan, dan kapitalisasi.


## 13. Menghitung Jumlah Program Studi pada Tabel Referensi

**Query SQL**

```sql
SELECT COUNT(*) AS canonical_programs
FROM src.program_studi;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| canonical_programs |
| --- |
| 6 |

**Interpretasi**

Referensi berisi 6 program studi, sedangkan prodi_raw memuat 30 label. Perlu pemetaan ke kode/nama canonical setelah profiling, bukan mengubah raw.


| Keterangan | Jumlah |
|---|---:|
| Variasi label prodi_raw | 30 |
| Program studi canonical | 6 |

## 14. Menampilkan Distribusi Label Program Studi Mentah

**Query SQL**

```sql
SELECT
    prodi_raw,
    COUNT(*) AS jumlah
FROM src.mahasiswa
GROUP BY prodi_raw
ORDER BY prodi_raw;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| prodi_raw | jumlah |
| --- | --- |
| BD | 21 |
| Bisnis Dig. | 18 |
| Bisnis digital | 15 |
| Bisnis Digital | 229 |
| BISNIS DIGITAL | 12 |
| Data Science | 8 |
| DS | 25 |
| IF | 34 |
| informatika | 20 |
| Informatika | 276 |
| INFORMATIKA | 16 |
| Sains data | 15 |
| Sains Data | 234 |
| SAINS DATA | 11 |
| SI | 17 |
| Sist. Informasi | 17 |
| Sistem informasi | 19 |
| Sistem Informasi | 281 |
| SISTEM INFORMASI | 18 |
| Tek. Informasi | 25 |
| Tek. Rekayasa Komputer | 16 |
| Teknik Informatika | 25 |
| Teknologi informasi | 13 |
| Teknologi Informasi | 286 |
| TEKNOLOGI INFORMASI | 24 |
| Teknologi Rekayasa Komputer | 224 |
| TEKNOLOGI REKAYASA KOMPUTER | 12 |
| TI | 25 |
| TR | 13 |
| TRK | 16 |

**Interpretasi**

Label terbanyak Teknologi Informasi (286), paling sedikit Data Science (8). Misalnya TI, Tek. Informasi, dan TEKNOLOGI INFORMASI perlu dicocokkan ke referensi; jangan langsung menganggap semua label sebagai prodi berbeda.


## 15. Menampilkan Variasi Label Jenis Kelamin

**Query SQL**

```sql
SELECT
    jk_raw,
    COUNT(*) AS jumlah
FROM src.mahasiswa
GROUP BY jk_raw
ORDER BY jk_raw;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| jk_raw | jumlah |
| --- | --- |
| F | 39 |
| L | 764 |
| Laki-laki | 162 |
| M | 53 |
| P | 764 |
| Perempuan | 183 |

**Interpretasi**

Terdapat enam variasi: L, P, Laki-laki, Perempuan, M, F. L/P masing-masing 764 record. Perlu kamus pemetaan yang divalidasi, tanpa mengganti data raw.


## 16. Menampilkan Sampel Record Tabel Mahasiswa

**Query SQL**

```sql
SELECT *
FROM src.mahasiswa
LIMIT 5;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| nim | nama | jk_raw | tanggal_lahir_raw | kota_asal_raw | kode_prodi_raw | prodi_raw | angkatan | tanggal_masuk_raw | status_raw | email_kampus |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| 21TI0001 | Dimas Sari Permatasari | M | 14/01/2002 | Surabaya | TI | Teknologi Informasi | 2021 | 2021-08-25 | Aktif | 21ti0001@student.uadw.ac.id |
| 21TI0002 | Fitri Nugraha | L | 2002-05-20 | Kendari | TI | Teknologi Informasi | 2021 | 2021-08-22 | Lulus | 21ti0002@student.uadw.ac.id |
| 21TI0003 | Dian Sari | Laki-laki | 2002-09-14 | Kendari | TI | Teknologi Informasi | 2021 | 2021-08-21 | Lulus | 21ti0003@student.uadw.ac.id |
| 21TI0004 | Alya Kurniawan | Perempuan | 2002-01-10 | Kendari | TI | Teknologi Informasi | 2021 | 2021-08-19 | Lulus | 21ti0004@student.uadw.ac.id |
| 21TI0005 | Fauzan Febriani Setiaji | P | 07/06/2001 | Padang | TI | Teknologi Informasi | 2021 | 2021-08-25 | Lulus | 21ti0005@student.uadw.ac.id |

**Interpretasi**

Sampel memperlihatkan NIM, nama, kode, tanggal mentah yang berbeda format, status, dan prodi. LIMIT tanpa ORDER BY tidak menjamin urutan di PostgreSQL. Lima sampel tidak representatif untuk mengukur kualitas seluruh populasi; gunakan COUNT, GROUP BY dan pemeriksaan lengkap.


## 17. Mengidentifikasi Source dengan Jumlah Baris Terbesar

**Query SQL**

```sql
SELECT 'program_studi' AS source, COUNT(*) AS rows FROM src.program_studi
UNION ALL SELECT 'semester', COUNT(*) FROM src.semester
UNION ALL SELECT 'mahasiswa', COUNT(*) FROM src.mahasiswa
UNION ALL SELECT 'dosen', COUNT(*) FROM src.dosen
UNION ALL SELECT 'mata_kuliah', COUNT(*) FROM src.mata_kuliah
UNION ALL SELECT 'krs', COUNT(*) FROM src.krs
UNION ALL SELECT 'nilai', COUNT(*) FROM src.nilai
UNION ALL SELECT 'aktivitas_lms', COUNT(*) FROM src.aktivitas_lms
UNION ALL SELECT 'pembayaran', COUNT(*) FROM src.pembayaran
UNION ALL SELECT 'kelulusan', COUNT(*) FROM src.kelulusan
ORDER BY rows DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| source | rows |
| --- | --- |
| aktivitas_lms | 200356 |
| krs | 57025 |
| nilai | 57000 |
| pembayaran | 9500 |
| mahasiswa | 1965 |
| kelulusan | 347 |
| mata_kuliah | 208 |
| dosen | 96 |
| semester | 8 |
| program_studi | 6 |

**Interpretasi**

Aktivitas LMS adalah source terbesar dengan 200.356 record. Perlu memperhatikan volume dan agregasi aktivitas sebelum dihubungkan ke penilaian untuk menghindari penggandaan nilai.


## 18. Mengidentifikasi Indikasi Relasi Mahasiswa dengan Tabel Transaksi

**Query SQL**

```sql
SELECT 'krs' AS source,
       COUNT(DISTINCT nim) AS distinct_nim
FROM src.krs
UNION ALL
SELECT 'nilai', COUNT(DISTINCT nim) FROM src.nilai
UNION ALL
SELECT 'aktivitas_lms', COUNT(DISTINCT nim) FROM src.aktivitas_lms
UNION ALL
SELECT 'pembayaran', COUNT(DISTINCT nim) FROM src.pembayaran
UNION ALL
SELECT 'kelulusan', COUNT(DISTINCT nim) FROM src.kelulusan;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| source | distinct_nim |
| --- | --- |
| aktivitas_lms | 1950 |
| krs | 1950 |
| nilai | 1950 |
| pembayaran | 1950 |
| kelulusan | 345 |

**Interpretasi**

KRS, nilai, LMS, dan pembayaran masing-masing memuat 1.950 NIM berbeda, kelulusan 345. Kesamaan nama kolom dan jumlah berbeda bukan bukti integritas referensial; perlu pemeriksaan orphan dan uniqueness pada Unit 1.2.


### 18.1 Catatan relasi awal
| Rel ID | Source A & key | Source B & key | Hubungan bisnis | Verifikasi lanjutan |
| --- | --- | --- | --- | --- |
| REL01 | mahasiswa.nim | krs.nim | 1 : banyak transaksi/aktivitas | Periksa NIM yatim dan keunikan master/grain |
| REL02 | mahasiswa.nim | nilai.nim | 1 : banyak transaksi/aktivitas | Periksa NIM yatim dan keunikan master/grain |
| REL03 | mahasiswa.nim | aktivitas_lms.nim | 1 : banyak transaksi/aktivitas | Periksa NIM yatim dan keunikan master/grain |
| REL04 | mahasiswa.nim | pembayaran.nim | 1 : banyak transaksi/aktivitas | Periksa NIM yatim dan keunikan master/grain |
| REL05 | mahasiswa.nim | kelulusan.nim | 1 : 0/1 outcome | Periksa NIM yatim dan keunikan master/grain |

## 19. Ringkasan Hasil Initial Profiling
| Aspek | Temuan | Tindak lanjut |
| --- | --- | --- |
| Environment | PostgreSQL 16.15; uadw_lab; postgres | Terverifikasi |
| Schema & tabel | src, 10 tabel aktual | Terverifikasi |
| Impor | 10 tabel berisi 326.511 record, count sesuai acuan | Tidak mengimpor ulang |
| Jumlah baris | 326.511; 10/10 sesuai acuan | Pertahankan raw |
| Jumlah kolom | 5–11; metadata mahasiswa VARCHAR/INTEGER | Catat perbedaan tipe dari acuan TEXT |
| NIM | 15 baris berlebih | Cek duplicate groups |
| Angkatan | 2021–2024 | Validasi tipe tahun |
| Kota asal | 30 kosong | Cek kelengkapan |
| Prodi | 30 label / 6 referensi | Pemetaan canonical |
| Jenis kelamin | 6 label | Pemetaan kategori |
| Source terbesar | LMS, 200.356 | Agregasi sesuai grain |
| Relasi | NIM menghubungkan 5 tabel | Cek orphan & key |

## 20. Kesimpulan
Eksekusi aktual PostgreSQL 16.15 pada database uadw_lab berhasil memverifikasi 10 tabel dan 326.511 record, tanpa perubahan isi saat profiling. Tabel mahasiswa menunjukkan 15 record berlebih berdasarkan NIM, 30 kota asal kosong, variasi label program studi dan jenis kelamin. Volume LMS terbesar dan hubungan NIM memerlukan penilaian lebih rinci. Unit 1.2 memeriksa masalah kualitas dan referensial; Hasil PostgreSQL yang diekspor melalui DBeaver mengonfirmasi pemeriksaan data awal.

## Lampiran Bukti Praktikum
Lihat folder Bukti_Hasil_CSV/Unit_1.1_Environment_01–03 dan Unit_1.1_Bagian_04–18 serta Hasil_Modul_1_PostgreSQL_Aktual.csv. File ini merupakan bukti hasil aktual. Screenshot DDL dan impor awal tidak tersedia; apabila dosen mewajibkan tangkapan layar, gunakan hasil DBeaver asli, bukan gambar rekaan.

## Pernyataan Integritas Data
Query verifikasi aktual bersifat read-only, hanya untuk profiling; tidak ada cleaning, standardisasi, deduplikasi, UPDATE atau DELETE pada tahap ini. Dataset yang sudah tersedia tidak diimpor ulang.

## Sumber
- [Template laporan dan SQL dosen](https://github.com/adamMaulachela/Data_Warehouse/tree/main)
- [CSV sumber resmi](https://github.com/adamMaulachela/Data_Warehouse/tree/main/Dataset/UADW_v1.0/01_raw_data)
