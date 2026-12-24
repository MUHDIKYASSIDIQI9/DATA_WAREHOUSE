# LAPORAN MODUL 1 UNIT 1.2
# DATA PROFILING DAN DATA QUALITY ASSESSMENT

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
Memeriksa struktur dan ukuran data akademik, uniqueness, completeness, validity, consistency, duplikasi dan referential integrity; menafsirkan hasil tanpa modifikasi sumber.

## Ketentuan Pengerjaan
Gunakan PostgreSQL dan schema src, dataset asli UADW v1.0; jangan menjalankan UPDATE, DELETE, standardisasi atau deduplikasi pada tabel src; sertakan query, hasil dan interpretasi.

**Status bukti:** Seluruh hasil di laporan ini berasal dari eksekusi PostgreSQL 16.15 melalui DBeaver pada database `uadw_lab`, user `postgres`, schema `src`, yang diekspor pada 24 Desember 2026. CSV aktual berisi 60 pemeriksaan lengkap (18 Unit 1.1, 41 Unit 1.2, 1 validasi tambahan Unit 1.3). Hasil dibandingkan dengan pemeriksaan independen seluruh 10 CSV asli dosen; nilai profil sesuai. Terdapat perbedaan jenis kolom mahasiswa (VARCHAR/INTEGER pada database lokal dibandingkan TEXT pada DDL acuan). Hasil aktual dipertahankan; tidak dilakukan perubahan raw source dalam pemeriksaan ini. Bukti utama berupa keluaran CSV (bukan 60 screenshot).

# 1. Menyiapkan dan Memverifikasi Environment Praktikum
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

# 2. Profiling Struktur dan Ukuran Dataset


## 2.1 Soal 1 — Menghitung jumlah record setiap tabel

**Tujuan pemeriksaan**

Mengetahui jumlah record pada sepuluh tabel sumber database akademik.

**Query SQL**

```sql
SELECT 'program_studi' AS dataset, COUNT(*) AS rows FROM src.program_studi
UNION ALL
SELECT 'semester', COUNT(*) FROM src.semester
UNION ALL
SELECT 'mahasiswa', COUNT(*) FROM src.mahasiswa
UNION ALL
SELECT 'dosen', COUNT(*) FROM src.dosen
UNION ALL
SELECT 'mata_kuliah', COUNT(*) FROM src.mata_kuliah
UNION ALL
SELECT 'krs', COUNT(*) FROM src.krs
UNION ALL
SELECT 'nilai', COUNT(*) FROM src.nilai
UNION ALL
SELECT 'aktivitas_lms', COUNT(*) FROM src.aktivitas_lms
UNION ALL
SELECT 'pembayaran', COUNT(*) FROM src.pembayaran
UNION ALL
SELECT 'kelulusan', COUNT(*) FROM src.kelulusan;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| dataset | rows |
| --- | --- |
| aktivitas_lms | 200356 |
| krs | 57025 |
| nilai | 57000 |
| pembayaran | 9500 |
| mahasiswa | 1965 |
| program_studi | 6 |
| semester | 8 |
| kelulusan | 347 |
| mata_kuliah | 208 |
| dosen | 96 |

**Interpretasi**

LMS memiliki jumlah record terbesar (200.356), disusul KRS (57.025) dan nilai (57.000). Yang terkecil program_studi (6) dan semester (8). Total 326.511 record.


## 2.2 Soal 2 — Menghitung jumlah kolom setiap tabel

**Tujuan pemeriksaan**

Mengetahui jumlah kolom pada setiap tabel dalam schema `src`.

**Query SQL**

```sql
SELECT
    table_name,
    COUNT(*) AS column_count
FROM information_schema.columns
WHERE table_schema = 'src'
GROUP BY table_name
ORDER BY table_name;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| table_name | column_count |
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

Struktur memiliki 5–11 kolom; mahasiswa (11) paling banyak, program_studi (5) paling sedikit. Seluruh header sesuai definisi raw.


# 3. Profiling Tabel Mahasiswa


## 3.1 Soal 3 — Mengukur keunikan NIM

**Tujuan pemeriksaan**

Mengetahui jumlah record mahasiswa, jumlah NIM unik, dan indikasi kelebihan record berdasarkan NIM.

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

Dari 1.965 record, terdapat 1.950 NIM unik dan 15 baris berlebih. Ini menandakan NIM belum unik, tetapi bukan dasar langsung untuk menghapus data.


## 3.2 Soal 4 — Mengidentifikasi kelompok NIM duplikat

**Tujuan pemeriksaan**

Menampilkan NIM yang muncul lebih dari satu kali beserta jumlah kemunculannya.

**Query SQL**

```sql
SELECT
    nim,
    COUNT(*) AS jumlah
FROM src.mahasiswa
GROUP BY nim
HAVING COUNT(*) > 1
ORDER BY jumlah DESC, nim;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| nim | jumlah |
| --- | --- |
| 21IF0052 | 2 |
| 21TI0042 | 2 |
| 21TR0015 | 2 |
| 22BD0068 | 2 |
| 22IF0004 | 2 |
| 23DS0040 | 2 |
| 23SI0066 | 2 |
| 23SI0082 | 2 |
| 23TI0055 | 2 |
| 24BD0013 | 2 |
| 24BD0019 | 2 |
| 24BD0028 | 2 |
| 24DS0078 | 2 |
| 24TI0005 | 2 |
| 24TI0062 | 2 |

**Interpretasi**

15 kelompok NIM berulang, masing-masing muncul 2 kali. Periksa perbedaan atribut dan kemungkinan data historis, karena grain master belum dipastikan unik.


## 3.3 Soal 5 — Memeriksa kelengkapan kota asal mahasiswa

**Tujuan pemeriksaan**

Menghitung jumlah record dengan `kota_asal_raw` kosong, `NULL`, atau hanya berisi spasi.

**Query SQL**

```sql
SELECT COUNT(*) AS missing_kota
FROM src.mahasiswa
WHERE TRIM(COALESCE(kota_asal_raw,'')) = '';
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| missing_kota |
| --- |
| 30 |

