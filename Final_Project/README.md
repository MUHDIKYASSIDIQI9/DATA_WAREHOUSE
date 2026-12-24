# Final Project Data Warehouse

## Identitas Mahasiswa

- Nama: Muh Diky Assidiqi
- NIM: 240306052
- Kelas: B
- Kelompok: 4
- Semester: 5
- Program Studi: Teknologi Informasi
- Universitas: UIN Mataram
- Tahun: 2026

## Judul Proyek

Perancangan Data Warehouse untuk Analisis
Keberhasilan Studi dan Kelulusan Tepat Waktu.

## Studi Kasus

Universitas Digital Nusantara (UDN)
menggunakan Dataset UADW v1.0.

## Teknologi

- PostgreSQL 16.15
- DBeaver
- SQL
- PowerShell
- Microsoft Word

## Fokus Implementasi

AQ-1: Mata kuliah apa yang memiliki failure rate
tertinggi pada setiap semester selama periode
2021/2022 sampai 2024/2025?

## Tahapan Pengerjaan

1. Persiapan tabel referensi.
2. Data cleaning dan transformation.
3. Validasi hasil cleaning.
4. Loading dimension.
5. Validasi dimension.
6. Pre-load fact.
7. Loading fact.
8. Validasi fact.
9. Analisis KPI per semester.
10. Analisis KPI per mata kuliah.
11. Analisis Top 5 AQ-1.
12. Jawaban utama AQ-1.

## Dimensional Modeling

Dimension tables:

- dw.dim_date
- dw.dim_mahasiswa
- dw.dim_mata_kuliah
- dw.dim_semester

Fact tables:

- dw.fact_krs
- dw.fact_nilai

## Hasil Pengujian

| Indikator | Hasil |
|---|---:|
| Mahasiswa bersih | 1950 |
| Fact KRS | 57000 |
| Fact Nilai | 57000 |
| Nilai valid | 56968 |
| Nilai invalid | 12 |
| Nilai missing | 20 |
| Nilai lulus | 55211 |
| Nilai gagal | 1757 |
| Rata-rata nilai | 77.3994 |
| Failure rate | 3.0842% |
| Pass rate | 96.9158% |
| Total record dimensi | 3966 |
| Total record fakta | 114000 |

## Hasil Analisis AQ-1

Failure rate meningkat dari 1.4831% pada semester
2021/2022 Ganjil menjadi 3.9935% pada semester
2024/2025 Genap.

Big Data Bisnis memiliki failure rate tertinggi
di antara hasil peringkat pertama, yaitu 16.25%
pada semester 2024/2025 Ganjil.

Hasil tersebut bersifat deskriptif dan tidak
menunjukkan hubungan sebab-akibat.

## Struktur Folder

- SQL: 12 script pengerjaan dan pengujian.
- Bukti_Hasil_CSV: hasil validasi dan analisis.
- Laporan: laporan akhir dalam format PDF.

## Catatan

Implementasi fisik difokuskan pada AQ-1.
AQ lainnya merupakan rancangan analitik.

Dataset mentah dan log yang berpotensi memuat
informasi pribadi tidak disertakan dalam folder
Final Project pada repository ini.

## Referensi

Materi praktikum dan script referensi dosen:
https://github.com/adamMaulachela/Data_Warehouse

Dataset UADW v1.0.
