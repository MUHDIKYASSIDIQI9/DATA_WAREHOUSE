# RTM 3 v0.3 - Fact Table and Measure Design

# UNIT 2.1 - BUSINESS PROCESS & GRAIN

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

Mengidentifikasi proses bisnis berdasarkan kebutuhan
analitik Unit 1.3, menetapkan grain yang konsisten,
memvalidasi dukungan source data, serta menghindari
mixed grain dan double counting.

## 2. Aktivitas A - Process Identification

| AQ ID | Analytical Question | Business Process | Justification | Source |
|---|---|---|---|---|
| AQ-01 | Mata kuliah dengan failure rate tertinggi setiap semester | Penilaian | Nilai akhir menentukan kegagalan akademik | nilai, mata_kuliah, semester |
| AQ-02 | Proporsi mahasiswa gagal minimal dua mata kuliah berbeda antarprodi dan semester | Penilaian dan KRS | Mengidentifikasi kegagalan berulang dan cakupan pengambilan MK | nilai, krs, mahasiswa, program_studi, semester |
| AQ-03 | Perubahan rata-rata nilai valid per prodi dari semester awal hingga terakhir | Penilaian | Nilai akhir menjadi dasar pengukuran tren akademik | nilai, mahasiswa, program_studi, semester |
| AQ-04 | Perbedaan rata-rata nilai berdasarkan kelompok jumlah event LMS unik | Aktivitas LMS dan Penilaian | Menghubungkan keterlibatan LMS dengan hasil akademik | aktivitas_lms, nilai, mata_kuliah, semester |
| AQ-05 | Persentase lulusan tepat waktu berdasarkan angkatan, prodi dan tahun kelulusan serta kelayakan perbandingan lulusan terlambat | Kelulusan | Mengukur outcome penyelesaian studi | kelulusan, mahasiswa, program_studi |

## 3. Aktivitas B - Process Consolidation

### Business Process Register

| ID | Business Process | Main Event | Source Utama | Prioritas |
|---|---|---|---|---|
| BP-01 | Pengambilan mata kuliah | Mahasiswa mengambil satu mata kuliah | krs | Medium |
| BP-02 | Penilaian | Nilai akhir mata kuliah diterbitkan | nilai | High |
| BP-03 | Aktivitas LMS | Satu aktivitas pembelajaran tercatat | aktivitas_lms | High |
| BP-04 | Kelulusan | Penyelesaian studi mahasiswa tercatat | kelulusan | High |

### Konsolidasi Analytical Question

- BP-01 mendukung AQ-02.
- BP-02 mendukung AQ-01, AQ-02, AQ-03 dan AQ-04.
- BP-03 mendukung AQ-04.
- BP-04 mendukung AQ-05.

Mahasiswa, mata kuliah, semester dan program studi
merupakan entity atau konteks analitik, bukan proses bisnis.

Pembayaran tidak dipilih karena tidak menjadi fokus
lima Analytical Questions pada Unit 1.3.

## 4. Aktivitas C - Grain Drafting

### Grain Statement Register

| Grain ID | Process | Target Grain | Business Key | Reason |
|---|---|---|---|---|
| G-01 | KRS | Satu pengambilan mata kuliah oleh satu mahasiswa pada satu semester | nim, kode_mk, semester_id | Menjaga detail pengambilan MK |
| G-02 | Penilaian | Satu nilai akhir mahasiswa untuk satu mata kuliah pada satu semester | nim, kode_mk, semester_id | Mendukung analisis hasil akademik |
| G-03 | Aktivitas LMS | Satu event aktivitas LMS unik | lms_event_id | Menjaga detail aktivitas pembelajaran |
| G-04 | Kelulusan | Satu outcome kelulusan resmi per mahasiswa | nim | Menghindari penghitungan lulusan berulang |

## 5. Aktivitas D - Grain Challenge

### G-01 KRS

1. Source mendukung detail pengambilan mata kuliah.
2. Grain bersifat atomic pada level pengambilan MK.
3. Keunikan ditentukan oleh NIM, kode MK dan semester.
4. Terdapat 25 grup berulang dengan atribut bisnis identik.
5. Agregasi per semester menghilangkan detail mata kuliah.
6. Grain lebih detail dapat mencampurkan revisi administrasi.

### G-02 Penilaian

1. Source menyediakan nilai akhir mahasiswa.
2. Grain atomic pada level nilai akhir mata kuliah.
3. Keunikan berdasarkan NIM, kode MK dan semester.
4. Tidak ditemukan duplikasi pada kombinasi tersebut.
5. Agregasi prematur menghilangkan detail kegagalan MK.
6. Grain per komponen ujian tidak didukung source nilai akhir.

### G-03 Aktivitas LMS

1. Source menyediakan detail event pembelajaran.
2. Grain atomic pada level event.
3. Keunikan berdasarkan lms_event_id.
4. Terdapat 30 grup event berulang dengan atribut identik.
5. Agregasi prematur menghilangkan detail waktu dan tipe event.
6. Grain lebih detail dari event tidak didukung source.

### G-04 Kelulusan

1. Source menyediakan catatan outcome kelulusan.
2. Grain atomic pada level outcome resmi mahasiswa.
3. Keunikan target berdasarkan NIM.
4. Terdapat dua grup dengan atribut kelulusan identik.
5. Agregasi menghilangkan detail masa studi mahasiswa.
6. Grain per revisi dapat menyebabkan penghitungan lulusan ganda.

## 6. Aktivitas E - SQL Evidence

### 6.1 Hasil Validasi Grain

