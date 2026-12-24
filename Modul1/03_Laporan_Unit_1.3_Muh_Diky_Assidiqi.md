# LAPORAN MODUL 1 UNIT 1.3
## Business Requirement to Data Requirement

## Identitas Laporan

| Identitas | Keterangan |
|---|---|
| Nama | Muh Diky Assidiqi |
| NIM | 240306052 |
| Program Studi | Teknologi Informasi |
| Kelas/Kelompok | Belum dikonfirmasi (isi kelas dan kelompok Data Warehouse) |
| Modul | 1 |
| Unit | 1.3 |
| Tanggal praktikum | Tanggal praktikum belum dikonfirmasi; verifikasi 24 Desember 2026 |
| Dosen | Adam Bachtiar Maulachela, S.Kom., M.MT. |

## Studi Kasus

Universitas Digital Nusantara ingin mengintegrasikan informasi akademik yang selama ini dievaluasi secara terpisah oleh setiap program studi. Pimpinan memerlukan informasi tentang mata kuliah yang menjadi hambatan, kelompok mahasiswa yang berpotensi membutuhkan pendampingan, hubungan keterlibatan LMS dengan hasil nilai, serta pola kelulusan tepat waktu. Tujuan unit ini adalah menerjemahkan kebutuhan keputusan menjadi kebutuhan informasi dan data yang dapat ditelusuri ke UADW v1.0; belum membuat Star Schema final atau ETL. Pembayaran hanya bersifat pengayaan dan tidak digunakan sebagai variabel utama kasus ini.

Kasus mengikuti template Unit 1.3 dosen, bukan skenario LMS khusus yang dipilih Minazati. Analisis data fitness menggunakan hasil aktual PostgreSQL 16.15 dari database uadw_lab yang diekspor melalui DBeaver pada 24 Desember 2026; seluruh 38 hasil Unit 1.2 sesuai nilai pemeriksaan independen CSV versi dosen. Tiga kandidat key tambahan memiliki 6/6, 208/208 dan 8/8 nilai unik tanpa kosong, sebagaimana bukti CSV Unit 1.3.

## 1. Identifikasi Stakeholder

| Stakeholder | Information Need | Decision Supported | Priority |
|---|---|---|---|
| S01 – Wakil Rektor Bidang Akademik | Tren nilai lintas prodi dan profil kelulusan | Prioritas peningkatan mutu dan evaluasi kebijakan akademik | Tinggi |
| S02 – Ketua Program Studi | Failure rate mata kuliah dan mahasiswa dengan beberapa nilai tidak lulus | Memilih mata kuliah untuk evaluasi/remedial serta kelompok pendampingan | Tinggi |
| S03 – Dosen pembimbing akademik | Daftar mahasiswa yang mengalami hambatan studi, semester dan mata kuliah terkait | Menentukan mahasiswa yang perlu konsultasi dan pendampingan | Tinggi |
| S04 – Pengelola LMS | Pola aktivitas belajar dan hasil nilai menurut semester/mata kuliah | Memilih indikator keterlibatan serta prioritas perbaikan pembelajaran digital | Sedang |
| S05 – Bagian administrasi akademik | Outcome kelulusan, lama studi, angkatan dan kelengkapan data | Memvalidasi kelulusan dan mengidentifikasi kekurangan informasi untuk evaluasi | Tinggi |

## 2. Problem Statement

1. **Kondisi sekarang:** Program studi memiliki informasi KRS dan nilai, serta universitas memiliki data LMS dan kelulusan, tetapi evaluasi masih banyak dilakukan secara terpisah.
2. **Masalah:** Pihak universitas belum dapat menghubungkan performa nilai, mata kuliah, semester, prodi dan aktivitas LMS secara konsisten; kelompok berisiko dan pola kelulusan sulit dikenali melalui satu informasi terintegrasi.
3. **Dampak:** Pemilihan mata kuliah prioritas dan pendampingan mahasiswa berpotensi terlambat atau kurang berbasis bukti. Evaluasi pencapaian lintas prodi dan semester juga sulit dibandingkan.
4. **Kebutuhan analitik:** Dibutuhkan ukuran failure rate, proporsi mahasiswa dengan beberapa mata kuliah gagal, tren nilai, perbandingan nilai menurut aktivitas LMS, serta profil ketepatan waktu kelulusan, dengan catatan kualitas dan batas data.