**Interpretasi**

30 record kosong (1,53% dari 1.965). Analisis per wilayah perlu menyediakan kategori tidak diketahui atau mengklarifikasi sumber.


## 3.4 Soal 6 — Distribusi mahasiswa berdasarkan program studi mentah

**Tujuan pemeriksaan**

Menampilkan frekuensi setiap label pada kolom `prodi_raw`.

**Query SQL**

```sql
SELECT prodi_raw, COUNT(*) AS frekuensi
FROM src.mahasiswa
GROUP BY prodi_raw
ORDER BY frekuensi DESC, prodi_raw;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| prodi_raw | frekuensi |
| --- | --- |
| Teknologi Informasi | 286 |
| Sistem Informasi | 281 |
| Informatika | 276 |
| Sains Data | 234 |
| Bisnis Digital | 229 |
| Teknologi Rekayasa Komputer | 224 |
| IF | 34 |
| DS | 25 |
| Tek. Informasi | 25 |
| Teknik Informatika | 25 |
| TI | 25 |
| TEKNOLOGI INFORMASI | 24 |
| BD | 21 |
| informatika | 20 |
| Sistem informasi | 19 |
| Bisnis Dig. | 18 |
| SISTEM INFORMASI | 18 |
| SI | 17 |
| Sist. Informasi | 17 |
| INFORMATIKA | 16 |
| Tek. Rekayasa Komputer | 16 |
| TRK | 16 |
| Bisnis digital | 15 |
| Sains data | 15 |
| Teknologi informasi | 13 |
| TR | 13 |
| BISNIS DIGITAL | 12 |
| TEKNOLOGI REKAYASA KOMPUTER | 12 |
| SAINS DATA | 11 |
| Data Science | 8 |

**Interpretasi**

Teknologi Informasi paling sering (286); Data Science paling sedikit (8). Label TI, Tek. Informasi dan TEKNOLOGI INFORMASI adalah contoh variasi yang perlu direkonsiliasi.


## 3.5 Soal 7 — Menghitung variasi nama program studi

**Tujuan pemeriksaan**

Menghitung jumlah nilai berbeda pada kolom `prodi_raw`.

**Query SQL**

```sql
SELECT COUNT(DISTINCT prodi_raw) AS distinct_raw_prodi
FROM src.mahasiswa;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| distinct_raw_prodi |
| --- |
| 30 |

**Interpretasi**

30 label mentah dibandingkan 6 nama program studi resmi; tidak berarti terdapat 30 program studi.


## 3.6 Soal 8 — Distribusi jenis kelamin mahasiswa

**Tujuan pemeriksaan**

Menampilkan setiap nilai `jk_raw` dan frekuensi kemunculannya.

**Query SQL**

```sql
SELECT jk_raw, COUNT(*) AS frekuensi
FROM src.mahasiswa
GROUP BY jk_raw
ORDER BY frekuensi DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| jk_raw | frekuensi |
| --- | --- |
| P | 764 |
| L | 764 |
| Perempuan | 183 |
| Laki-laki | 162 |
| M | 53 |
| F | 39 |

**Interpretasi**

Enam label ditemukan (L, P, Laki-laki, Perempuan, M, F); L dan P sama-sama 764. Kode harus dipetakan setelah validasi domain.


## 3.7 Soal 9 — Distribusi status mahasiswa

**Tujuan pemeriksaan**

Menampilkan variasi nilai `status_raw` dan jumlah record pada setiap status.

**Query SQL**

```sql
SELECT status_raw, COUNT(*) AS frekuensi
FROM src.mahasiswa
GROUP BY status_raw
ORDER BY frekuensi DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| status_raw | frekuensi |
| --- | --- |
| Aktif | 1567 |
| Lulus | 348 |
| AKTIF | 18 |
| Aktif␠ | 16 |
| cuti | 9 |
| Cuti | 7 |

**Interpretasi**

Aktif 1.567, Lulus 348, AKTIF 18, Aktif dengan spasi 16, cuti 9, Cuti 7. Kapitalisasi dan spasi perlu diseragamkan pada layer berikutnya.


## 3.8 Soal 10 — Distribusi kode program studi

**Tujuan pemeriksaan**

Menampilkan nilai `kode_prodi_raw` dan frekuensi kemunculannya.

**Query SQL**

