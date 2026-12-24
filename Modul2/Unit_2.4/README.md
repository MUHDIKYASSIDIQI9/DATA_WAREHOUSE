# UNIT 2.4 - FACT TABLE & MEASURE DESIGN

## Identitas Mahasiswa

- Nama: Muh Diky Assidiqi
- NIM: 240306052
- Kelas: B
- Kelompok: 4
- Semester: 5
- Program Studi: Teknologi Informasi
- Studi Kasus: UADW v1.0
- Fase: DESIGN

## 1. Tujuan Praktikum

Merancang Fact Table berdasarkan validated grain,
menentukan surrogate foreign key, mengidentifikasi
stored dan derived measures, mengevaluasi additivity,
grain-measure compatibility, fact type dan
degenerate dimension.

## 2. Aktivitas A - Fact Candidate Review

| ID | Fact | Business Purpose | Process | AQ | Source |
|---|---|---|---|---|---|
| F-01 | fact_krs | Analisis pengambilan mata kuliah | BP-01 | AQ-02 | src.krs |
| F-02 | fact_penilaian | Analisis performa akademik | BP-02 | AQ-01 sampai AQ-04 | src.nilai |
| F-03 | fact_aktivitas_lms | Analisis aktivitas pembelajaran | BP-03 | AQ-04 | src.aktivitas_lms |
| F-04 | fact_kelulusan | Analisis ketepatan waktu kelulusan | BP-04 | AQ-05 | src.kelulusan |

### Grain Statements

- G-01: Satu pengambilan mata kuliah per mahasiswa
  per semester.
- G-02: Satu nilai akhir mahasiswa per mata kuliah
  per semester.
- G-03: Satu event LMS unik.
- G-04: Satu outcome kelulusan resmi per mahasiswa.

### Revalidasi Grain

| Process | Source Rows | Unique Grain | Duplicate Groups | Excess Rows | Maximum Rows per Grain |
|---|---:|---:|---:|---:|---:|
| KRS | 57025 | 57000 | 25 | 25 | 2 |
| Penilaian | 57000 | 57000 | 0 | 0 | 1 |
| Aktivitas LMS | 200356 | 200326 | 30 | 30 | 2 |
| Kelulusan | 347 | 345 | 2 | 2 | 2 |
| Total | 314728 | 314671 | 57 | 57 | - |

### Grain Evaluation

1. Setiap row memiliki satu arti business event.
2. Grain bersifat atomic terhadap kebutuhan analitik.
3. Grain konsisten dengan lima AQ.
4. Source mendukung grain berdasarkan hasil SQL.
5. Tidak ada pencampuran transaction dan snapshot.
6. Duplicate telah diidentifikasi.
7. Grain tidak terlalu agregat.

Jumlah 314671 merupakan proyeksi grain unik,
bukan jumlah baris fact yang telah diimplementasikan.

### Risk Register

| Fact | Risk | Treatment |
|---|---|---|
| KRS | Duplicate enrollment | Deduplikasi grain |
| Penilaian | Missing dan invalid score | Validasi domain |
| Aktivitas LMS | Duplicate event | Deduplikasi event ID |
| Kelulusan | Duplicate outcome dan satu kategori status | Validasi outcome dan batasan analitik |

## 3. Aktivitas B - Foreign Key Design

| Fact FK | Dimension | Dimension PK | Source Lookup |
|---|---|---|---|
| mahasiswa_key | dim_mahasiswa | mahasiswa_key | nim |
| mata_kuliah_key | dim_mata_kuliah | mata_kuliah_key | kode_mk |
| prodi_key | dim_program_studi | prodi_key | mahasiswa.kode_prodi_raw |
| semester_key | dim_semester | semester_key | semester_id |
| tanggal_ambil_key | dim_tanggal | tanggal_key | krs.tanggal_ambil_raw |
| tanggal_input_key | dim_tanggal | tanggal_key | nilai.tanggal_input_raw |
| tanggal_event_key | dim_tanggal | tanggal_key | aktivitas_lms.waktu_event |
| tanggal_lulus_key | dim_tanggal | tanggal_key | kelulusan.tanggal_lulus_raw |

### Foreign Key Assignment