**Problem Statement:** Saat ini evaluasi akademik Universitas Digital Nusantara dilakukan secara terpisah, tetapi universitas belum memiliki informasi terintegrasi untuk menilai hambatan perkuliahan, risiko akademik, keterlibatan LMS dan pola kelulusan. Akibatnya, intervensi serta evaluasi mutu kurang tepat waktu dan sulit dibandingkan. Oleh karena itu diperlukan kebutuhan analitik yang terukur, terintegrasi, dan dapat ditelusuri ke sumber data akademik UADW v1.0.

## 3. Business Process

**Kejadian bisnis:** Pengambilan mata kuliah, pemberian nilai akhir, pencatatan aktivitas LMS, dan pencatatan outcome kelulusan.

**Aktor:** Mahasiswa, dosen, pengelola LMS, dan administrasi akademik.

**Objek:** KRS mahasiswa, nilai akhir mahasiswa untuk mata kuliah, event pembelajaran, dan hasil kelulusan mahasiswa.

**Waktu:** Periode pengambilan KRS, semester penilaian, waktu event LMS, dan tanggal kelulusan.

| ID | Domain | Business Process (Actor + Event + Object + Time) |
|---|---|---|
| BP01 | KRS | Mahasiswa mengajukan atau mengambil suatu mata kuliah pada periode KRS setiap semester; sistem akademik mencatat kelas dan status pengambilan. |
| BP02 | Penilaian | Dosen memberikan nilai akhir mahasiswa untuk mata kuliah pada semester tertentu dan sistem mencatat tanggal input serta status kelulusan mata kuliah. |
| BP03 | Aktivitas LMS | Mahasiswa melakukan event belajar digital pada mata kuliah tertentu pada waktu tertentu dalam satu semester. |
| BP04 | Kelulusan | Administrasi akademik mencatat outcome kelulusan, IPK final, lama studi dan status tepat waktu ketika mahasiswa lulus. |

## 4. Business Objective

| ID | Tujuan bisnis |
|---|---|
| BO01 | Meningkatkan kemampuan program studi mengidentifikasi mata kuliah dengan performa rendah agar perbaikan pembelajaran diprioritaskan berdasarkan bukti. |
| BO02 | Mempercepat identifikasi mahasiswa yang memiliki hambatan akademik agar pendampingan pada semester berikutnya lebih terarah. |
| BO03 | Memperkuat pemantauan tren nilai lintas prodi dan semester agar kebijakan peningkatan mutu dapat dievaluasi. |
| BO04 | Mengevaluasi pola keterlibatan LMS terhadap performa nilai agar indikator pembelajaran digital dapat digunakan secara bertanggung jawab. |
| BO05 | Meningkatkan pemahaman tentang ketepatan waktu kelulusan agar program dukungan studi dapat dievaluasi dan kebutuhan data historis teridentifikasi. |

## 5. Decision Requirement

| ID | Stakeholder | Kebutuhan keputusan | Tujuan |
|---|---|---|---|
| DR01 | Kaprodi | Menentukan mata kuliah prioritas remedial/evaluasi berdasarkan persentase nilai tidak lulus per semester dan jumlah peserta dengan nilai valid. | BO01 |
| DR02 | Dosen pembimbing dan Kaprodi | Menentukan kelompok pendampingan berdasarkan jumlah mahasiswa yang memiliki minimal dua mata kuliah tidak lulus pada satu semester. | BO02 |
| DR03 | Wakil Rektor Akademik | Menentukan prodi atau periode yang perlu evaluasi berdasarkan tren rata-rata nilai valid dan jumlah observasi. | BO03 |
| DR04 | Pengelola LMS dan Kaprodi | Menentukan apakah frekuensi aktivitas layak dipertimbangkan sebagai indikator pendukung dengan membandingkan pola aktivitas dan hasil nilai. | BO04 |
| DR05 | Wakil Rektor dan administrasi akademik | Menentukan kebutuhan peninjauan kelulusan per angkatan/prodi berdasar proporsi lulusan tepat waktu dan kelengkapan data kelompok terlambat. | BO05 |

