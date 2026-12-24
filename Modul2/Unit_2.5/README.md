# UNIT 2.5 - SCD, DATA INTEGRATION & DATA QUALITY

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

Merancang kebutuhan histori, SCD, data quality,
canonical mapping, integration, transformation
dan validation rules sebagai persiapan ETL.

## 2. Aktivitas A - Change Scenario Analysis

Perubahan atribut dibedakan menjadi koreksi
dan perubahan bisnis yang sah.

Koreksi typo, kapitalisasi dan kesalahan
input tidak memerlukan versi historis baru.

Perubahan status mahasiswa, SKS resmi dan
struktur organisasi dapat memerlukan histori.

Delapan skenario telah dirancang.

[Change Scenario Register](../RTM/Change_Scenario_Register.csv)

Frekuensi dan dampak pada register merupakan
estimasi desain, bukan hasil pengamatan histori.

## 3. Historical Requirement Statement

AQ-02 dan AQ-03 membutuhkan konteks program
studi mahasiswa yang sesuai dengan periode
analisis.

AQ-05 membutuhkan konteks angkatan, prodi
dan tanggal kelulusan.

Apabila mahasiswa resmi berpindah prodi,
fact lama harus mempertahankan prodi saat
kejadian dan fact baru menggunakan prodi baru.

Program studi tetap menjadi conformed
dimension tersendiri.

Riwayat keanggotaan prodi mahasiswa memerlukan
source assignment history yang terverifikasi.

Dataset saat ini tidak membuktikan tersedianya
riwayat perpindahan prodi.

Oleh karena itu, pemetaan berdasarkan master
mahasiswa saat ini harus diberi label current
source attribution, bukan historical attribution.

Untuk versi awal tanpa histori, gunakan waktu observasi yang terdokumentasi, bukan tanggal efektif bisnis rekaan. Fact historis yang memakai prodi saat ini harus ditandai sebagai atribusi proksi; jangan campur dengan atribusi historis terverifikasi. Perpindahan prodi resmi memerlukan histori assignment tambahan sebelum lookup as-of dapat diimplementasikan.

Tidak boleh membuat tanggal efektif atau
riwayat perpindahan yang tidak tersedia.

## 4. Aktivitas B - SCD Decision Matrix

| Attribute | Scenario | History | Strategy |
|---|---|---|---|
| nama_prodi | Koreksi typo | No | Type 1 |
| status_mahasiswa | Standardisasi label | No | Type 1 |
| nama_mk | Koreksi typo | No | Type 1 |
| tanggal_mulai | Koreksi kalender resmi | No | Type 1 |
| angkatan | Koreksi tahun masuk | No | Type 1 |
| status_mahasiswa | Aktif menjadi Cuti | Yes | Type 2 |
| sks | Perubahan kurikulum resmi | Yes | Type 2 |
| fakultas | Perubahan organisasi resmi | Yes | Type 2 |

Type 1 menimpa nilai yang dikoreksi.

Type 2 menghasilkan surrogate key baru
untuk perubahan bisnis yang membutuhkan histori.

Supporting attributes:

- effective_from.
- effective_to.
- is_current.
- version_number.

Periode efektif menggunakan interval
awal inklusif dan akhir eksklusif.

Setiap natural key memiliki maksimal satu
versi current dan periode tidak overlap.

Tanggal efektif bisnis harus berasal dari
sumber yang terverifikasi.

Jika hanya tanggal observasi tersedia,
tanggal tersebut tidak boleh diklaim sebagai
tanggal efektif historis yang sebenarnya.

Dimensi tanggal menggunakan Type 0.

[SCD Decision Matrix](../RTM/SCD_Decision_Matrix.csv)

## 5. Aktivitas C - Data Quality Rulebook

Data quality dimensions yang digunakan:

1. Completeness.
2. Uniqueness.
3. Validity.
4. Consistency.
5. Accuracy.
6. Referential Integrity.

### Profiling Evidence

| Issue | Result |
|---|---:|
| Duplicate mahasiswa | 15 |
| Duplicate KRS | 25 |
| Duplicate LMS | 30 |
| Duplicate kelulusan | 2 |
| Missing nilai | 20 |
| Invalid nilai | 12 |
| Missing kota asal | 30 |
| Variasi nama prodi | 30 |
| Variasi gender | 6 |
| Variasi status setelah trim | 5 |
| Missing reference mahasiswa | 0 |
| Missing reference mata kuliah | 0 |
| Missing reference semester | 0 |