| Fact | Surrogate Foreign Keys |
|---|---|
| F-01 | mahasiswa_key, mata_kuliah_key, prodi_key, semester_key, tanggal_ambil_key |
| F-02 | mahasiswa_key, mata_kuliah_key, prodi_key, semester_key, tanggal_input_key |
| F-03 | mahasiswa_key, mata_kuliah_key, prodi_key, semester_key, tanggal_event_key |
| F-04 | mahasiswa_key, prodi_key, tanggal_lulus_key |

Seluruh dimension telah dirancang pada Unit 2.3.

### Referential Integrity Evidence

| Fact | Source Rows | Missing Student | Missing Course | Missing Semester |
|---|---:|---:|---:|---:|
| KRS | 57025 | 0 | 0 | 0 |
| Penilaian | 57000 | 0 | 0 | 0 |
| Aktivitas LMS | 200356 | 0 | 0 | 0 |
| Kelulusan | 347 | 0 | N/A | N/A |

Tidak ada missing reference pada natural key
mahasiswa, mata kuliah dan semester yang diuji.

Pengujian menggunakan existence check, bukan
bukti bahwa join langsung aman dari duplikasi.

Mahasiswa harus dideduplikasi sebelum lookup.
Prodi dan tanggal masih membutuhkan validasi.

### Unknown Member Requirement

Setiap FK harus menunjuk dimension member yang valid.

Unknown member dengan key 0 direncanakan untuk
referensi yang belum dapat dipetakan.

Record yang kehilangan business key utama harus
dikarantina apabila grain tidak dapat ditentukan.

Implementasi unknown member dan FK constraint
dilakukan pada fase BUILD.

## 4. Aktivitas C - Measure Dictionary

| ID | Fact | Measure | Business Definition | Source atau Formula | Type | AQ |
|---|---|---|---|---|---|---|
| M-01 | F-01 | enrollment_count | Jumlah pengambilan MK | 1 per grain unik | Derived | AQ-02 |
| M-02 | F-02 | nilai_angka | Skor akhir mahasiswa | nilai.nilai_angka | Stored | AQ-01 sampai AQ-04 |
| M-03 | F-02 | valid_flag | Indikator skor valid | 1 jika skor 0-100, selain itu 0 | Derived | AQ-01 sampai AQ-04 |
| M-04 | F-02 | failure_flag | Indikator nilai gagal | 1 jika skor valid kurang dari 60 | Derived | AQ-01, AQ-02 |
| M-05 | F-03 | event_count | Jumlah event LMS unik | 1 per event unik | Derived | AQ-04 |
| M-06 | F-03 | durasi_menit | Durasi event dalam menit | aktivitas_lms.durasi_menit | Stored | Pendukung AQ-04 |
| M-07 | F-04 | graduate_count | Jumlah lulusan tercatat | 1 per outcome resmi | Derived | AQ-05 |
| M-08 | F-04 | masa_studi_bulan | Lama studi dalam bulan | kelulusan.masa_studi_bulan | Stored | Pendukung AQ-05 |
| M-09 | F-04 | ipk_final | IPK akhir lulusan | kelulusan.ipk_final | Stored | Analisis pendukung |
| M-10 | F-04 | on_time_flag | Indikator lulus tepat waktu | Mapping status_tepat_waktu | Derived | AQ-05 |

### Numeric Code Exclusion

NIM, kode mata kuliah, semester ID, surrogate key
dan event identifier bukan measure.

SKS merupakan atribut dim_mata_kuliah pada desain
ini dan tidak otomatis menjadi measure penilaian.

### Derived Measure Rules

valid_flag:

- 1 jika nilai numerik berada pada rentang 0-100.
- 0 jika missing, nonnumeric atau di luar domain.

failure_flag:

- 1 jika skor valid kurang dari 60.
- 0 jika skor valid minimal 60.
- NULL jika skor tidak valid.

on_time_flag:

- 1 jika status canonical Ya.
- 0 jika status canonical Tidak dan telah tervalidasi.
- NULL jika status tidak diketahui.

Enrollment count dapat dihitung dengan COUNT(*)
sehingga tidak wajib disimpan sebagai kolom fisik.

## 5. Measure Profiling Evidence

