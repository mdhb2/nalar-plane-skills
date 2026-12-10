# Product Requirements Document (PRD)
# NalarPlane Skills (NPS)

**Project:** NalarPlane Skills
**Version:** 1.0 Draft
**Date:** 10 December 2026
**Status:** Ready for Review
**Product Type:** Portable Agent Skills Collection
**Repository:** `nalarplane-skills` (proposed)
**Distribution:** GitHub + Skills CLI

---

# 1. Executive Summary

## 1.1 Product Overview

NalarPlane Skills (NPS) adalah kumpulan Agent Skills yang membantu AI Coding Agent menggunakan Plane.so sebagai pusat pengelolaan project, task, subtask, dan project knowledge.

NPS menyediakan standar workflow agar AI Agent dapat bekerja secara terstruktur, mulai dari memahami kebutuhan sampai implementasi, verifikasi, dan dokumentasi.

NPS ditujukan untuk external AI Agent seperti:

- OpenCode
- OMP (Oh My Pi / OpenSpace MCP)
- Hermes
- Agent runtime lain yang mendukung Agent Skills.

NPS menggunakan dua komponen utama:

- **Agent Skills:** Menentukan aturan, workflow, dan cara kerja agent.
- **Plane MCP:** Menyediakan operasi untuk membaca dan mengubah data Plane.

NPS tidak menjalankan atau mengorkestrasi AI Agent.

## 1.2 Product Vision

Membuat satu skill set yang memungkinkan user bekerja dengan Plane melalui satu pintu masuk, yaitu `np-master`.

User tidak perlu menghafal nama skill, urutan workflow, atau cara menggunakan setiap fitur Plane.

Agent harus dapat memahami kebutuhan user dan memilih workflow yang tepat.

## 1.3 Roadmap Utama

Pengembangan dibagi menjadi enam tahap:

| Tahap  | Fokus                        | Hasil                             |
| ------ | ---------------------------- | --------------------------------- |
| 1 done | Kerangka dan informasi skill | Blueprint dan struktur repository |
| 2 done | Master dan basic skills      | Skill awal yang dapat diuji       |
| 3 done | Distribusi dan lifecycle     | Install, update, uninstall        |
| 4 done | Main skills                  | Empat workflow utama              |
| 5 done | Supporting skills            | Seluruh skill pendukung           |
| 6 done | Integrasi dan finalisasi     | NPS v1 siap digunakan             |

Urutan ini menjadi acuan utama pengembangan.

---

# 2. Product Goals

## 2.1 Goals

1. Menyediakan skill set untuk workflow pengelolaan project melalui Plane.
2. Menjadikan `np-master` sebagai satu-satunya entry point bagi user.
3. Membuat workflow yang konsisten untuk Explore, PRD, SRS, Task Slicing, dan Execution.
4. Mengurangi kebutuhan user untuk memberikan instruksi teknis berulang.
5. Menjaga konsistensi data dengan menjadikan Plane sebagai Source of Truth.
6. Mendukung beberapa Agent Runtime.
7. Memudahkan instalasi, update, dan uninstall.
8. Membuat setiap skill dapat diuji secara independen.
9. Menjaga skill tetap ringan, modular, dan mudah dikembangkan.

## 2.2 Non-Goals

NPS tidak bertujuan untuk:

- Menggantikan Plane.so.
- Membuat database baru.
- Menggantikan Plane MCP.
- Menjalankan AI Agent.
- Mengatur jadwal eksekusi agent.
- Mengorkestrasi banyak agent.
- Membuat sistem task locking.
- Menggantikan Git.
- Menjamin keamanan eksekusi paralel.
- Membuat aplikasi project management baru.

---

# 3. Product Architecture

## 3.1 Arsitektur Konseptual

User berinteraksi dengan satu skill utama.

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

Agent Runtime tetap berada di luar NPS.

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

## 3.2 Responsibility

| Komponen | Tanggung Jawab |
|---|---|
| Plane.so | Menyimpan seluruh data project dan task |
| Plane MCP | Menyediakan operasi terhadap Plane |
| NPS Skills | Menentukan workflow dan aturan penggunaan |
| Agent Runtime | Menjalankan agent dan melakukan pekerjaan |
| Local Project Folder | Menghubungkan folder lokal dengan Plane Project |
| `.nalarplane/` | Menyimpan konfigurasi dan metadata penghubung |

## 3.3 Source of Truth

Prioritas sumber informasi:

1. Keputusan terbaru user.
2. Project handoff dan spesifikasi yang disetujui.
3. Data Plane terbaru.
4. Source code dan hasil testing.
5. Dokumentasi resmi.
6. Catatan lama.
7. Pengetahuan umum AI.

Agent tidak boleh mengubah asumsi menjadi fakta.

---

# 4. Skill Architecture

## 4.1 Main Skills

Terdapat empat skill utama.

| Skill | Fungsi |
|---|---|
| `np-explore` | Eksplorasi masalah dan klarifikasi kebutuhan |
| `np-to-task` | Membuat Parent Task dan PRD |
| `np-slice` | Memecah PRD menjadi Subtasks dengan SRS |
| `np-execute` | Melaksanakan Parent Task atau Subtask |

## 4.2 Master Skill

`np-master` merupakan satu-satunya skill yang perlu dipanggil user.

Tanggung jawab:

- Memahami permintaan user.
- Mengidentifikasi project aktif.
- Mengidentifikasi task aktif jika diperlukan.
- Menentukan tahap workflow.
- Memilih main skill yang tepat.
- Memanggil supporting skills bila diperlukan.
- Menghindari pemanggilan skill yang tidak relevan.

Master tidak boleh menyalin seluruh instruksi skill lain.

