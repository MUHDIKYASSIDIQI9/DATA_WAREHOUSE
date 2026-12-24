# Final Dimensional Model

```mermaid
erDiagram
    DIM_MAHASISWA ||--o{ FACT_KRS : mahasiswa_key
    DIM_MAHASISWA ||--o{ FACT_PENILAIAN : mahasiswa_key
    DIM_MAHASISWA ||--o{ FACT_AKTIVITAS_LMS : mahasiswa_key
    DIM_MAHASISWA ||--o{ FACT_KELULUSAN : mahasiswa_key

    DIM_MATA_KULIAH ||--o{ FACT_KRS : mata_kuliah_key
    DIM_MATA_KULIAH ||--o{ FACT_PENILAIAN : mata_kuliah_key
    DIM_MATA_KULIAH ||--o{ FACT_AKTIVITAS_LMS : mata_kuliah_key

    DIM_PROGRAM_STUDI ||--o{ FACT_KRS : prodi_key
    DIM_PROGRAM_STUDI ||--o{ FACT_PENILAIAN : prodi_key
    DIM_PROGRAM_STUDI ||--o{ FACT_AKTIVITAS_LMS : prodi_key
    DIM_PROGRAM_STUDI ||--o{ FACT_KELULUSAN : prodi_key

    DIM_SEMESTER ||--o{ FACT_KRS : semester_key
    DIM_SEMESTER ||--o{ FACT_PENILAIAN : semester_key
    DIM_SEMESTER ||--o{ FACT_AKTIVITAS_LMS : semester_key

    DIM_TANGGAL ||--o{ FACT_KRS : tanggal_ambil_key
    DIM_TANGGAL ||--o{ FACT_PENILAIAN : tanggal_input_key
    DIM_TANGGAL ||--o{ FACT_AKTIVITAS_LMS : tanggal_event_key
    DIM_TANGGAL ||--o{ FACT_KELULUSAN : tanggal_lulus_key

    DIM_MAHASISWA {
        integer mahasiswa_key PK
        varchar nim
        varchar jenis_kelamin
        integer angkatan
        varchar kota_asal
        varchar status
        date effective_from
        date effective_to
        boolean is_current
        integer version_number
    }

    DIM_MATA_KULIAH {
        integer mata_kuliah_key PK
        varchar kode_mk
        varchar nama_mk
        integer sks
        varchar kategori
        boolean aktif
        date effective_from
        date effective_to
        boolean is_current
        integer version_number
    }

    DIM_PROGRAM_STUDI {
        integer prodi_key PK
        varchar kode_prodi
        varchar nama_prodi
        varchar fakultas
        varchar departemen
        varchar status
        date effective_from
        date effective_to
        boolean is_current
        integer version_number
    }

    DIM_SEMESTER {
        integer semester_key PK
        varchar semester_id
        varchar tahun_akademik
        varchar term
        integer urutan_tahun
        date tanggal_mulai
        date tanggal_selesai
    }

    DIM_TANGGAL {
        integer tanggal_key PK
        date tanggal
        integer hari
        integer bulan
        integer kuartal
        integer tahun
    }

    FACT_KRS {
        key mahasiswa_key FK
        key mata_kuliah_key FK
        key prodi_key FK
        key semester_key FK
        key tanggal_ambil_key FK
        identifier krs_id
        derived enrollment_count
    }

    FACT_PENILAIAN {
        key mahasiswa_key FK
        key mata_kuliah_key FK
        key prodi_key FK
        key semester_key FK
        key tanggal_input_key FK
        identifier nilai_id
        measure nilai_angka
        derived valid_flag
        derived failure_flag
    }

    FACT_AKTIVITAS_LMS {
        key mahasiswa_key FK
        key mata_kuliah_key FK
        key prodi_key FK
        key semester_key FK
        key tanggal_event_key FK
        identifier lms_event_id
        derived event_count
        measure durasi_menit
    }

    FACT_KELULUSAN {
        key mahasiswa_key FK
        key prodi_key FK
        key tanggal_lulus_key FK
        identifier kelulusan_id
        derived graduate_count
        measure masa_studi_bulan
        measure ipk_final
        derived on_time_flag
    }


```

Model konseptual; SCD prospektif, histori prodi belum tersedia.