| Measure | Total | Missing | Nonnumeric | Invalid Domain | Valid Domain | Min | Max | Mean Valid |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| nilai_angka | 57000 | 20 | 0 | 12 | 56968 | -18 | 106 | 77.3994 |
| durasi_menit | 200356 | 0 | 0 | 0 | 200356 | 1 | 111 | 14.4694 |
| ipk_final | 347 | 0 | 0 | 0 | 347 | 2.26 | 3.43 | 2.9235 |
| masa_studi_bulan | 347 | 0 | 0 | 0 | 347 | 46 | 47 | 46.1124 |

Minimum dan maksimum mencakup nilai numerik
sebelum filter domain.

Rata-rata LMS dan kelulusan masih menggunakan
baris source sebelum deduplikasi.

### Derived Measure Validation

| Indicator | Result |
|---|---:|
| Total nilai | 57000 |
| Nilai valid | 56968 |
| Nilai invalid | 32 |
| Nilai gagal | 1757 |
| Nilai lulus | 55211 |
| Failure rate | 3.0842% |
| Mean valid score | 77.3994 |

Validasi rekonsiliasi:

- 56968 + 32 = 57000.
- 1757 + 55211 = 56968.
- Failure rate = 1757 / 56968 x 100%.

Hasil tersebut merupakan baseline profiling
source, bukan KPI produksi Data Warehouse.

### Graduation Status Evidence

| Status | Source Rows | Unique Students |
|---|---:|---:|
| Ya | 347 | 345 |

Seluruh status tercatat adalah Ya.

Proporsi tepat waktu pada lulusan tercatat
adalah 100 persen setelah deduplikasi.

Tidak tersedia kelompok lulusan terlambat
untuk perbandingan.

Hasil tidak dapat digeneralisasikan menjadi
graduation rate seluruh mahasiswa.

## 6. Aktivitas D - Additivity Matrix

| Measure | Classification | Aggregation | Reason |
|---|---|---|---|
| enrollment_count | Additive | SUM atau COUNT | Jumlah enrollment unik |
| nilai_angka | Non-additive sebagai skor | AVG | Total skor bukan KPI performa |
| valid_flag | Additive | SUM | Jumlah nilai valid |
| failure_flag | Additive | SUM | Jumlah nilai gagal |
| event_count | Additive | SUM | Jumlah event unik |
| durasi_menit | Additive | SUM | Total menit aktivitas tercatat |
| graduate_count | Additive | SUM | Jumlah outcome resmi unik |
| masa_studi_bulan | Additive sebagai total bulan-orang | SUM atau AVG | Total durasi dapat dijumlahkan |
| ipk_final | Non-additive | AVG | IPK bukan nilai yang dijumlahkan sebagai KPI |
| on_time_flag | Additive | SUM | Jumlah lulusan tepat waktu |

Jumlah skor valid dapat digunakan sebagai
komponen matematis perhitungan rata-rata.

Total durasi LMS tidak otomatis sama dengan
durasi waktu nyata apabila event overlap.

Jumlah lulusan dapat dijumlahkan pada kelompok
yang tidak overlap setelah deduplikasi.

Tidak ada measure semi-additive pada empat
fact utama yang dipilih.

Contoh semi-additive adalah jumlah mahasiswa
aktif pada periodic snapshot semester.
Measure tersebut tidak boleh dijumlahkan
lintas semester sebagai jumlah mahasiswa unik.

## 7. Aktivitas E - Grain-Measure Compatibility

| Fact | Measure | Compatible | Reason |
|---|---|---|---|
| F-01 | enrollment_count | Yes | Satu enrollment per grain |
| F-02 | nilai_angka | Yes | Satu skor akhir per grain |
| F-02 | valid_flag | Yes | Validitas satu skor |
| F-02 | failure_flag | Yes | Status kegagalan satu skor |
| F-03 | event_count | Yes | Satu event unik |
| F-03 | durasi_menit | Yes | Durasi satu event |
| F-04 | graduate_count | Yes | Satu outcome kelulusan |
| F-04 | masa_studi_bulan | Yes | Durasi studi satu lulusan |
| F-04 | ipk_final | Yes | IPK akhir satu lulusan |
| F-04 | on_time_flag | Yes | Status outcome kelulusan |
| F-02 | ipk_final | No | IPK akhir berbeda grain |
| F-02 | total_event_lms | Conditional | Harus diagregasi ke grain penilaian |
| F-03 | nilai_angka | No | Satu skor akan berulang pada banyak event |
| F-01 | nominal_pembayaran | No | Grain transaksi berbeda |