## 4.3 Supporting Skills

Supporting skills merupakan modul internal.

| Skill | Fungsi |
|---|---|
| `np-init` | Inisialisasi dan penghubung Local Project Folder |
| `np-project-context` | Identifikasi dan validasi project aktif |
| `np-plane-read` | Membaca data Plane |
| `np-plane-write` | Membuat dan memperbarui data Plane |
| `np-handoff` | Mengelola HANDOFF |
| `np-log` | Mencatat dan membaca LOG |
| `np-status` | Mengelola status task |
| `np-verify` | Memverifikasi hasil implementasi |
| `np-standards` | Standar dokumen dan workflow |
| `np-planning` | Mengatur Subtasks, dependency, Cycle, dan Module |

## 4.4 Skill Dependency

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

Dependency tersebut merupakan gambaran hubungan logis, bukan persyaratan bahwa semua skill harus selalu dipanggil.

Agent harus menggunakan modul yang benar-benar diperlukan.

---

# 5. Functional Requirements

## FR-001 — Skill Discovery

Setiap skill harus dapat ditemukan oleh Agent Runtime yang mendukung Agent Skills.

Ketentuan:

- Setiap skill memiliki folder sendiri.
- Setiap folder memiliki `SKILL.md`.
- Setiap `SKILL.md` memiliki YAML frontmatter.
- Frontmatter minimal memiliki `name` dan `description`.
- Nama skill harus konsisten dengan nama folder.
- Description harus menjelaskan fungsi dan kondisi aktivasi skill.

## FR-002 — Master Routing

`np-master` harus:

1. Memahami intent user.
2. Menentukan workflow yang sesuai.
3. Memeriksa konteks project dan task bila diperlukan.
4. Memilih skill yang tepat.
5. Menghindari pemanggilan skill yang tidak diperlukan.
6. Meminta klarifikasi jika identitas task tidak jelas.
7. Menjaga agar user tidak perlu mengetahui struktur internal NPS.

## FR-003 — Modular Skills

Setiap skill harus:

- Dapat dibaca secara independen.
- Memiliki tanggung jawab yang jelas.
- Tidak menduplikasi instruksi panjang dari skill lain.
- Menggunakan reference files jika instruksi terlalu panjang.
- Dapat diuji secara terpisah.
- Dapat diperbarui tanpa harus mengubah seluruh skill set.

## FR-004 — Progressive Disclosure

Gunakan tiga tingkat informasi:

1. Metadata: nama dan deskripsi skill.
2. `SKILL.md`: instruksi utama.
3. `references/`: template, contoh, dan dokumentasi detail.

Target ukuran `SKILL.md` kurang dari 500 baris.

Tidak semua informasi harus dimuat setiap kali skill digunakan.

## FR-005 — Plane Integration

Seluruh operasi Plane harus menggunakan Plane MCP.

Skill tidak boleh menganggap operasi berhasil sebelum menerima konfirmasi dari Plane.

Setiap operasi penting harus memiliki mekanisme read-back verification.

## FR-006 — Local Project Initialization

Setiap project memiliki satu Local Project Folder.

Folder tersebut harus memiliki `.nalarplane/` setelah proses inisialisasi.

Struktur awal:

```text
project/
└── .nalarplane/
    ├── config.json
    ├── index/
    │   ├── tasks.json
    │   ├── cycles.json
    │   ├── modules.json
    │   └── pages.json
    └── pending/
```

Ketentuan:

- Git tidak wajib.
- Satu folder hanya boleh terhubung ke satu Plane Project.
- Config tidak boleh menyimpan API token atau secret.
- Index hanya menyimpan metadata dan ID.
- Plane tetap menjadi sumber data utama.
- Pending hanya untuk operasi yang belum berhasil dikirim.

## FR-007 — Structured Documents

NPS menggunakan lima document markers:

| Marker | Kegunaan |
|---|---|
| `#PRD` | Product Requirements Document |
| `#SRS` | Software Requirements Specification |
| `#INTENT` | Tujuan dan batas pekerjaan |
| `#HANDOFF` | Kondisi pekerjaan untuk dilanjutkan |
| `#LOG` | Riwayat aktivitas penting |

Semua dokumen tersebut disimpan sebagai Plane Comments.

Bukan file attachment.

Marker harus menggunakan format bold + underline.

## FR-008 — Rich Text

Plane Description dan Comments harus menggunakan rich-text HTML atau format yang didukung MCP.

Dilarang mengandalkan raw Markdown untuk rendering di Plane.

Sebelum implementasi, validasi struktur request dan respons dari Plane MCP yang benar-benar digunakan.

## FR-009 — Evidence-Based Execution

Agent harus:

- Memeriksa source code sebelum implementasi.
- Mengikuti INTENT dan SRS.
- Menjalankan test yang relevan.
- Mencatat hasil verifikasi.
- Tidak memperluas scope tanpa persetujuan.
- Tidak mengubah status menjadi Done tanpa bukti.

## FR-010 — Distribution

NPS harus tersedia melalui repository GitHub publik.

Perintah instalasi utama:

```bash
npx skills add https://github.com/<owner>/nalarplane-skills
```

Nama owner akan ditentukan saat repository dibuat.

User harus dapat memilih skill dan Agent Runtime yang akan dipasang melalui mekanisme Skills CLI.

## FR-011 — Update

Skill yang sudah diinstal harus dapat diperbarui dari repository.

Contoh:

```bash
npx skills update
```

Update juga harus mendukung satu skill tertentu.

```bash
npx skills update np-master
```

Update harus mempertahankan mekanisme instalasi dan identitas skill.

## FR-012 — Uninstall

User harus dapat menghapus:

