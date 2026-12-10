# Contributing — NalarPlane Skills

## Phase-Based Development

Kerjakan satu Phase pada satu waktu (PRD §14.2). Jangan langsung membuat semua skill. Setiap Phase harus memiliki hasil yang dapat diperiksa; jalankan test sebelum menyatakan Phase selesai. Jangan memulai Phase berikutnya sebelum Definition of Done Phase sebelumnya terpenuhi atau user menyetujui pengecualian.

## Skill-Based Development

Pada Phase 4 dan 5: kembangkan satu skill pada satu waktu (PRD §14.3). Periksa dependency skill, periksa instruksi yang sudah tersedia (rujuk `np-standards`, jangan duplikasi), gunakan reference files jika instruksi terlalu panjang, buat realistic test prompts, jalankan testing, dan perbaiki hasil sebelum melanjutkan ke skill berikutnya.

## Change Management

Jika ditemukan kebutuhan yang tidak ada di PRD (PRD §14.4):

1. Identifikasi masalah.
2. Jelaskan alasan perubahan.
3. Evaluasi dampak.
4. Usulkan perubahan.
5. Minta persetujuan jika mengubah scope atau arsitektur penting.

Jangan memperluas produk secara otomatis.

## Evidence

Setiap laporan pekerjaan harus menyertakan (PRD §14.5):

- File yang dibuat atau diubah.
- Fitur yang selesai.
- Test yang dijalankan.
- Hasil test.
- Masalah yang belum selesai.
- Risiko yang masih ada.

Tanpa bukti = belum selesai.

## Larangan Secret

Tanpa API token, credential, atau secret apa pun di repo, contoh, fixture, atau test — termasuk `.nalarplane/config.json` user. Credential hanya via konfigurasi global MCP / environment; skill memakai akses MCP yang ada dan tidak membuat jalur akses sendiri.