| Process | Total Baris | Grain Berbeda | Grup Duplikat | Kelebihan Baris |
|---|---:|---:|---:|---:|
| KRS | 57025 | 57000 | 25 | 25 |
| Penilaian | 57000 | 57000 | 0 | 0 |
| Aktivitas LMS | 200356 | 200326 | 30 | 30 |
| Kelulusan | 347 | 345 | 2 | 2 |
| Total | 314728 | 314671 | 57 | 57 |

### 6.2 Hasil Validasi Kualitas Grain

| Process | Grain Kosong | Grup Atribut Identik | Grup Atribut Berbeda |
|---|---:|---:|---:|
| KRS | 0 | 25 | 0 |
| Penilaian | 0 | 0 | 0 |
| Aktivitas LMS | 0 | 30 | 0 |
| Kelulusan | 0 | 2 | 0 |

### 6.3 Interpretasi

Seluruh grain didukung oleh level detail source.
Tidak ditemukan grain kosong.

Penilaian memenuhi keunikan grain yang diuji.
KRS, LMS dan kelulusan membutuhkan aturan deduplikasi
karena ditemukan 57 kelebihan baris dengan atribut
bisnis identik berdasarkan kolom yang diperiksa.

Identitas teknis catatan KRS dan kelulusan tidak
digunakan dalam perbandingan atribut bisnis.

Deduplikasi belum diterapkan pada source.
Aturan treatment akan dirinci pada Unit 2.5.

Validasi keunikan grain tidak membuktikan seluruh
atribut source telah memenuhi aturan kualitas data.

### 6.4 File Bukti

- [SQL Validasi Grain](../SQL/01_Unit_2.1_Validasi_Grain.sql)
- [SQL Validasi Kualitas Grain](../SQL/02_Unit_2.1_Validasi_Kualitas_Grain.sql)
- [CSV Validasi Grain](../Bukti_Hasil_CSV/Unit_2.1_Validasi_Grain.csv)
- [CSV Validasi Kualitas Grain](../Bukti_Hasil_CSV/Unit_2.1_Validasi_Kualitas_Grain.csv)

## 7. Aktivitas F - Grain Review

Metode review: self-review karena praktikum
dikerjakan secara individual.

- [x] Arti satu baris jelas.
- [x] Grain bukan sekadar nama tabel.
- [x] Tidak mencampurkan beberapa jenis event.
- [x] Mendukung Analytical Question.
- [x] Mendukung KPI dengan batasan kualitas data.
- [x] Dukungan source diperiksa.
- [x] Risiko duplicate dicatat.
- [x] Tidak melakukan agregasi prematur.

## 8. Requirement-Process-Grain Traceability

| AQ | KPI | Process | Grain | Source | Evidence |
|---|---|---|---|---|---|
| AQ-01 | Course Failure Rate | BP-02 | G-02 | nilai, mata_kuliah, semester | Unit 1.2, 1.3, SQL 2.1 |
| AQ-02 | Multiple Course Failure Rate | BP-01, BP-02 | G-01, G-02 | krs, nilai, mahasiswa, program_studi, semester | Unit 1.2, 1.3, SQL 2.1 |
| AQ-03 | Mean Valid Course Score | BP-02 | G-02 | nilai, mahasiswa, program_studi, semester | Unit 1.2, 1.3, SQL 2.1 |
| AQ-04 | Mean Score by LMS Engagement Band | BP-02, BP-03 | G-02, G-03 | nilai, aktivitas_lms, mata_kuliah, semester | Unit 1.2, 1.3, SQL 2.1 |
| AQ-05 | On-Time Graduation Rate Among Recorded Graduates | BP-04 | G-04 | kelulusan, mahasiswa, program_studi | Unit 1.2, 1.3, SQL 2.1 |

### Batasan Analitik

- AQ-01: nilai valid berada pada rentang 0-100.
  Kegagalan didefinisikan sebagai nilai kurang dari 60.
- AQ-02: hitung mata kuliah gagal yang berbeda.
  Denominator hanya mahasiswa dengan nilai valid.
- AQ-03: gunakan jumlah nilai valid dibagi jumlah
  record nilai valid, bukan rata-rata dari rata-rata.
- AQ-04: agregasikan event LMS unik ke grain
  mahasiswa, mata kuliah dan semester sebelum
  digabungkan dengan nilai. Kelompok event adalah
  0, 1-5, 6-10 dan lebih dari 10.
  Hubungan ini tidak membuktikan sebab-akibat.
- AQ-05: denominator adalah lulusan tercatat.
  Perbandingan dengan lulusan terlambat belum
  dinyatakan layak berdasarkan Unit 1.3.

## 9. Computational Thinking Reflection

### 1. Source paling kompleks

Aktivitas LMS karena memiliki volume 200356 baris
dan level detail yang berbeda dari data nilai.

### 2. Penerapan abstraction

Source disederhanakan menjadi empat proses bisnis:
KRS, penilaian, aktivitas LMS dan kelulusan.

### 3. Informasi yang diabaikan

Nama mahasiswa, email dan atribut administratif
tidak dijadikan grain karena bukan inti kejadian
bisnis. Atribut relevan dapat dipertimbangkan
sebagai dimension pada tahap berikutnya.

### 4. Keputusan grain paling sulit

Aktivitas LMS karena event memiliki level detail
lebih rendah daripada nilai akhir. Event harus
dipertahankan secara atomic dan diagregasikan
sebelum analisis gabungan dengan penilaian.

### 5. Risiko kesalahan grain