## 6. Analytical Questions

Pola pertanyaan yang dipakai:

- **Trend:** Bagaimana perubahan rata-rata nilai valid menurut prodi mahasiswa dari semester ke semester?
- **Comparison:** Bagaimana proporsi mahasiswa dengan minimal dua nilai mata kuliah tidak lulus antarprodi dalam semester yang sama?
- **Ranking:** Mata kuliah apa yang memiliki failure rate tertinggi pada tiap semester?
- **Relationship:** Bagaimana pola hubungan antara jumlah event LMS unik dan nilai akhir yang valid pada mahasiswa–mata kuliah–semester yang sama?

| AQ | Analytical Question | Stakeholder | Decision | Priority |
|---|---|---|---|---|
| AQ01 | Mata kuliah apa yang memiliki failure rate tertinggi pada setiap semester selama periode data 2021/2022–2024/2025? | S02 | DR01 | Tinggi |
| AQ02 | Bagaimana proporsi mahasiswa yang gagal pada minimal dua mata kuliah berbeda antarprodi dan semester, di antara mahasiswa dengan setidaknya satu nilai valid? | S02, S03 | DR02 | Tinggi |
| AQ03 | Bagaimana perubahan rata-rata nilai valid per prodi mahasiswa dari semester awal ke semester terakhir yang tersedia? | S01 | DR03 | Tinggi |
| AQ04 | Bagaimana perbedaan rata-rata nilai akhir antar kelompok jumlah event LMS unik (0, 1–5, 6–10, >10) pada mata kuliah dan semester yang sama? | S04, S02 | DR04 | Sedang |
| AQ05 | Bagaimana persentase lulusan tepat waktu menurut angkatan, prodi, dan tahun kelulusan yang tersedia, serta apakah data mendukung perbandingan dengan lulusan terlambat? | S01, S05 | DR05 | Tinggi |

Rentang waktu mengikuti data semester atau tanggal kelulusan yang benar-benar tersedia, bukan tanggal buatan. Kelompok frekuensi LMS dan batas dua mata kuliah gagal merupakan usulan analitis untuk diskusi stakeholder, bukan aturan akademik resmi.

## 7. Key Performance Indicator (KPI)

### KPI01 – Course Failure Rate (BO01 → DR01 → AQ01)

- **Tujuan dan keputusan:** Kaprodi memerlukan ukuran hambatan pembelajaran per mata kuliah untuk menetapkan prioritas evaluasi.
- **Definisi:** Proporsi peserta dengan nilai akhir valid di bawah 60, sesuai batas kelulusan pada Unit 1.2.
- **Formula:** (Jumlah grain mahasiswa–MK–semester dengan skor valid <60 / jumlah grain mahasiswa–MK–semester berskor valid) × 100%. Kelompok tanpa denominator valid tidak diberi nilai nol.
- **Konteks:** Mata kuliah, semester, prodi penawar mata kuliah; tampilkan jumlah peserta berskor valid.
- **Caveat:** Skor kosong dan invalid dikeluarkan (coverage dilaporkan); validasi status dan nilai huruf. Ranking kelompok kecil dapat tidak stabil. KRS yang dibatalkan perlu diperiksa; tidak mengukur putus studi universitas. Dosen pengampu tidak tersedia pada tabel nilai/KRS sehingga belum bisa dianalisis per dosen.

### KPI02 – Multiple Course Failure Rate (BO02 → DR02 → AQ02)

- **Tujuan dan keputusan:** Memilih kelompok mahasiswa yang memerlukan peninjauan atau pendampingan lebih lanjut.
- **Definisi:** Proporsi mahasiswa pada suatu semester yang mendapat skor valid di bawah 60 pada minimal dua mata kuliah berbeda.
- **Formula:** (Jumlah mahasiswa–semester dengan ≥2 kode MK berbeda yang memiliki skor valid <60 / jumlah mahasiswa–semester dengan ≥1 skor valid) × 100%.
- **Konteks:** Prodi mahasiswa, angkatan dan semester; satu mahasiswa dihitung sekali pada semester yang sama.
- **Caveat:** Ini indikator untuk peninjauan, bukan penetapan status resmi berisiko. Tidak mencakup mahasiswa yang belum memiliki nilai valid. KRS digunakan untuk mengecek konteks pengambilan/coverage setelah pemeriksaan grain; prodi harus dipetakan agar tidak terhitung ganda.

