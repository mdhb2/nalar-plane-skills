---
name: np-master
description: DRAFT single entry point for NalarPlane Skills; routes user intent to the right workflow skill. Full routing lands in Phase 2.
---

> DRAFT — Phase 1 blueprint only. Do not implement workflows.

## Responsibilities (planned)

- Memahami permintaan user.
- Mengidentifikasi project aktif.
- Mengidentifikasi task aktif jika diperlukan.
- Menentukan tahap workflow.
- Memilih main skill yang tepat.
- Memanggil supporting skills bila diperlukan.
- Menghindari pemanggilan skill yang tidak relevan.

Lihat `docs/skill-catalog.md` untuk daftar 15 skill dan `docs/architecture.md` untuk pohon dependency.
