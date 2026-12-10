# Skill Catalog — NalarPlane Skills

Katalog 15 skill NPS (v1.0.0). Sumber: PRD §4 (Skill Architecture). Phase 6: seluruh skill terimplementasi dan teruji E2E.

## Ringkasan

| Skill | Tipe | Fungsi | Phase |
|---|---|---|---|
| `np-master` | master | Satu-satunya entry point; deteksi intent dan routing ke workflow skill | 2-basic |
| `np-explore` | main | Eksplorasi masalah dan klarifikasi kebutuhan | 4 |
| `np-to-task` | main | Membuat Parent Task dan PRD di Plane | 4 |
| `np-slice` | main | Memecah PRD menjadi Subtasks dengan SRS | 4 |
| `np-execute` | main | Melaksanakan Parent Task atau Subtask | 4 |
| `np-standards` | supporting | Standar dokumen dan workflow (disempurnakan di Phase 5) | 2-basic |
| `np-project-context` | supporting | Identifikasi dan validasi project aktif (disempurnakan di Phase 5) | 2-basic |
| `np-plane-read` | supporting | Membaca data Plane (disempurnakan di Phase 5) | 2-basic |
| `np-plane-write` | supporting | Membuat dan memperbarui data Plane (disempurnakan di Phase 5) | 2-basic |
| `np-init` | supporting | Inisialisasi dan penghubung Local Project Folder (disempurnakan di Phase 5) | 2-basic |
| `np-handoff` | supporting | Mengelola HANDOFF | 5 |
| `np-log` | supporting | Mencatat dan membaca LOG | 5 |
| `np-status` | supporting | Mengelola status task | 5 |
| `np-verify` | supporting | Memverifikasi hasil implementasi | 5 |
| `np-planning` | supporting | Mengatur Subtasks, dependency, Cycle, dan Module | 5 |

Master me-routing ke 4 main skills; main skills memanggil supporting skills hanya yang diperlukan (hubungan logis, bukan kewajiban memanggil semua). Lihat pohon dependency di `docs/architecture.md`.

## Detail Skill

### np-master

- **Nama:** `np-master`
- **Tujuan:** Satu-satunya entry point bagi user; memahami intent dan memilih workflow skill yang tepat.
- **Deskripsi:** Menerima permintaan user, mengidentifikasi project/task aktif bila perlu, menentukan tahap workflow, memilih main skill yang tepat, dan memanggil supporting skills bila diperlukan — tanpa menyalin instruksi skill lain.
- **Input:** Permintaan user + konteks percakapan (project/task aktif bila relevan).
- **Output:** Routing ke main/supporting skill yang tepat, atau permintaan klarifikasi bila identitas task tidak jelas.
- **Trigger:** Setiap permintaan user yang berkaitan dengan NPS atau membutuhkan akses Plane.
- **Dependency:** `np-explore`, `np-to-task`, `np-slice`, `np-execute` (routing target; detail di Phase 2/6).
- **Batasan:** Dilarang menyalin seluruh instruksi skill lain; dilarang menebak project/task yang tidak diketahui; routing workflow utama berupa placeholder sampai Phase 4.
- **Tahap pengembangan:** Phase 2-basic (routing dasar), finalisasi Phase 6.
- **Test requirements:** Skill discovery; routing dasar (minta info project → skill tepat); tolak asumsi project/task ambigu; regresi routing saat master berubah.

### np-explore

