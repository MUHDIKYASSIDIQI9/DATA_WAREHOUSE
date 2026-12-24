WITH sumber AS (
    SELECT
        'KRS' AS proses,
        nim,
        kode_mk,
        semester_id,
        tanggal_ambil AS tanggal_transaksi
    FROM stg.v_krs_clean

    UNION ALL

    SELECT
        'Nilai',
        nim,
        kode_mk,
        semester_id,
        tanggal_input
    FROM stg.v_nilai_clean
)
SELECT
    s.proses,
    COUNT(*) AS total_rows,
    COUNT(*) FILTER (
        WHERE dm.mahasiswa_key IS NULL
    ) AS unresolved_mahasiswa,
    COUNT(*) FILTER (
        WHERE mk.mata_kuliah_key IS NULL
    ) AS unresolved_mata_kuliah,
    COUNT(*) FILTER (
        WHERE ds.semester_key IS NULL
    ) AS unresolved_semester,
    COUNT(*) FILTER (
        WHERE dt.date_key IS NULL
    ) AS unresolved_date
FROM sumber s
LEFT JOIN dw.dim_semester ds
    ON ds.semester_id = s.semester_id
LEFT JOIN dw.dim_mahasiswa dm
    ON dm.nim = s.nim
   AND ds.tanggal_selesai
       BETWEEN dm.effective_from
           AND dm.effective_to
LEFT JOIN dw.dim_mata_kuliah mk
    ON mk.kode_mk = s.kode_mk
LEFT JOIN dw.dim_date dt
    ON dt.tanggal = s.tanggal_transaksi
   AND dt.date_key <> 0
GROUP BY s.proses
ORDER BY s.proses;
