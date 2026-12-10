# MCP Capability Matrix — NPS Phase 2

Hasil verifikasi aktual terhadap Plane MCP pada runtime ini. Sumber: PRD §2.3.
Jangan mengasumsikan tool tersedia hanya berdasarkan dokumentasi API — matriks ini
dicatat dari pemanggilan langsung dan harus diuji ulang per runtime
(OpenCode / OMP / Hermes) sebelum diandalkan.

Workspace terverifikasi: `mdhb2` (`526f3103-bc6b-47a1-9b5c-94b821b50b2b`, via OAuth).
Project uji: `mdhb2` (`2e2d9a5c-1fdd-48ac-84e5-047f6dee21a4`, identifier `MDHB2`).
Item probe yang dibuat selama verifikasi sudah dihapus kembali.

## Tool Matrix

| Tool / Action | Arg Schema (aktual) | Hasil Uji | Keterbatasan | Status |
|---|---|---|---|---|
| `workspace retrieve` | tanpa arg | OK — slug, id, name, connected_via | — | Didukung |
| `project list` | cursor, per_page, order_by (opsional) | OK — 5 project, field ringkas | Gunakan `retrieve` untuk detail penuh | Didukung |
| `project retrieve` | project_id | OK — detail + description_html + member_role | — | Didukung |
| `workitem list` | project_id, pql, order_by, per_page, cursor, expand, fields (opsional) | OK — 7 item pada project uji | Tanpa project_id = cari seluruh workspace | Didukung |
| `workitem retrieve` | project_id, workitem_id (+ expand/fields opsional) | OK — seluruh field + description_html | UUID workitem_id wajib; gunakan identifier via `retrieve_by_identifier` bila hanya tahu `MDHB2-N` | Didukung |
| `workitem create` | project_id, name (+ description_html, priority, state, dsb. opsional) | OK — dibuat + terbaca kembali | `description_html` menang atas `description_stripped` bila keduanya diisi | Didukung |
| `workitem update` state → `completed` (Done) | project_id, workitem_id, state=<Done UUID> (`--state` maupun `-j`) | GAGAL konsisten: HTTP 400 `State is not valid` pada item E2E (baru + lama), semua jalur arg; 1 keberhasilan `-j` terisolasi tak terulang | Target Todo/In Progress/Cancelled via flag OK; selesai E2E = status `In Progress` + HANDOFF final sebagai bukti | Tidak didukung (project ini) |
| `workitem delete` Parent + Subtasks | project_id, workitem_id (Parent) | OK — delete Parent men-cascade Subtasks (probe MDHB2-13/14/15 hilang, count kembali 7); delete Subtask langsung 403 setelah Parent terhapus | Hapus Parent = hapus seluruh subtree; persetujuan user wajib | Didukung |
| `workitem_comment list` | project_id, workitem_id (+ cursor, per_page) | OK — daftar kosong terbaca benar | — | Didukung |
| `workitem_comment retrieve` | project_id, workitem_id, comment_id | OK | — | Didukung |
| `workitem_comment create` | project_id, workitem_id, comment_html (+ access opsional) | OK — marker `<u><strong>#LOG</strong></u>` tersimpan dan terbaca kembali persis | `comment_html` wajib HTML; mention berupa `@[<user uuid>]` | Didukung |
| `workitem_comment update` | project_id, workitem_id, comment_id (+ comment_html) | OK — `v1` → `v2 updated` terverifikasi | — | Didukung |
| `workitem_comment delete` | project_id, workitem_id, comment_id | OK | Irreversible | Didukung |
| `state list` | project_id opsional | OK — Backlog/Todo/In Progress/Done/Cancelled + group + id | Tanpa project_id = katalog workspace; state triage milik Plane, tidak tercantum | Didukung |
| `cycle list` / `retrieve` | project_id (+ archived, status, cursor, per_page) | OK — 2 cycle pada project uji | — | Didukung |
| `module list` / `retrieve` | project_id (+ archived, cursor, per_page) | OK — 3 module pada project uji | — | Didukung |
| `page list` / `retrieve` | project_id opsional (+ page_id for retrieve) | OK — 1 page pada project uji (`Project Design Spec`), retrieve by id terverifikasi | — | Didukung |
| `page create` / `archive` / `delete` | name + description_html (+ project_id); delete mensyaratkan archived | OK — probe page dibuat + terbaca kembali + archive + delete terverifikasi | Delete irreversible; archive dulu sebelum delete | Didukung |
| `cycle manage_workitems` / `list_workitems` | project_id, cycle_id (+ add_ids/remove_ids) | OK — add + read-back `list_workitems` terverifikasi pada cycle aktif; `create` butuh `owned_by` (member id) | Menambah item ke cycle yang sudah completed ditolak (HTTP 400); gunakan cycle aktif | Didukung |
| `module manage_workitems` / `list_workitems` | project_id, module_id (+ add_ids/remove_ids) | OK — add + read-back + remove terverifikasi | — | Didukung |

## Rich-Text

- `description_html` dan `comment_html` menerima HTML (`<p>`, `<strong>`, `<u>`, `<h1 class="editor-heading-block">`, dsb.).
- Round-trip terverifikasi: `<p>Probe <strong>rich-text</strong> write.</p>` dan
  `<p><u><strong>#LOG</strong></u> probe comment</p>` tersimpan dan terbaca kembali persis.
- Marker dokumen (`#PRD`/`#SRS`/`#INTENT`/`#HANDOFF`/`#LOG`) ditulis sebagai
  `<u><strong>#MARKER</strong></u>` di dalam `comment_html`.

## Catatan

- Semua operasi tulis penting wajib read-back verification (dibuktikan pada uji create/update/comment di atas).
- Operasi delete bersifat irreversible — selalu minta persetujuan user (PRD §10.5).
- Matriks ini mencakup runtime ini saja; ulangi verifikasi untuk OpenCode / OMP / Hermes sebelum klaim kompatibilitas.