- **Nama:** `np-explore`
- **Tujuan:** Membantu user memahami dan memperjelas masalah atau kebutuhan sebelum dibuatkan task.
- **Deskripsi:** Menggali masalah, kondisi saat ini, tujuan, kebutuhan, business rules, constraint, dan edge cases secara bertahap; memisahkan fakta dari asumsi; menghasilkan hasil eksplorasi yang siap menjadi PRD.
- **Input:** Permintaan/ide awal user yang belum jelas.
- **Output:** Problem Statement, Goals, Current Situation, Requirements, Business Rules, Constraints, Non-goals, Open Questions, Decisions.
- **Trigger:** Permintaan fitur baru atau kebutuhan yang masih ambigu; tidak dipicu bila permintaan sudah cukup jelas untuk langsung dikerjakan.
- **Dependency:** `np-project-context`, `np-plane-read`.
- **Batasan:** Tidak langsung membuat Plane Task; tidak langsung coding; tidak mengubah asumsi menjadi fakta; hentikan eksplorasi ketika kebutuhan sudah cukup jelas.
- **Tahap pengembangan:** Phase 4.
- **Test requirements:** Permintaan feature baru; permintaan ambigu; permintaan yang sebenarnya tidak membutuhkan eksplorasi (negatif).

### np-to-task

- **Nama:** `np-to-task`
- **Tujuan:** Mengubah hasil eksplorasi yang sudah disetujui menjadi Parent Task dan PRD di Plane.
- **Deskripsi:** Membaca hasil eksplorasi, memastikan project aktif, meminta konfirmasi pembuatan task, membuat Parent Task + Description + `#INTENT` + `#PRD` sebagai Plane Comment, lalu read-back verification dan pelaporan.
- **Input:** Hasil eksplorasi yang disetujui + project aktif.
- **Output:** Parent Task di Plane berisi Description (ringkasan, tujuan, masalah, solusi tingkat tinggi, roadmap singkat) dan Comment `#PRD` (Overview, Problem, Goals, Non-goals, Users/Use Cases, Scope, FR, Business Rules, User Flows, Acceptance Criteria, Dependencies, Risks, Open Questions, References — hanya bagian yang relevan).
- **Trigger:** User menyetujui hasil eksplorasi dan meminta pembuatan task.
- **Dependency:** `np-standards`, `np-project-context`, `np-plane-read`, `np-plane-write`.
- **Batasan:** Wajib konfirmasi sebelum membuat task bila persetujuan belum ada; cegah duplicate comment (cek marker sebelum create); wajib read-back verification; PRD disimpan sebagai Plane Comment, bukan attachment.
- **Tahap pengembangan:** Phase 4.
- **Test requirements:** Pembuatan Parent Task + PRD; data tidak lengkap; operasi gagal; duplicate prevention; read-back verification.

### np-slice

- **Nama:** `np-slice`
- **Tujuan:** Mengubah Parent Task + PRD menjadi Subtasks yang dapat dikerjakan coding agent, masing-masing dengan SRS.
- **Deskripsi:** Membaca Parent Task, INTENT, dan PRD; memeriksa kebutuhan teknis; mengidentifikasi requirement groups dan dependency; membuat Subtasks dengan Description, INTENT, dan SRS; memverifikasi seluruh hasil dengan traceability ke PRD.
- **Input:** Parent Task + `#INTENT` + `#PRD`.
- **Output:** Subtasks di Plane, masing-masing dengan Description, INTENT, dan SRS (atomic, deterministic, testable, implementation-oriented, dengan acceptance criteria, dependency jelas, dan traceability ke PRD; requirement IDs `FR/BR/VR/EC/API/DB/AC/TEST-NNN` bila perlu).
- **Trigger:** Parent Task dengan PRD yang sudah disetujui dan siap dipecah.
- **Dependency:** `np-standards`, `np-plane-read`, `np-plane-write`, `np-planning`.
- **Batasan:** Jangan membuat Subtask artifisial hanya untuk memperbanyak task; SRS wajib testable dan tertelusur ke PRD.
- **Tahap pengembangan:** Phase 4.
- **Test requirements:** PRD sederhana; PRD kompleks; PRD ber-dependency; PRD belum cukup jelas; validasi traceability PRD→SRS.

### np-execute

