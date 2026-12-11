# NalarPlane Skills (NPS)

NalarPlane Skills (NPS) adalah kumpulan portable Agent Skills yang memberi workflow standar kepada AI Coding Agent untuk memakai Plane.so sebagai pusat project, task, subtask, dan project knowledge — mulai dari memahami kebutuhan sampai implementasi, verifikasi, dan dokumentasi. Satu-satunya entry point bagi user adalah `np-master`, yang mendeteksi intent lalu me-routing ke workflow skill yang tepat.

## Status

Phase 6 — Integration & Release. 15 skills (`check-skills.sh` 15/0); E2E A/B/C terverifikasi di project MDHB2; Matrix mencakup Page/Cycle/Module + batasan Done; rilis v1.0.0 siap (lihat `CHANGELOG.md`).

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

## Struktur Repo

```text
nalarplane-skills/
├── README.md LICENSE CHANGELOG.md CONTRIBUTING.md .gitignore
├── nps-prd.md
├── docs/
│   ├── architecture.md
│   ├── roadmap.md
│   ├── skill-catalog.md
│   ├── development-guide.md
│   ├── installation.md
│   ├── update-uninstall.md
│   ├── troubleshooting.md
│   └── mcp-capability-matrix.md
├── skills/
│   ├── np-master/ np-standards/ np-project-context/
│   ├── np-plane-read/ np-plane-write/ np-init/
│   ├── np-explore/ np-to-task/ np-slice/ np-execute/
│   ├── np-handoff/ np-log/ np-status/ np-verify/ np-planning/
│   └── (masing-masing berisi SKILL.md; np-standards + references/)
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

Via GitHub + Skills CLI (`npx -y skills@1.10.1`, Node ≥22.20). Shorthand kanonis `mdhb2/nalar-plane-skills` (alias URL penuh `https://github.com/mdhb2/nalar-plane-skills` — diuji sekali di `docs/installation.md`).

```bash
#Install 
npx skills add mdhb2/nalar-plane-skills

# Lihat isi tanpa instal
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --list

# Instal penuh ke runtime terdeteksi
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --skill '*' -y

# Instal selektif
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --skill np-master -a opencode -y

# Update
npx skills check
npx skills update np-master -y
npx skills update -p -y --discover
npx skills update -p -y --prune

# Hapus
npx skills remove np-master -y
npx skills remove mdhb2/nalar-plane-skills -y

# Scope: tanpa flag = project (`./<agent>/skills/`), `-g` = global (`~/…`); contoh global:
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --skill '*' -g -a opencode -y
```

Detail: `docs/installation.md`, `docs/update-uninstall.md`.

## Lisensi

MIT — lihat `LICENSE`.