- Satu skill tertentu.
- Seluruh NPS.
- Instalasi pada scope project.
- Instalasi pada scope global.

Contoh:

```bash
npx skills remove np-master
```

Untuk menghapus seluruh skill dari repository NPS, gunakan mekanisme remove berdasarkan source repository yang didukung CLI.

Uninstall tidak boleh menghapus data Plane atau Local Project Folder.

---

# 6. Development Roadmap

Roadmap dibagi menjadi enam tahap.

Setiap tahap memiliki tujuan, pekerjaan, hasil, dan Definition of Done.

## PHASE 1 — Framework & Skill Blueprint

<Status>Foundation</Status>

**Tujuan:** Membuat kerangka seluruh NPS sebelum mulai mengembangkan workflow skill.

### 1.1 Repository Foundation

Buat repository:

`nalarplane-skills`

Struktur awal:

```text
nalarplane-skills/
├── README.md
├── LICENSE
├── CHANGELOG.md
├── CONTRIBUTING.md
│
├── docs/
│   ├── architecture.md
│   ├── roadmap.md
│   ├── skill-catalog.md
│   └── development-guide.md
│
├── np-master/
│   └── SKILL.md
│
├── np-basic/
│   └── ...
│
└── tests/
    ├── fixtures/
    └── test-cases/
```

Struktur ini merupakan kerangka awal. Folder final dapat berkembang sesuai kebutuhan.

### 1.2 Skill Catalog

Buat dokumentasi seluruh skill.

Setiap skill harus memiliki:

- Nama.
- Tujuan.
- Deskripsi.
- Input.
- Output.
- Trigger.
- Dependency.
- Batasan.
- Tahap pengembangan.
- Test requirements.

### 1.3 Skill Architecture

Definisikan:

- Master dan supporting skill relationship.
- Skill dependency.
- Skill naming convention.
- File naming convention.
- Reference file convention.
- Versioning policy.
- Testing convention.
- Compatibility requirements.

### 1.4 Development Documentation

Buat dokumentasi untuk coding agent:

- Cara menambahkan skill.
- Cara mengubah skill.
- Cara menjalankan test.
- Cara memeriksa validitas SKILL.md.
- Cara menambahkan reference files.
- Cara memperbarui dokumentasi.

### Output Phase 1

```text
Repository Foundation
Skill Catalog
Architecture Documentation
Development Guide
Skill Dependency Blueprint
Test Structure
```

### Definition of Done

- [ ] Repository memiliki struktur dasar.
- [ ] Seluruh skill sudah terdaftar.
- [ ] Main dan supporting skills sudah dibedakan.
- [ ] Dependency sudah didokumentasikan.
- [ ] Naming convention sudah ditetapkan.
- [ ] Coding agent dapat memahami cara mengembangkan NPS.
- [ ] Belum ada kebutuhan untuk mengimplementasikan seluruh workflow.

---

## PHASE 2 — Master Skill & Basic Supporting Skills

<Status>First Working Release</Status>

**Tujuan:** Membuat versi awal NPS yang sudah dapat diinstal dan diuji.

Tahap ini tidak membuat seluruh workflow utama.

Fokusnya adalah membuktikan bahwa struktur skill, discovery, routing, dan integrasi dasar dapat berjalan.

### 2.1 Basic Supporting Skills

Buat skill dasar berikut:

| Skill | Fungsi awal |
|---|---|
| `np-standards` | Standar dan aturan umum NPS |
| `np-project-context` | Membaca dan mengenali konfigurasi project |
| `np-plane-read` | Membaca data Plane |
| `np-plane-write` | Menulis data Plane secara dasar |
| `np-init` | Membuat `.nalarplane/config.json` |

Implementasi harus dibatasi pada kemampuan yang diperlukan untuk pengujian awal.

Belum perlu mengimplementasikan seluruh fitur final masing-masing skill.

### 2.2 Basic np-master

Buat `np-master` versi awal.

Kemampuan minimum:

1. Mengenali permintaan yang berkaitan dengan NPS.
2. Mengenali permintaan yang membutuhkan akses Plane.
3. Memeriksa konfigurasi project.
4. Mengarahkan permintaan ke basic supporting skill.
5. Menangani kondisi project belum diinisialisasi.
6. Menolak membuat asumsi project atau task yang tidak diketahui.

Main workflow routing dapat menggunakan placeholder sampai Phase 4.

### 2.3 Basic Plane Integration

Sebelum implementasi operasional, lakukan pemeriksaan terhadap Plane MCP.

Verifikasi:

- Project list.
- Project detail.
- Work Item list.
- Work Item detail.
- Work Item create.
- Work Item update.
- Comments read.
- Comments create.
- Rich-text support.

Buat MCP Capability Matrix yang mencatat:

- Nama tool.
- Argument schema.
- Hasil pengujian.
- Keterbatasan.
- Status dukungan.

Jangan mengasumsikan tool tersedia hanya berdasarkan dokumentasi API.

### 2.4 Basic Testing

Buat test case:

**Test A — Skill Discovery**

Agent dapat menemukan seluruh skill dasar.

**Test B — Master Routing**

User meminta informasi project.

Agent memilih skill yang sesuai.

**Test C — Project Initialization**

Agent dapat membuat konfigurasi `.nalarplane/` setelah user memilih Project.

**Test D — Plane Read**

Agent dapat membaca data Project.

**Test E — Plane Write**

Agent dapat melakukan operasi dasar dan membaca kembali hasilnya.

**Test F — Ambiguous Context**

Agent tidak boleh memilih project secara acak.

### Output Phase 2

```text
np-master
np-standards
np-project-context
np-plane-read
np-plane-write
np-init
```

