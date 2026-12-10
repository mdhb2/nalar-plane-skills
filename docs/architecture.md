# Architecture — NalarPlane Skills

Rujukan konvensi NPS. Sumber: PRD §3–§4, §6.3, §8–§9. Blueprint Phase 1 — tanpa konten workflow baru.

## Diagram Konseptual

```text
                 USER
                   |
                   v
               np-master
                   |
          Intent Detection
                   |
          Workflow Selection
                   |
       +-----------+-----------+
       |           |           |
       v           v           v
   np-explore  np-to-task   np-slice
                               |
                               v
                           np-execute
                               |
                               v
                       Supporting Skills
                               |
                               v
                           Plane MCP
                               |
                               v
                           Plane.so
                               |
                               v
                        SOURCE OF TRUTH
```

Agent Runtime tetap berada di luar NPS:

```text
OpenCode / OMP / Hermes
          |
          v
     NPS Skills
          |
          v
      Plane MCP
          |
          v
       Plane.so
```

## Responsibility

| Komponen | Tanggung Jawab |
|---|---|
| Plane.so | Menyimpan seluruh data project dan task |
| Plane MCP | Menyediakan operasi terhadap Plane |
| NPS Skills | Menentukan workflow dan aturan penggunaan |
| Agent Runtime | Menjalankan agent dan melakukan pekerjaan |
| Local Project Folder | Menghubungkan folder lokal dengan Plane Project |
| `.nalarplane/` | Menyimpan konfigurasi dan metadata penghubung |

## Source of Truth

Prioritas sumber informasi:

1. Keputusan terbaru user.
2. Project handoff dan spesifikasi yang disetujui.
3. Data Plane terbaru.
4. Source code dan hasil testing.
5. Dokumentasi resmi.
6. Catatan lama.
7. Pengetahuan umum AI.

Agent tidak boleh mengubah asumsi menjadi fakta.

## Pohon Dependency

```text
np-master
    |
    +-- np-explore
    |      |
    |      +-- np-project-context
    |      +-- np-plane-read
    |
    +-- np-to-task
    |      |
    |      +-- np-standards
    |      +-- np-project-context
    |      +-- np-plane-read
    |      +-- np-plane-write
    |
    +-- np-slice
    |      |
    |      +-- np-standards
    |      +-- np-plane-read
    |      +-- np-plane-write
    |      +-- np-planning
    |
    +-- np-execute
           |
           +-- np-project-context
           +-- np-plane-read
           +-- np-plane-write
           +-- np-handoff
           +-- np-log
           +-- np-status
           +-- np-verify
           +-- np-standards
```

Hubungan di atas bersifat logis — panggil hanya skill yang diperlukan, bukan semuanya.

## Konvensi Penamaan

- Folder skill: `skills/np-<lowercase-hyphen>/` (mis. `skills/np-project-context/`).
- File skill selalu bernama `SKILL.md` (kapital).
- Reference files: `references/<lowercase-hyphen>.md`.
- Document marker: `#PRD`, `#SRS`, `#INTENT`, `#HANDOFF`, `#LOG` — disimpan sebagai Plane Comments dengan format bold + underline.
- Requirement IDs bila perlu: `FR-NNN`, `BR-NNN`, `VR-NNN`, `EC-NNN`, `API-NNN`, `DB-NNN`, `AC-NNN`, `TEST-NNN`.

## Versioning

SemVer `vX.Y.Z` via git tags + GitHub Release + `CHANGELOG.md` (format Keep a Changelog). Setiap rilis mencatat compatibility matrix dan known limitations. Jangan distribusikan secret, credential, atau `.nalarplane/config.json` user.

## Testing Convention

- Tiap skill minimal 2–3 realistic test prompts: (1) normal, (2) ambigu, (3) negatif (tidak seharusnya memicu skill).
- Cek statis tiap skill: frontmatter `name` + `description` valid, body <500 baris, tanpa secret — via `bash tests/validation/check-skills.sh` (semua skill harus PASS).
- Regresi: setiap perubahan diuji terhadap test case lama; perubahan `np-master` tidak boleh merusak routing existing.
- Token efficiency adalah kriteria kualitas: hanya baca file yang perlu, muat reference on-demand, tanpa instruksi duplikat, master tetap ramping.

## Compatibility

| Runtime | Status |
|---|---|
| OpenCode | Required |
| OMP | Required |
| Hermes | Required |
| Runtime lain yang kompatibel | Optional |

Larangan: jangan mengklaim kompatibilitas runtime / fitur apa pun tanpa bukti uji. Schema tool MCP aktual harus divalidasi di tiap runtime (nama tool, arg schema, hasil uji, keterbatasan) sebelum diandalkan.