- **Nama:** `np-execute`
- **Tujuan:** Melaksanakan pekerjaan berdasarkan Parent Task atau satu Subtask, dengan evidence.
- **Deskripsi:** Mode A (Parent Task): membaca Parent + seluruh Subtasks, memahami dependency, menentukan urutan, melaksanakan Subtasks secara aman, verifikasi, update Parent HANDOFF. Mode B (Subtask spesifik): membaca Parent + Subtask + INTENT + PRD/SRS + HANDOFF, memeriksa source code, implementasi, menjalankan test, mencatat LOG, update HANDOFF dan status berdasarkan evidence.
- **Input:** Parent Task atau Subtask + INTENT + PRD/SRS + HANDOFF (+ source code untuk Mode B).
- **Output:** Perubahan kode terimplementasi + hasil test + LOG + HANDOFF terbarui + status task sesuai evidence.
- **Trigger:** User meminta eksekusi Parent Task atau Subtask tertentu yang sudah memiliki SRS.
- **Dependency:** `np-project-context`, `np-plane-read`, `np-plane-write`, `np-handoff`, `np-log`, `np-status`, `np-verify`, `np-standards`.
- **Batasan:** Bukan locking system — status `In Progress` bukan ownership/lock; dilarang menjalankan parallel execution otomatis; dilarang memperluas scope diam-diam; dilarang klaim test berhasil tanpa hasil test; dilarang menandai Done tanpa verification.
- **Tahap pengembangan:** Phase 4.
- **Test requirements:** Eksekusi satu Subtask; eksekusi Parent Task; resume dari HANDOFF; task ber-blocker; test gagal; scope berubah.

### np-standards

- **Nama:** `np-standards`
- **Tujuan:** Menjadi pemilik tunggal standar dokumen dan workflow NPS agar skill lain merujuk, bukan menduplikasi.
- **Deskripsi:** Menyediakan standar rich-text, standar marker, template INTENT/PRD/SRS/HANDOFF/Parent-HANDOFF/LOG, status policy, dan verification policy (detail template mendarat di Phase 5 sebagai `references/`).
- **Input:** Kebutuhan standarisasi dari skill lain.
- **Output:** Aturan dan template canonical yang dipakai seluruh skill.
- **Trigger:** Internal — dirujuk skill lain saat membuat/membaca dokumen terstruktur.
- **Dependency:** Tidak ada dependency internal.
- **Batasan:** Aturan bersama milik skill ini; skill lain wajib merujuk, bukan menyalin.
- **Tahap pengembangan:** Phase 2-basic (aturan awal), disempurnakan Phase 5.
- **Test requirements:** Konsistensi template; tidak ada duplikasi aturan di skill lain; status & verification policy terdokumentasi.

### np-project-context

- **Nama:** `np-project-context`
- **Tujuan:** Mengidentifikasi dan memvalidasi project aktif penghubung folder lokal ↔ Plane Project.
- **Deskripsi:** Membaca `.nalarplane/config.json`, memvalidasi Plane Project (workspace sesuai), mengidentifikasi task dari konteks percakapan, dan meminta klarifikasi jika task tidak jelas.
- **Input:** Konteks percakapan + `.nalarplane/config.json`.
- **Output:** Project aktif tervalidasi (+ task aktif bila dapat diidentifikasi) atau permintaan klarifikasi.
- **Trigger:** Setiap workflow yang membutuhkan kepastian project/task aktif.
- **Dependency:** Tidak ada dependency internal.
- **Batasan:** Dilarang menebak project/task; bila ambigu, wajib minta klarifikasi.
- **Tahap pengembangan:** Phase 2-basic, disempurnakan Phase 5.
- **Test requirements:** Config valid terbaca; workspace tidak sesuai ditolak; task ambigu → klarifikasi, bukan tebakan.

### np-plane-read