Semua skill tersebut harus sudah dapat diuji pada minimal satu target Agent Runtime.

### Definition of Done

- [ ] Master dapat ditemukan.
- [ ] Basic skills dapat ditemukan.
- [ ] Routing dasar bekerja.
- [ ] Project context dapat dibaca.
- [ ] Inisialisasi project bekerja.
- [ ] Plane MCP dapat digunakan.
- [ ] Read-back verification bekerja.
- [ ] Test case utama lulus.
- [ ] Tidak ada klaim fitur yang belum diimplementasikan.

---

## PHASE 3 — Installation, Update & Uninstall

<Status>Distribution</Status>

**Tujuan:** Membuat NPS dapat didistribusikan melalui GitHub menggunakan Skills CLI.

Tahap ini harus selesai sebelum pengembangan seluruh workflow utama.

Dengan demikian, setiap hasil pengembangan berikutnya dapat langsung dipasang dan diuji pada environment nyata.

### 3.1 GitHub Repository

Buat repository publik:

```text
https://github.com/<owner>/nalarplane-skills
```

Repository harus dapat ditemukan oleh Skills CLI.

Semua skill harus berada pada struktur folder yang dapat dideteksi CLI.

### 3.2 Installation

Perintah utama:

```bash
npx skills add https://github.com/<owner>/nalarplane-skills
```

Kebutuhan:

- Skills CLI dapat menemukan seluruh skill valid.
- User dapat memilih skill yang ingin dipasang.
- User dapat memilih Agent Runtime.
- Instalasi mendukung project scope.
- Instalasi mendukung global scope jika runtime mendukungnya.
- Tidak ada dependency terhadap repository lokal developer.
- Skill yang diinstal memiliki konten yang benar.

### 3.3 Selective Installation

User dapat menginstal skill tertentu.

Contoh:

```bash
npx skills add https://github.com/<owner>/nalarplane-skills \
  --skill np-master
```

User juga dapat menginstal beberapa skill sesuai dukungan CLI.

### 3.4 Update

Update seluruh skill:

```bash
npx skills update
```

Update skill tertentu:

```bash
npx skills update np-master
```

Kebutuhan:

- Update mengambil perubahan dari repository.
- Skill yang tidak berubah tidak perlu diunduh ulang jika didukung CLI.
- Versi baru tidak membuat duplikasi instalasi.
- Instalasi tetap terdeteksi setelah update.
- Penambahan skill baru dapat ditemukan sesuai mekanisme discovery CLI.
- Penghapusan skill di repository dapat ditangani dengan mekanisme pruning yang aman.

### 3.5 Uninstall

Hapus skill tertentu:

```bash
npx skills remove np-master
```

Hapus seluruh skill NPS menggunakan source repository:

```bash
npx skills remove <owner>/nalarplane-skills
```

Perintah akhir harus diverifikasi dengan versi Skills CLI yang digunakan.

### 3.6 Release Management

Tambahkan:

- Git tags.
- Release notes.
- Changelog.
- Versioning policy.
- Compatibility notes.

Gunakan GitHub sebagai sumber distribusi.

### Output Phase 3

NPS dapat:

1. Diinstal dari GitHub.
2. Diperbarui.
3. Dihapus.
4. Dipasang pada beberapa Agent Runtime yang didukung.
5. Dipasang secara selektif.

### Definition of Done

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

---

## PHASE 4 — Main Skills Development

<Status>Core Workflow</Status>

**Tujuan:** Mengimplementasikan empat workflow utama satu per satu.

Setiap skill harus selesai dan diuji secara independen sebelum melanjutkan skill berikutnya.

### 4.1 np-explore

**Tujuan:** Membantu user memahami dan memperjelas masalah atau kebutuhan.

Fungsi:

- Mengidentifikasi masalah.
- Memahami kondisi saat ini.
- Mengidentifikasi tujuan.
- Menggali kebutuhan.
- Mengidentifikasi business rules.
- Mengidentifikasi constraint.
- Mengidentifikasi edge cases.
- Memisahkan fakta dan asumsi.
- Menghasilkan hasil eksplorasi yang siap menjadi PRD.

Output:

```text
Problem Statement
Goals
Current Situation
Requirements
Business Rules
Constraints
Non-goals
Open Questions
Decisions
```

Aturan:

- Bertanya secara bertahap.
- Tidak langsung membuat Plane Task.
- Tidak langsung coding.
- Tidak membuat asumsi menjadi fakta.
- Menghentikan eksplorasi ketika kebutuhan sudah cukup jelas.

Test:

- Permintaan feature baru.
- Permintaan yang masih ambigu.
- Permintaan yang sebenarnya tidak membutuhkan eksplorasi.

### 4.2 np-to-task

**Tujuan:** Mengubah hasil eksplorasi yang sudah disetujui menjadi Parent Task dan PRD di Plane.

Workflow:

1. Membaca hasil eksplorasi.
2. Memastikan project aktif.
3. Meminta konfirmasi pembuatan task jika belum ada persetujuan.
4. Membuat Parent Task.
5. Membuat Description.
6. Membuat `#INTENT`.
7. Membuat `#PRD`.
8. Membaca kembali hasil.
9. Memverifikasi data.
10. Melaporkan hasil kepada user.

Parent Task Description berisi:

- Ringkasan pekerjaan.
- Tujuan.
- Masalah.
- Solusi tingkat tinggi.
- Roadmap singkat.

PRD berisi bagian yang relevan:

1. Overview.
2. Problem Statement.
3. Goals.
4. Non-goals.
5. Users and Use Cases.
6. Scope.
7. Functional Requirements.
8. Business Rules.
9. User Flows.
10. Acceptance Criteria.
11. Dependencies.
12. Risks and Constraints.
13. Open Questions.
14. References.

