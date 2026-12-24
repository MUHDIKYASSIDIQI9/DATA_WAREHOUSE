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
