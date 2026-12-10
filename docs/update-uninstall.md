# Update & Uninstall NPS

Semua perintah memakai CLI terpin `npx -y skills@1.10.1` (atau `npx skills …` bila CLI sudah tersedia di PATH). Terverifikasi empiris pada CLI 1.10.1.

## Cek pembaruan

```bash
npx skills check
```

Exit 0/1 keduanya valid (1 = ada update tersedia); catat output. Contoh output aktual: `Checking for skill updates… / Fetching N sources…`.

## Update

```bash
npx skills update np-master -y          # satu skill
npx skills update -p -y --discover      # semua skill project + instal skill baru dari source terlacak
npx skills update -p -y --prune         # bersihkan skill project yang dihapus upstream
```

Assert setelah update: `npx skills list` tetap menampilkan skill (`All project skills are up to date` bila tidak ada perubahan).

## Hapus satu skill

```bash
npx skills remove np-master -y
```

Assert: folder skill hilang dari direktori agent, lock terbarui.

## Hapus seluruh source NPS

```bash
npx skills remove mdhb2/nalar-plane-skills -y
```

Argumen harus persis lock source (`mdhb2/nalar-plane-skills`), bukan URL penuh. Terverifikasi menghapus 6 skill (`Successfully removed 6 skill(s)`); skill manual di luar lock tidak ikut terhapus.

## Hapus global

```bash
npx skills remove --global np-master -y
```

## Darurat

```bash
npx skills remove --all
```

Peringatan: `remove --all` hanya menyentuh skill yang tercatat di lock — tetapi menghapus *semua* source, bukan hanya NPS. Gunakan hanya bila benar-benar perlu reset total.

## Yang TIDAK dihapus uninstall

Uninstall **tidak menghapus data Plane atau Local Project Folder** (`.nalarplane/`, task, comment, dan isi workspace Plane.so tetap utuh). Yang dihapus hanya file skill di direktori agent + entri lock.