Kesalahan grain dapat menyebabkan mixed grain,
double counting, denominator yang salah dan
hasil KPI yang menyesatkan.

## 10. Exit Reflection

### Pertanyaan 1

Business process harus ditentukan terlebih dahulu
agar Fact Table dibangun berdasarkan kejadian
bisnis dan kebutuhan analitik, bukan sekadar
mengikuti struktur tabel sumber.

### Pertanyaan 2

Grain adalah definisi eksplisit mengenai arti
tepat satu baris pada Fact Table.

### Pertanyaan 3

Grain ambigu dapat menyebabkan ketidakkonsistenan
data, kesalahan agregasi dan double counting.

### Pertanyaan 4

Source grain menjelaskan arti satu baris pada
sumber, sedangkan target grain menjelaskan arti
satu baris pada Fact Table yang dirancang.

### Pertanyaan 5

Beberapa Analytical Questions dapat menggunakan
business process yang sama karena mengukur
kejadian bisnis yang sama dari sudut pandang
atau KPI yang berbeda.

## 11. Design Gate

Status self-review: PASS.

Empat business process dan empat grain telah
ditetapkan berdasarkan lima Analytical Questions.
Dukungan source dan risiko duplicate telah diuji.

Status PASS merupakan penilaian mandiri pada
tahap desain, bukan persetujuan resmi dosen.

Data quality treatment masih diperlukan sebelum
implementasi ETL. Tidak ada Fact Table fisik
yang dibuat pada Unit 2.1.

## 12. Kesimpulan

Unit 2.1 menghasilkan business process, grain,
SQL evidence dan traceability sebagai dasar
perancangan conceptual dimensional model
pada Unit 2.2.


---

# UNIT 2.2 - STAR SCHEMA & DIMENSIONAL MODEL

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

Mengidentifikasi candidate dimension, fact dan measure,
merancang conceptual Star Schema, menyusun Bus Matrix,
serta memastikan traceability terhadap kebutuhan analitik.

## 2. Dasar Perancangan

Model menggunakan lima Analytical Questions dari Unit 1.3
dan empat grain yang telah divalidasi pada Unit 2.1.

Tidak ditemukan grain kosong. Terdapat 57 kelebihan baris
dengan atribut bisnis identik yang membutuhkan deduplikasi
sebelum implementasi ETL.

## 3. Aktivitas A - Candidate Dimension Identification

| ID | Dimension | Business Meaning | Supported AQ | Source | Reason |
|---|---|---|---|---|---|
| D-01 | dim_mahasiswa | Konteks mahasiswa dan angkatan | AQ-01 sampai AQ-05 | mahasiswa | Identifikasi mahasiswa |
| D-02 | dim_mata_kuliah | Konteks mata kuliah | AQ-01 sampai AQ-04 | mata_kuliah | Analisis akademik per MK |
| D-03 | dim_program_studi | Konteks prodi mahasiswa | AQ-02, AQ-03, AQ-05 | mahasiswa, program_studi | Pengelompokan prodi |
| D-04 | dim_semester | Periode akademik | AQ-01 sampai AQ-04 | semester | Analisis tren akademik |
| D-05 | dim_tanggal | Waktu kejadian bisnis | AQ-05 dan analisis pendukung | Tanggal source event | Analisis waktu |

### Dimension per Business Process

| Process | Grain | Candidate Dimensions |
|---|---|---|
| KRS | Satu pengambilan MK per mahasiswa per semester | Mahasiswa, MK, Prodi, Semester, Tanggal |
| Penilaian | Satu nilai akhir per mahasiswa per MK per semester | Mahasiswa, MK, Prodi, Semester, Tanggal |
| Aktivitas LMS | Satu event LMS unik | Mahasiswa, MK, Prodi, Semester, Tanggal |
| Kelulusan | Satu outcome resmi per mahasiswa | Mahasiswa, Prodi, Tanggal |

Program studi merepresentasikan prodi mahasiswa,
bukan otomatis prodi pemilik mata kuliah.

Pemetaan historis prodi masih membutuhkan verifikasi.
Dimensi tanggal memiliki role tanggal pengambilan KRS,
tanggal input nilai, tanggal event dan tanggal kelulusan.

Tanggal input nilai bukan otomatis tanggal penerbitan nilai.

Dosen tidak dipilih karena tidak diperlukan oleh lima AQ
dan hubungan pengampu belum tersedia pada grain tersebut.

## 4. Aktivitas B - Candidate Fact Identification

| ID | Fact | Process | Grain | Supported AQ | Source |
|---|---|---|---|---|---|
| F-01 | fact_krs | BP-01 | G-01 | AQ-02 | krs |
| F-02 | fact_penilaian | BP-02 | G-02 | AQ-01 sampai AQ-04 | nilai |
| F-03 | fact_aktivitas_lms | BP-03 | G-03 | AQ-04 | aktivitas_lms |
| F-04 | fact_kelulusan | BP-04 | G-04 | AQ-05 | kelulusan |

Fact dipilih berdasarkan kejadian bisnis dan grain,
bukan hanya berdasarkan nama tabel sumber.

Fact penilaian digunakan bersama oleh beberapa AQ.

## 5. Aktivitas C - Candidate Measure Identification