```sql
SELECT kode_prodi_raw, COUNT(*) AS frekuensi
FROM src.mahasiswa
GROUP BY kode_prodi_raw
ORDER BY frekuensi DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| kode_prodi_raw | frekuensi |
| --- | --- |
| IF | 336 |
| TI | 326 |
| SI | 319 |
| DS | 265 |
| BD | 256 |
| TR | 255 |
|  TI | 19 |
|  BD | 17 |
| SI␠ | 16 |
| TI␠ | 15 |
| if | 14 |
|  IF | 14 |
| ti | 13 |
| ds | 13 |
|  DS | 12 |
|  TR | 12 |
| bd | 12 |
| tr | 11 |
| BD␠ | 10 |
| si | 9 |
|  SI | 8 |
| IF␠ | 7 |
| TR␠ | 3 |
| DS␠ | 3 |

**Interpretasi**

24 representasi kode; IF (336) terbanyak. Kode dengan spasi awal/akhir dan huruf kecil, misalnya " TI" dan "if", perlu dibandingkan dengan referensi.


## 3.9 Soal 11 — Mengidentifikasi nama program studi yang tidak sesuai standar

**Tujuan pemeriksaan**

Menghitung record mahasiswa dengan `prodi_raw` yang tidak memiliki kecocokan persis pada `program_studi.nama_prodi`.

**Query SQL**

```sql
SELECT COUNT(*) AS non_standard_prodi_rows
FROM src.mahasiswa m
LEFT JOIN src.program_studi p
  ON m.prodi_raw = p.nama_prodi
WHERE p.kode_prodi IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| non_standard_prodi_rows |
| --- |
| 435 |

**Interpretasi**

435 dari 1.965 record (22,14%) tidak cocok persis dengan nama canonical. Ketidakcocokan bisa berupa alias, kapitalisasi atau spasi; periksa mapping sebelum klasifikasi.


## 3.10 Soal 12 — Mengidentifikasi variasi format tanggal masuk

**Tujuan pemeriksaan**

Mengelompokkan `tanggal_masuk_raw` berdasarkan format `YYYY-MM-DD`, `DD/MM/YYYY`, `DD-Mon-YYYY`, dan `OTHER`.

**Query SQL**

```sql
SELECT
    CASE
      WHEN tanggal_masuk_raw ~ '^\d{4}-\d{2}-\d{2}$'
        THEN 'YYYY-MM-DD'
      WHEN tanggal_masuk_raw ~ '^\d{2}/\d{2}/\d{4}$'
        THEN 'DD/MM/YYYY'
      WHEN tanggal_masuk_raw ~ '^\d{2}-[A-Za-z]{3}-\d{4}$'
        THEN 'DD-Mon-YYYY'
      ELSE 'OTHER'
    END AS format_tanggal,
    COUNT(*) AS jumlah
FROM src.mahasiswa
GROUP BY 1
ORDER BY 2 DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| format_tanggal | jumlah |
| --- | --- |
| YYYY-MM-DD | 1429 |
| DD/MM/YYYY | 346 |
| DD-Mon-YYYY | 190 |

**Interpretasi**

Terdapat 3 format: YYYY-MM-DD 1.429, DD/MM/YYYY 346, DD-Mon-YYYY 190; OTHER tidak muncul (0). Kesesuaian pola bukan jaminan tanggal kalender valid.

Kategori OTHER: 0 (tidak muncul pada hasil GROUP BY).


# 4. Profiling Tabel KRS


## 4.1 Soal 13 — Membandingkan jumlah record KRS dengan KRS unik

**Tujuan pemeriksaan**

Membandingkan jumlah seluruh record KRS dengan jumlah `krs_id` yang unik.

**Query SQL**

```sql
SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT krs_id) AS distinct_krs_id
FROM src.krs;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| raw_rows | distinct_krs_id |
| --- | --- |
| 57025 | 57000 |

**Interpretasi**

57.025 record dan 57.000 ID unik, selisih 25. ID berulang perlu ditelusuri.


## 4.2 Soal 14 — Mengidentifikasi duplikasi pengambilan mata kuliah

**Tujuan pemeriksaan**

Menemukan kombinasi `nim`, `kode_mk`, dan `semester_id` yang muncul lebih dari satu kali pada tabel KRS.

**Query SQL**

```sql
SELECT
    nim,
    kode_mk,
    semester_id,
    COUNT(*) AS jumlah
FROM src.krs
GROUP BY nim, kode_mk, semester_id
HAVING COUNT(*) > 1
ORDER BY jumlah DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| nim | kode_mk | semester_id | jumlah |
| --- | --- | --- | --- |
| 22IF0013 | IF302 | 2023G | 2 |
| 21TI0005 | TI101 | 2021G | 2 |
| 23TR0002 | TR204 | 2023E | 2 |
| 24DS0022 | DS102 | 2024G | 2 |
| 21SI0070 | MKU201 | 2021E | 2 |
| 23SI0072 | MKU101 | 2023G | 2 |
| 21BD0014 | MKU302 | 2022G | 2 |
| 21BD0005 | BD604 | 2023E | 2 |
| 23IF0077 | IF301 | 2024G | 2 |
| 22SI0026 | MKU202 | 2022E | 2 |
| 22IF0025 | IF101 | 2022G | 2 |
| 22TR0008 | TR301 | 2023G | 2 |
| 21TR0020 | MKU801 | 2024E | 2 |
| 21DS0054 | DS703 | 2024G | 2 |
| 21TI0022 | MKU502 | 2023G | 2 |
| 21DS0003 | DS202 | 2021E | 2 |
| 21DS0039 | DS703 | 2024G | 2 |
| 21SI0031 | SI604 | 2023E | 2 |
| 21TI0024 | MKU501 | 2023G | 2 |
| 21SI0017 | SI102 | 2021G | 2 |
| 21DS0027 | MKU801 | 2024E | 2 |
| 21TR0047 | TR801 | 2024E | 2 |
| 21SI0011 | SI101 | 2021G | 2 |
| 22TR0041 | TR203 | 2022E | 2 |
| 24SI0043 | MKU202 | 2024E | 2 |

**Interpretasi**

25 kombinasi NIM–MK–semester berulang; kemunculan maksimum 2 kali. Periksa kelas, status KRS, dan riwayat perubahan sebelum menyimpulkan duplikasi tidak sah.


## 4.3 Soal 15 — Menghitung kelebihan record KRS akibat duplikasi

**Tujuan pemeriksaan**

Menghitung total record yang melebihi satu record pada setiap kelompok kombinasi NIM, mata kuliah, dan semester yang duplikat.

**Query SQL**

```sql
SELECT SUM(jumlah - 1) AS excess_duplicate_krs
FROM (
    SELECT
        nim,
        kode_mk,
        semester_id,
        COUNT(*) AS jumlah
    FROM src.krs
    GROUP BY nim, kode_mk, semester_id
    HAVING COUNT(*) > 1
) x;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| excess_duplicate_krs |
| --- |
| 25 |

