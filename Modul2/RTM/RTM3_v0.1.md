# RTM 3 v0.1 - Dimensional Modeling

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

