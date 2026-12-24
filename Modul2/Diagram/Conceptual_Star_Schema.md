# Conceptual Dimensional Model UADW

## Star Schema Utama - Penilaian

```mermaid
flowchart TD
    M[Dim Mahasiswa] --- F[Fact Penilaian]
    MK[Dim Mata Kuliah] --- F
    P[Dim Program Studi] --- F
    S[Dim Semester] --- F
    T[Dim Tanggal Input] --- F
```

Grain: satu nilai akhir per mahasiswa per MK per semester.

## Fact Constellation UADW

```mermaid
flowchart TB
    M[Dim Mahasiswa]
    MK[Dim Mata Kuliah]
    P[Dim Program Studi]
    S[Dim Semester]
    T[Dim Tanggal]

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

## Grain

- Fact KRS: satu pengambilan MK per mahasiswa per semester.
- Fact Penilaian: satu nilai akhir per mahasiswa per MK per semester.
- Fact Aktivitas LMS: satu event LMS unik.
- Fact Kelulusan: satu outcome resmi per mahasiswa.
