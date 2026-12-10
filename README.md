# NalarPlane Skills (NPS)

NalarPlane Skills (NPS) adalah kumpulan portable Agent Skills yang memberi workflow standar kepada AI Coding Agent untuk memakai Plane.so sebagai pusat project, task, subtask, dan project knowledge — mulai dari memahami kebutuhan sampai implementasi, verifikasi, dan dokumentasi. Satu-satunya entry point bagi user adalah `np-master`, yang mendeteksi intent lalu me-routing ke workflow skill yang tepat.

## Status

Phase 1 — Foundation (PRD v1.0 Draft). Kerangka repo, katalog skill, dan dokumentasi arsitektur; belum ada workflow skill yang diimplementasikan.

## Arsitektur

```text
USER
  |
  v
np-master
  |
  v
main / supporting skills
  |
  v
Plane MCP → Plane.so (SOURCE OF TRUTH)
```

Lihat `docs/architecture.md` untuk diagram konseptual lengkap, tabel responsibility, dan pohon dependency.

## Struktur Repo (Phase 2)

```text
nalarplane-skills/
├── README.md LICENSE CHANGELOG.md CONTRIBUTING.md .gitignore
├── nps-prd.md
├── docs/
│   ├── architecture.md
│   ├── roadmap.md
│   ├── skill-catalog.md
│   ├── development-guide.md
│   └── mcp-capability-matrix.md
├── skills/
│   ├── np-master/ np-standards/ np-project-context/
│   ├── np-plane-read/ np-plane-write/ np-init/
│   └── (masing-masing berisi SKILL.md)
└── tests/
    ├── fixtures/
    ├── schemas/
    ├── validation/
    │   └── check-skills.sh
    └── scenarios/
```

## Kontribusi

Baca `CONTRIBUTING.md` dan `docs/development-guide.md` sebelum mengubah apa pun.

## Distribusi

Distribusi via GitHub + Skills CLI mendarat di Phase 3.

## Lisensi

MIT — lihat `LICENSE`.