**Interpretasi**

25 kelebihan record atas kombinasi grain. Masing-masing kelompok dua record menyumbang sebuah kelebihan; tidak selalu sama jumlahnya dengan kelompok.


# 5. Profiling Tabel Nilai


## 5.1 Soal 16 — Menghitung nilai angka yang kosong

**Tujuan pemeriksaan**

Menghitung record dengan `nilai_angka` kosong, `NULL`, atau hanya berisi spasi.

**Query SQL**

```sql
SELECT COUNT(*) AS missing_nilai_angka
FROM src.nilai
WHERE TRIM(COALESCE(nilai_angka::text,'')) = '';
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| missing_nilai_angka |
| --- |
| 20 |

**Interpretasi**

20 record nilai angka kosong. Nilai yang belum diisi tidak boleh otomatis dianggap nol atau gagal.


## 5.2 Soal 17 — Mengidentifikasi nilai angka di luar rentang valid

**Tujuan pemeriksaan**

Menghitung nilai angka di luar rentang 0–100. Nilai kosong tidak dihitung sebagai nilai di luar rentang pada pemeriksaan ini.

**Query SQL**

```sql
SELECT COUNT(*) AS invalid_nilai_angka
FROM src.nilai
WHERE NULLIF(TRIM(nilai_angka::text),'') IS NOT NULL
  AND CAST(nilai_angka AS numeric) NOT BETWEEN 0 AND 100;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| invalid_nilai_angka |
| --- |
| 12 |

**Interpretasi**

12 record bernilai angka di luar 0–100 (nilai kosong dikecualikan). Perlu validasi dan klarifikasi.


## 5.3 Soal 18 — Menghitung statistik deskriptif nilai mahasiswa

**Tujuan pemeriksaan**

Menghitung jumlah nilai valid, nilai minimum, maksimum, dan rata-rata untuk nilai angka dalam rentang 0–100.

**Query SQL**

```sql
SELECT
    COUNT(*) AS valid_rows,
    MIN(CAST(nilai_angka AS numeric)) AS min_nilai,
    MAX(CAST(nilai_angka AS numeric)) AS max_nilai,
    AVG(CAST(nilai_angka AS numeric)) AS avg_nilai
FROM src.nilai
WHERE NULLIF(TRIM(nilai_angka::text),'') IS NOT NULL
  AND CAST(nilai_angka AS numeric) BETWEEN 0 AND 100;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| valid_rows | min_nilai | max_nilai | avg_nilai |
| --- | --- | --- | --- |
| 56968 | 34.8 | 100 | 77.39938 |

**Interpretasi**

56.968 nilai valid berada pada rentang 34,8–100 dengan rata-rata sekitar 77,39938. Ini statistik deskriptif atas skor valid, bukan evaluasi kualitas pembelajaran seluruhnya.


## 5.4 Soal 19 — Memeriksa konsistensi nilai angka dengan nilai huruf

**Tujuan pemeriksaan**

Menghitung record dengan ketidaksesuaian antara `nilai_angka` dan `nilai_huruf` berdasarkan aturan konversi berikut.

| Nilai Angka | Nilai Huruf |
|---|---|
| 85–100 | A |
| 80–<85 | AB |
| 75–<80 | B |
| 70–<75 | BC |
| 60–<70 | C |
| 50–<60 | D |
| 0–<50 | E |

**Query SQL**

```sql
WITH valid_score AS (
    SELECT
        *,
        CAST(nilai_angka AS numeric) AS score
    FROM src.nilai
    WHERE NULLIF(TRIM(nilai_angka::text),'') IS NOT NULL
      AND CAST(nilai_angka AS numeric) BETWEEN 0 AND 100
),
expected AS (
    SELECT
        *,
        CASE
          WHEN score >= 85 THEN 'A'
          WHEN score >= 80 THEN 'AB'
          WHEN score >= 75 THEN 'B'
          WHEN score >= 70 THEN 'BC'
          WHEN score >= 60 THEN 'C'
          WHEN score >= 50 THEN 'D'
          ELSE 'E'
        END AS expected_huruf
    FROM valid_score
)
SELECT COUNT(*) AS letter_mismatch
FROM expected
WHERE nilai_huruf <> expected_huruf;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| letter_mismatch |
| --- |
| 20 |

**Interpretasi**

20 record dengan nilai angka valid memiliki nilai huruf tidak sesuai aturan konversi dosen. Perlu verifikasi aturan/riwayat input; pembandingan <> juga tidak menilai NULL sebagai mismatch.


