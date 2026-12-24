-- Jalankan hanya pada database latihan baru yang kosong; tidak menghapus tabel atau data lama.
BEGIN;
CREATE SCHEMA IF NOT EXISTS src;

CREATE TABLE src.program_studi (
    kode_prodi TEXT,
    nama_prodi TEXT,
    fakultas TEXT,
    departemen TEXT,
    status TEXT
);

CREATE TABLE src.semester (
    semester_id TEXT,
    tahun_akademik TEXT,
    term TEXT,
    urutan_tahun TEXT,
    tanggal_mulai TEXT,
    tanggal_selesai TEXT
);

CREATE TABLE src.mahasiswa (
    nim TEXT,
    nama TEXT,
    jk_raw TEXT,
    tanggal_lahir_raw TEXT,
    kota_asal_raw TEXT,
    kode_prodi_raw TEXT,
    prodi_raw TEXT,
    angkatan TEXT,
    tanggal_masuk_raw TEXT,
    status_raw TEXT,
    email_kampus TEXT
);

CREATE TABLE src.dosen (
    nidn TEXT,
    nama_dosen TEXT,
    jk_raw TEXT,
    unit_prodi_raw TEXT,
    jabatan_akademik TEXT,
    tanggal_masuk_raw TEXT,
    status TEXT
);

CREATE TABLE src.mata_kuliah (
    kode_mk TEXT,
    nama_mk TEXT,
    kode_prodi TEXT,
    sks TEXT,
    semester_rekomendasi TEXT,
    kategori TEXT,
    aktif TEXT
);

CREATE TABLE src.krs (
    krs_id TEXT,
    nim TEXT,
    kode_mk TEXT,
    semester_id TEXT,
    kelas TEXT,
    status_krs TEXT,
    tanggal_ambil_raw TEXT,
    sumber_sistem TEXT
);

CREATE TABLE src.nilai (
    nilai_id TEXT,
    nim TEXT,
    kode_mk TEXT,
    semester_id TEXT,
    nilai_angka TEXT,
    nilai_huruf TEXT,
    status_lulus TEXT,
    tanggal_input_raw TEXT
);

CREATE TABLE src.aktivitas_lms (
    lms_event_id TEXT,
    nim TEXT,
    kode_mk TEXT,
    semester_id TEXT,
    waktu_event TEXT,
    tipe_event TEXT,
    durasi_menit TEXT,
    skor_kuis TEXT,
    platform TEXT
);

CREATE TABLE src.pembayaran (
    pembayaran_id TEXT,
    nim TEXT,
    semester_id TEXT,
    tanggal_bayar_raw TEXT,
    nominal_tagihan TEXT,
    nominal_bayar TEXT,
    status_pembayaran TEXT,
    kanal TEXT
);

CREATE TABLE src.kelulusan (
    kelulusan_id TEXT,
    nim TEXT,
    tanggal_lulus_raw TEXT,
    ipk_final TEXT,
    masa_studi_bulan TEXT,
    predikat TEXT,
    status_tepat_waktu TEXT
);
COMMIT;