Measure yang tidak compatible tidak dimasukkan
ke fact utama.

Cross-fact analysis harus menggunakan agregasi
pada grain bersama sebelum join.

## 8. Aktivitas F - Fact Type Decision

| Fact | Selected Type | Reason |
|---|---|---|
| F-01 | Factless Fact | Mencatat kejadian pengambilan MK |
| F-02 | Transaction Fact | Mencatat outcome penilaian akhir |
| F-03 | Transaction Fact | Mencatat setiap event LMS |
| F-04 | Transaction Fact | Mencatat outcome kelulusan resmi |

Fact KRS memiliki karakter event-based,
namun dipilih sebagai factless fact karena
tidak membutuhkan measure numerik utama.

Student Semester Snapshot merupakan kandidat
periodic snapshot pada grain mahasiswa-semester.

Snapshot belum dipilih sebagai fact utama
karena AQ-02 dapat dihitung dari fact_penilaian.

Accumulating snapshot kelulusan belum dipilih
karena source tidak menyediakan milestone lengkap.

## 9. Aktivitas G - Degenerate Dimension Decision

| Fact | Identifier | Total | Empty | Unique | Excess |
|---|---|---:|---:|---:|---:|
| F-01 | krs_id | 57025 | 0 | 57000 | 25 |
| F-02 | nilai_id | 57000 | 0 | 57000 | 0 |
| F-03 | lms_event_id | 200356 | 0 | 200326 | 30 |
| F-04 | kelulusan_id | 347 | 0 | 345 | 2 |

### Design Decision

- krs_id: kandidat identifier enrollment pada fact.
- nilai_id: identifier audit penilaian.
- lms_event_id: degenerate identifier event LMS.
- kelulusan_id: identifier audit outcome kelulusan.

lms_event_id dipilih sebagai contoh degenerate
dimension karena mengidentifikasi event tanpa
memerlukan tabel dimension identifier tersendiri.

Tidak dibuat dim_lms_event_id, dim_krs_id,
dim_nilai_id atau dim_kelulusan_id.

Identifier tersebut bukan measure.

Keunikan identifier setelah deduplikasi harus
divalidasi sebelum constraint diterapkan.

## 10. Aktivitas H - Fact Specification

### F-01 - Fact KRS

- Fact Name: fact_krs.
- Process: BP-01 KRS.
- Business Purpose: analisis pengambilan MK.
- Grain: satu pengambilan MK per mahasiswa per semester.
- Fact Type: Factless Fact.
- FK: mahasiswa_key, mata_kuliah_key, prodi_key,
  semester_key, tanggal_ambil_key.
- Measure: enrollment_count sebagai hitungan turunan.
- Identifier: krs_id.
- Source: src.krs.
- Supported AQ: AQ-02 sebagai coverage check.
- Refresh: kandidat incremental atau periodik.
- Quality: 25 kelebihan baris.
- Target: satu record per grain valid.

### F-02 - Fact Penilaian (Model Utama)

- Fact Name: fact_penilaian.
- Process: BP-02 Penilaian.
- Business Purpose: analisis performa akademik.
- Grain: satu nilai akhir mahasiswa per MK per semester.
- Fact Type: Transaction Fact.
- FK: mahasiswa_key, mata_kuliah_key, prodi_key,
  semester_key, tanggal_input_key.
- Measures: nilai_angka, valid_flag, failure_flag.
- Identifier: nilai_id.
- Source: src.nilai.
- Supported AQ: AQ-01 sampai AQ-04.
- Refresh: kandidat periodik dengan upsert grain.
- Quality: 20 missing dan 12 invalid score.
- Target: nilai invalid tidak masuk denominator KPI.

### F-03 - Fact Aktivitas LMS

- Fact Name: fact_aktivitas_lms.
- Process: BP-03 Aktivitas LMS.
- Business Purpose: analisis engagement pembelajaran.
- Grain: satu event LMS unik.
- Fact Type: Transaction Fact.
- FK: mahasiswa_key, mata_kuliah_key, prodi_key,
  semester_key, tanggal_event_key.
- Measures: event_count, durasi_menit.
- Degenerate Dimension: lms_event_id.
- Source: src.aktivitas_lms.
- Supported AQ: AQ-04.
- Refresh: kandidat incremental event.
- Quality: 30 kelebihan baris.
- Target: satu record per event unik.

