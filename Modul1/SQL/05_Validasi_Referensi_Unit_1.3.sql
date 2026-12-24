-- Pemeriksaan tambahan untuk data fitness Unit 1.3, read-only
SELECT 'program_studi' AS dataset, COUNT(*) AS raw_rows,
       COUNT(DISTINCT kode_prodi) AS distinct_key,
       SUM(CASE WHEN TRIM(COALESCE(kode_prodi, '')) = '' THEN 1 ELSE 0 END) AS missing_key
FROM src.program_studi
UNION ALL
SELECT 'mata_kuliah', COUNT(*), COUNT(DISTINCT kode_mk),
       SUM(CASE WHEN TRIM(COALESCE(kode_mk, '')) = '' THEN 1 ELSE 0 END)
FROM src.mata_kuliah
UNION ALL
SELECT 'semester', COUNT(*), COUNT(DISTINCT semester_id),
       SUM(CASE WHEN TRIM(COALESCE(semester_id, '')) = '' THEN 1 ELSE 0 END)
FROM src.semester;