## 5.5 Soal 20 — Memeriksa konsistensi nilai angka dengan status kelulusan

**Tujuan pemeriksaan**

Menghitung record dengan ketidaksesuaian antara `nilai_angka` dan `status_lulus`, dengan ketentuan nilai minimal 60 dinyatakan `Lulus`, sedangkan nilai di bawah 60 dinyatakan `Tidak Lulus`.

**Query SQL**

```sql
WITH valid_score AS (
    SELECT
        *,
        CAST(nilai_angka AS numeric) AS score
    FROM src.nilai
    WHERE NULLIF(TRIM(nilai_angka::text),'') IS NOT NULL
      AND CAST(nilai_angka AS numeric) BETWEEN 0 AND 100
)
SELECT COUNT(*) AS status_mismatch
FROM valid_score
WHERE status_lulus <>
      CASE WHEN score >= 60 THEN 'Lulus' ELSE 'Tidak Lulus' END;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| status_mismatch |
| --- |
| 0 |

**Interpretasi**

0 ketidakcocokan status pada skor valid berdasarkan batas minimal 60 dan perbandingan SQL. Ini tidak menyatakan baris kosong atau skor invalid sudah benar.


## 5.6 Soal 21 — Mengidentifikasi duplikasi record nilai

**Tujuan pemeriksaan**

Menampilkan kombinasi `nim`, `kode_mk`, dan `semester_id` yang tercatat lebih dari satu kali pada tabel nilai.

**Query SQL**

```sql
SELECT
    nim,
    kode_mk,
    semester_id,
    COUNT(*) AS jumlah
FROM src.nilai
GROUP BY nim, kode_mk, semester_id
HAVING COUNT(*) > 1;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

*Tidak ada baris hasil (0 baris).*

**Interpretasi**

Tidak ditemukan kombinasi nilai NIM–MK–semester berulang (0 kelompok). Grain nilai merupakan kandidat yang kuat pada snapshot ini; tetap validasi revisi nilai.


# 6. Pemeriksaan Referential Integrity pada KRS dan Nilai


## 6.1 Soal 22 — Memeriksa NIM KRS yang tidak terdaftar sebagai mahasiswa

**Tujuan pemeriksaan**

Menghitung record KRS dengan NIM yang tidak ditemukan pada tabel mahasiswa.

**Query SQL**

```sql
SELECT COUNT(*) AS krs_nim_tidak_terdaftar
FROM src.krs k
LEFT JOIN src.mahasiswa m ON k.nim = m.nim
WHERE m.nim IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| krs_nim_tidak_terdaftar |
| --- |
| 0 |

**Interpretasi**

0 KRS tanpa pasangan NIM di mahasiswa pada pemeriksaan ini; master NIM masih memiliki duplikasi sehingga join dapat menggandakan record.


## 6.2 Soal 23 — Memeriksa NIM pada tabel nilai yang tidak terdaftar sebagai mahasiswa

**Tujuan pemeriksaan**

Menghitung record nilai dengan NIM yang tidak ditemukan pada tabel mahasiswa.

**Query SQL**

```sql
SELECT COUNT(*) AS nim_tidak_terdaftar
FROM src.nilai n
LEFT JOIN src.mahasiswa m ON n.nim = m.nim
WHERE m.nim IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| nim_tidak_terdaftar |
| --- |
| 0 |

**Interpretasi**

0 record nilai tanpa NIM mahasiswa pada snapshot ini. Cek uniqueness master sebelum join.


## 6.3 Soal 24 — Memeriksa kode mata kuliah yang tidak memiliki referensi

**Tujuan pemeriksaan**

Menghitung record nilai dengan `kode_mk` yang tidak ditemukan pada tabel `mata_kuliah`.

**Query SQL**

```sql
SELECT COUNT(*) AS orphan_nilai_mk
FROM src.nilai n
LEFT JOIN src.mata_kuliah mk ON n.kode_mk = mk.kode_mk
WHERE mk.kode_mk IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| orphan_nilai_mk |
| --- |
| 0 |

**Interpretasi**

0 nilai tanpa kode MK terdaftar pada pemeriksaan ini.


## 6.4 Soal 25 — Memeriksa semester nilai yang tidak memiliki referensi

**Tujuan pemeriksaan**

Menghitung record nilai dengan `semester_id` yang tidak ditemukan pada tabel `semester`.

**Query SQL**

```sql
SELECT COUNT(*) AS orphan_nilai_semester
FROM src.nilai n
LEFT JOIN src.semester s ON n.semester_id = s.semester_id
WHERE s.semester_id IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| orphan_nilai_semester |
| --- |
| 0 |

**Interpretasi**

0 nilai tanpa referensi semester pada pemeriksaan ini.


# 7. Profiling Aktivitas LMS


## 7.1 Soal 26 — Mengukur duplikasi aktivitas LMS

**Tujuan pemeriksaan**

Membandingkan jumlah seluruh record aktivitas LMS dengan jumlah `lms_event_id` unik.

**Query SQL**