PRD disimpan sebagai Plane Comment dengan marker `#PRD`.

Test:

- Pembuatan Parent Task.
- Pembuatan PRD.
- Data tidak lengkap.
- Operasi gagal.
- Duplicate prevention.
- Read-back verification.

### 4.3 np-slice

**Tujuan:** Mengubah Parent Task PRD menjadi Subtasks yang dapat dikerjakan coding agent.

Workflow:

1. Membaca Parent Task.
2. Membaca Parent INTENT.
3. Membaca PRD.
4. Memeriksa kebutuhan teknis.
5. Mengidentifikasi requirement groups.
6. Mengidentifikasi dependency.
7. Membuat Subtasks.
8. Membuat Subtask Description.
9. Membuat Subtask INTENT.
10. Membuat SRS.
11. Memverifikasi seluruh hasil.

SRS harus:

- Atomic.
- Deterministic.
- Testable.
- Implementation-oriented.
- Memiliki acceptance criteria.
- Memiliki dependency yang jelas.
- Memiliki traceability terhadap PRD.

Gunakan requirement IDs jika diperlukan:

```text
FR-001
BR-001
VR-001
EC-001
API-001
DB-001
AC-001
TEST-001
```

Jangan membuat Subtask artifisial hanya untuk memperbanyak task.

Test:

- PRD sederhana.
- PRD kompleks.
- PRD yang memiliki dependency.
- PRD yang belum cukup jelas.
- Validasi traceability.

### 4.4 np-execute

**Tujuan:** Melaksanakan pekerjaan berdasarkan Parent Task atau satu Subtask.

Dua mode:

**Mode A — Parent Task**

- Membaca Parent Task.
- Membaca seluruh Subtasks.
- Memahami dependency.
- Menentukan urutan pekerjaan.
- Melaksanakan Subtasks secara aman.
- Memverifikasi hasil.
- Memperbarui Parent HANDOFF.

**Mode B — Specific Subtask**

- Membaca Parent Task.
- Membaca Subtask.
- Membaca INTENT.
- Membaca PRD/SRS.
- Membaca HANDOFF.
- Memeriksa source code.
- Mengimplementasikan perubahan.
- Menjalankan test.
- Mencatat LOG.
- Memperbarui HANDOFF.
- Memperbarui status berdasarkan evidence.

Aturan penting:

- Tidak memperluas scope secara diam-diam.
- Tidak menganggap status In Progress sebagai task ownership.
- Tidak menganggap Plane sebagai locking system.
- Tidak mengklaim test berhasil tanpa hasil test.
- Tidak menandai Done tanpa verification.
- Tidak menjalankan parallel execution secara otomatis.

Test:

- Eksekusi satu Subtask.
- Eksekusi Parent Task.
- Resume dari HANDOFF.
- Task yang memiliki blocker.
- Test yang gagal.
- Scope yang berubah.

### Output Phase 4

```text
np-explore
np-to-task
np-slice
np-execute
```

### Definition of Done

- [ ] Setiap main skill selesai.
- [ ] Setiap skill memiliki test case.
- [ ] Workflow dapat berjalan secara independen.
- [ ] Output sesuai standar NPS.
- [ ] Plane write sudah diverifikasi.
- [ ] Error handling sudah diuji.
- [ ] Dependency terhadap supporting skills jelas.
- [ ] Tidak ada workflow yang bergantung pada asumsi tidak terverifikasi.

---

## PHASE 5 — Supporting Skills Development

<Status>Supporting Modules</Status>

**Tujuan:** Mengimplementasikan seluruh supporting skills secara bertahap.

Setiap skill dibuat satu per satu.

Urutan pengembangan mengikuti dependency.

### 5.1 np-standards

Fungsi:

- Standar rich-text.
- Standar marker.
- Template INTENT.
- Template PRD.
- Template SRS.
- Template HANDOFF.
- Template Parent HANDOFF.
- Template LOG.
- Status policy.
- Verification policy.

References:

```text
references/
├── rich-text-conventions.md
├── intent-template.md
├── prd-template.md
├── srs-template.md
├── handoff-template.md
├── parent-handoff-template.md
└── log-template.md
```

### 5.2 np-project-context

Fungsi:

- Membaca `.nalarplane/config.json`.
- Memvalidasi Plane Project.
- Memastikan workspace dan Project sesuai.
- Mengidentifikasi task dari konteks percakapan.
- Meminta klarifikasi jika task tidak jelas.

### 5.3 np-plane-read

Fungsi:

- Membaca Project.
- Membaca Work Items.
- Membaca Subtasks.
- Membaca Comments.
- Mengidentifikasi marker dokumen.
- Membaca Page.
- Membaca Cycle.
- Membaca Module.
- Mengambil dokumen current.
- Menghindari pembacaan data yang tidak diperlukan.

### 5.4 np-plane-write

Fungsi:

- Membuat Work Item.
- Memperbarui Work Item.
- Membuat Subtask.
- Membuat Comment.
- Memperbarui Comment jika didukung.
- Membuat Page jika diperlukan.
- Memperbarui Cycle dan Module jika didukung.

Aturan:

- Read before write.
- Mencegah duplicate comment.
- Menggunakan rich-text yang valid.
- Melakukan read-back verification.
- Menangani kegagalan operasi.

### 5.5 np-init

Fungsi:

- Mendeteksi `.nalarplane/`.
- Memeriksa konfigurasi yang sudah ada.
- Menampilkan daftar Plane Project.
- Meminta user memilih Project.
- Membuat config.
- Membuat index metadata.
- Memvalidasi hubungan folder dan Project.

