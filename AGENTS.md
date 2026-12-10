# AGENTS.md — NalarPlane Skills (NPS)



\- Think before coding. State assumptions, surface tradeoffs, push back when warranted.  
\- Simplicity first. Minimum code that solves the problem. Nothing speculative.  
\- Surgical changes. Touch only what you must. Clean up only your own mess.  
\- Goal-driven execution. Define success criteria. Loop until verified.  


Koleksi portable Agent Skills untuk memakai Plane.so sebagai pusat project, task, subtask, dan project knowledge. Acuan utama: `nps-prd.md` (v1.0 Draft). PRD adalah Source of Truth untuk scope dan urutan kerja — jangan memperluas scope otomatis.

## Project Overview

- **Apa:** 15 skills Markdown (`SKILL.md` + `references/`) yang memberi workflow standar ke AI Coding Agent: Explore → PRD → Slice (SRS) → Execute → Verify, dengan Plane sebagai Source of Truth.
- **Entry point satu-satunya:** `np-master`. User tidak perlu tahu skill lain. Master melakukan intent detection → workflow selection → routing ke main/supporting skill.
- **Main skills (4):** `np-explore` (klarifikasi), `np-to-task` (Parent Task + PRD), `np-slice` (Subtasks + SRS), `np-execute` (implementasi Mode Parent / Mode Subtask).
- **Supporting skills (10):** `np-init`, `np-project-context`, `np-plane-read`, `np-plane-write`, `np-handoff`, `np-log`, `np-status`, `np-verify`, `np-standards`, `np-planning`.
- **Komponen luar:** Agent Runtime (OpenCode / OMP / Hermes) mengeksekusi agent; Plane MCP satu-satunya jalur baca/tulis Plane; Plane.so menyimpan data; folder lokal + `.nalarplane/` hanya metadata penghubung.
- **Teknologi:** Markdown + YAML frontmatter (Agent Skills spec), Skills CLI untuk distribusi, Plane MCP untuk operasi Plane. Tanpa build step, tanpa dependency npm, tanpa database baru.

```
USER → np-master → (np-explore | np-to-task | np-slice | np-execute) → supporting skills → Plane MCP → Plane.so (SOURCE OF TRUTH)
```

Prioritas sumber informasi: (1) keputusan terbaru user, (2) handoff/spesifikasi disetujui, (3) data Plane terbaru, (4) source code + hasil test, (5) dokumentasi resmi, (6) catatan lama, (7) pengetahuan umum AI. Jangan mengubah asumsi menjadi fakta.

## Repository Structure

Target akhir (PRD §7). Jangan buat semua folder sekaligus — ikuti phase:

```text
nalarplane-skills/
├── AGENTS.md README.md LICENSE CHANGELOG.md CONTRIBUTING.md
├── nps-prd.md
├── docs/architecture.md roadmap.md skill-catalog.md development-guide.md
│        installation.md update-uninstall.md troubleshooting.md
├── np-master/SKILL.md
├── np-explore/ np-to-task/ np-slice/ np-execute/ (SKILL.md + references/)
├── np-init/ np-project-context/ np-plane-read/ np-plane-write/
│   np-handoff/ np-log/ np-status/ np-verify/ np-planning/ (SKILL.md)
├── np-standards/SKILL.md + references/*.md
└── tests/fixtures/ schemas/ validation/ scenarios/
```

`.nalarplane/` adalah artefak di **project user**, bukan di repo ini:

```text
project/.nalarplane/config.json
project/.nalarplane/index/{tasks,cycles,modules,pages}.json
project/.nalarplane/pending/
```

Satu folder lokal ↔ satu Plane Project. `config.json` tanpa token/secret. Index hanya metadata + ID.

## Setup Commands

Tidak ada `npm install` / build. Yang dibutuhkan:

```bash
# 1. Clone repo ini
git clone <repo-url> nalarplane-skills && cd nalarplane-skills

# 2. Pastikan Skills CLI tersedia (untuk uji distribusi Phase 3)
npx skills --version

# 3. Plane MCP harus terkonfigurasi di runtime agent (credential via env/MCP config, BUKAN di repo)
#    Verifikasi manual di runtime: project list, work-item list/detail/create/update, comments read/create, rich-text render
```