```sql
SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT lms_event_id) AS distinct_event_id,
    COUNT(*) - COUNT(DISTINCT lms_event_id) AS duplicate_excess
FROM src.aktivitas_lms;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| raw_rows | distinct_event_id | duplicate_excess |
| --- | --- | --- |
| 200356 | 200326 | 30 |

**Interpretasi**

200.356 record, 200.326 ID event unik, 30 record berlebih. Perlu membedakan duplikasi teknis dari aktivitas riil.


## 7.2 Soal 27 — Menganalisis distribusi tipe aktivitas LMS

**Tujuan pemeriksaan**

Menampilkan setiap `tipe_event` dan jumlah aktivitas pada masing-masing tipe.

**Query SQL**

```sql
SELECT tipe_event, COUNT(*) AS jumlah
FROM src.aktivitas_lms
GROUP BY tipe_event
ORDER BY jumlah DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| tipe_event | jumlah |
| --- | --- |
| view_material | 56040 |
| login | 50136 |
| assignment_submit | 43859 |
| quiz_attempt | 40321 |
| forum_post | 10000 |

**Interpretasi**

view_material terbanyak (56.040), login 50.136, assignment_submit 43.859, quiz_attempt 40.321, forum_post 10.000. Frekuensi mentah belum setara dengan kualitas keterlibatan.


## 7.3 Soal 28 — Memeriksa kelengkapan skor kuis

**Tujuan pemeriksaan**

Menghitung aktivitas bertipe `quiz_attempt` yang tidak memiliki skor pada `skor_kuis`.

**Query SQL**

```sql
SELECT COUNT(*) AS quiz_missing_score
FROM src.aktivitas_lms
WHERE tipe_event = 'quiz_attempt'
  AND TRIM(COALESCE(skor_kuis::text,'')) = '';
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| quiz_missing_score |
| --- |
| 0 |

**Interpretasi**

0 quiz_attempt tanpa skor. Pemeriksaan kelengkapan tidak membuktikan semua skor valid.


## 7.4 Soal 29 — Mengidentifikasi skor pada aktivitas selain kuis

**Tujuan pemeriksaan**

Menghitung aktivitas selain `quiz_attempt` yang tetap memiliki nilai pada kolom `skor_kuis`.

**Query SQL**

```sql
SELECT COUNT(*) AS nonquiz_with_score
FROM src.aktivitas_lms
WHERE tipe_event <> 'quiz_attempt'
  AND TRIM(COALESCE(skor_kuis::text,'')) <> '';
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| nonquiz_with_score |
| --- |
| 0 |

**Interpretasi**

0 aktivitas non-kuis dengan skor terisi. Kondisi sesuai makna kolom pada pemeriksaan ini.


# 8. Profiling Tabel Pembayaran


## 8.1 Soal 30 — Mengidentifikasi nominal pembayaran negatif

**Tujuan pemeriksaan**

Menghitung record pembayaran dengan `nominal_bayar` kurang dari nol.

**Query SQL**

```sql
SELECT COUNT(*) AS negative_payment
FROM src.pembayaran
WHERE CAST(nominal_bayar AS numeric) < 0;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| negative_payment |
| --- |
| 5 |

**Interpretasi**

5 transaksi memiliki nominal bayar negatif. Periksa apakah koreksi/refund yang sah atau kesalahan data.


## 8.2 Soal 31 — Memeriksa tanggal pembayaran yang kosong

**Tujuan pemeriksaan**

Menghitung pembayaran dengan nominal positif tetapi `tanggal_bayar_raw` kosong, `NULL`, atau hanya berisi spasi.

**Query SQL**

```sql
SELECT COUNT(*) AS positive_payment_missing_date
FROM src.pembayaran
WHERE CAST(nominal_bayar AS numeric) > 0
  AND TRIM(COALESCE(tanggal_bayar_raw,'')) = '';
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| positive_payment_missing_date |
| --- |
| 12 |

**Interpretasi**

12 transaksi dengan nominal positif tidak memiliki tanggal pembayaran; berisiko mengganggu analisis waktu.


## 8.3 Soal 32 — Menganalisis distribusi status pembayaran

**Tujuan pemeriksaan**

Menampilkan jumlah record berdasarkan setiap nilai `status_pembayaran`.

**Query SQL**

```sql
SELECT status_pembayaran, COUNT(*) AS jumlah
FROM src.pembayaran
GROUP BY status_pembayaran
ORDER BY jumlah DESC;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| status_pembayaran | jumlah |
| --- | --- |
| Lunas | 7962 |
| Cicilan | 1077 |
| Belum Lunas | 461 |

**Interpretasi**

Lunas 7.962, Cicilan 1.077, Belum Lunas 461. Distribusi ini hanya status mentah, belum audit kesesuaian nominal dan status.


# 9. Profiling Tabel Kelulusan


## 9.1 Soal 33 — Memeriksa duplikasi data kelulusan

**Tujuan pemeriksaan**

Membandingkan jumlah seluruh record kelulusan dengan jumlah NIM unik.

**Query SQL**

```sql
SELECT
    COUNT(*) AS raw_rows,
    COUNT(DISTINCT nim) AS distinct_graduate_nim,
    COUNT(*) - COUNT(DISTINCT nim) AS duplicate_excess
FROM src.kelulusan;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| raw_rows | distinct_graduate_nim | duplicate_excess |
| --- | --- | --- |
| 347 | 345 | 2 |

**Interpretasi**

347 record kelulusan dengan 345 NIM unik, 2 record berlebih. Periksa apakah revisi kelulusan atau duplikasi.


## 9.2 Soal 34 — Menganalisis status kelulusan tepat waktu

**Tujuan pemeriksaan**

Menampilkan jumlah record berdasarkan setiap nilai `status_tepat_waktu`.

**Query SQL**