| Fact | Measure | Business Meaning | Source atau Derivation | AQ | Status |
|---|---|---|---|---|---|
| fact_krs | enrollment_count | Jumlah pengambilan MK | Derived: 1 per grain unik | AQ-02 | Candidate |
| fact_penilaian | nilai_angka | Nilai akhir | nilai.nilai_angka | AQ-01 sampai AQ-04 | Conditional |
| fact_penilaian | valid_flag | Indikator nilai valid | Derived: nilai numerik 0-100 | AQ-01 sampai AQ-04 | Candidate |
| fact_penilaian | failure_flag | Indikator kegagalan | Derived: nilai valid kurang dari 60 | AQ-01, AQ-02 | Candidate |
| fact_aktivitas_lms | event_count | Jumlah event unik | Derived: 1 per event unik | AQ-04 | Candidate |
| fact_aktivitas_lms | durasi_menit | Durasi aktivitas | aktivitas_lms.durasi_menit | Pendukung AQ-04 | Conditional |
| fact_kelulusan | graduate_count | Jumlah lulusan tercatat | Derived: 1 per outcome resmi | AQ-05 | Candidate |
| fact_kelulusan | masa_studi_bulan | Lama studi | kelulusan.masa_studi_bulan | AQ-05 | Conditional |
| fact_kelulusan | ipk_final | IPK akhir | kelulusan.ipk_final | Analisis pendukung | Conditional |
| fact_kelulusan | on_time_flag | Indikator tepat waktu | Mapping status_tepat_waktu | AQ-05 | Conditional |

Fact KRS merupakan kandidat factless fact.
Enrollment count dapat dihitung dari jumlah grain unik.

NIM, kode MK dan identifier lainnya bukan measure.

Nilai tidak valid tidak dianggap gagal maupun lulus.
Klasifikasi additivity dibahas pada Unit 2.4.

## 6. Aktivitas D - Conceptual Star Schema

Model utama adalah fact_penilaian dengan grain satu
nilai akhir mahasiswa per mata kuliah per semester.

Dimension yang terhubung secara langsung adalah:

- dim_mahasiswa
- dim_mata_kuliah
- dim_program_studi
- dim_semester
- dim_tanggal

Model keseluruhan menggunakan empat Star Schema
dengan shared dimensions atau fact constellation.

Fact dengan grain berbeda tidak digabungkan langsung.

File diagram:

[Conceptual Star Schema](../Diagram/Conceptual_Star_Schema.md)

## 7. Aktivitas E - Star vs Snowflake Evaluation

| Aspek | Star Schema | Snowflake Schema |
|---|---|---|
| Dimension | Denormalized | Normalized |
| Join | Lebih sedikit | Lebih banyak |
| Query | Sederhana | Lebih kompleks |
| Redundansi | Relatif tinggi | Relatif rendah |
| Keterbacaan | Tinggi | Lebih kompleks |

1. Star Schema cukup untuk lima Analytical Questions.
2. Prodi dan fakultas berpotensi dinormalisasi.
3. Snowflaking dapat mengurangi redundansi atribut.
4. Snowflaking menambah join dan kompleksitas query.
5. Pilihan konseptual adalah Star Schema.

Fakultas dapat menjadi atribut dim_program_studi.

## 8. Aktivitas F - Initial Bus Matrix

| Process | Mahasiswa | MK | Prodi | Semester | Tanggal |
|---|---|---|---|---|---|
| KRS | X | X | X | X | X |
| Penilaian | X | X | X | X | X |
| Aktivitas LMS | X | X | X | X | X |
| Kelulusan | X | - | X | - | X |

### Candidate Conformed Dimensions

- Mahasiswa: empat fact.
- Mata Kuliah: tiga fact.
- Program Studi: empat fact.
- Semester: tiga fact.
- Tanggal: empat fact dengan role berbeda.

Conformance membutuhkan definisi dan pemetaan
identitas yang konsisten lintas proses.

## 9. Aktivitas G - Requirement Model Traceability

| AQ | Process | Grain | Dimensions | Fact | Measures |
|---|---|---|---|---|---|
| AQ-01 | BP-02 | G-02 | D-02, D-04 | F-02 | valid_flag, failure_flag |
| AQ-02 | BP-01, BP-02 | G-01, G-02 | D-01, D-02, D-03, D-04 | F-01, F-02 | enrollment_count, valid_flag, failure_flag |
| AQ-03 | BP-02 | G-02 | D-01, D-03, D-04 | F-02 | nilai_angka, valid_flag |
| AQ-04 | BP-02, BP-03 | G-02, G-03 | D-01, D-02, D-04 | F-02, F-03 | nilai_angka, valid_flag, event_count |
| AQ-05 | BP-04 | G-04 | D-01, D-03, D-05 | F-04 | graduate_count, on_time_flag |

### Aturan Analitik

AQ-01:
Jumlah nilai gagal dibagi jumlah nilai valid.

AQ-02:
Hitung mahasiswa yang gagal pada minimal dua MK
berbeda. Denominator adalah mahasiswa dengan
minimal satu nilai valid per prodi dan semester.
KRS digunakan untuk pemeriksaan cakupan.

AQ-03:
Jumlah skor valid dibagi jumlah record nilai valid.
Bandingkan semester awal dan akhir per prodi.

AQ-04:
Agregasikan event LMS unik ke grain mahasiswa,
MK dan semester sebelum digabungkan dengan nilai.
Gunakan left join dari nilai valid agar mahasiswa
tanpa event LMS tetap masuk kelompok nol event.

Kelompok event: 0, 1-5, 6-10, lebih dari 10.
Hubungan ini tidak membuktikan sebab-akibat.

AQ-05:
Persentase tepat waktu dihitung pada lulusan tercatat.
Perbandingan dengan lulusan terlambat belum layak
berdasarkan batasan data fitness Unit 1.3.

