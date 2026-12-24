# Updated Star Schema - Unit 2.3

PK: Primary Key. NK: Natural Key.

```mermaid
flowchart TB
    M["Dim Mahasiswa: mahasiswa_key PK, nim NK"]
    MK["Dim Mata Kuliah: mata_kuliah_key PK, kode_mk NK"]
    P["Dim Prodi: prodi_key PK, kode_prodi NK"]
    S["Dim Semester: semester_key PK, semester_id NK"]
    T["Dim Tanggal: tanggal_key PK, tanggal NK"]

    K[Fact KRS]
    N[Fact Penilaian]
    L[Fact Aktivitas LMS]
    G[Fact Kelulusan]

    M --- K
    M --- N
    M --- L
    M --- G

    MK --- K
    MK --- N
    MK --- L

    P --- K
    P --- N
    P --- L
    P --- G

    S --- K
    S --- N
    S --- L

    T --- K
    T --- N
    T --- L
    T --- G

    classDef dim fill:#e2f0d9,stroke:#548235,color:#000
    classDef fact fill:#ddebf7,stroke:#4472c4,color:#000
    class M,MK,P,S,T dim
    class K,N,L,G fact
```

Model konseptual dengan lima shared dimensions.
Surrogate key merupakan rancangan, belum DDL fisik.