```sql
SELECT status_tepat_waktu, COUNT(*) AS jumlah
FROM src.kelulusan
GROUP BY status_tepat_waktu;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| status_tepat_waktu | jumlah |
| --- | --- |
| Ya | 347 |

**Interpretasi**

347 record berlabel Ya; kategori Tidak tidak muncul. Jangan menyimpulkan semua mahasiswa lulus tepat waktu: hanya record kelulusan yang tersedia, masih ada NIM berulang dan tidak ada kelompok terlambat.


# 10. Pemeriksaan Relasi Antar-Tabel


## 10.1 Soal 35 — Memeriksa aktivitas LMS dengan NIM yang tidak terdaftar

**Tujuan pemeriksaan**

Menghitung record aktivitas LMS dengan NIM yang tidak ditemukan pada tabel mahasiswa.

**Query SQL**

```sql
SELECT COUNT(*) AS orphan_lms_student
FROM src.aktivitas_lms l
LEFT JOIN src.mahasiswa m ON l.nim = m.nim
WHERE m.nim IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| orphan_lms_student |
| --- |
| 0 |

**Interpretasi**

0 aktivitas LMS dengan NIM tanpa pasangan di master mahasiswa. Master duplikat tetap perlu ditangani sebelum integrasi.


## 10.2 Soal 36 — Memeriksa aktivitas LMS dengan mata kuliah yang tidak terdaftar

**Tujuan pemeriksaan**

Menghitung record aktivitas LMS dengan `kode_mk` yang tidak ditemukan pada tabel mata kuliah.

**Query SQL**

```sql
SELECT COUNT(*) AS orphan_lms_course
FROM src.aktivitas_lms l
LEFT JOIN src.mata_kuliah mk ON l.kode_mk = mk.kode_mk
WHERE mk.kode_mk IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| orphan_lms_course |
| --- |
| 0 |

**Interpretasi**

0 aktivitas LMS dengan kode mata kuliah tanpa pasangan.


## 10.3 Soal 37 — Memeriksa pembayaran dengan NIM yang tidak terdaftar

**Tujuan pemeriksaan**

Menghitung record pembayaran dengan NIM yang tidak ditemukan pada tabel mahasiswa.

**Query SQL**

```sql
SELECT COUNT(*) AS orphan_payment_student
FROM src.pembayaran p
LEFT JOIN src.mahasiswa m ON p.nim = m.nim
WHERE m.nim IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| orphan_payment_student |
| --- |
| 0 |

**Interpretasi**

0 pembayaran dengan NIM tanpa pasangan pada mahasiswa.


## 10.4 Soal 38 — Memeriksa data kelulusan dengan NIM yang tidak terdaftar

**Tujuan pemeriksaan**

Menghitung record kelulusan dengan NIM yang tidak ditemukan pada tabel mahasiswa.

**Query SQL**

```sql
SELECT COUNT(*) AS orphan_graduation_student
FROM src.kelulusan g
LEFT JOIN src.mahasiswa m ON g.nim = m.nim
WHERE m.nim IS NULL;
```

**Hasil eksekusi PostgreSQL (DBeaver)**

| orphan_graduation_student |
| --- |
| 0 |

**Interpretasi**

0 kelulusan dengan NIM tanpa pasangan pada mahasiswa.


# 11. Rekapitulasi Hasil Data Profiling dan Data Quality
| No | Area | Indikator | Hasil | Status | Catatan |
| --- | --- | --- | --- | --- | --- |
| 1 | Dataset | Jumlah baris | 326.511 (10 tabel) | Tidak ditemukan masalah | Sesuai acuan |
| 2 | Dataset | Jumlah kolom | 5–11 | Tidak ditemukan masalah | Sesuai CSV |
| 3 | Mahasiswa | Record berlebih NIM | 15 | Perlu pemeriksaan | Master belum unik |
| 4 | Mahasiswa | Kelompok NIM duplikat | 15 | Perlu pemeriksaan | Maks. 2 |
| 5 | Mahasiswa | Kota asal kosong | 30 | Perlu pemeriksaan | 1,53% |
| 6 | Mahasiswa | Variasi prodi | 30 | Perlu pemeriksaan | 6 canonical |
| 7 | Mahasiswa | Variasi jenis kelamin | 6 | Perlu pemeriksaan | Alias/kode |
| 8 | Mahasiswa | Prodi tidak cocok | 435 | Perlu pemeriksaan | Exact match |
| 9 | Mahasiswa | Format tanggal | 3; OTHER 0 | Perlu pemeriksaan | Perlu parse tanggal |
| 10 | KRS | Record berlebih ID | 25 | Perlu pemeriksaan | 57.000 ID unik |
| 11 | KRS | Grain berlebih | 25 | Perlu pemeriksaan | 25 kelompok |
| 12 | Nilai | Kosong | 20 | Perlu pemeriksaan | Bukan nol |
| 13 | Nilai | Invalid | 12 | Perlu pemeriksaan | Di luar 0–100 |
| 14 | Nilai | Statistik valid | 56.968; 34,8–100; avg 77,39938 | Tidak ditemukan masalah | Hanya skor valid |
| 15 | Nilai | Mismatch huruf | 20 | Perlu pemeriksaan | Aturan dosen |
| 16 | Nilai | Mismatch status | 0 | Tidak ditemukan masalah | Skor valid saja |
| 17 | Nilai | Grain duplikat | 0 | Tidak ditemukan masalah | Pada snapshot |
| 18 | Relasi | NIM KRS yatim | 0 | Tidak ditemukan masalah | Master masih duplikat |
| 19 | Relasi | NIM nilai yatim | 0 | Tidak ditemukan masalah | Master masih duplikat |
| 20 | Relasi | MK nilai yatim | 0 | Tidak ditemukan masalah | Pada snapshot |
| 21 | Relasi | Semester nilai yatim | 0 | Tidak ditemukan masalah | Pada snapshot |
| 22 | LMS | ID event berlebih | 30 | Perlu pemeriksaan | 200.326 ID unik |
| 23 | LMS | Distribusi tipe | 5 tipe | Tidak ditemukan masalah | Lihat soal 27 |
| 24 | LMS | Skor kuis kosong | 0 | Tidak ditemukan masalah | Kelengkapan |
| 25 | LMS | Non-kuis dengan skor | 0 | Tidak ditemukan masalah | Konsistensi |
| 26 | Pembayaran | Nominal negatif | 5 | Perlu pemeriksaan | Koreksi/refund? |
| 27 | Pembayaran | Positif tanpa tanggal | 12 | Perlu pemeriksaan | Missing time |
| 28 | Pembayaran | Status | 3 kategori | Tidak ditemukan masalah | Lihat soal 32 |
| 29 | Kelulusan | NIM berlebih | 2 | Perlu pemeriksaan | 345 NIM unik |
| 30 | Kelulusan | Tepat waktu | 347 Ya, 0 Tidak | Data belum cukup | Tidak ada pembanding terlambat |
| 31 | Relasi LMS | NIM yatim | 0 | Tidak ditemukan masalah | Pada snapshot |
| 32 | Relasi LMS | MK yatim | 0 | Tidak ditemukan masalah | Pada snapshot |
| 33 | Relasi pembayaran | NIM yatim | 0 | Tidak ditemukan masalah | Pada snapshot |
| 34 | Relasi kelulusan | NIM yatim | 0 | Tidak ditemukan masalah | Pada snapshot |
# 12. Kesimpulan Praktikum