Snapshot mahasiswa-semester dapat dipertimbangkan
sebagai agregat turunan untuk AQ-02.

## 10. Aktivitas H - Model Review

1. Fact merepresentasikan business event.
2. Dimension merepresentasikan analytical context.
3. Grain konsisten dengan Unit 2.1.
4. Tidak semua source menjadi dimension.
5. Shared dimension menghindari duplikasi konsep.
6. Measure sesuai kebutuhan AQ.
7. Tidak menggunakan over-snowflaking.
8. Model cukup sederhana untuk kebutuhan analitik.

## 11. Data Fitness

| Model Element | Concern | Required Treatment |
|---|---|---|
| dim_program_studi | Variasi label prodi | Canonical mapping |
| dim_tanggal | Format tanggal | Parsing dan validasi |
| fact_krs | 25 kelebihan baris | Deduplikasi |
| fact_penilaian | Domain nilai | Validasi 0-100 |
| fact_aktivitas_lms | 30 kelebihan baris | Deduplikasi event |
| fact_kelulusan | 2 kelebihan baris | Validasi outcome resmi |
| fact_kelulusan | Status tepat waktu | Validasi domain dan coverage |

## 12. Computational Thinking Reflection

1. Source disederhanakan menjadi empat proses bisnis
   berdasarkan kejadian yang dianalisis.

2. Grain menentukan konteks dimension yang relevan.

3. Program studi paling sulit diklasifikasikan karena
   dapat menjadi atribut mahasiswa atau dimension
   tersendiri. Dipilih sebagai kandidat shared dimension.

4. Pembayaran dan dosen tidak dipilih karena tidak
   diperlukan oleh lima Analytical Questions.

5. Star Schema dipilih karena mudah dipahami dan
   mengurangi kompleksitas query analitik.

6. Mahasiswa, MK, prodi, semester dan tanggal
   merupakan kandidat conformed dimensions.

## 13. Exit Reflection

### Pertanyaan 1

Dimension harus ditentukan berdasarkan konteks
analitik, bukan hanya keberadaan tabel sumber.

### Pertanyaan 2

Grain menentukan arti satu baris fact dan
mengendalikan dimension serta measure yang sesuai.

### Pertanyaan 3

Fact merepresentasikan kejadian bisnis.
Measure merupakan nilai yang diukur dari kejadian.

### Pertanyaan 4

Beberapa AQ dapat menggunakan fact yang sama
jika berasal dari business process dan grain yang sama.

### Pertanyaan 5

Bus Matrix menunjukkan penggunaan dimension
lintas business process untuk menjaga konsistensi.

### Pertanyaan 6

Star Schema menjadi baseline karena sederhana,
mudah dipahami dan mendukung query analitik.

## 14. Design Gate

Status self-review konseptual: PASS.

- [x] Grain konsisten.
- [x] Dimension merupakan analytical context.
- [x] Fact merepresentasikan event.
- [x] Measure relevan.
- [x] Star Schema dirancang.
- [x] Bus Matrix tersedia.
- [x] Conformed dimension teridentifikasi.
- [x] Traceability tersedia.
- [x] Tidak membuat DDL final.
- [x] Tidak mengimplementasikan SCD.

PASS merupakan hasil self-review desain,
bukan persetujuan resmi dosen.

## 15. Kesimpulan

Unit 2.2 menghasilkan empat candidate facts,
lima candidate dimensions, sepuluh candidate measures,
conceptual Star Schema, Bus Matrix dan traceability
sebagai dasar Dimension Table Design Unit 2.3.


---

# UNIT 2.3 - DIMENSION TABLE DESIGN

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

Merancang dimension berdasarkan kebutuhan analitik,
menentukan natural key dan surrogate key, memilih
atribut, merancang hierarchy, role-playing dimension,
conformed dimension serta kandidat SCD.

## 2. Business Purpose Register

| ID | Dimension | Business Purpose | Supported AQ |
|---|---|---|---|
| D-01 | dim_mahasiswa | Identifikasi mahasiswa dan angkatan | AQ-01 sampai AQ-05 |
| D-02 | dim_mata_kuliah | Analisis berdasarkan mata kuliah | AQ-01 sampai AQ-04 |
| D-03 | dim_program_studi | Analisis berdasarkan prodi dan fakultas | AQ-02, AQ-03, AQ-05 |
| D-04 | dim_semester | Analisis periode akademik | AQ-01 sampai AQ-04 |
| D-05 | dim_tanggal | Analisis waktu kejadian dan kelulusan | AQ-05 dan pendukung |

## 3. Natural Key dan Surrogate Key

| Dimension | Natural Key | Surrogate Key | Source |
|---|---|---|---|
| dim_mahasiswa | nim | mahasiswa_key | src.mahasiswa |
| dim_mata_kuliah | kode_mk | mata_kuliah_key | src.mata_kuliah |
| dim_program_studi | kode_prodi | prodi_key | src.program_studi |
| dim_semester | semester_id | semester_key | src.semester |
| dim_tanggal | tanggal | tanggal_key | Generated calendar |

Surrogate key digunakan untuk memisahkan identitas
Data Warehouse dari identitas operasional source.

Surrogate key direncanakan menggunakan integer.
Tanggal dapat menggunakan integer YYYYMMDD.

Natural key mahasiswa dan prodi tetap disimpan
untuk kebutuhan lookup dan integrasi.

Keunikan natural key pada satu snapshot tidak
membuktikan stabilitasnya sepanjang waktu.

## 4. Hasil Natural Key Profiling

