SELECT
    'Mahasiswa' AS proses,
    (SELECT COUNT(*) FROM src.mahasiswa) AS raw_rows,
    (SELECT COUNT(*) FROM stg.v_mahasiswa_clean) AS clean_rows

UNION ALL

SELECT
    'KRS',
    (SELECT COUNT(*) FROM src.krs),
    (SELECT COUNT(*) FROM stg.v_krs_clean)

UNION ALL

SELECT
    'Nilai',
    (SELECT COUNT(*) FROM src.nilai),
    (SELECT COUNT(*) FROM stg.v_nilai_clean);

SELECT
    dq_score_status,
    COUNT(*) AS jumlah
FROM stg.v_nilai_clean
GROUP BY dq_score_status
ORDER BY dq_score_status;

SELECT
    SUM(grade_record_count) AS nilai_valid,
    SUM(is_lulus) AS nilai_lulus,
    SUM(is_gagal) AS nilai_gagal,
    ROUND(
        100.0 * SUM(is_gagal)
        / NULLIF(SUM(grade_record_count), 0),
        4
    ) AS failure_rate_pct
FROM stg.v_nilai_clean;

SELECT
    rule_id,
    reason,
    COUNT(*) AS jumlah
FROM audit.quarantine
WHERE batch_id = 'UADW_BASE_3_3'
GROUP BY rule_id, reason
ORDER BY rule_id;

SELECT
    COUNT(*) AS total_mahasiswa,
    COUNT(*) FILTER (
        WHERE kode_program_studi IS NULL
    ) AS prodi_tidak_terpetakan,
    COUNT(*) FILTER (
        WHERE tanggal_masuk IS NULL
    ) AS tanggal_masuk_tidak_tersedia,
    COUNT(*) FILTER (
        WHERE dq_missing_kota
    ) AS kota_missing
FROM stg.v_mahasiswa_clean;

SELECT
    COUNT(*) AS total_krs,
    COUNT(*) FILTER (
        WHERE tanggal_ambil IS NULL
    ) AS tanggal_ambil_tidak_tersedia
FROM stg.v_krs_clean;

SELECT
    COUNT(*) AS total_nilai,
    COUNT(*) FILTER (
        WHERE tanggal_input IS NULL
    ) AS tanggal_input_tidak_tersedia
FROM stg.v_nilai_clean;