- **Nama:** `np-plane-read`
- **Tujuan:** Membaca data Plane secara hemat dan tepat sasaran.
- **Deskripsi:** Membaca Project, Work Items, Subtasks, Comments (termasuk identifikasi marker dokumen), Page, Cycle, dan Module; mengambil dokumen current; menghindari pembacaan data yang tidak diperlukan.
- **Input:** Kebutuhan baca dari workflow + ID project/task yang sudah tervalidasi.
- **Output:** Data Plane yang diminta (+ identifikasi marker `#PRD/#SRS/#INTENT/#HANDOFF/#LOG` bila membaca comments).
- **Trigger:** Setiap workflow yang membutuhkan data Plane terkini.
- **Dependency:** Tidak ada dependency internal.
- **Batasan:** Hanya baca yang diperlukan (efisiensi token); tidak berasumsi dari dokumentasi API — schema tool aktual harus diverifikasi per runtime.
- **Tahap pengembangan:** Phase 2-basic, disempurnakan Phase 5.
- **Test requirements:** Baca project, work item, comments + identifikasi marker; dokumen current terambil; tidak ada over-fetch yang tidak perlu.

### np-plane-write

- **Nama:** `np-plane-write`
- **Tujuan:** Membuat dan memperbarui data Plane secara aman dengan verifikasi.
- **Deskripsi:** Membuat Work Item/Subtask/Comment (/Page bila perlu), memperbarui Work Item/Comment bila didukung, memperbarui Cycle dan Module bila didukung — selalu read-before-write dengan read-back verification.
- **Input:** Data yang akan ditulis + hasil baca terkini (read-before-write).
- **Output:** Data Plane tertulis + hasil read-back verification.
- **Trigger:** Setiap workflow yang perlu membuat/memperbarui data Plane.
- **Dependency:** Tidak ada dependency internal.
- **Batasan:** Read before write; cegah duplicate comment (cek marker); rich-text valid; tangani kegagalan operasi secara eksplisit; `pending/` bukan data tersimpan; ikuti permission Plane.
- **Tahap pengembangan:** Phase 2-basic, disempurnakan Phase 5.
- **Test requirements:** Create + read-back; update bila didukung; duplicate prevention; operasi gagal ditangani eksplisit.

### np-init

- **Nama:** `np-init`
- **Tujuan:** Inisialisasi dan penghubung Local Project Folder ke satu Plane Project.
- **Deskripsi:** Mendeteksi `.nalarplane/` yang sudah ada, memeriksa konfigurasi, menampilkan daftar Plane Project, meminta user memilih Project, lalu membuat config dan index metadata serta memvalidasi hubungan folder ↔ Project.
- **Input:** Folder lokal + pilihan Plane Project dari user.
- **Output:** `.nalarplane/config.json` + `index/{tasks,cycles,modules,pages}.json` + direktori `pending/`, tervalidasi.
- **Trigger:** Folder lokal yang belum terhubung ke Plane Project.
- **Dependency:** Tidak ada dependency internal.
- **Batasan:** Dilarang memilih Project otomatis berdasarkan tebakan; satu folder hanya untuk satu Plane Project; config tanpa token/secret; index hanya metadata + ID.
- **Tahap pengembangan:** Phase 2-basic, disempurnakan Phase 5.
- **Test requirements:** Inisialisasi setelah user memilih Project; config existing terdeteksi; tidak ada auto-tebak Project.

### np-handoff

- **Nama:** `np-handoff`
- **Tujuan:** Mengelola HANDOFF agar pekerjaan dapat dilanjutkan sesi berikutnya.
- **Deskripsi:** Membaca, membuat, dan memperbarui HANDOFF (termasuk Parent aggregate HANDOFF); menyimpan kondisi pekerjaan dan menjelaskan langkah selanjutnya.
- **Input:** Kondisi pekerjaan saat ini (+ HANDOFF sebelumnya bila ada).
- **Output:** HANDOFF (`#HANDOFF`) terkini di Plane Comment.
- **Trigger:** Akhir sesi eksekusi atau titik lanjut yang perlu direkam.
- **Dependency:** Tidak ada dependency internal (dipakai oleh `np-execute`).
- **Batasan:** HANDOFF adalah kondisi lanjutan, bukan LOG aktivitas; disimpan sebagai Plane Comment dengan marker bold+underline.
- **Tahap pengembangan:** Phase 5.
- **Test requirements:** Buat, baca, update HANDOFF; Parent aggregate HANDOFF; resume dari HANDOFF melanjutkan pekerjaan.