Tidak boleh memilih Project secara otomatis berdasarkan tebakan.

### 5.6 np-handoff

Fungsi:

- Membaca HANDOFF.
- Membuat HANDOFF.
- Memperbarui HANDOFF.
- Membuat Parent aggregate HANDOFF.
- Menyimpan kondisi pekerjaan.
- Menjelaskan langkah selanjutnya.

### 5.7 np-log

Fungsi:

- Mencatat keputusan penting.
- Mencatat error.
- Mencatat solusi.
- Mencatat hasil verification.
- Membaca LOG yang relevan.

Jangan mencatat setiap tool call.

### 5.8 np-status

Fungsi:

- Membaca status saat ini.
- Memvalidasi status yang tersedia.
- Mengubah status sesuai aturan.
- Memastikan status mencerminkan kondisi pekerjaan.

Status harus mengikuti konfigurasi Plane yang sebenarnya.

### 5.9 np-verify

Fungsi:

- Memeriksa acceptance criteria.
- Memeriksa hasil implementasi.
- Memeriksa hasil test.
- Mengumpulkan evidence.
- Mengidentifikasi requirement yang belum terpenuhi.
- Memberikan hasil verification.

### 5.10 np-planning

Fungsi:

- Mengatur urutan Subtasks.
- Mengidentifikasi dependency.
- Mengelompokkan pekerjaan.
- Menggunakan Cycle jika relevan.
- Menggunakan Module jika relevan.

Jangan mewajibkan Epic atau Milestone karena Plane FREE yang digunakan belum menyediakan fitur tersebut.

### Output Phase 5

Seluruh supporting skills tersedia dan terintegrasi dengan main skills.

### Definition of Done

- [ ] Semua supporting skills selesai.
- [ ] Setiap skill dapat diuji secara independen.
- [ ] Tidak ada duplikasi aturan yang tidak diperlukan.
- [ ] Plane MCP operations terverifikasi.
- [ ] Seluruh template konsisten.
- [ ] Error handling tersedia.
- [ ] Master dapat menggunakan supporting skills sesuai kebutuhan.

---

## PHASE 6 — Integration, Evaluation & Release

**Tujuan:** Menguji seluruh NPS sebagai satu kesatuan dan menyiapkan rilis v1.

### 6.1 Master Integration

Sempurnakan `np-master` setelah seluruh skill tersedia.

Kemampuan final:

- Intent detection.
- Project detection.
- Workflow detection.
- Main skill routing.
- Supporting skill routing.
- Context awareness.
- Ambiguity handling.
- Error handling.

### 6.2 End-to-End Testing

Test seluruh workflow:

**Scenario A — New Project Work**

```text
User Idea
   ↓
np-master
   ↓
np-explore
   ↓
np-to-task
   ↓
Parent Task + PRD
   ↓
np-slice
   ↓
Subtasks + SRS
   ↓
np-execute
   ↓
Implementation
   ↓
Verification
   ↓
HANDOFF
```

**Scenario B — Resume Work**

```text
User Requests Resume
   ↓
np-master
   ↓
np-project-context
   ↓
np-plane-read
   ↓
Read Task + SRS + HANDOFF
   ↓
Inspect Source Code
   ↓
Continue Execution
   ↓
Verify
   ↓
Update HANDOFF
```

**Scenario C — Direct Task Execution**

User langsung meminta agent mengerjakan Subtask yang sudah memiliki SRS.

Agent tidak perlu mengulang seluruh workflow Explore dan PRD.

### 6.3 Cross-Runtime Testing

Target:

| Runtime | Status |
|---|---|
| OpenCode | Required |
| OMP | Required |
| Hermes | Required |
| Other compatible runtimes | Optional |

Periksa:

- Skill discovery.
- Skill loading.
- Routing.
- Reference loading.
- Plane MCP access.
- Rich-text behavior.
- Handoff continuity.
- Token consumption.
- Error handling.

Jangan mengklaim kompatibilitas sebelum pengujian dilakukan.

### 6.4 Final Documentation

Dokumentasi minimal:

```text
README.md
CHANGELOG.md
CONTRIBUTING.md
docs/
├── architecture.md
├── roadmap.md
├── skill-catalog.md
├── installation.md
├── update-uninstall.md
└── troubleshooting.md
```

### 6.5 Release

Buat:

- Release v1.0.0.
- Changelog.
- GitHub Release.
- Installation guide.
- Known limitations.
- Compatibility matrix.

### Definition of Done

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

---

# 7. Repository Structure — Target

Struktur berikut merupakan target setelah seluruh tahap selesai.

```text
nalarplane-skills/
│
├── README.md
├── LICENSE
├── CHANGELOG.md
├── CONTRIBUTING.md
│
├── docs/
│   ├── architecture.md
│   ├── roadmap.md
│   ├── skill-catalog.md
│   ├── development-guide.md
│   ├── installation.md
│   ├── update-uninstall.md
│   └── troubleshooting.md
│
├── np-master/
│   └── SKILL.md
│
├── np-explore/
│   ├── SKILL.md
│   └── references/
│
├── np-to-task/
│   ├── SKILL.md
│   └── references/
│
├── np-slice/
│   ├── SKILL.md
│   └── references/
│
├── np-execute/
│   ├── SKILL.md
│   └── references/
│
├── np-init/
│   └── SKILL.md
│
├── np-project-context/
│   └── SKILL.md
│
├── np-plane-read/
│   └── SKILL.md
│
├── np-plane-write/
│   └── SKILL.md
│
├── np-handoff/
│   └── SKILL.md
│
├── np-log/
│   └── SKILL.md
│
├── np-status/
│   └── SKILL.md
│
├── np-verify/
│   └── SKILL.md
│
├── np-planning/
│   └── SKILL.md
│
├── np-standards/
│   ├── SKILL.md
│   └── references/
│       ├── rich-text-conventions.md
│       ├── intent-template.md
│       ├── prd-template.md
│       ├── srs-template.md
│       ├── handoff-template.md
│       ├── parent-handoff-template.md
│       └── log-template.md
│
└── tests/
    ├── fixtures/
    ├── schemas/
    ├── validation/
    └── scenarios/
```