| Dimension | Total Baris | Key Kosong | Key Unik | Kelebihan Key |
|---|---:|---:|---:|---:|
| Mahasiswa | 1965 | 0 | 1950 | 15 |
| Mata Kuliah | 208 | 0 | 208 | 0 |
| Program Studi | 6 | 0 | 6 | 0 |
| Semester | 8 | 0 | 8 | 0 |

Dimensi tanggal belum memiliki source table karena
akan dibangkitkan berdasarkan rentang tanggal valid.

### Validasi Duplikasi Mahasiswa

- Grup duplikat: 15.
- Kelebihan baris: 15.
- Grup atribut identik: 15.
- Grup atribut berbeda: 0.
- Maksimum baris per NIM: 2.

Seluruh grup duplikat identik berdasarkan atribut
yang diuji. Tidak ada bukti perubahan historis
pada grup tersebut.

Target awal dim_mahasiswa adalah 1950 natural key
unik sebelum mempertimbangkan versi SCD dan
unknown member.

## 5. Attribute Selection Matrix

| Dimension | Selected Attributes | Excluded Attributes | Reason |
|---|---|---|---|
| Mahasiswa | nim, jenis_kelamin, angkatan, kota_asal, status | email_kampus, nama, tanggal_lahir_raw | Meminimalkan data pribadi dan atribut yang tidak diperlukan |
| Mata Kuliah | kode_mk, nama_mk, sks, kategori, aktif | semester_rekomendasi | Tidak diperlukan untuk lima AQ utama |
| Program Studi | kode_prodi, nama_prodi, fakultas, departemen, status | Variasi label mentah | Gunakan nilai canonical |
| Semester | semester_id, tahun_akademik, term, urutan_tahun, tanggal_mulai, tanggal_selesai | Tidak ada | Mendukung periode akademik |
| Tanggal | tanggal, hari, bulan, kuartal, tahun | Timestamp lengkap | Dimension berada pada grain tanggal |

Atribut prodi mahasiswa dipetakan ke dim_program_studi
melalui lookup saat ETL.

Label raw dipertahankan pada source atau staging
untuk kebutuhan audit, bukan sebagai label analitik.

## 6. Attribute Dictionary

Tipe data berikut merupakan rancangan target,
bukan struktur fisik yang sudah diimplementasikan.

| Dimension | Attribute | Target Type | Source atau Derivation | Treatment |
|---|---|---|---|---|
| Mahasiswa | mahasiswa_key | INTEGER | Generated | Surrogate key |
| Mahasiswa | nim | VARCHAR | mahasiswa.nim | Trim dan deduplikasi |
| Mahasiswa | jenis_kelamin | VARCHAR | mahasiswa.jk_raw | Canonical mapping L/P |
| Mahasiswa | angkatan | INTEGER | mahasiswa.angkatan | Validasi tahun |
| Mahasiswa | kota_asal | VARCHAR | mahasiswa.kota_asal_raw | Trim, Unknown jika kosong |
| Mahasiswa | status | VARCHAR | mahasiswa.status_raw | Canonical mapping |
| Mata Kuliah | mata_kuliah_key | INTEGER | Generated | Surrogate key |
| Mata Kuliah | kode_mk | VARCHAR | mata_kuliah.kode_mk | Trim |
| Mata Kuliah | nama_mk | VARCHAR | mata_kuliah.nama_mk | Standardisasi |
| Mata Kuliah | sks | INTEGER | mata_kuliah.sks | Validasi domain |
| Mata Kuliah | kategori | VARCHAR | mata_kuliah.kategori | Standardisasi |
| Mata Kuliah | aktif | BOOLEAN | mata_kuliah.aktif | Validasi dan mapping |
| Program Studi | prodi_key | INTEGER | Generated | Surrogate key |
| Program Studi | kode_prodi | VARCHAR | program_studi.kode_prodi | Trim dan uppercase |
| Program Studi | nama_prodi | VARCHAR | program_studi.nama_prodi | Canonical label |
| Program Studi | fakultas | VARCHAR | program_studi.fakultas | Standardisasi |
| Program Studi | departemen | VARCHAR | program_studi.departemen | Standardisasi |
| Program Studi | status | VARCHAR | program_studi.status | Validasi domain |
| Semester | semester_key | INTEGER | Generated | Surrogate key |
| Semester | semester_id | VARCHAR | semester.semester_id | Trim |
| Semester | tahun_akademik | VARCHAR | semester.tahun_akademik | Validasi format |
| Semester | term | VARCHAR | semester.term | Ganjil atau Genap |
| Semester | urutan_tahun | INTEGER | semester.urutan_tahun | Validasi urutan |
| Semester | tanggal_mulai | DATE | semester.tanggal_mulai | Validasi tanggal |
| Semester | tanggal_selesai | DATE | semester.tanggal_selesai | Validasi tanggal |
| Tanggal | tanggal_key | INTEGER | Generated YYYYMMDD | Unique |
| Tanggal | tanggal | DATE | Generated calendar | Natural key |
| Tanggal | hari | INTEGER | Extract day | 1 sampai 31 |
| Tanggal | bulan | INTEGER | Extract month | 1 sampai 12 |
| Tanggal | kuartal | INTEGER | Extract quarter | 1 sampai 4 |
| Tanggal | tahun | INTEGER | Extract year | Tahun kalender |

## 7. Attribute Profiling

