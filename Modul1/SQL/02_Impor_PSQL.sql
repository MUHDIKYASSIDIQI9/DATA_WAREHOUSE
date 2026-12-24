-- psql: ganti /PATH/UADW_v1.0/01_raw_data dengan lokasi CSV yang benar. Impor tepat sekali.
\copy src.program_studi FROM '/PATH/UADW_v1.0/01_raw_data/program_studi.csv' CSV HEADER ENCODING 'UTF8';
\copy src.semester FROM '/PATH/UADW_v1.0/01_raw_data/semester.csv' CSV HEADER ENCODING 'UTF8';
\copy src.mahasiswa FROM '/PATH/UADW_v1.0/01_raw_data/mahasiswa.csv' CSV HEADER ENCODING 'UTF8';
\copy src.dosen FROM '/PATH/UADW_v1.0/01_raw_data/dosen.csv' CSV HEADER ENCODING 'UTF8';
\copy src.mata_kuliah FROM '/PATH/UADW_v1.0/01_raw_data/mata_kuliah.csv' CSV HEADER ENCODING 'UTF8';
\copy src.krs FROM '/PATH/UADW_v1.0/01_raw_data/krs.csv' CSV HEADER ENCODING 'UTF8';
\copy src.nilai FROM '/PATH/UADW_v1.0/01_raw_data/nilai.csv' CSV HEADER ENCODING 'UTF8';
\copy src.aktivitas_lms FROM '/PATH/UADW_v1.0/01_raw_data/aktivitas_lms.csv' CSV HEADER ENCODING 'UTF8';
\copy src.pembayaran FROM '/PATH/UADW_v1.0/01_raw_data/pembayaran.csv' CSV HEADER ENCODING 'UTF8';
\copy src.kelulusan FROM '/PATH/UADW_v1.0/01_raw_data/kelulusan.csv' CSV HEADER ENCODING 'UTF8';