### F-04 - Fact Kelulusan

- Fact Name: fact_kelulusan.
- Process: BP-04 Kelulusan.
- Business Purpose: analisis outcome kelulusan.
- Grain: satu outcome resmi per mahasiswa.
- Fact Type: Transaction Fact.
- FK: mahasiswa_key, prodi_key, tanggal_lulus_key.
- Measures: graduate_count, masa_studi_bulan,
  ipk_final, on_time_flag.
- Identifier: kelulusan_id.
- Source: src.kelulusan.
- Supported AQ: AQ-05.
- Refresh: kandidat periodik berdasarkan outcome.
- Quality: 2 kelebihan baris dan satu kategori status.
- Target: satu outcome resmi yang tervalidasi.

Refresh expectation merupakan rancangan,
bukan jadwal ETL yang sudah diterapkan.

## 11. Aktivitas I - Updated Star Schema

Diagram menampilkan empat fact, lima shared
dimensions, surrogate key dan selected measures.

[Updated Star Schema Unit 2.4](../Diagram/Updated_Star_Schema_Unit_2.4.md)

Tidak ada DDL, index atau partitioning fisik.

## 12. Requirement-Fact Traceability

| AQ | KPI | Fact | Grain | Measures | Dimensions |
|---|---|---|---|---|---|
| AQ-01 | Course Failure Rate | F-02 | G-02 | failure_flag, valid_flag | D-02, D-04 |
| AQ-02 | Multiple Course Failure Rate | F-01, F-02 | G-01, G-02 | enrollment_count, failure_flag, valid_flag | D-01, D-02, D-03, D-04 |
| AQ-03 | Mean Valid Course Score | F-02 | G-02 | nilai_angka, valid_flag | D-01, D-03, D-04 |
| AQ-04 | Mean Score by LMS Engagement Band | F-02, F-03 | G-02, G-03 | nilai_angka, valid_flag, event_count | D-01, D-02, D-04 |
| AQ-05 | On-Time Graduation Rate Among Recorded Graduates | F-04 | G-04 | graduate_count, on_time_flag | D-01, D-03, D-05 |

## 13. KPI Aggregation Rules

### KPI-01 - Course Failure Rate

SUM(failure_flag) dibagi SUM(valid_flag)
dikali 100 persen per MK dan semester.

Jika denominator nol, hasil adalah NULL.

### KPI-02 - Multiple Course Failure Rate

Hitung jumlah MK berbeda yang gagal per
mahasiswa dan semester.

Numerator adalah mahasiswa yang gagal pada
minimal dua MK berbeda.

Denominator adalah mahasiswa dengan minimal
satu nilai valid pada prodi dan semester.

KRS digunakan untuk pemeriksaan cakupan,
bukan denominator utama.

### KPI-03 - Mean Valid Course Score

Jumlah skor valid dibagi jumlah nilai valid.

Bandingkan semester awal dan terakhir yang
tersedia pada masing-masing prodi.

### KPI-04 - Mean Score by LMS Engagement Band

Deduplikasi event LMS.

Agregasikan event ke grain mahasiswa,
mata kuliah dan semester.

Lakukan left join dari penilaian valid ke
hasil agregasi LMS.

Kelompokkan jumlah event menjadi:

- 0 event.
- 1 sampai 5 event.
- 6 sampai 10 event.
- Lebih dari 10 event.

Hitung rata-rata nilai valid per kelompok.

Hasil tidak membuktikan hubungan sebab-akibat.

### KPI-05 - On-Time Graduation Rate

Numerator adalah lulusan tercatat dengan
status tepat waktu yang tervalidasi.

Denominator adalah lulusan tercatat unik.

Jika status tidak diketahui, coverage status
harus dilaporkan bersama KPI.

Data aktual hanya memiliki status Ya.

Perbandingan dengan lulusan terlambat
belum dapat dilakukan.

## 14. Computational Thinking Reflection

### Pertanyaan 1

Measure yang paling sulit diklasifikasikan
adalah nilai_angka karena dapat dijumlahkan
sebagai komponen rata-rata, tetapi jumlah
skor bukan indikator performa yang tepat.

### Pertanyaan 2

Surrogate key dan semester_id dapat berbentuk
angka, tetapi keduanya merupakan identifier,
bukan measure.

### Pertanyaan 3

