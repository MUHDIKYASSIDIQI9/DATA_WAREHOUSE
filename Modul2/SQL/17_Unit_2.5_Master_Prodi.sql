BEGIN TRANSACTION READ ONLY;

SELECT
    kode_prodi,
    nama_prodi,
    fakultas,
    status
FROM src.program_studi
ORDER BY kode_prodi;

COMMIT;
