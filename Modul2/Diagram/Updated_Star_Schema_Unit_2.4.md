# Updated Star Schema - Unit 2.4

Conceptual Fact Constellation UADW v1.0.

Labels key, attribute, identifier, measure and derived are conceptual categories, not physical SQL types.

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
        key mahasiswa_key PK
        attribute nim
        attribute angkatan
        attribute status
    }

    DIM_MATA_KULIAH {
        key mata_kuliah_key PK
        attribute kode_mk
        attribute nama_mk
        attribute sks
    }

    DIM_PROGRAM_STUDI {
        key prodi_key PK
        attribute kode_prodi
        attribute nama_prodi
        attribute fakultas
    }

    DIM_SEMESTER {
        key semester_key PK
        attribute semester_id
        attribute tahun_akademik
        attribute term
    }

    DIM_TANGGAL {
        key tanggal_key PK
        attribute tanggal
        attribute bulan
        attribute kuartal
        attribute tahun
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

Fact Penilaian is the primary analytical fact.
All fact tables maintain their own validated grain.