### KPI03 – Mean Valid Course Score (BO03 → DR03 → AQ03)

- **Tujuan dan keputusan:** Memantau perubahan performa lintas prodi dari periode ke periode.
- **Definisi:** Rata-rata skor akhir valid dari grain mahasiswa–MK–semester pada kelompok prodi mahasiswa dan semester.
- **Formula:** SUM(nilai_angka valid) / COUNT(grain nilai valid).
- **Konteks:** Prodi mahasiswa (bukan prodi penawar MK), angkatan dan semester.
- **Caveat:** Berbobot per pengambilan mata kuliah, bukan IPK atau rata-rata per mahasiswa. Laporkan jumlah valid dan excluded; perubahan komposisi mata kuliah dapat memengaruhi tren. Jangan merata-ratakan rata-rata prodi tanpa bobot.

### KPI04 – Mean Score by LMS Engagement Band (BO04 → DR04 → AQ04)

- **Tujuan dan keputusan:** Menilai apakah frekuensi event belajar layak sebagai indikator pendukung.
- **Definisi:** Rata-rata nilai akhir valid menurut kelompok jumlah event LMS unik pada grain mahasiswa–MK–semester.
- **Formula:** Agregasikan COUNT(DISTINCT lms_event_id) per NIM–MK–semester; kelompokkan frekuensi 0, 1–5, 6–10, >10. Setelah memasangkan hasil agregasi pada grain nilai yang sama, hitung SUM(skor valid)/COUNT(grain nilai valid) per band.
- **Konteks:** Mata kuliah, semester, kelompok frekuensi event; tampilkan jumlah observasi tiap kelompok.
- **Caveat:** Aktivitas hanya membuktikan pencatatan, bukan kualitas belajar. Band 0 hanya boleh ditafsirkan sebagai tidak ada aktivitas tercatat jika coverage LMS memadai. Event duplikat perlu ditinjau. Perbandingan bersifat asosiasi, bukan sebab-akibat; jangan menggabungkan baris event langsung dengan baris nilai.

### KPI05 – On-Time Graduation Rate Among Recorded Graduates (BO05 → DR05 → AQ05)

- **Tujuan dan keputusan:** Mengevaluasi ketepatan waktu di antara lulusan yang tercatat dan kebutuhan pengayaan data.
- **Definisi:** Proporsi lulusan unik dengan status tepat waktu yang diketahui dan terverifikasi.
- **Formula:** (Jumlah lulusan unik dengan status Ya / jumlah lulusan unik dengan status Ya atau Tidak yang diketahui) × 100%.
- **Konteks:** Angkatan, prodi mahasiswa, tahun lulus (tanggal_lulus_raw yang berhasil diparse).
- **Caveat:** Raw kelulusan memiliki 347 record, 345 NIM unik dan seluruh 347 status Ya. Setelah deduplikasi/validasi, data ini mungkin hanya mendukung profil lulusan positif. Belum mendukung perbandingan dengan kelompok terlambat; jangan menganggap 100% seluruh mahasiswa lulus tepat waktu. Coverage dan kemungkinan bias seleksi harus diperiksa. Lama studi tersedia sebagai atribut evaluasi; tidak membuat batas bulan sendiri.

## 8. Data Requirement

