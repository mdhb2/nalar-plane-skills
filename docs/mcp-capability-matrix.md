# MCP Capability Matrix — NPS Phase 2

Hasil verifikasi aktual terhadap Plane MCP pada runtime ini. Sumber: PRD §2.3.
Jangan mengasumsikan tool tersedia hanya berdasarkan dokumentasi API — matriks ini
dicatat dari pemanggilan langsung dan harus diuji ulang per runtime
(OpenCode / OMP / Hermes) sebelum diandalkan.

Workspace terverifikasi: `mdhb2` (`526f3103-bc6b-47a1-9b5c-94b821b50b2b`, via OAuth).
Project uji: `mdhb2` (`2e2d9a5c-1fdd-48ac-84e5-047f6dee21a4`, identifier `MDHB2`).
Item probe yang dibuat selama verifikasi sudah dihapus kembali.

## Performance Baseline (diukur langsung 2026-12-11, project MDHB2, 11 work item)

Setiap MCP call ≈ 0.9–2.0 s end-to-end (median ~1.3 s). Serial N call ≈ N × 1.3 s.

| Call | Waktu | Ukuran | Catatan |
|---|---|---|---|
| `project retrieve` | 1298 ms | 16 KB | hanya slow path (index miss) |
| `state list` | 1380 ms | 2,7 KB | cache per sesi |
| `workitem list` FULL | 1958 ms | **70 KB** | JANGAN untuk cek eksistensi |
| `workitem count` | 891 ms | 77 B | untuk dup-check (hemat ~90× bandwidth) |
| `workitem search` | 956 ms | 563 B | alternatif dup-check |
| `workitem retrieve` | 1591 ms | 12 KB | read-back murah: 1× cukup |
| `retrieve_by_identifier` | 1383 ms | 12 KB | setara `retrieve` |
| `comment list` | 939 ms | 3 KB | SATU list, partisi semua marker |
| `comment create` / `retrieve` / `update` | 1713 / 1015 / 1176 ms | — | create kembalikan objek penuh |
| `workitem create` / `delete` | 1123 / 1589 ms | 1,1 KB | create kembalikan objek penuh |
| `cycle list` / `module list` | 921 / 861 ms | 1,8 / 2,5 KB | via index dulu |
| Paralel x4 (project+state+cycle+module) | 1359 ms | — | vs serial 4460 ms (**3,3×**) |

## Probe 2026-12-11 — stateGroup scope (project MDHB2, 11 items)

`state list` mapping: Backlog→`backlog`, Todo→`unstarted`, In Progress→`started`, Done→`completed`, Cancelled→`cancelled`. `activeStates()` = `unstarted`+`started` = Todo + In Progress.

| Probe | Result | Note |
|---|---|---|
| `count` total | 11 | all `completed` on this project |
| `count --pql 'stateGroup IN activeStates()'` | 0 (894 ms) | filter verified server-side |
| `count --pql 'stateGroup IN openStates()'` / `= "backlog"` | 0 / 0 | consistent |
| `count --group-by state__group` | 11× `completed` | cheap distribution probe |
| `list --pql 'stateGroup IN activeStates()' --per-page 50` | 140 B envelope, 0 items (959 ms) | vs 70 KB full (4282 ms this run — latency varies 1–10 s; payload win is the stable gain) |

Default scope for all batch `list`/`count` per `np-standards` § Default List Scope. Exceptions: dup-check unfiltered, slice final coverage refresh full. `parent` filtering still client-side only (PQL rejects it, § Forbidden).

## Forbidden / Broken (terbukti via benchmark — JANGAN dipakai skill)

| Pola | Bukti | Pengganti |
|---|---|---|
| `workitem list` / `retrieve` dengan `fields` | return semua field `null` (list 3762 ms, retrieve 1648 ms) | `retrieve` penuh, atau `count`/`search` untuk cek eksistensi |
| PQL filter `parent` (cth. `parent = "<UUID>"`) | `Filtering on field 'parent' is not allowed`; referensi PQL tidak mencantumkan field `parent` | SATU `workitem list` + filter `parent` client-side, reuse untuk seluruh batch |

## Tool Matrix

