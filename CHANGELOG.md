# Changelog

Semua perubahan penting pada project ini dicatat di file ini.

Format mengikuti [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

## [1.1.1] - 2026-12-11

### Added

- Status policy bersama (`np-standards` + § output CTA): auto-`In Progress` setelah coding selesai, ask-before-`Done` (kecuali instruksi auto-`Done` eksplisit per task/run), Done-LOG (`#LOG` done-summary + mirror link-only di Parent), konvensi CTA `👉 Kenapa | Apa | Bagaimana | Aksi`.
- Default scope `activeStates()` untuk `workitem list` batch (filter server-side via grup `unstarted`+`started`; envelope `tasks.json` bawa `scope`); dup-check `np-to-task` dan refresh coverage `np-slice` tetap full/unfiltered.
- `np-slice` creation order = identifier order: grup sesuai urutan FR di PRD, topological sort stabil, create Subtask sekuensial satu-per-satu (larang create paralel — identifier Plane ikut waktu creation), verifikasi akhir assert urutan identifier = urutan creation.

## [1.1.0] - 2026-12-11

### Added

- Optimasi performa baca/tulis Plane P0: index-first reads (`.nalarplane/index/*.json`, 0 MCP saat cache hit), dup-check via `workitem count` + `pql: title ~` (891 ms / 77 B vs `list` FULL 1958 ms / 70 KB), SATU `comment list` partisi semua marker, cheap read-back (respons `create` + 1 `retrieve`), read independen concurrent (3,3× vs serial).
- P1: `np-slice` batch-read (1 `count` + 1 `list` reuse seluruh batch), `np-execute` Mode A agregat (LOG-mini per Subtask + 1 HANDOFF agregat + 1 status sweep), TTL index di `np-standards` (tasks 1 jam, cycles/modules 24 jam, state per-sesi).
- P2 instrumentasi: kind `#LOG` `perf` + § Perf Budgets (to-task ≤6, slice ≤4/Subtask, execute-B ≤8, execute-A ≤5+3N call) + § Per-Runtime di capability matrix; setiap workflow run mencatat SATU `perf` entry (roundtrip terverifikasi live).
- Capability matrix: § Performance Baseline (angka ukur langsung 2026-12-11), § Forbidden/Broken (`fields` → null; PQL tanpa field `parent`), baris `workitem count`, § Per-Runtime (OMP terverifikasi; OpenCode/Hermes belum).

### Fixed

- `np-slice`: deskripsi + komentar Subtask wajib compact HTML (perbaikan sebelum rilis ini, commit `db2fa7c`).

## [1.0.0] - 2026-12-10

### Added

- Phase 4: 4 main skills (`np-explore`, `np-to-task`, `np-slice`, `np-execute`) dengan routing master dan evidence-based execution.
- Phase 5: 7 template kanonis di `skills/np-standards/references/`; 4 basic skill disempurnakan; 5 skill baru (`np-handoff`, `np-log`, `np-status`, `np-verify`, `np-planning`); dedup inline Phase-4.
- Phase 6: final `np-master` integration (main + supporting routing, context awareness, error handling); E2E A/B/C terverifikasi di project MDHB2 (Parent+PRD → 2 Subtask+SRS → eksekusi → LOG/HANDOFF → In Progress); `docs/troubleshooting.md`.
- Matrix: Page (`list/retrieve/create/archive/delete`), Cycle/Module (`manage_workitems`+`list_workitems`) Didukung; batasan `workitem update → Done` (HTTP 400 konsisten, project ini) + cascade delete Parent→Subtasks tercatat.
- `np-master` Scenario A routing fix: Intent Detection klasifikasi dulu (`needs_project`/`needs_task`); path `np-explore` lewati Project Check; task-ask hanya saat `needs_task=true`.

### Known limitations

- `workitem update` ke state grup `completed` (Done) ditolak server di project ini — selesaikan di `In Progress` + HANDOFF final sebagai bukti (lihat `docs/troubleshooting.md`).
- Repo terpublikasi saat audit masih 6 skill; push Phase 4–6 lalu ulangi audit `--list` (ekspektasi 15) sebelum klaim instal penuh v1.
- Klaim kompatibilitas OpenCode/OMP/Hermes membutuhkan uji per runtime (belum dilakukan).

## [Unreleased]

### Added

- Repo foundation: `README.md`, `LICENSE` (MIT), `CONTRIBUTING.md`, `.gitignore`.
- Skill catalog: `docs/skill-catalog.md` memuat 15 skill beserta tipe, dependency, dan tahap pengembangan.
- Architecture docs: `docs/architecture.md` dan `docs/roadmap.md` (dependency, naming convention, versioning, testing, compatibility, roadmap 6 Phase).
- Development guide + validation script: `docs/development-guide.md` dan `tests/validation/check-skills.sh`.
- Basic skills (Phase 2): `np-master` + 5 basic supporting skills (`np-standards`, `np-project-context`, `np-plane-read`, `np-plane-write`, `np-init`) dengan routing placeholder untuk main workflow.
- MCP capability matrix: `docs/mcp-capability-matrix.md` hasil verifikasi aktual (project/workitem/comment/state/cycle/module; `workitem_type` tidak didukung pada plan workspace ini).
## [0.3.0] - 2026-12-10

### Added

- Distribusi Phase 3: repo publik `mdhb2/nalar-plane-skills` dengan layout `skills/` terdeteksi Skills CLI 1.10.1 (`--list` menampilkan 6 skill: `np-master`, `np-standards`, `np-project-context`, `np-plane-read`, `np-plane-write`, `np-init`).
- Instal/update/uninstall terverifikasi (CLI 1.10.1): penuh `--skill '*'`, selektif `--skill np-master`, scope project (`.agents/skills/`, `.hermes/skills/`) dan global (`~/.agents/skills/`, `~/.hermes/skills/`), `check`/`update`/`--discover`/`--prune`, hapus satu skill, satu source (`remove mdhb2/nalar-plane-skills`), dan `--all`.
- Dokumen baru: `docs/installation.md` (prasyarat Node ≥22.20, matriks runtime→path, audit `--list`, symlink-vs-`--copy`, `skills-lock.json`) dan `docs/update-uninstall.md` (check/update/remove, pernyataan uninstall tidak menyentuh data Plane).