| AQ | Measure | Context | Time | Filter/Comparison | Required Data |
|---|---|---|---|---|---|
| AQ01/KPI01 | Jumlah gagal, jumlah skor valid, failure rate | MK, prodi penawar | Semester | Skor valid 0–100, gagal <60; ranking | nilai: nim, kode_mk, semester_id, nilai_angka, nilai_huruf, status_lulus; mata_kuliah: kode_mk,nama_mk,kode_prodi; semester |
| AQ02/KPI02 | Jumlah MK gagal per mahasiswa, mahasiswa ≥2 gagal, jumlah mahasiswa berskor valid | NIM, prodi mahasiswa, angkatan | Semester | Bandingkan prodi; cek KRS aktif/coverage | nilai: nim,kode_mk,semester_id,nilai_angka; mahasiswa: nim,kode_prodi_raw,angkatan; krs: nim,kode_mk,semester_id,status_krs; program_studi |
| AQ03/KPI03 | Jumlah skor valid, total skor, rata-rata nilai | Prodi mahasiswa, angkatan | Semester/tahun akademik | Gunakan grain nilai valid; tren | nilai: nim,kode_mk,semester_id,nilai_angka; mahasiswa: nim,kode_prodi_raw,angkatan; program_studi dan semester |
| AQ04/KPI04 | Event unik, band aktivitas, total skor, jumlah nilai valid, rata-rata | Mahasiswa, MK, band | Semester/waktu event | 0, 1–5, 6–10, >10 event; data memiliki coverage | aktivitas_lms: lms_event_id,nim,kode_mk,semester_id,waktu_event,tipe_event; nilai: nim,kode_mk,semester_id,nilai_angka; mata_kuliah, semester |
| AQ05/KPI05 | Jumlah lulusan tepat waktu, jumlah lulusan dengan status diketahui, rasio | NIM, angkatan, prodi | Tahun lulus | Ya vs Tidak jika keduanya tersedia (saat ini tidak) | kelulusan: kelulusan_id,nim,status_tepat_waktu,tanggal_lulus_raw,masa_studi_bulan; mahasiswa: nim,angkatan,kode_prodi_raw; program_studi |

Kebutuhan integrasi utama adalah grain mahasiswa–mata kuliah–semester untuk KRS, nilai dan agregasi LMS; kelulusan dipetakan menggunakan NIM yang terverifikasi. Sumber belum boleh diubah pada Modul 1.

## 9. Source Mapping

| Data Requirement | Source | Column | Role |
|---|---|---|---|
| Identitas mahasiswa | src.mahasiswa | nim | Integration key |
| Angkatan | src.mahasiswa | angkatan | Analytical context |
| Prodi mahasiswa | src.mahasiswa | kode_prodi_raw,prodi_raw | Integration key/context; mapping canonical diperlukan |
| Prodi resmi | src.program_studi | kode_prodi,nama_prodi | Analytical context, canonical reference |
| Identitas mata kuliah | src.mata_kuliah | kode_mk | Course identifier |
| Nama dan prodi MK | src.mata_kuliah | nama_mk,kode_prodi | Analytical context |
| Periode | src.semester | semester_id,tahun_akademik,term,tanggal_mulai,tanggal_selesai | Time key/context |
| KRS | src.krs | krs_id,nim,kode_mk,semester_id,status_krs,kelas | Event identifier, integration key dan filter coverage |
| Nilai | src.nilai | nilai_id,nim,kode_mk,semester_id,nilai_angka | Integration key, measure, KPI component |
| Lulus/gagal MK | src.nilai | nilai_huruf,status_lulus | KPI component/validasi aturan |
| Event LMS | src.aktivitas_lms | lms_event_id,nim,kode_mk,semester_id | Event identifier, integration key |
| Waktu dan jenis event | src.aktivitas_lms | waktu_event,tipe_event | Time/context |
| Identitas outcome kelulusan | src.kelulusan | kelulusan_id,nim | Event identifier, integration key |
| Ketepatan waktu | src.kelulusan | status_tepat_waktu,masa_studi_bulan | KPI component, konteks validasi |
| Periode kelulusan | src.kelulusan | tanggal_lulus_raw | Time context |

Data pembayaran, dosen dan atribut pribadi seperti email tidak dibutuhkan oleh KPI utama. Dosen pengampu tidak dapat diperoleh hanya dari master dosen karena tidak ada kolom nidn pengampu pada KRS/nilai; jika diminta, butuh sumber penugasan dosen tambahan.

## 10. Data Fitness

Fitness berarti kesiapan untuk analisis yang dimaksud, bukan kualitas absolut suatu tabel. Ready = cukup untuk konteks yang telah diperiksa; Conditional Ready = perlu validasi/transformasi sebelum dipakai; Not Ready = data tidak mendukung kebutuhan yang didefinisikan.

