SELECT
    ds.semester_id,
    ds.tahun_akademik,
    ds.term,
    COUNT(*) AS total_record,
    SUM(f.grade_record_count) AS nilai_valid,
    SUM(f.is_lulus) AS nilai_lulus,
    SUM(f.is_gagal) AS nilai_gagal,
    COUNT(*) FILTER (
        WHERE f.dq_score_status = 'INVALID'
    ) AS nilai_invalid,
    COUNT(*) FILTER (
        WHERE f.dq_score_status = 'MISSING'
    ) AS nilai_missing,
    ROUND(AVG(f.nilai_num), 4) AS rata_rata_nilai,
    ROUND(
        100.0 * SUM(f.is_gagal)
        / NULLIF(SUM(f.grade_record_count), 0),
        4
    ) AS failure_rate_pct
FROM dw.fact_nilai f
JOIN dw.dim_semester ds
    ON ds.semester_key = f.semester_key
GROUP BY
    ds.semester_id,
    ds.tahun_akademik,
    ds.term,
    ds.tanggal_mulai
ORDER BY ds.tanggal_mulai;
