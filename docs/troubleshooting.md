# Troubleshooting — NalarPlane Skills

Gejala → penyebab umum → cek. Sumber: temuan E2E Phase 6 di project MDHB2 + `docs/mcp-capability-matrix.md`.

## Status Done ditolak (HTTP 400)

Gejala: `workitem update --state <Done-UUID>` → `State is not valid please pass a valid state_id`,
padahal `state list --project-id` menampilkan Done milik project ini.

- Terverifikasi: Todo / In Progress / Cancelled via flag OK; Done gagal konsisten
  (item baru + lama, flag `--state` maupun raw JSON `-j`).
- Bukan masalah argumen: quoting, `=` form, dan state Done project lain juga gagal.
- Satu keberhasilan `-j` terisolasi tidak terulang — anggap anomali, bukan pola.
- Perbaikan: jangan kejar Done yang tak bisa. `np-status` menolak Done-path dengan alasan,
  menyelesaikan di status kerja terdekat (`In Progress`) + HANDOFF final sebagai bukti selesai.
  Tercatat di matrix sebagai `Tidak didukung (project ini)`.

## Hapus Parent men-cascade Subtask

Gejala: delete Subtask langsung → `403 Forbidden` setelah Parent terhapus.

- Penyebab: delete Parent menghapus seluruh subtree (probe MDHB2-13/14/15 hilang sekaligus).
- Perbaikan: hapus Parent saja untuk bersih-bersih E2E; jangan hapus children satu per satu.
  Selalu minta persetujuan user dulu (irreversible).

## Tambah item ke Cycle completed ditolak

Gejala: `cycle manage_workitems --add-ids` → `HTTP 400: Cycle has already been completed`.

- Perbaikan: gunakan cycle aktif; bila tidak ada, catat grouping by name di HANDOFF
  tanpa assignment call (lihat `np-planning`).

## Cycle create butuh owner

Gejala: `cycle create` → `requires: owned_by`.

- Perbaikan: isi `owned_by` dengan member id (`member me` untuk user sendiri).

## Page delete butuh archive dulu

Gejala: `page delete` langsung gagal.

- Perbaikan: `page archive` dulu, baru `page delete`.

## Skill tidak terdeteksi

- Nama folder ≠ `name` frontmatter; `description` kosong/tidak menyebut trigger.
- Cek: `bash tests/validation/check-skills.sh` harus `PASS: 15, FAIL: 0`.