| Attribute | Total | Missing | Variasi Setelah Trim | Variasi Setelah Lowercase |
|---|---:|---:|---:|---:|
| mahasiswa.angkatan | 1965 | 0 | 4 | 4 |
| mahasiswa.jk_raw | 1965 | 0 | 6 | 6 |
| mahasiswa.kode_prodi_raw | 1965 | 0 | 12 | 6 |
| mahasiswa.kota_asal_raw | 1965 | 30 | 20 | 20 |
| mahasiswa.prodi_raw | 1965 | 0 | 30 | 19 |
| mahasiswa.status_raw | 1965 | 0 | 5 | 3 |
| mata_kuliah.kategori | 208 | 0 | 2 | 2 |
| mata_kuliah.sks | 208 | 0 | 3 | 3 |
| program_studi.fakultas | 6 | 0 | 1 | 1 |
| semester.term | 8 | 0 | 2 | 2 |

### Interpretasi

1. Angkatan memiliki empat domain: 2021 sampai 2024.
2. Jenis kelamin memiliki enam variasi label.
3. Nama prodi membutuhkan canonical mapping.
4. Kode prodi berkurang dari 12 menjadi 6 variasi
   setelah normalisasi huruf.
5. Kota asal memiliki 30 nilai kosong.
6. Status mahasiswa membutuhkan standardisasi.
7. SKS memiliki domain 2, 3 dan 6.
8. Semester memiliki domain Ganjil dan Genap.
9. Enam prodi berada pada satu nilai fakultas.

### Candidate Canonical Mapping

| Attribute | Raw Values | Target |
|---|---|---|
| Jenis kelamin | L, Laki-laki, M | L |
| Jenis kelamin | P, Perempuan, F | P |
| Status | Aktif, AKTIF, variasi spasi | Aktif |
| Status | Lulus | Lulus |
| Status | cuti, Cuti | Cuti |
| Prodi | TI, Tek. Informasi | Teknologi Informasi |
| Prodi | IF, Teknik Informatika | Informatika |
| Prodi | SI, Sist. Informasi | Sistem Informasi |
| Prodi | DS, Data Science | Sains Data |
| Prodi | BD, Bisnis Dig. | Bisnis Digital |
| Prodi | TR, TRK, Tek. Rekayasa Komputer | Teknologi Rekayasa Komputer |
| Kota asal | NULL atau kosong | Unknown |

Mapping prodi merupakan kandidat yang harus
diverifikasi dengan kode dan tabel referensi resmi.
Konflik antara kode dan label tidak boleh diperbaiki
secara otomatis tanpa aturan yang jelas.

## 8. Dimension Specification

### D-01 - Dim Mahasiswa

- Grain: satu versi identitas mahasiswa.
- Natural key: nim.
- Surrogate key: mahasiswa_key.
- Attributes: jenis kelamin, angkatan, kota asal, status.
- Source: src.mahasiswa.
- Facts: F-01, F-02, F-03, F-04.
- Concern: 15 kelebihan baris dan variasi atribut.
- Treatment: deduplikasi, standardisasi, unknown member.
- SCD candidate: Type 1 untuk koreksi; Type 2 untuk
  perubahan status apabila riwayat diperlukan.

### D-02 - Dim Mata Kuliah

- Grain: satu versi mata kuliah.
- Natural key: kode_mk.
- Surrogate key: mata_kuliah_key.
- Attributes: nama MK, SKS, kategori, aktif.
- Source: src.mata_kuliah.
- Facts: F-01, F-02, F-03.
- Concern: validasi domain dan perubahan kurikulum.
- SCD candidate: Type 1 untuk koreksi label;
  Type 2 untuk perubahan SKS yang perlu dilacak.

### D-03 - Dim Program Studi

- Grain: satu versi program studi.
- Natural key: kode_prodi.
- Surrogate key: prodi_key.
- Attributes: nama prodi, fakultas, departemen, status.
- Source: src.program_studi.
- Facts: F-01, F-02, F-03, F-04.
- Concern: variasi kode dan nama prodi mahasiswa.
- Treatment: canonical mapping dan referential lookup.
- SCD candidate: Type 1 untuk koreksi label;
  Type 2 untuk perubahan struktur organisasi.

### D-04 - Dim Semester

- Grain: satu periode semester akademik.
- Natural key: semester_id.
- Surrogate key: semester_key.
- Attributes: tahun akademik, term, urutan tahun,
  tanggal mulai dan tanggal selesai.
- Source: src.semester.
- Facts: F-01, F-02, F-03.
- Concern: konsistensi periode dan rentang tanggal.
- SCD candidate: Type 0 untuk identitas periode;
  Type 1 untuk koreksi administratif.

### D-05 - Dim Tanggal

- Grain: satu tanggal kalender.
- Natural key: tanggal.
- Surrogate key: tanggal_key.
- Attributes: hari, bulan, kuartal, tahun.
- Source: generated calendar.
- Facts: F-01, F-02, F-03, F-04.
- Concern: parsing tanggal source.
- SCD candidate: Type 0 untuk atribut kalender.

Kandidat SCD belum merupakan keputusan implementasi.
Keputusan final dibahas pada Unit 2.5.

## 9. Hierarchy Design

| ID | Dimension | Hierarchy | Purpose |
|---|---|---|---|
| H-01 | Program Studi | Fakultas > Program Studi | Analisis organisasi |
| H-02 | Semester | Tahun Akademik > Semester | Tren akademik |
| H-03 | Tanggal | Tahun > Kuartal > Bulan > Tanggal | Analisis kalender |
| H-04 | Mahasiswa | Angkatan > Mahasiswa | Analisis cohort |

Hierarchy organisasi menggunakan satu fakultas
berdasarkan hasil profiling saat ini.

