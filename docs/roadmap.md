# Roadmap — NalarPlane Skills

Sumber: PRD §1.3 dan §6. Tanpa jadwal/tanggal — urutan Phase mengikat, waktu tidak.

| Phase | Fokus | Hasil |
|---|---|---|
| 1 | Kerangka dan informasi skill | Blueprint dan struktur repository |
| 2 | Master dan basic skills | Skill awal yang dapat diuji |
| 3 | Distribusi dan lifecycle | Install, update, uninstall |
| 4 | Main skills | Empat workflow utama |
| 5 | Supporting skills | Seluruh skill pendukung |
| 6 | Integrasi dan finalisasi | NPS v1 siap digunakan |

## Phase 1 — Framework & Skill Blueprint

**Tujuan:** Membuat kerangka seluruh NPS sebelum mulai mengembangkan workflow skill.

**Output:**

- Repository Foundation
- Skill Catalog
- Architecture Documentation
- Development Guide
- Skill Dependency Blueprint
- Test Structure

**DoD:**

- [ ] Repository memiliki struktur dasar.
- [ ] Seluruh skill sudah terdaftar.
- [ ] Main dan supporting skills sudah dibedakan.
- [ ] Dependency sudah didokumentasikan.
- [ ] Naming convention sudah ditetapkan.
- [ ] Coding agent dapat memahami cara mengembangkan NPS.
- [ ] Belum ada kebutuhan untuk mengimplementasikan seluruh workflow.

## Phase 2 — Master Skill & Basic Supporting Skills

**Tujuan:** Membuat versi awal NPS yang sudah dapat diinstal dan diuji (tanpa seluruh workflow utama).

**Output:**

- `np-master` (basic: intent detection, cek project context, routing ke basic supporting skills, placeholder untuk main workflow)
- `np-standards`, `np-project-context`, `np-plane-read`, `np-plane-write`, `np-init` (basic)
- MCP Capability Matrix (nama tool, arg schema, hasil uji, keterbatasan, status dukungan)
- Basic test cases A–F (discovery, routing, init, plane read, plane write + read-back, ambiguous context)

**DoD:**

- [ ] Master dapat ditemukan.
- [ ] Basic skills dapat ditemukan.
- [ ] Routing dasar bekerja.
- [ ] Project context dapat dibaca.
- [ ] Inisialisasi project bekerja.
- [ ] Plane MCP dapat digunakan.
- [ ] Read-back verification bekerja.
- [ ] Test case utama lulus.
- [ ] Tidak ada klaim fitur yang belum diimplementasikan.

## Phase 3 — Installation, Update & Uninstall

**Tujuan:** Membuat NPS dapat didistribusikan melalui GitHub menggunakan Skills CLI.

**Output:**

- Repository publik `https://github.com/<owner>/nalarplane-skills` (owner diputuskan di Phase 3)
- Install (penuh + selektif), update (semua + satu skill), uninstall (satu skill + seluruh NPS + project/global scope)
- Git tags, release notes, changelog, versioning policy, compatibility notes
- Dokumentasi instalasi

**DoD:**

- [ ] Repository publik tersedia.
- [ ] Install command bekerja.
- [ ] Skill discovery bekerja.
- [ ] Selective installation bekerja.
- [ ] Update bekerja.
- [ ] Uninstall bekerja.
- [ ] Project scope teruji.
- [ ] Global scope teruji pada runtime yang mendukungnya.
- [ ] Tidak ada file konfigurasi rahasia yang ikut terdistribusi.
- [ ] Dokumentasi instalasi tersedia.

## Phase 4 — Main Skills Development

**Tujuan:** Mengimplementasikan empat workflow utama satu per satu, masing-masing selesai dan teruji independen sebelum lanjut.

**Output:**

- `np-explore` (eksplorasi → hasil siap-PRD)
- `np-to-task` (Parent Task + PRD sebagai Plane Comment)
- `np-slice` (Subtasks + SRS dengan traceability PRD→SRS)
- `np-execute` (Mode Parent + Mode Subtask, evidence-based, HANDOFF/LOG/status)

**DoD:**

- [ ] Setiap main skill selesai.
- [ ] Setiap skill memiliki test case.
- [ ] Workflow dapat berjalan secara independen.
- [ ] Output sesuai standar NPS.
- [ ] Plane write sudah diverifikasi.
- [ ] Error handling sudah diuji.
- [ ] Dependency terhadap supporting skills jelas.
- [ ] Tidak ada workflow yang bergantung pada asumsi tidak terverifikasi.

## Phase 5 — Supporting Skills Development

**Tujuan:** Mengimplementasikan seluruh supporting skills secara bertahap mengikuti dependency (Phase 2 = dasar, Phase 5 = sempurnakan, bukan duplikat).

**Output:**

- `np-standards` lengkap (+ `references/`: rich-text, intent, prd, srs, handoff, parent-handoff, log templates)
- `np-project-context`, `np-plane-read`, `np-plane-write`, `np-init` lengkap
- `np-handoff`, `np-log`, `np-status`, `np-verify`, `np-planning`
- Seluruh template konsisten; error handling tersedia

**DoD:**

- [ ] Semua supporting skills selesai.
- [ ] Setiap skill dapat diuji secara independen.
- [ ] Tidak ada duplikasi aturan yang tidak diperlukan.
- [ ] Plane MCP operations terverifikasi.
- [ ] Seluruh template konsisten.
- [ ] Error handling tersedia.
- [ ] Master dapat menggunakan supporting skills sesuai kebutuhan.

## Phase 6 — Integration, Evaluation & Release

**Tujuan:** Menguji seluruh NPS sebagai satu kesatuan dan menyiapkan rilis v1.

**Output:**

- Final `np-master` integration (intent/project/workflow detection + routing + ambiguity/error handling)
- End-to-end scenarios A (idea→verify→HANDOFF), B (resume), C (direct subtask)
- Cross-runtime testing (OpenCode, OMP, Hermes)
- Dokumentasi final + Release v1.0.0 (changelog, compatibility matrix, known limitations)

**DoD:**

- [ ] Semua workflow end-to-end berhasil diuji.
- [ ] Semua skill dapat ditemukan.
- [ ] Master routing berjalan.
- [ ] Plane read/write bekerja.
- [ ] Rich-text tervalidasi.
- [ ] Handoff dapat melanjutkan pekerjaan.
- [ ] Verification menggunakan evidence.
- [ ] OpenCode teruji.
- [ ] OMP teruji.
- [ ] Hermes teruji.
- [ ] Instalasi dan update terdokumentasi.
- [ ] Uninstall terdokumentasi.
- [ ] Release v1.0.0 siap.