| Tool / Action | Arg Schema (aktual) | Hasil Uji | Keterbatasan | Status |
|---|---|---|---|---|
| `workspace retrieve` | tanpa arg | OK — slug, id, name, connected_via | — | Didukung |
| `project list` | cursor, per_page, order_by (opsional) | OK — 5 project, field ringkas | Gunakan `retrieve` untuk detail penuh | Didukung |
| `project retrieve` | project_id | OK — detail + description_html + member_role (1298 ms / 16 KB) | Slow path saja — index-first bila memungkinkan | Didukung |
| `workitem list` | project_id, pql, order_by, per_page, cursor, expand (opsional); JANGAN `fields` (broken, § Forbidden) | OK — 11 item project uji (1958 ms / 70 KB FULL) | Tanpa project_id = cari seluruh workspace; filter `parent` HANYA client-side (PQL menolak) | Didukung |
| `workitem retrieve` | project_id, workitem_id (+ expand opsional; JANGAN `fields`) | OK — seluruh field + description_html (1591 ms / 12 KB) | UUID workitem_id wajib; gunakan identifier via `retrieve_by_identifier` bila hanya tahu `MDHB2-N` | Didukung |
| `workitem create` | project_id, name (+ description_html, priority, state, dsb. opsional) | OK — dibuat + terbaca kembali (1123 ms; respons create = konfirmasi #1) | `description_html` menang atas `description_stripped` bila keduanya diisi | Didukung |
| `workitem update` state → `completed` (Done) | project_id, workitem_id, state=<Done UUID> (`--state` maupun `-j`) | GAGAL konsisten: HTTP 400 `State is not valid` pada item E2E (baru + lama), semua jalur arg; 1 keberhasilan `-j` terisolasi tak terulang | Target Todo/In Progress/Cancelled via flag OK; selesai E2E = status `In Progress` + HANDOFF final sebagai bukti | Tidak didukung (project ini) |
| `workitem delete` Parent + Subtasks | project_id, workitem_id (Parent) | OK — delete Parent men-cascade Subtasks (probe MDHB2-13/14/15 hilang, count kembali 7); delete Subtask langsung 403 setelah Parent terhapus | Hapus Parent = hapus seluruh subtree; persetujuan user wajib | Didukung |
| `workitem count` | project_id, pql (opsional) | OK — 11 item project uji, 891 ms / 77 B; `pql: title ~ "x"` untuk dup-check murah | — | Didukung |
| `workitem_comment list` | project_id, workitem_id (+ cursor, per_page) | OK — daftar kosong terbaca benar (939 ms; SATU list untuk semua marker) | — | Didukung |
| `workitem_comment retrieve` | project_id, workitem_id, comment_id | OK (1015 ms — read-back murah) | — | Didukung |
| `workitem_comment create` | project_id, workitem_id, comment_html (+ access opsional) | OK — marker `<u><strong>#LOG</strong></u>` tersimpan dan terbaca kembali persis (1713 ms; respons create = konfirmasi #1) | `comment_html` wajib HTML; mention berupa `@[<user uuid>]` | Didukung |
| `workitem_comment update` | project_id, workitem_id, comment_id (+ comment_html) | OK — `v1` → `v2 updated` terverifikasi (1176 ms) | — | Didukung |
| `workitem_comment delete` | project_id, workitem_id, comment_id | OK | Irreversible | Didukung |
| `state list` | project_id opsional | OK — Backlog/Todo/In Progress/Done/Cancelled + group + id (1380 ms; cache per sesi) | Tanpa project_id = katalog workspace; state triage milik Plane, tidak tercantum | Didukung |
| `cycle list` / `retrieve` | project_id (+ archived, status, cursor, per_page) | OK — 2 cycle pada project uji (921 ms; via index dulu) | — | Didukung |
| `module list` / `retrieve` | project_id (+ archived, cursor, per_page) | OK — 3 module pada project uji (861 ms; via index dulu) | — | Didukung |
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

- Semua operasi tulis penting wajib read-back verification CHEAP form (respons `create`/`update` + SATU `retrieve`, bukan `create → list → retrieve`).
- Operasi delete bersifat irreversible — selalu minta persetujuan user (PRD §10.5).
- Perf: setiap workflow run mencatat SATU `#LOG` `perf` entry (budget: `np-standards` § Perf Budgets). Entri `perf` per runtime mengisi tabel § Per-Runtime di bawah.

## Per-Runtime (P2 — diisi dari entri `perf` terverifikasi)

| Runtime | Workflows teruji | mcp_calls tipikal | plane_io_ms tipikal | Forbidden/Broken khusus | Status |
|---|---|---|---|---|---|
| OMP (native, OAuth, 2026-12-11) | count/search/create/retrieve/update/delete, comment CRUD, state/cycle/module/page list, PQL ref | to-task ~5–6; slice ~4/Subtask; execute-B ~7–8 | ~1 s/call (median 1,3 s; varian 1–10 s) | `fields` → null; PQL tanpa `parent`; Done-`update` HTTP 400 | Terverifikasi |
| OpenCode | — | — | — | — | Belum diuji — JANGAN klaim |
| Hermes | — | — | — | — | Belum diuji — JANGAN klaim |

Aturan: sebelum skill mengandalkan op baru di suatu runtime, verifikasi di runtime itu, catat hasilnya di tabel ini, dan tulis SATU `perf` entry sebagai bukti. Tanpa baris terverifikasi = tanpa klaim kompatibilitas.