Total kelebihan baris mahasiswa dan fact
adalah 72.

Kelebihan baris fact adalah 57.

Tidak ada penghapusan source pada fase DESIGN.

### Accuracy Limitation

Nilai 85 berada pada domain yang valid.

Namun, nilai tersebut belum tentu akurat
tanpa pembandingan dengan sumber resmi.

Domain validity tidak membuktikan accuracy.

[Data Quality Rulebook](../RTM/Data_Quality_Rulebook.csv)

## 6. Aktivitas D - Severity and Treatment

Duplicate hanya boleh dihapus dari staging
atau target apabila business key dan payload
telah diperiksa.

Jika duplicate memiliki atribut berbeda,
record harus diinvestigasi.

Nilai di luar domain tidak boleh dipotong
menjadi 0 atau 100 tanpa aturan resmi.

Raw score dipertahankan untuk audit.

Analytical score invalid menjadi NULL,
valid_flag menjadi 0 dan failure_flag NULL.

Missing kota asal dipertahankan sebagai NULL.

Atribut geografis tidak digunakan untuk lima
AQ utama.

Unknown member digunakan untuk dimension
reference yang tidak dapat diselesaikan
sesuai kebijakan ETL.

Business key utama yang hilang harus
dikarantina jika grain tidak dapat ditentukan.

[Severity and Treatment Register](../RTM/Severity_Treatment_Register.csv)

## 7. Aktivitas E - Canonical Mapping

### Program Studi

| Code | Canonical Name | Unique Students |
|---|---|---:|
| BD | Bisnis Digital | 291 |
| DS | Sains Data | 291 |
| IF | Informatika | 369 |
| SI | Sistem Informasi | 350 |
| TI | Teknologi Informasi | 369 |
| TR | Teknologi Rekayasa Komputer | 280 |
| Total | | 1950 |

Hasil verifikasi:

- Total record mahasiswa unik: 1950.
- Kode prodi kosong: 0.
- Kode cocok dengan master: 1950.
- Kode tidak cocok: 0.

Canonical mapping menggunakan master code
yang telah dinormalisasi dengan TRIM dan UPPER.

Contoh:

TI, Tek. Informasi dan variasi kapitalisasi
dipetakan ke Teknologi Informasi.

Mapping tidak dianggap sebagai perubahan SCD.

### Gender

L, M dan Laki-laki dipetakan ke Laki-laki.

P, F dan Perempuan dipetakan ke Perempuan.

Gender dipertahankan sebagai atribut pendukung dim_mahasiswa, dengan domain Laki-laki/Perempuan. Tidak menjadi atribut wajib KPI.

### Student Status

Variasi Aktif, AKTIF dan whitespace
dipetakan ke Aktif.

Variasi cuti dan Cuti dipetakan ke Cuti.

Lulus dipertahankan sebagai Lulus.

Canonical Mapping Register dibangun dari
hasil profiling SQL aktual.

Frekuensi prodi menggunakan mahasiswa unik,
sedangkan gender dan status menggunakan
baris source sebelum deduplikasi.

[Canonical Mapping Register](../RTM/Canonical_Mapping_Register.csv)

## 8. Aktivitas F - Integration Rules

Natural key digunakan untuk lookup
ke dimension surrogate key.

Master mahasiswa harus dideduplikasi
sebelum integrasi agar tidak terjadi
row multiplication.

### Integration Evidence

| Check | Unmatched |
|---|---:|
| KRS tanpa nilai | 0 |
| Nilai tanpa KRS | 0 |
| LMS grain tanpa KRS | 0 |
| Nilai tanpa aktivitas LMS | 0 |
| LMS grain tanpa nilai | 0 |

Kelima pemeriksaan menggunakan kombinasi
nim, kode_mk dan semester_id.

AQ-04 membutuhkan agregasi LMS terlebih
dahulu sebelum left join dengan nilai.

Tidak adanya kelompok zero-event pada
dataset saat ini tidak menghapus kategori
tersebut dari rancangan.

### Late Arriving Dimension

Fact dengan reference yang belum tersedia
dapat menggunakan unknown key sesuai
kebijakan dan dicatat dalam exception log.

Fact harus direkonsiliasi setelah
dimension member yang benar tersedia.