1. Dataset berisi 10 tabel, 326.511 record, 5–11 kolom. LMS merupakan sumber yang paling besar.
2. Kualitas yang perlu diperiksa ialah uniqueness (NIM, KRS, event LMS, kelulusan), completeness (kota, skor, tanggal bayar), validity (skor di luar domain, nominal negatif) dan consistency (alias prodi, jenis kelamin, status, format tanggal, nilai huruf).
3. Mahasiswa perlu diprioritaskan karena berperan sebagai master penghubung; nilai juga kritis untuk KPI akademik, sementara event LMS harus diperiksa sebelum agregasi.
4. Tidak ditemukan orphan pada delapan pemeriksaan hubungan yang diminta. Ini tidak menjamin semua relasi sempurna, khususnya jika master belum unik atau ada relasi lain yang belum diperiksa.
5. Sebelum cleansing, selidiki penyebab duplicate, validasi kamus referensi/aturan domain, pisahkan data tidak valid serta dokumentasikan keputusan penanganan di layer staging. Source tetap utuh.

## 12.1 Temuan Utama
- 15 kelebihan NIM mahasiswa dan 435 label prodi tidak cocok dengan master.
- 25 kelebihan grain KRS dan 30 kelebihan event LMS.
- 20 skor kosong, 12 skor invalid, 20 ketidaksesuaian huruf.
- 5 nominal bayar negatif, 12 bayar positif tanpa tanggal.
- Dua record kelulusan berlebih dan tidak terdapat label terlambat dalam snapshot.

## 12.2 Rekomendasi Pemeriksaan Lanjutan
1. Validasi candidate key/grain, bedakan perubahan historis dan duplikasi teknis.
2. Rancang mapping prodi serta parser tanggal; verifikasi aturan skor, status, dan nominal.
3. Validasi referensial lagi pada data terintegrasi dan ukur coverage kelulusan/input LMS.

# 13. Lampiran
## 13.1 Bukti Eksekusi Query
Seluruh 38 hasil aktual PostgreSQL disimpan pada folder Bukti_Hasil_CSV (Unit_1.2_Soal_01–38.csv), serta file ekspor lengkap Hasil_Modul_1_PostgreSQL_Aktual.csv. Soal 21 menghasilkan 0 baris, dan itu merupakan hasil valid. Tiga hasil environment juga tersedia. Screenshot aktual tambahan disertakan apabila dosen mewajibkannya.

## 13.2 Catatan Kendala Praktikum
| Kendala | Penyebab | Solusi |
|---|---|---|
| Ekspor awal gagal karena koneksi baru | DBeaver mencoba menjalankan query pada koneksi berbeda | Ekspor hasil pada koneksi aktif; 60 hasil aktual berhasil disimpan dalam satu CSV |
| Tanggal raw bervariasi | Dataset pembelajaran menyimpan format campuran | Profiling pola; standardisasi ditunda ke tahap yang sesuai |
| Data kelulusan hanya Ya | Snapshot tidak menyediakan kelompok terlambat | Laporkan keterbatasan, gunakan tambahan data hanya sesuai instruksi |

## 13.3 Referensi
- [Repository dosen dan template laporan](https://github.com/adamMaulachela/Data_Warehouse/tree/main/Laporan)
- [SQL resmi Unit 1.2](https://github.com/adamMaulachela/Data_Warehouse/blob/main/SQL/Modul_1_Unit_1.2.sql)
- [UADW v1.0](https://github.com/adamMaulachela/Data_Warehouse/tree/main/Dataset/UADW_v1.0)

**Akhir laporan**