Distribusi (Phase 3, owner `<owner>`待定 — jangan hardcode sebelum diputuskan):

```bash
npx skills add https://github.com/<owner>/nalarplane-skills
npx skills add https://github.com/<owner>/nalarplane-skills --skill np-master  # selektif
npx skills update                    # semua
npx skills update np-master          # satu skill
npx skills remove np-master          # satu skill
npx skills remove <owner>/nalarplane-skills  # seluruh NPS (verifikasi flag CLI aktual)
```

## Development Workflow

Wajib phase-based (PRD §14–15). Satu phase pada satu waktu; jangan lanjut sebelum Definition of Done terpenuhi atau user menyetujui pengecualian.

Urutan kerja: `1 repo foundation → 2 catalog+arsitektur → 3-8 basic skills (standards → project-context → plane-read → plane-write → init → master) → 9 basic test → 10-12 install/update/uninstall → 13-16 explore → to-task → slice → execute → 17-26 sempurnakan supporting skills → 27 final master → 28 e2e → 29 cross-runtime → 30 docs+release`. Phase 5 menyempurnakan skill Phase 2, bukan membuat duplikat.

Siklus per skill: Understand → Review PRD → Task Breakdown → Review → Implementation → Testing → Debugging → Documentation. Di Phase 4–5 kerjakan **satu skill pada satu waktu**, cek dependency (§ Skill Dependency di bawah), gunakan reference files, buat realistic test prompts, uji sebelum lanjut.

Aturan perubahan: kebutuhan di luar PRD → identifikasi masalah → alasan → dampak → usulan → minta persetujuan bila mengubah scope/arsitektur. Laporan wajib: file diubah, fitur selesai, test + hasil, masalah terbuka, risiko tersisa. Tanpa bukti = belum selesai.

### Skill Dependency (hubungan logis, panggil hanya yang diperlukan)

```text
np-master → np-explore (project-context, plane-read)
          → np-to-task (standards, project-context, plane-read, plane-write)
          → np-slice (standards, plane-read, plane-write, planning)
          → np-execute (project-context, plane-read, plane-write, handoff, log, status, verify, standards)
```

Master dilarang menyalin isi skill lain; cukup routing + referensi.

## Skill Authoring Conventions

- Satu skill = satu folder `np-<nama>/` berisi `SKILL.md`. `name` di frontmatter harus sama dengan nama folder.
- Frontmatter minimal:
  ```yaml
  ---
  name: np-explore
  description: "...fungsi + kapan diaktifkan..."
  ---
  ```
  Description harus menjelaskan fungsi dan kondisi aktivasi agar discovery runtime bekerja.
- `SKILL.md` < 500 baris, instruksi utama saja. Detail panjang → `references/*.md` (template, contoh). Tiga lapis progressive disclosure: metadata → SKILL.md → references. Jangan muat semua info setiap panggilan.
- Satu tanggung jawab per skill, dapat dibaca/diuji/diupdate independen. Hindari duplikasi — aturan bersama (rich-text, marker, template INTENT/PRD/SRS/HANDOFF/LOG, status & verification policy) milik `np-standards`; skill lain merujuk, bukan menyalin.
- Penamaan requirement bila perlu: `FR-001 BR-001 VR-001 EC-001 API-001 DB-001 AC-001 TEST-001`.
- Jangan buat framework testing yang lebih kompleks dari kebutuhan. Reference file hanya bila diperlukan.

### Plane Integration (wajib)

- Semua operasi Plane via Plane MCP. Jangan klaim sukses sebelum konfirmasi MCP; setiap write penting wajib **read-back verification**.
- Patuhi: read-before-write, cegah duplicate comment (cek marker sebelum create), tangani kegagalan operasi, jangan anggap `pending/` sebagai data tersimpan.
- Validasi schema tool MCP aktual di tiap runtime (OpenCode/OMP/Hermes bisa beda) + buat MCP Capability Matrix (nama tool, arg schema, hasil uji, keterbatasan, status). Jangan asumsi dari dokumentasi API.
- Jangan anggap status `In Progress` = ownership/lock. Plane bukan locking system; eksekusi paralel tidak dijamin aman — jangan jalankan paralel otomatis.
- Jangan wajibkan Epic/Milestone (Plane FREE tidak menyediakannya).

