SELECT
    ds.semester_id,
    ds.tahun_akademik,
    ds.term,
    mk.kode_mk,
    mk.nama_mk,
    mk.program_studi_pemilik,
    COUNT(*) AS total_record,
    SUM(f.grade_record_count) AS nilai_valid,
    SUM(f.is_lulus) AS nilai_lulus,
    SUM(f.is_gagal) AS nilai_gagal,
    ROUND(AVG(f.nilai_num), 4) AS rata_rata_nilai,
    ROUND(
        100.0 * SUM(f.is_gagal)
        / NULLIF(SUM(f.grade_record_count), 0),
        4
    ) AS failure_rate_pct
FROM dw.fact_nilai f
JOIN dw.dim_semester ds
    ON ds.semester_key = f.semester_key
JOIN dw.dim_mata_kuliah mk
    ON mk.mata_kuliah_key = f.mata_kuliah_key
GROUP BY
    ds.semester_id,
    ds.tahun_akademik,
    ds.term,
    ds.tanggal_mulai,
    mk.kode_mk,
    mk.nama_mk,
    mk.program_studi_pemilik
ORDER BY
    ds.tanggal_mulai,
    failure_rate_pct DESC NULLS LAST,
    mk.kode_mk;