### np-log

- **Nama:** `np-log`
- **Tujuan:** Mencatat dan membaca LOG riwayat penting.
- **Deskripsi:** Mencatat keputusan penting, error, solusi, dan hasil verification; membaca LOG yang relevan saat dibutuhkan.
- **Input:** Kejadian penting yang perlu dicatat.
- **Output:** Entri `#LOG` di Plane Comment.
- **Trigger:** Keputusan penting, error/solusi, atau hasil verification selama eksekusi.
- **Dependency:** Tidak ada dependency internal (dipakai oleh `np-execute`).
- **Batasan:** Hanya kejadian penting — jangan mencatat setiap tool call.
- **Tahap pengembangan:** Phase 5.
- **Test requirements:** LOG keputusan/error/solusi/verification tercatat; LOG relevan terbaca; tidak ada spam tool-call.

### np-status

- **Nama:** `np-status`
- **Tujuan:** Mengelola status task agar mencerminkan kondisi pekerjaan yang sebenarnya.
- **Deskripsi:** Membaca status saat ini, memvalidasi status yang tersedia pada konfigurasi Plane, dan mengubah status sesuai aturan berbasis evidence.
- **Input:** Task + evidence pekerjaan + status tersedia di Plane.
- **Output:** Status task terbarui yang mencerminkan kondisi nyata.
- **Trigger:** Perubahan kondisi pekerjaan yang perlu tercermin pada status.
- **Dependency:** Tidak ada dependency internal (dipakai oleh `np-execute`).
- **Batasan:** Status mengikuti konfigurasi Plane yang sebenarnya (tidak fixed/asumsi); status bukan ownership/lock.
- **Tahap pengembangan:** Phase 5.
- **Test requirements:** Status valid berubah sesuai evidence; status invalid ditolak; status mencerminkan kondisi nyata.

### np-verify

- **Nama:** `np-verify`
- **Tujuan:** Memverifikasi hasil implementasi sebelum task ditandai selesai.
- **Deskripsi:** Memeriksa acceptance criteria, hasil implementasi, dan hasil test; mengumpulkan evidence; mengidentifikasi requirement yang belum terpenuhi; memberikan hasil verification.
- **Input:** Acceptance criteria (PRD/SRS) + hasil implementasi + hasil test.
- **Output:** Hasil verification (lolos/gagal + requirement yang belum terpenuhi + evidence).
- **Trigger:** Sebelum status task diubah menjadi Done.
- **Dependency:** Tidak ada dependency internal (dipakai oleh `np-execute`).
- **Batasan:** Tanpa evidence = tanpa Done; tidak mengklaim test berhasil tanpa hasil test.
- **Tahap pengembangan:** Phase 5.
- **Test requirements:** Acceptance criteria terpenuhi → lolos; tidak terpenuhi → teridentifikasi; evidence terkumpul.

### np-planning

- **Nama:** `np-planning`
- **Tujuan:** Mengatur Subtasks, dependency, Cycle, dan Module.
- **Deskripsi:** Mengatur urutan Subtasks, mengidentifikasi dependency antar-Subtask, mengelompokkan pekerjaan, dan menggunakan Cycle/Module bila relevan.
- **Input:** Daftar Subtasks + kebutuhan pengelompokan/penjadwalan.
- **Output:** Urutan dan dependency Subtasks (+ penetapan Cycle/Module bila dipakai).
- **Trigger:** Saat slicing menghasilkan Subtasks ber-dependency atau perlu pengelompokan.
- **Dependency:** Tidak ada dependency internal (dipakai oleh `np-slice`).
- **Batasan:** Jangan mewajibkan Epic atau Milestone — Plane FREE yang digunakan belum menyediakan fitur tersebut.
- **Tahap pengembangan:** Phase 5.
- **Test requirements:** Urutan + dependency benar; pengelompokan tepat; tanpa ketergantungan pada Epic/Milestone.