| Source | Evidence Unit 1.2 / pemeriksaan tambahan | Fitness | Required Action |
|---|---|---|---|
| mahasiswa | 1.965 rows/1.950 NIM unik, 15 kelebihan; 435 prodi tidak cocok persis; 30 kota kosong; 30 label prodi, 24 kode raw | Conditional Ready | Validasi keunikan NIM; tentukan representasi prodi/angkatan yang sah; mapping canonical. |
| program_studi | 6 rows; pemeriksaan tambahan: 6 kode unik, 0 kosong | Ready (referensi kode) | Pertahankan referensi; validasi mapping alias sebelum join mahasiswa. |
| mata_kuliah | 208 rows; tambahan: 208 kode unik dan 0 kosong; soal 24, 36 menemukan 0 orphan MK | Ready (konteks MK) | Pertahankan key; validasi referensi prodi jika diperlukan. |
| semester | 8 rows; tambahan: 8 ID unik dan 0 kosong; soal 25 menemukan 0 orphan semester nilai | Ready (konteks semester) | Validasi urutan semester serta tanggal awal/akhir untuk analisis tren. |
| krs | 57.025 rows/57.000 ID unik; 25 grain berlebih; 0 NIM yatim | Conditional Ready | Tentukan status KRS relevan dan periksa riwayat kelas/status; rekonsiliasi dengan grain nilai. |
| nilai | 57.000 rows; 20 skor kosong, 12 invalid, 20 mismatch huruf, 0 mismatch status pada skor valid, 0 grain duplikat; 0 orphan NIM/MK/semester | Conditional Ready | Validasi domain, laporkan coverage, selidiki mismatch; integrasi dengan master unik. |
| aktivitas_lms | 200.356 rows/200.326 event ID unik; 30 berlebih; 0 skor kuis kosong, 0 skor pada nonkuis, 0 orphan NIM/MK | Conditional Ready | Validasi event berulang, cakupan, semester dan waktu; agregasi sesuai grain nilai. |
| kelulusan – profil on-time | 347 records, 345 NIM unik, 2 kelebihan; 347 Ya; 0 NIM yatim | Conditional Ready | Validasi outcome/revisi per NIM dan tanggal; deskripsikan hanya lulusan tercatat. |
| kelulusan – on-time vs late | 0 record Tidak pada distribusi status; populasi terlambat tidak teramati | Not Ready untuk perbandingan | Minta tambahan dataset outcome terlambat dan verifikasi cakupan cohort; tunda kesimpulan komparatif. |

Catatan: Tidak ditemukan orphan pada hubungan yang diuji, tetapi NIM master belum unik. Oleh sebab itu join mentah dapat menghasilkan baris ganda. Pemeriksaan tambahan referensi menggunakan COUNT(*), COUNT(DISTINCT key), dan COUNT atas kondisi key kosong.

## 11. Candidate Model

Belum membuat Star Schema final, surrogate key, atau ETL. Kandidat berikut diturunkan dari event dan grain yang dibutuhkan AQ.

| AQ | Business Event | Candidate Grain | Candidate Fact | Candidate Dimensions | Candidate Measures |
|---|---|---|---|---|---|
| AQ01 | Mahasiswa memperoleh nilai akhir | Satu nilai akhir mahasiswa per MK per semester | Fact_Penilaian | Mahasiswa, Mata Kuliah, Semester, Prodi penawar | score_valid, valid_count=1, is_fail=0/1; failure rate derived |
| AQ02 | Mahasiswa mengambil mata kuliah dan memperoleh hasil penilaian pada semester | Fact_Penilaian atomic per mahasiswa–MK–semester; kandidat snapshot agregat satu mahasiswa per semester | Fact_Penilaian, Fact_KRS; candidate Student_Semester_Snapshot | Mahasiswa, Prodi mahasiswa, Semester; Mata Kuliah pada fact atomic | failed_course_count, has_valid_grade_flag, multiple_failure_flag; rate derived |
| AQ03 | Dosen memberikan hasil penilaian | Satu nilai akhir mahasiswa per MK per semester | Fact_Penilaian | Mahasiswa, Prodi mahasiswa, Semester, Mata Kuliah | score_valid, score_sum, valid_count; mean derived |
| AQ04 | Event aktivitas LMS terjadi; mahasiswa memperoleh nilai | Fact_LMS: satu event unik; Fact_Penilaian: satu nilai mahasiswa–MK–semester. Agregasi LMS ke grain nilai sebelum dipasangkan | Fact_LMS dan Fact_Penilaian | Mahasiswa, Mata Kuliah, Semester, Waktu Event, Jenis Event; band sebagai hasil agregasi | event_count, score_valid, valid_count; mean by band derived |
| AQ05 | Mahasiswa dinyatakan lulus dan outcome dicatat | Satu outcome kelulusan resmi per mahasiswa setelah validasi revisi | Fact_Kelulusan | Mahasiswa, Prodi, Angkatan, Tanggal Kelulusan | graduate_count, on_time_flag, status_known_flag, masa_studi_bulan; rate derived |