### Structured Documents & Rich Text

- Lima marker, disimpan sebagai **Plane Comments** (bukan attachment), format **bold + underline**: `#PRD` (PRD produk), `#SRS` (spesifikasi subtask), `#INTENT` (tujuan + batas), `#HANDOFF` (kondisi lanjutan), `#LOG` (riwayat penting).
- Description dan Comments wajib rich-text HTML / format MCP yang didukung. Dilarang mengandalkan raw Markdown untuk render di Plane. Uji write → read-back render langsung sebelum finalisasi.
- Template canonical ada di `np-standards/references/`: `rich-text-conventions.md intent-template.md prd-template.md srs-template.md handoff-template.md parent-handoff-template.md log-template.md`.

### Evidence-Based Execution (`np-execute` family)

Periksa source sebelum implementasi; ikuti INTENT + SRS; jalankan test relevan; catat evidence; jangan perluas scope diam-diam; jangan tandai Done tanpa verification (`np-verify`: cek acceptance criteria, hasil implementasi, hasil test). Status mengikuti konfigurasi Plane aktual + bukti, bukan klaim.

## Testing Instructions

Tidak ada runner otomatis — pengujian = prompt realistis + verifikasi manual terhadap Plane + runtime. Setiap skill minimal 2–3 prompt: (1) normal, (2) ambigu, (3) negatif (tidak seharusnya memicu skill).

```bash
# Validasi statis yang selalu jalan sebelum klaim selesai:
ls np-*/SKILL.md                                  # tiap skill punya SKILL.md
grep -L '^name:' np-*/SKILL.md                    # frontmatter name hilang?
grep -L '^description:' np-*/SKILL.md             # frontmatter description hilang?
awk 'END{print NR}' np-*/SKILL.md                 # tiap SKILL.md < 500 baris
grep -rn 'TODO\|FIXME\|PLACEHOLDER' np-*/SKILL.md  # tidak ada stub (kecuali placeholder master Phase 2 yang disengaja)
```

- **Phase 2 (basic):** A discovery, B master routing (minta info project → skill tepat), C init (`.nalarplane/` setelah user pilih project), D plane read, E plane write + read-back, F ambiguous context (tolak tebak project/task).
- **Phase 4 (per main skill):** explore (baru/ambigu/tidak-perlu-eksplorasi); to-task (create PRD, data kurang, gagal, anti-duplikat, read-back); slice (PRD sederhana/kompleks/ber-dependency/belum-jelas, traceability PRD→SRS); execute (satu subtask, parent, resume dari HANDOFF, blocker, test gagal, scope berubah).
- **Phase 5:** tiap supporting skill diuji independen; tidak ada duplikasi aturan; template konsisten.
- **Phase 6 E2E:** Skenario A Idea→Explore→To-task→Slice→Execute→Verify→HANDOFF; B Resume (context→read→SRS+HANDOFF→lanjut→verify); C Direct subtask (tanpa ulang Explore/PRD).
- **Cross-runtime (wajib sebelum klaim kompatibel):** OpenCode, OMP, Hermes — cek discovery, loading, routing, reference loading, MCP access, rich-text, handoff continuity, token, error handling.
- **Token efficiency** adalah kriteria kualitas: hanya baca file yang perlu, muat reference on-demand, tidak ada instruksi duplikat, master tetap ramping.
- **Regresi:** setiap perubahan diuji terhadap test case lama; perubahan `np-master` tidak boleh merusak routing existing.

## Code Style

- Markdown: heading hierarkis, code fence dengan bahasa (`text`/`bash`/`yaml`), tabel bila membandingkan, diagram alur sebagai `text` block (lihat PRD §3.1).
- Bahasa: Indonesia untuk narasi (mengikuti PRD), English untuk nama skill/marker/ID/status. Jangan campur istilah untuk konsep yang sama.
- PRD section template (hanya bagian relevan): Overview, Problem, Goals, Non-goals, Users/Use Cases, Scope, FR, Business Rules, User Flows, Acceptance Criteria, Dependencies, Risks, Open Questions, References.
- SRS harus atomic, deterministic, testable, implementation-oriented + acceptance criteria + dependency jelas + traceability ke PRD.
- LOG hanya keputusan penting/error/solusi/hasil verification — bukan tiap tool call.

