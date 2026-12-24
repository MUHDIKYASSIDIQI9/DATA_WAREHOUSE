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

### Pemeriksaan desain key

Keunikan dan nilai kosong diuji pada empat master. Format NIM, kode MK dan semester dipertahankan sebagai teks; kode prodi dinormalisasi. Kesesuaian lintas sumber diuji pada Unit 2.4–2.5. Stabilitas dan kemungkinan perubahan natural key belum terbukti dari snapshot; perubahan identitas resmi perlu rekonsiliasi, bukan penggantian otomatis. Kalender dibangkitkan dengan tanggal unik. Surrogate key diperlukan untuk versi dan integrasi.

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
| Mahasiswa | jenis_kelamin | VARCHAR | mahasiswa.jk_raw | Canonical mapping Laki-laki/Perempuan |
| Mahasiswa | angkatan | INTEGER | mahasiswa.angkatan | Validasi tahun |
| Mahasiswa | kota_asal | VARCHAR | mahasiswa.kota_asal_raw | Trim, NULL jika kosong |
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

Dictionary lengkap: [Attribute Dictionary](../RTM/Attribute_Dictionary.csv).

Keputusan per atribut: [Attribute Selection Matrix](../RTM/Attribute_Selection_Matrix.csv).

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
| Jenis kelamin | L, Laki-laki, M | Laki-laki |
| Jenis kelamin | P, Perempuan, F | Perempuan |
| Status | Aktif, AKTIF, variasi spasi | Aktif |
| Status | Lulus | Lulus |
| Status | cuti, Cuti | Cuti |
| Prodi | TI, Tek. Informasi | Teknologi Informasi |
| Prodi | IF, Teknik Informatika | Informatika |
| Prodi | SI, Sist. Informasi | Sistem Informasi |
| Prodi | DS, Data Science | Sains Data |
| Prodi | BD, Bisnis Dig. | Bisnis Digital |
| Prodi | TR, TRK, Tek. Rekayasa Komputer | Teknologi Rekayasa Komputer |
| Kota asal | NULL atau kosong | NULL |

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

| Fact | Grain | Time Decision | Alasan |
|---|---|---|---|
| KRS | Mahasiswa-MK-semester | Keduanya | Periode akademik dan tanggal ambil |
| Penilaian | Mahasiswa-MK-semester | Keduanya | Periode akademik dan tanggal input, bukan tanggal publikasi resmi |
| LMS | Event unik | Keduanya | Semester dan tanggal event |
| Kelulusan | Outcome resmi mahasiswa | Tanggal | Tahun kelulusan; semester tidak tersedia sebagai referensi langsung |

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

1. Atribut tersulit adalah prodi mahasiswa karena kode dan label bervariasi serta histori perpindahan belum tersedia.
2. Nama, email dan tanggal lahir dikeluarkan karena tidak dibutuhkan KPI dan menambah paparan identitas.
3. Surrogate key membedakan versi dimension dengan natural key yang sama.
4. Mahasiswa dan prodi paling luas digunakan karena muncul pada empat fact.
5. Hierarchy tahun akademik ke semester berguna untuk tren AQ-03; angkatan ke mahasiswa untuk AQ-05.
6. Tanggal kalender menunjukkan waktu kejadian, semester menunjukkan periode akademik; keduanya tidak dapat saling menggantikan.
7. Profiling menunjukkan 15 duplikat mahasiswa, 30 variasi label prodi dan 30 kota kosong; hasil ini mendasari deduplikasi, mapping dan penanganan NULL.

## 16. Exit Reflection

1. Natural key adalah identitas bisnis; surrogate key adalah identitas target/version.
2. Tidak semua atribut diperlukan karena relevansi AQ, privasi dan kualitas berbeda.
3. Hierarchy mendukung roll-up dan drill-down.
4. Tanggal kalender berbeda dari semester akademik; fact dapat membutuhkan keduanya.
5. Conformed dimension menjaga definisi konsisten lintas fact.
6. SCD dicatat sebagai kandidat pada Unit 2.3 karena keputusan histori dan kualitas baru diperdalam pada Unit 2.5.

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