Hierarchy semester dan kalender dipisahkan karena
periode akademik tidak selalu sama dengan kalender.

## 10. Time Dimension Decision

Dim Semester digunakan untuk periode akademik.
Dim Tanggal digunakan untuk waktu kejadian.

Dim Tanggal dibangkitkan berdasarkan rentang tanggal
valid dari seluruh kejadian yang relevan.

Tanggal yang tidak dapat diparsing ditangani dengan
unknown member dan dicatat sebagai data quality issue.

## 11. Role-Playing Dimension

| Role | Fact | Source Attribute |
|---|---|---|
| Tanggal Pengambilan | fact_krs | tanggal_ambil_raw |
| Tanggal Input Nilai | fact_penilaian | tanggal_input_raw |
| Tanggal Event | fact_aktivitas_lms | waktu_event |
| Tanggal Kelulusan | fact_kelulusan | tanggal_lulus_raw |

Seluruh role menggunakan satu definisi dim_tanggal.

## 12. Conformed Dimension Matrix

| Dimension | KRS | Penilaian | LMS | Kelulusan |
|---|---|---|---|---|
| Mahasiswa | X | X | X | X |
| Mata Kuliah | X | X | X | - |
| Program Studi | X | X | X | X |
| Semester | X | X | X | - |
| Tanggal | X | X | X | X |

Definisi natural key, atribut dan domain harus
konsisten lintas fact.

Konteks prodi pada fact adalah prodi mahasiswa.
Apabila riwayat tidak tersedia, analisis menggunakan
prodi yang tersedia dengan batasan yang dinyatakan.

## 13. Updated Star Schema

Diagram diperbarui dengan natural key,
surrogate key dan hubungan dimension-fact.

[Updated Star Schema](../Diagram/Updated_Star_Schema_Unit_2.3.md)

## 14. Requirement-Dimension Traceability

| AQ | Dimensions | Relevant Attributes |
|---|---|---|
| AQ-01 | D-02, D-04 | kode_mk, nama_mk, semester_id |
| AQ-02 | D-01, D-02, D-03, D-04 | nim, kode_mk, nama_prodi, semester_id |
| AQ-03 | D-01, D-03, D-04 | nim, nama_prodi, urutan_tahun, term |
| AQ-04 | D-01, D-02, D-04 | nim, kode_mk, semester_id |
| AQ-05 | D-01, D-03, D-05 | angkatan, nama_prodi, tahun |

## 15. Computational Thinking Reflection

Decomposition dilakukan dengan memisahkan konteks
mahasiswa, mata kuliah, prodi, semester dan tanggal.

Pattern recognition digunakan untuk mengenali
variasi label, duplikasi dan missing value.

Abstraction dilakukan dengan memilih atribut
yang relevan dan mengabaikan data pribadi yang
tidak dibutuhkan oleh Analytical Questions.

Algorithmic thinking diterapkan melalui rancangan
normalisasi, deduplikasi, lookup dan canonical mapping.

## 16. Exit Reflection

1. Natural key berasal dari identitas bisnis source,
   sedangkan surrogate key dibuat oleh Data Warehouse.

2. Surrogate key membantu menjaga identitas dimension
   dan mendukung penyimpanan beberapa versi historis.

3. Atribut dipilih berdasarkan kebutuhan analitik,
   kualitas data dan relevansinya terhadap grain.

4. Hierarchy mendukung drill-down dan roll-up
   pada beberapa tingkat agregasi.

5. Role-playing dimension memungkinkan satu dimensi
   digunakan untuk beberapa peran kejadian.

6. Conformed dimension menjaga konsistensi analisis
   lintas beberapa business process.

## 17. SQL Evidence

- [Natural Key SQL](../SQL/03_Unit_2.3_Validasi_Natural_Key.sql)
- [Attribute Profiling SQL](../SQL/04_Unit_2.3_Attribute_Profiling.sql)
- [Domain Profiling SQL](../SQL/05_Unit_2.3_Domain_Profiling.sql)
- [Duplicate Validation SQL](../SQL/06_Unit_2.3_Validasi_Duplikasi_Mahasiswa.sql)
- [Natural Key CSV](../Bukti_Hasil_CSV/Unit_2.3_Validasi_Natural_Key.csv)
- [Attribute Profiling CSV](../Bukti_Hasil_CSV/Unit_2.3_Attribute_Profiling.csv)
- [Domain Profiling CSV](../Bukti_Hasil_CSV/Unit_2.3_Domain_Profiling.csv)
- [Duplicate Validation CSV](../Bukti_Hasil_CSV/Unit_2.3_Validasi_Duplikasi_Mahasiswa.csv)

## 18. Design Gate

Status self-review konseptual: PASS dengan catatan.

- Lima dimension specification tersedia.
- Natural key dan surrogate key ditentukan.
- Attribute profiling menggunakan data aktual.
- Hierarchy dan role-playing dimension dirancang.
- Conformed dimension konsisten dengan Bus Matrix.
- Kandidat SCD dicatat.
- Traceability tersedia.

Canonical mapping, stabilitas historis, validasi
tanggal dan aturan SCD masih membutuhkan verifikasi
sebelum implementasi ETL.

PASS merupakan penilaian mandiri tahap desain,
bukan persetujuan resmi dosen.

## 19. Kesimpulan

Unit 2.3 menghasilkan rancangan lima dimension,
attribute dictionary, natural key, surrogate key,
hierarchy, role-playing dimension, conformed
dimension dan kandidat SCD.

Hasil menjadi dasar Fact Table and Measure Design
pada Unit 2.4.


---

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