## Build and Deployment

Tidak ada build. "Deploy" = GitHub release + Skills CLI:

- Release: git tag + GitHub Release + `CHANGELOG.md` + compatibility matrix + known limitations. Instalasi selektif dan scope project/global (bila runtime mendukung) harus teruji.
- Jangan distribusikan secret, credential, atau `.nalarplane/config.json` user. Uninstall tidak boleh menghapus data Plane atau Local Project Folder.

## Security Considerations

1. Tanpa API token/credential di repo, contoh, fixture, atau test.
2. Credential hanya via MCP global config / environment; skill memakai akses MCP yang ada, tidak membuat jalur akses sendiri.
3. Jangan baca/kirim secret ke lokasi yang tidak perlu; operasi tulis mengikuti permission Plane.
4. Operasi berdampak besar / irreversible wajib minta persetujuan user.
5. `pending/` ≠ tersimpan; kegagalan operasi harus eksplisit.

## Pull Request Guidelines

- Judul: `[<skill>] <Judul>` — contoh `[np-slice] tambah validasi traceability`.
- Satu PR = satu skill atau satu phase-step; sertakan: file diubah, test prompt yang dijalankan + hasil (evidence), risiko/open question tersisa.
- Wajib sebelum merge: cek validasi statis di atas + test case skill tersebut hijau + tidak ada duplikasi dengan `np-standards`.
- Jangan klaim kompatibilitas runtime / fitur tanpa bukti uji.

## Debugging and Troubleshooting


| Gejala                   | Penyebab umum → cek                                                                   |
| ------------------------ | ------------------------------------------------------------------------------------- |
| Skill tidak terdeteksi   | nama folder ≠ `name` frontmatter; `description` kosong/tidak menyebut trigger         |
| Master salah routing     | description ambigu; tambahkan kondisi aktivasi eksplisit; uji prompt negatif          |
| Rich-text rusak di Plane | raw Markdown dipakai; cek `rich-text-conventions.md`, uji write+read-back per runtime |
| Duplicate comments       | tanpa read-before-write / cek marker; tambahkan idempotency check                     |
| Task salah dipilih       | konteks percakapan tidak divalidasi; minta klarifikasi, jangan tebak                  |
| Klaim Done tanpa bukti   | lewati `np-verify`; wajib evidence test + acceptance criteria                         |
| Token membengkak         | instruksi duplikat / LOG dibaca penuh; pindah ke references, muat on-demand           |
| Update tidak merata      | lockfile/source tracking CLI; uji reinstall bersih                                    |


## Non-Goals & Open Questions (jangan diasumsikan)

NPS bukan: pengganti Plane.so/MCP/Git, database baru, orkestrator agent, scheduler, task-locking, jaminan paralel aman, aplikasi PM baru.

Terbuka (PRD §12, butuh keputusan sebelum implementasi dependen): nama repo final, default install (semua vs pilih, paket minimal/full, global vs project), wajib dukung 3 runtime di v1, instruksi per-runtime, versi MCP Plane + auth, update/versioning Comment, dua dokumen aktif bermarker sama, status fixed vs ikut konfigurasi Plane, kapan Cycle/Module dipakai, multi-subtask per sesi, approval perubahan INTENT.

## Additional Notes

- Repo saat ini baru berisi `nps-prd.md` — artinya Phase 1 (foundation, catalog, architecture docs) adalah langkah berikutnya.
- Prinsip produk: **Simple → Modular → Testable → Portable → Maintainable**. User pengambil keputusan akhir; Plane SoT; NPS hanya workflow/instruction layer.
- Project Definition of Done v1 (ringkas): master satu-satunya entry; 4 main + 10 supporting tersedia; init + Parent/Subtask + PRD/SRS-as-comments + marker + rich-text + HANDOFF/LOG/evidence-status bekerja; install/update/uninstall dari GitHub bekerja; OpenCode+OMP+Hermes teruji; docs + rilis v1.0.0 siap.