Grain dipertahankan konsisten: satu event LMS bukan satu nilai; snapshot mahasiswa-semester adalah agregasi, bukan sumber master; rasio tidak dijumlahkan antar kelompok. KRS kandidat grain satu pengambilan mata kuliah pada mahasiswa–MK–semester, dengan evaluasi kelas/status dan 25 pengulangan sebelum finalisasi. Kandidat proses kelulusan bergantung pada validasi 2 kelebihan record.

## 12. Traceability

| ID | Problem | Objective | Stakeholder/Decision | AQ | KPI | Data Requirement / Source | Fitness | Candidate Model |
|---|---|---|---|---|---|---|---|---|
| TR01 | MK berisiko sulit ditemukan | BO01 | S02/DR01 | AQ01 | KPI01 Course Failure Rate | NIM–MK–semester, skor/status: nilai, mata_kuliah, semester | Nilai conditional; referensi ready | BP02; grain nilai mahasiswa–MK–semester; Fact_Penilaian, Mahasiswa/MK/Semester/Prodi; fail_flag, valid_count |
| TR02 | Mahasiswa dengan hambatan belum teridentifikasi | BO02 | S02/S03, DR02 | AQ02 | KPI02 Multiple Course Failure Rate | nilai, mahasiswa, krs, program_studi, semester | Mahasiswa/KRS/nilai conditional | BP01/BP02; fact atomic penilaian/KRS, kandidat snapshot mahasiswa-semester; Mahasiswa/Prodi/Semester; failed_course_count, multiple_failure_flag |
| TR03 | Tren antarprodi sulit dibandingkan | BO03 | S01/DR03 | AQ03 | KPI03 Mean Valid Course Score | nilai, mahasiswa, program_studi, semester | Nilai/master mahasiswa conditional | BP02; Fact_Penilaian grain mahasiswa–MK–semester; Mahasiswa/Prodi/Semester/MK; score_sum, valid_count |
| TR04 | Hubungan aktivitas LMS dan performa belum jelas | BO04 | S04/S02, DR04 | AQ04 | KPI04 Mean Score by LMS Engagement Band | aktivitas_lms, nilai, mata_kuliah, semester, mahasiswa | LMS/nilai/master conditional | BP03/BP02; Fact_LMS grain event dan Fact_Penilaian grain nilai; Mahasiswa/MK/Semester/Waktu; event_count, score_valid |
| TR05 | Evaluasi ketepatan kelulusan kurang lengkap | BO05 | S01/S05, DR05 | AQ05 | KPI05 On-Time Graduation Rate | kelulusan, mahasiswa, program_studi | Profil conditional; perbandingan terlambat not ready | BP04; Fact_Kelulusan grain outcome resmi per NIM; Mahasiswa/Prodi/Angkatan/Tanggal; graduate_count, on_time_flag, status_known_flag |

**TR01 – Course Failure.** Karena mata kuliah yang menghambat studi sulit dikenali, Kaprodi perlu meningkatkan kualitas pembelajaran dan memilih mata kuliah prioritas. AQ01 dijawab dengan failure rate yang membutuhkan NIM, MK, semester, dan skor/status dari nilai, mata_kuliah dan semester. Nilai conditional karena skor kosong/invalid dan mismatch huruf, sedangkan referensi ready. Kandidat Fact_Penilaian ber-grain satu nilai akhir mahasiswa per MK per semester dengan dimensi mahasiswa, mata kuliah, semester, prodi penawar serta fail_flag dan valid_count.