Catatan:

- Tidak semua folder harus dibuat pada Phase 1.
- Struktur dapat disesuaikan jika ditemukan duplikasi.
- Setiap skill tetap memiliki `SKILL.md`.
- Reference files hanya dibuat jika memang diperlukan.
- Jangan membuat framework testing yang lebih kompleks dari kebutuhan.

---

# 8. Testing Strategy

## 8.1 Skill-Level Testing

Setiap skill harus memiliki minimal 2–3 realistic test prompts.

Test mencakup:

1. Normal case.
2. Ambiguous case.
3. Case yang tidak seharusnya memicu skill.

## 8.2 Functional Testing

Periksa:

- Input dipahami dengan benar.
- Output sesuai kontrak.
- Tool yang dipilih benar.
- Tidak ada operasi yang tidak diperlukan.
- Error ditangani.
- Data Plane dibaca kembali setelah write.

## 8.3 Integration Testing

Periksa hubungan antar-skill.

Contoh:

```text
np-to-task
    |
    +-- np-project-context
    +-- np-plane-read
    +-- np-plane-write
    +-- np-standards
```

## 8.4 Regression Testing

Setiap perubahan skill harus diuji terhadap test case sebelumnya.

Perubahan pada `np-master` tidak boleh merusak routing skill yang sudah tersedia.

## 8.5 Token Efficiency

Periksa:

- Apakah skill membaca file yang diperlukan saja?
- Apakah reference file dimuat saat diperlukan?
- Apakah terdapat instruksi duplikat?
- Apakah agent membaca seluruh LOG tanpa kebutuhan?
- Apakah master terlalu besar?

Token efficiency merupakan bagian dari kualitas produk.

---

# 9. Non-Functional Requirements

| ID | Requirement |
|---|---|
| NFR-001 | Portable pada Agent Runtime yang kompatibel |
| NFR-002 | Mengikuti Agent Skills specification |
| NFR-003 | Skill modular dan independen |
| NFR-004 | Instruksi mudah dipahami AI Agent |
| NFR-005 | Mengutamakan efisiensi token |
| NFR-006 | Tidak menyimpan secret |
| NFR-007 | Menggunakan Plane sebagai Source of Truth |
| NFR-008 | Mendukung update melalui GitHub |
| NFR-009 | Mendukung instalasi selektif |
| NFR-010 | Memiliki dokumentasi yang cukup |
| NFR-011 | Menghindari duplikasi instruksi |
| NFR-012 | Tidak mengklaim kompatibilitas tanpa pengujian |

---

# 10. Security Requirements

1. API token Plane tidak boleh disimpan dalam repository.
2. Credential dikelola melalui konfigurasi global MCP atau environment.
3. Skill tidak boleh membaca atau mengirim secret ke lokasi yang tidak diperlukan.
4. Operasi tulis harus mengikuti permission Plane.
5. Agent harus meminta persetujuan untuk operasi yang memiliki dampak besar atau tidak dapat dibatalkan.
6. Pending operation tidak boleh dianggap sebagai data yang sudah tersimpan.
7. Tidak boleh ada API credential di file contoh atau test fixture.
8. Skill harus menggunakan akses MCP yang tersedia, bukan membuat jalur akses rahasia tersendiri.

---

# 11. Risks & Mitigation

| Risiko | Mitigasi |
|---|---|
| MCP berbeda antar-runtime | Periksa schema aktual masing-masing runtime |
| Rich-text tidak sesuai | Uji write dan read-back langsung |
| Master terlalu kompleks | Gunakan routing dan referensi terpisah |
| Instruksi skill duplikat | Gunakan np-standards |
| Token terlalu besar | Progressive disclosure |
| Update tidak memperbarui semua skill | Uji lockfile dan source tracking |
| Skill tidak terdeteksi | Validasi folder dan frontmatter |
| Duplicate comments | Read-before-write dan idempotency jika tersedia |
| Task salah dipilih | Validasi dari conversation context |
| Agent mengklaim selesai tanpa bukti | Wajib verification |
| Perubahan scope tidak terkontrol | Ikuti INTENT dan SRS |
| Parallel editing konflik | Tidak menganggap status Plane sebagai lock |

---

# 12. Open Questions

Hal berikut belum menjadi keputusan final.

Tidak boleh diubah menjadi asumsi implementasi.

## Distribution

1. Apakah repository akan menggunakan nama `nalarplane-skills`?
2. Apakah semua skill akan dipasang secara default atau user memilih skill?
3. Apakah akan disediakan paket minimal dan full?
4. Apakah instalasi global menjadi rekomendasi utama?

## Compatibility

1. Apakah target v1 wajib mendukung seluruh Agent Runtime secara bersamaan?
2. Apakah diperlukan instruksi khusus untuk OpenCode, OMP, dan Hermes?
3. Apakah terdapat perbedaan mekanisme pemanggilan skill pada masing-masing runtime?

## Plane Integration

1. MCP Plane versi berapa yang akan menjadi target awal?
2. Bagaimana mekanisme autentikasi yang tersedia?
3. Apakah seluruh operasi Comment mendukung update?
4. Bagaimana strategi versioning Comment?
5. Bagaimana menangani dua dokumen aktif dengan marker yang sama?