[Integration Rules](../RTM/Integration_Rules.csv)

## 9. Aktivitas G - Transformation Rules

Transformation mencakup standardisasi,
mapping, derived measure, format conversion,
deduplication dan surrogate key resolution.

### Grade Consistency

| Raw Status | Derived Status | Count |
|---|---|---:|
| Lulus | Lulus | 55211 |
| Tidak Lulus | Gagal | 1757 |
| Lulus | Invalid domain | 12 |
| Lulus | Missing | 19 |
| Tidak Lulus | Missing | 1 |

Seluruh nilai valid konsisten dengan
passing threshold 60.

Sebanyak 32 record tidak dapat digunakan
untuk menentukan status berbasis skor.

### Date Format Profiling

| Attribute | ISO Date | Slash Date | Other | ISO Timestamp |
|---|---:|---:|---:|---:|
| tanggal_ambil_raw | 41013 | 10266 | 5746 | 0 |
| tanggal_input_raw | 40903 | 10233 | 5864 | 0 |
| tanggal_masuk_raw | 1429 | 346 | 190 | 0 |
| tanggal_lahir_raw | 1436 | 337 | 192 | 0 |
| waktu_event | 0 | 0 | 0 | 200356 |
| tanggal_lulus_raw | 347 | 0 | 0 | 0 |
| semester.tanggal_mulai | 8 | 0 | 0 | 0 |
| semester.tanggal_selesai | 8 | 0 | 0 | 0 |

Profiling tersebut mengidentifikasi pola,
bukan validitas tanggal kalender.

Slash date harus diperiksa berdasarkan
format resmi source.

Tanggal ambigu tidak boleh ditebak.

Other format harus diinventarisasi dan
divalidasi sebelum ETL.

Tanggal lahir tidak digunakan dalam model
analitik utama karena tidak dibutuhkan AQ.

[Transformation Rules](../RTM/Transformation_Rules.csv)

## 10. Validation Rules

Target harus memenuhi grain uniqueness,
domain validity, referential integrity,
SCD period consistency dan reconciliation.

Validasi juga harus memastikan bahwa
agregasi LMS tidak menggandakan nilai.

Denominator nol menghasilkan NULL.

[Validation Rules](../RTM/Validation_Rules.csv)

## 11. Aktivitas H - Final Model Update

Model mempertahankan empat fact utama
dan lima conformed dimensions.

SCD Type 2 supporting attributes
ditambahkan pada dimension yang memerlukan
histori bisnis.

Fact tetap menggunakan surrogate foreign key.

Tidak ada perubahan grain fact.

Historical prodi assignment memerlukan
source tambahan apabila analisis historis
yang akurat diwajibkan.

[Final Dimensional Model](../Diagram/Final_Dimensional_Model.md)

## 12. Aktivitas I - ETL Readiness Matrix

Komponen desain telah didefinisikan.

Date parsing masih memerlukan verifikasi
format source pada persiapan implementasi.

SCD Type 2 membutuhkan perubahan bisnis
dan tanggal efektif yang terverifikasi.

[ETL Readiness Matrix](../RTM/ETL_Readiness_Matrix.csv)

## 13. Data Fitness Revisited

| AQ | Fitness | Limitation |
|---|---|---|
| AQ-01 | Conditionally Ready | Exclude invalid scores |
| AQ-02 | Conditionally Ready | Student prodi history unavailable |
| AQ-03 | Conditionally Ready | Student prodi history unavailable |
| AQ-04 | Conditionally Ready | Deduplicate and aggregate LMS |
| AQ-05 | Conditionally Ready | Recorded graduates only |

Perbandingan lulusan tepat waktu dengan
lulusan terlambat berstatus NOT READY.

Seluruh 345 lulusan unik yang tercatat
memiliki status Ya.

Tidak boleh membuat kelompok lulusan
terlambat menggunakan data sintetis.

## 14. Requirement-Model Traceability Final

Kelima AQ ditelusuri ke fact, quality
rules, integration rules dan transformation.

[Final Traceability](../RTM/RTM3_v1.0_Final_Traceability.csv)

## 15. Computational Thinking Reflection

### 1. Perubahan yang paling sulit dibedakan

Perubahan program studi dan status mahasiswa
karena dapat berupa koreksi administratif
atau perubahan bisnis yang sah.

### 2. Mengapa tidak semua menggunakan Type 2?