**TR02 – Multiple Course Failure.** Karena mahasiswa dengan hambatan akademik belum teridentifikasi, Kaprodi dan dosen pembimbing perlu menentukan kelompok pendampingan berdasarkan AQ02 dan KPI02. KRS/nilai, NIM, MK, semester, prodi serta angkatan dipetakan dari krs, nilai, mahasiswa dan program_studi. KRS/nilai/mahasiswa conditional. Kandidat Fact_Penilaian dan Fact_KRS atomic, dengan snapshot agregat kandidat satu mahasiswa per semester, dimensi mahasiswa/prodi/semester, dan failed_course_count serta multiple_failure_flag; tidak menjadikan indikator sebagai diagnosis resmi.

**TR03 – Score Trend.** Karena tren nilai per prodi sulit dibandingkan, Wakil Rektor perlu memilih prioritas mutu dengan AQ03 dan KPI03. Data skor, NIM, prodi dan semester tersedia pada nilai, mahasiswa, program_studi, semester. Nilai/mahasiswa conditional, memerlukan validasi skor dan prodi. Fact_Penilaian memiliki grain nilai mahasiswa–MK–semester dengan dimensi mahasiswa, MK, prodi dan semester; komponen total skor dan jumlah nilai valid diringkas untuk menghitung rata-rata.

**TR04 – LMS Engagement.** Karena aktivitas LMS belum terhubung dengan hasil belajar, pengelola LMS dan Kaprodi perlu mengevaluasi indikator keterlibatan melalui AQ04 dan KPI04. Dibutuhkan lms_event_id, NIM, MK, semester, skor nilai; sumber aktivitas_lms, nilai, mata_kuliah, semester dan mahasiswa. LMS/nilai/master conditional. Kandidat Fact_LMS ber-grain event unik dan Fact_Penilaian ber-grain nilai akhir; gunakan dimensi mahasiswa, MK, semester, waktu dan jenis event, ukuran event_count, score_valid dan valid_count. Agregasikan event terlebih dahulu agar skor tidak berulang; hubungan bukan kausal.

**TR05 – Graduation Profile.** Karena informasi kelompok lulusan terlambat belum tersedia, Wakil Rektor dan administrasi akademik perlu mengevaluasi cakupan data melalui AQ05 dan KPI05. NIM, angkatan, prodi, tanggal lulus, status tepat waktu dan lama studi berasal dari kelulusan, mahasiswa dan program_studi. Profil on-time conditional; perbandingan on-time vs late not ready. Candidate Fact_Kelulusan ber-grain satu outcome kelulusan resmi per mahasiswa setelah validasi, dimensi mahasiswa, prodi, angkatan, tanggal kelulusan; ukur graduate_count, on_time_flag dan status_known_flag. Tidak ada kesimpulan tentang perbedaan lulusan terlambat sampai tersedia data.

## Kesimpulan

Lima tujuan bisnis dan kebutuhan keputusan diterjemahkan menjadi lima analytical questions, lima KPI, data requirement, source mapping, fitness dan candidate model yang dapat ditelusuri melalui lima traceability entries. Hasil Unit 1.2 menunjukkan sumber yang perlu diperiksa sebelum desain dan integrasi: master mahasiswa, KRS, nilai, LMS serta kelulusan. Fokus Modul 2 berikutnya adalah memvalidasi business process dan grain, bukan langsung membuat ETL. Keterbatasan kelulusan harus tetap dibawa ke analisis berikutnya.

## Referensi
- [Template Unit 1.3 dan kasus universitas](https://github.com/adamMaulachela/Data_Warehouse/blob/main/Laporan/03_Modul_1_Unit_1.3.md)
- [UADW v1.0 raw data](https://github.com/adamMaulachela/Data_Warehouse/tree/main/Dataset/UADW_v1.0/01_raw_data)
- Hasil aktual PostgreSQL dalam Bukti_Hasil_CSV/Hasil_Modul_1_PostgreSQL_Aktual.csv dan Unit_1.3_Validasi_Referensi.csv.