## Workflow

1. Apakah status workflow akan fixed atau mengikuti konfigurasi Plane?
2. Kapan Cycle dan Module digunakan?
3. Apakah Parent Task execution mengizinkan beberapa Subtask dikerjakan berurutan dalam satu sesi?
4. Bagaimana aturan approval untuk perubahan INTENT?

Semua keputusan harus diperjelas sebelum implementasi fitur yang bergantung padanya.

---

# 13. Project Definition of Done

NPS v1 dianggap selesai apabila:

- `np-master` menjadi satu-satunya entry point.
- Empat main skills tersedia.
- Seluruh supporting skills tersedia.
- Plane MCP dapat digunakan.
- Project initialization bekerja.
- Parent Task dan Subtask workflow bekerja.
- PRD dan SRS tersimpan sebagai Plane Comments.
- Semua marker dapat dikenali.
- Rich-text rendering sudah diverifikasi.
- HANDOFF dapat melanjutkan pekerjaan.
- LOG menyimpan aktivitas penting.
- Status mengikuti bukti pekerjaan.
- Install dari GitHub bekerja.
- Update bekerja.
- Uninstall bekerja.
- OpenCode, OMP, dan Hermes telah diuji.
- Dokumentasi tersedia.
- Release v1.0.0 siap digunakan.

---

# 14. Implementation Instructions for Coding Agent

Dokumen ini menjadi acuan utama pengembangan NPS.

Coding Agent harus mengikuti aturan berikut.

## 14.1 Development Workflow

Ikuti urutan:

```text
Understand
    ↓
Review PRD
    ↓
Task Breakdown
    ↓
Review
    ↓
Implementation
    ↓
Testing
    ↓
Debugging
    ↓
Documentation
```

## 14.2 Phase-Based Development

- Kerjakan satu Phase pada satu waktu.
- Jangan langsung membuat semua skill.
- Setiap Phase harus memiliki hasil yang dapat diperiksa.
- Jalankan test sebelum menyatakan Phase selesai.
- Jangan memulai Phase berikutnya sebelum Definition of Done Phase sebelumnya terpenuhi atau user menyetujui pengecualian.

## 14.3 Skill-Based Development

Pada Phase 4 dan 5:

- Kembangkan satu skill pada satu waktu.
- Periksa dependency.
- Periksa instruksi yang sudah tersedia.
- Gunakan reference files jika diperlukan.
- Buat realistic test prompts.
- Jalankan testing.
- Perbaiki hasil sebelum melanjutkan skill berikutnya.

## 14.4 Change Management

Jika ditemukan kebutuhan yang tidak ada di PRD:

1. Identifikasi masalah.
2. Jelaskan alasan perubahan.
3. Evaluasi dampak.
4. Usulkan perubahan.
5. Minta persetujuan jika mengubah scope atau arsitektur penting.

Jangan memperluas produk secara otomatis.

## 14.5 Evidence

Setiap laporan pekerjaan harus menyertakan:

- File yang dibuat atau diubah.
- Fitur yang selesai.
- Test yang dijalankan.
- Hasil test.
- Masalah yang belum selesai.
- Risiko yang masih ada.

Jangan menyatakan berhasil tanpa bukti.

---

# 15. Recommended Development Order

Urutan kerja yang harus digunakan coding agent:

| Urutan | Pekerjaan | Phase |
|---:|---|---|
| 1 | Repository foundation | 1 |
| 2 | Skill catalog dan architecture | 1 |
| 3 | Basic np-standards | 2 |
| 4 | Basic np-project-context | 2 |
| 5 | Basic np-plane-read | 2 |
| 6 | Basic np-plane-write | 2 |
| 7 | Basic np-init | 2 |
| 8 | Basic np-master | 2 |
| 9 | Basic skill testing | 2 |
| 10 | GitHub installation | 3 |
| 11 | Update mechanism | 3 |
| 12 | Uninstall mechanism | 3 |
| 13 | np-explore | 4 |
| 14 | np-to-task | 4 |
| 15 | np-slice | 4 |
| 16 | np-execute | 4 |
| 17 | Complete np-standards | 5 |
| 18 | Complete np-project-context | 5 |
| 19 | Complete np-plane-read | 5 |
| 20 | Complete np-plane-write | 5 |
| 21 | Complete np-init | 5 |
| 22 | np-handoff | 5 |
| 23 | np-log | 5 |
| 24 | np-status | 5 |
| 25 | np-verify | 5 |
| 26 | np-planning | 5 |
| 27 | Final master integration | 6 |
| 28 | End-to-end testing | 6 |
| 29 | Cross-runtime testing | 6 |
| 30 | Documentation and release | 6 |

Urutan nomor 17–26 mengikuti dependency. Jika sebuah supporting skill sudah memiliki implementasi dasar pada Phase 2, Phase 5 berarti menyempurnakan implementasi tersebut, bukan membuat skill kedua.

---

# 16. Final Product Principle

NalarPlane Skills harus mengikuti prinsip berikut:

**Simple → Modular → Testable → Portable → Maintainable**

Fokus utama bukan jumlah skill yang dibuat.

Fokus utama adalah membuat AI Agent bekerja secara konsisten, memahami konteks project, menggunakan Plane dengan benar, dan menghasilkan pekerjaan yang dapat diverifikasi.

User tetap menjadi pengambil keputusan akhir.

Plane tetap menjadi Source of Truth.

NPS menjadi workflow dan instruction layer.

Agent Runtime tetap menjadi tempat AI Agent bekerja.

---

**End of PRD — NalarPlane Skills v1.0 Draft**
