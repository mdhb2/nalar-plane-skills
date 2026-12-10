# Development Guide — NalarPlane Skills

Prosedur untuk coding agent yang mengembangkan NPS. Sumber: PRD §1.4, §14. Rujuk `docs/architecture.md` untuk konvensi dan `docs/skill-catalog.md` untuk dependency tiap skill.

## 1. Cara Menambahkan Skill

1. Pastikan skill tercantum di `docs/skill-catalog.md` dengan tahap pengembangan yang sudah tiba (jangan buat skill Phase 4/5 selama Phase 2).
2. Periksa dependency skill di pohon dependency (`docs/architecture.md`) dan pastikan skill yang dirujuk sudah tersedia pada level yang dibutuhkan.
3. Periksa instruksi yang sudah tersedia (terutama `np-standards`) — rujuk, jangan duplikasi.
4. Buat folder `skills/np-<nama>/` dengan file `SKILL.md` (frontmatter `name` == nama folder + `description` fungsi dan trigger).
5. Tambahkan `references/` hanya jika instruksi terlalu panjang untuk satu `SKILL.md`.
6. Daftarkan/perbarui entri skill di `docs/skill-catalog.md` bila katalog berubah.

## 2. Cara Mengubah Skill

1. Baca `SKILL.md` skill tersebut + skill yang menjadi dependency-nya.
2. Jika perubahan di luar PRD: ikuti change management (identifikasi masalah → alasan → dampak → usulan → minta persetujuan bila mengubah scope/arsitektur).
3. Terapkan perubahan minimal; perbarui `references/` terkait bila ada.
4. Pastikan tidak ada duplikasi baru dengan `np-standards`.
5. Jalankan validasi (prosedur 4) dan test skill tersebut + regresi test case lama.

## 3. Cara Menjalankan Tes

1. Dari root repo, jalankan:

   ```bash
   bash tests/validation/check-skills.sh
   ```

2. Kriteria lolos: semua skill `PASS` (ringkasan akhir `FAIL: 0`, exit 0).
3. Selain cek statis, uji tiap skill dengan minimal 2–3 realistic test prompts (normal, ambigu, negatif) sesuai test requirements di `docs/skill-catalog.md`.
4. Setiap perubahan skill wajib diuji terhadap test case lama (regresi); perubahan `np-master` tidak boleh merusak routing existing.

## 4. Cara Memeriksa Validitas SKILL.md

1. Jalankan:

   ```bash
   bash tests/validation/check-skills.sh
   ```

2. Skrip memeriksa tiap `skills/np-*/SKILL.md`:
   - Blok `---` pembuka frontmatter ada.
   - `name:` ada dan nilainya == nama folder.
   - `description:` ada dan tidak kosong.
   - Jumlah baris < 500.
   - Bebas dari pola kredensial apa pun (detail pola ada di skrip, tidak ditulis di sini agar tidak menjadi contoh yang bisa disalin).
3. Kriteria lolos: semua skill PASS. FAIL berarti perbaiki file-nya, bukan skripnya.

## 5. Cara Menambahkan Reference Files

1. Tambahkan reference hanya bila instruksi terlalu panjang untuk satu `SKILL.md` (<500 baris tetap batas).
2. Simpan di `skills/np-<nama>/references/<lowercase-hyphen>.md`.
3. Muat reference on-demand dari `SKILL.md` (progressive disclosure: metadata → `SKILL.md` → `references/`).
4. Template canonical (INTENT/PRD/SRS/HANDOFF/LOG, rich-text) milik `skills/np-standards/references/` — skill lain merujuk, bukan menyalin.

## 6. Cara Memperbarui Dokumentasi

1. Perubahan skill → perbarui `docs/skill-catalog.md` bila field katalog berubah.
2. Perubahan konvensi/dependency/versioning/testing → perbarui `docs/architecture.md`.
3. Perubahan urutan/tahap/DoD → perbarui `docs/roadmap.md` (butuh persetujuan karena mengubah scope/arsitektur).
4. Perubahan prosedur → perbarui file ini (`docs/development-guide.md`).
5. Setiap rilis → catat di `CHANGELOG.md` (format Keep a Changelog).
6. Jangan mengklaim kompatibilitas runtime / fitur tanpa bukti uji.

## Aturan SKILL.md

- Frontmatter: `name` == nama folder; `description` menyebut fungsi skill dan kondisi aktivasinya (untuk discovery runtime).
- Body < 500 baris; instruksi utama saja — detail panjang pindah ke `references/`.
- Rujuk `np-standards` untuk aturan bersama (rich-text, marker, template, status & verification policy); jangan duplikasi.
- Tanpa secret, token, credential, atau contoh berisi secret dalam bentuk apa pun.
