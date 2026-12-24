WITH kpi AS (
    SELECT
        ds.semester_id,
        ds.tahun_akademik,
        ds.term,
        ds.tanggal_mulai,
        mk.kode_mk,
        mk.nama_mk,
        mk.program_studi_pemilik,
        SUM(f.grade_record_count) AS nilai_valid,
        SUM(f.is_gagal) AS nilai_gagal,
        100.0 * SUM(f.is_gagal)
        / NULLIF(SUM(f.grade_record_count), 0)
            AS failure_rate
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
    HAVING SUM(f.grade_record_count) > 0
),
ranking AS (
    SELECT *,
        DENSE_RANK() OVER (
            PARTITION BY semester_id
            ORDER BY failure_rate DESC
        ) AS peringkat
    FROM kpi
)
SELECT
    semester_id,
    tahun_akademik,
    term,
    peringkat,
    kode_mk,
    nama_mk,
    program_studi_pemilik,
    nilai_valid,
    nilai_gagal,
    ROUND(failure_rate, 4) AS failure_rate_pct
FROM ranking
WHERE peringkat = 1
ORDER BY
    tanggal_mulai,
    peringkat,
    kode_mk;

