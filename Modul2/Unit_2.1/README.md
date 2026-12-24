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
