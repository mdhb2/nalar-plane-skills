# Instalasi NPS via Skills CLI

Sumber kanonis: shorthand `mdhb2/nalar-plane-skills`.
Alias URL penuh `https://github.com/mdhb2/nalar-plane-skills` teruji menampilkan 6 skill yang sama via `--list` (CLI 1.10.1).

> Catatan rilis: audit `--list` di atas merefleksikan commit terpublikasi saat audit.
> Setelah Phase 5/6 di-push, ulangi audit — ekspektasi 15 skill — sebelum klaim instalasi penuh v1.

## Prasyarat

- Node.js ≥22.20 (teruji lokal `v24.22.2`).
- CLI terpin: `npx -y skills@1.10.1` di semua perintah instalasi (versi teramati; jika versi baru mengubah flag, uji ulang `--help` dan catat versi aktual).
- Akses baca ke repo publik `https://github.com/mdhb2/nalar-plane-skills`.

## Runtime target → nama `-a` dan path

| Runtime | Nama `-a` | Path project | Path global (`-g`) |
|---|---|---|---|
| OpenCode | `opencode` | `.agents/skills/` | `~/.agents/skills/` |
| OMP (serumpun Pi) | `pi` | `.agents/skills/` | `~/.agents/skills/` |
| Hermes | `hermes-agent` | `.hermes/skills/` | `~/.hermes/skills/` |

Catatan OMP: CLI 1.10.1 tidak menyediakan nama `-a` khusus `omp`; pakai `pi` (path project sama `.agents/skills/`, terverifikasi empiris). Jika runtime OMP nyata membaca direktori lain, catat path aktual di sini dan uji ulang.

## Audit sebelum instal

```bash
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --list
```

Wajib menampilkan 6 skill: `np-master`, `np-standards`, `np-project-context`, `np-plane-read`, `np-plane-write`, `np-init`. Baca `SKILL.md` tiap skill sebelum instalasi penuh (skill berjalan dengan izin penuh agen).

## Instal penuh (project, runtime terdeteksi)

```bash
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --skill '*' -y
```

Assert: `.agents/skills/np-master/SKILL.md` ada, frontmatter `name == nama folder`, `skills-lock.json` terbentuk di root project.

## Instal selektif

```bash
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --skill np-master -a opencode -y
```

Assert: hanya `np-master` di `.agents/skills/`.

## Scope project vs global

- Tanpa flag = project (`./<agent>/skills/` di direktori kerja saat ini).
- `-g` = global (di bawah `HOME` pengguna).

```bash
# Global penuh ke OpenCode
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --skill '*' -g -a opencode -y
# Global selektif
npx -y skills@1.10.1 add mdhb2/nalar-plane-skills --skill np-master -g -a opencode -y
```

Terverifikasi empiris: instal global `-a opencode` mendarat di `~/.agents/skills/np-master/` (bukan `~/.config/opencode/skills/`).

## Symlink vs `--copy`

Bantuan CLI menyebut `--copy` ("Copy files instead of symlinking"), tetapi pada CLI 1.10.1 di Linux yang teramati adalah direktori biasa berisi `SKILL.md` reguler (bukan symlink). Dokumentasikan perilaku aktual ini; gunakan `--copy` eksplisit bila ingin menjamin salinan yang tidak mengikuti perubahan cache upstream.

## `skills-lock.json`

- Terbentuk di root project (`./skills-lock.json`) atau `~/.agents/.skill-lock.json` untuk global.
- Berisi `source: "mdhb2/nalar-plane-skills"`, `sourceType: "github"`, pin `commit` + `skillPath: "skills/np-master/SKILL.md"`.
- Commit `skills-lock.json` instalasi project ke version control agar instalasi dapat direproduksi (`npx skills install`).
- Jangan commit `skills-lock.json` hasil uji isolasi ke repo sumber NPS ini.