Risiko terbesar grain-measure incompatibility
adalah double counting dan KPI yang salah.

Contohnya satu nilai mahasiswa berulang
ketika digabungkan dengan banyak event LMS.

### Pertanyaan 4

IPK dan failure rate bersifat non-additive
karena penjumlahan langsung tidak mempunyai
makna analitik yang benar.

KPI rasio harus dihitung ulang dari komponen
numerator dan denominator.

### Pertanyaan 5

Penilaian, LMS dan kelulusan lebih tepat
menggunakan transaction fact.

KRS merupakan event factless fact.

Student Semester Snapshot merupakan kandidat
periodic snapshot untuk kondisi per semester.

### Pertanyaan 6

Student Semester Snapshot tidak dipilih
sebagai fact utama karena kebutuhan AQ-02
masih dapat dihitung dari penilaian atomic.

Pembayaran tidak dipilih karena tidak
mendukung lima AQ yang telah ditetapkan.

### Pertanyaan 7

Abstraction membantu memilih business event,
grain dan measure yang relevan.

Evaluation membantu menguji kualitas source,
additivity, compatibility dan traceability.

## 15. Exit Reflection

### Pertanyaan 1

Grain harus divalidasi ulang agar arti satu
row fact tetap konsisten dengan source dan AQ.

### Pertanyaan 2

Fact Table merepresentasikan kejadian bisnis,
sedangkan measure merupakan nilai yang diukur
dari kejadian tersebut.

### Pertanyaan 3

Numeric code digunakan sebagai identifier
dan tidak merepresentasikan besaran bisnis.

### Pertanyaan 4

Additive dapat dijumlahkan pada seluruh
dimension relevan.

Semi-additive hanya dapat dijumlahkan pada
sebagian dimension.

Non-additive tidak boleh dijumlahkan langsung
sebagai hasil analitik.

### Pertanyaan 5

Transaction fact merekam kejadian, sedangkan
periodic snapshot merekam kondisi pada periode
tertentu secara berkala.

### Pertanyaan 6

Grain-measure compatibility memastikan
measure mempunyai arti pada grain fact
yang telah ditentukan.

### Pertanyaan 7

Degenerate dimension menyimpan identifier
bisnis langsung pada fact tanpa membutuhkan
dimension table tersendiri.

## 16. SQL Evidence

- [Revalidasi Grain](../Bukti_Hasil_CSV/Unit_2.4_Revalidasi_Grain.csv)
- [Measure Profiling](../Bukti_Hasil_CSV/Unit_2.4_Measure_Profiling.csv)
- [Derived Measure](../Bukti_Hasil_CSV/Unit_2.4_Derived_Measure.csv)
- [Graduation Status](../Bukti_Hasil_CSV/Unit_2.4_Graduation_Status.csv)
- [Degenerate Dimension](../Bukti_Hasil_CSV/Unit_2.4_Degenerate_Dimension.csv)
- [Dimension Reference](../Bukti_Hasil_CSV/Unit_2.4_Dimension_Reference.csv)

## 17. Design Gate

Status self-review: PASS dengan catatan.

- [x] Grain konsisten.
- [x] Fact merepresentasikan business event.
- [x] Surrogate FK dirancang.
- [x] Measures memiliki business definition.
- [x] Additivity dianalisis.
- [x] Grain-measure compatibility dievaluasi.
- [x] Fact type memiliki alasan.
- [x] Degenerate dimension diidentifikasi.
- [x] Updated Star Schema tersedia.
- [x] Requirement traceability lengkap.
- [x] CT Reflection selesai.
- [x] Exit Reflection selesai.
- [x] RTM 3 v0.3 diperbarui.

Data quality, canonical mapping, SCD,
unknown member dan transformation rules
difinalisasi pada Unit 2.5.

PASS adalah hasil self-review desain,
bukan persetujuan resmi dosen.

## 18. Kesimpulan

Unit 2.4 menghasilkan empat Fact Specifications,
sepuluh candidate measures, sepuluh additivity
decisions, empat belas compatibility decisions,
foreign key mapping, fact type decisions,
degenerate dimension, updated Star Schema
dan requirement traceability.

Model tetap menggunakan grain Unit 2.1
dan dimensions Unit 2.3.

Tahap berikutnya adalah SCD, Data Integration
and Data Quality pada Unit 2.5.