Koreksi sederhana tidak memerlukan histori.
Type 2 yang tidak diperlukan meningkatkan
kompleksitas dan jumlah record dimension.

### 3. Data quality issue paling berbahaya

Duplicate pada business key dan grain karena
dapat menyebabkan double counting dan KPI
yang salah.

### 4. Contoh valid tetapi belum tentu accurate

Nilai 85 valid pada domain 0 sampai 100,
tetapi belum tentu sama dengan nilai resmi.

### 5. Mengapa duplicate tidak langsung dihapus?

Duplicate dapat merepresentasikan revisi
atau kejadian bisnis yang berbeda.
Grain dan payload harus diperiksa dahulu.

### 6. Manfaat canonical mapping

Menyatukan representasi berbeda menjadi
makna bisnis yang konsisten sehingga
pengelompokan analitik tidak terpecah.

### 7. Integration dan transformation

Integration menentukan hubungan antar-source.
Transformation menentukan perubahan nilai
dan struktur dari source ke target.

### 8. Persiapan ETL

Unit 2.5 menetapkan aturan yang akan
diterjemahkan menjadi proses ekstraksi,
pembersihan, integrasi dan loading.

### 9. Evaluation dan Abstraction

Evaluation digunakan untuk menilai histori,
kualitas dan risiko data.

Abstraction digunakan untuk menyatukan
label, memilih atribut relevan dan
menentukan aturan bisnis yang konsisten.

## 16. Exit Reflection

### 1. Koreksi dan perubahan historis

Koreksi memperbaiki kesalahan.
Perubahan historis merepresentasikan
perubahan kondisi bisnis yang sah.

### 2. Kapan Type 1 digunakan?

Ketika nilai lama tidak perlu dipertahankan,
misalnya koreksi typo dan standardisasi.

### 3. Kapan Type 2 digunakan?

Ketika analisis membutuhkan kondisi
dimension pada waktu kejadian.

### 4. Mengapa surrogate key penting?

Surrogate key membedakan versi dimension
yang mempunyai natural key sama.

### 5. Validity dan accuracy

Validity mengukur kesesuaian dengan domain.
Accuracy mengukur kesesuaian dengan
kondisi atau sumber resmi.

### 6. Canonical value

Representasi standar untuk suatu makna
bisnis yang sama.

### 7. Integration dan transformation

Integration menghubungkan data antar-source.
Transformation mengubah data menjadi
bentuk target sesuai aturan.

### 8. Treatment sebelum ETL

Agar implementasi mengikuti keputusan
desain dan tidak mengubah fakta bisnis
tanpa dasar yang sah.

## 17. SQL Evidence

- [Referensi Prodi](../Bukti_Hasil_CSV/Unit_2.5_Referensi_Prodi.csv)
- [Canonical Prodi](../Bukti_Hasil_CSV/Unit_2.5_Canonical_Prodi.csv)
- [Konsistensi Nilai](../Bukti_Hasil_CSV/Unit_2.5_Konsistensi_Nilai.csv)
- [Integrasi Fact](../Bukti_Hasil_CSV/Unit_2.5_Integrasi_Fact.csv)
- [Format Tanggal](../Bukti_Hasil_CSV/Unit_2.5_Format_Tanggal.csv)
- [Master Prodi](../Bukti_Hasil_CSV/Unit_2.5_Master_Prodi.csv)

## 18. Final Design Gate

Status self-review: READY FOR ETL secara bersyarat untuk persiapan BUILD.

Status tersebut berlaku untuk memasuki
fase BUILD dengan batasan yang dicatat,
bukan berarti ETL telah berhasil.

Prasyarat implementasi:

- Verifikasi format tanggal ambigu.
- Implementasi deduplikasi dan exception log.
- Validasi surrogate key lookup.
- Implementasi SCD berdasarkan source resmi.
- Pertahankan batasan histori prodi.
- Jangan mengklaim perbandingan lulusan
  terlambat yang tidak tersedia.

Persetujuan resmi tetap menjadi kewenangan
dosen.

## 19. Kesimpulan

Unit 2.5 menghasilkan rancangan SCD,
data quality rules, canonical mapping,
integration, transformation, validation,
final traceability dan ETL readiness.

Modul 2 menyelesaikan fase DESIGN.

Implementasi fisik Data Warehouse dan ETL
dilakukan pada fase BUILD.
