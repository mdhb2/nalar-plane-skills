# Changelog

Semua perubahan penting pada project ini dicatat di file ini.

Format mengikuti [Keep a Changelog](https://keepachangelog.com/en/1.0.0/).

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
