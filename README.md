# Dragons: versi chill

Minecraft **1.21.1** + **NeoForge 21.1.265**. Naga (Book of Dragons), maid, sihir, kuda, masak-memasak,
bangunan RPG, sungai, animasi Punchy, shader, dan keybind yang sama persis.

Repo ini berisi installer, config, dan keybind. Mod, resource pack, dan shader **tidak disimpan di sini**:
installer mengunduhnya otomatis dari sumber resmi (Modrinth, CurseForge, GitHub pembuatnya) dan
memeriksa checksum tiap file.

## Cara paling gampang: suruh asisten AI

Tempel ini ke asisten AI yang bisa menjalankan perintah di komputermu (misalnya Claude Code):

> Lakukan yang ada di README https://github.com/ryuukage-byte/dragons untuk menambah version ini.

## Pasang sendiri (Windows)

1. **Buat version NeoForge 1.21.1** di launcher-mu, beri nama `dragons`, dengan folder terpisah
   (*separate/isolated game directory*). Jalankan sekali sampai menu utama, lalu **tutup game**.
2. **Unduh repo ini**: tombol hijau **Code → Download ZIP**, lalu ekstrak.
3. Buka PowerShell di folder hasil ekstrak dan jalankan (sesuaikan path-nya):

```powershell
powershell -ExecutionPolicy Bypass -File install.ps1 -GameDir "$env:APPDATA\.minecraft\versions\dragons"
```

4. **Atur RAM** di launcher: 6 GB atau lebih (8 GB kalau komputermu 16 GB ke atas).
5. Jalankan game.

Unduhannya beberapa ratus MB. Kalau ada yang gagal, jalankan perintah yang sama lagi; file yang sudah
benar tidak diunduh ulang.

## Instruksi untuk asisten AI

1. Pastikan Windows dan Minecraft Java Edition sudah ada. Cari launcher yang dipakai user dan lokasi
   foldernya. Tanyakan kalau ada lebih dari satu.
2. Butuh version **NeoForge 21.1.265 untuk Minecraft 1.21.1** (minimal 21.1.234) dengan game directory
   terpisah. Kalau belum ada, bantu user membuatnya lewat launcher, atau pakai installer resmi dari
   https://neoforged.net. Minta izin user sebelum mengunduh atau menjalankan installer.
3. `git clone https://github.com/ryuukage-byte/dragons` (atau unduh ZIP) ke folder di luar `.minecraft`.
4. Baca `install.ps1` dan `manifest.json` dulu, lalu jelaskan singkat ke user apa yang akan diunduh.
5. Pastikan game tertutup, lalu jalankan:
   `powershell -ExecutionPolicy Bypass -File install.ps1 -GameDir "<game directory version itu>"`
6. Kalau game directory sudah berisi mod lain, beri tahu user bahwa mod itu akan dipindah ke folder
   `backup_before_dragons_<waktu>` (tidak dihapus).
7. Setelah selesai, minta user menjalankan game. Kalau crash, baca `logs/latest.log` dan cari baris
   `FATAL` atau `Caused by` yang pertama.

## Tombol penting

| Tombol | Fungsi |
|---|---|
| W A S D / Spasi | gerak / lompat |
| **Tab** | jongkok |
| **Ctrl** | lari |
| **Shift kiri** | panggil kuda |
| **`** (bawah Esc) | lentera di badan |
| **B** | backpack |
| **H** | slot Curios (spellbook, quiver) |
| **R** / **V** | roda spell / rapal (saat menunggang naga: turun / aksi) |
| **Caps Lock** (tahan) | pilih di spell bar |
| **J** | roda crafting BeezzCraft |
| **N** / **I** / **M** | waypoint baru / perbesar peta / peta dunia |
| **O** / **K** | tandai kuda milikmu / lihat status kuda |

Jangan tekan Alt bersamaan dengan Tab (jongkok), karena Windows akan pindah jendela.

## Isi utama

- **Petualangan:** Book of Dragons, Iron's Spells, Knight Quest, Treasures of the Dead, musket, quiver, glider, skill.
- **Santai:** Touhou Little Maid (bisa pakai sihir), Farmer's Delight, Hands On Delight, Icy's Better Horses,
  hewan liar Naturalist dan Critters and Companions.
- **Dunia:** Terralith, Streams Reflowing, Towns and Towers, Villages (CTOV), Dungeons and Taverns,
  Luki's Grand Capitals, Moog's Voyager Structures, Explorify, seri YUNG's Better.
- **Rasa:** Punchy + Punchy Moves, Fresh Animations, Patrix 32x, p1kl's 3D Items, Distant Horizons,
  shader Bliss (aktif), AmbientSounds, dynamic lights.

Daftar lengkap beserta link tiap file ada di [`manifest.json`](manifest.json).

## Pre-generate dunia (opsional)

Ketik di chat: `/chunky radius 2000`, lalu `/chunky start`. Lanjutkan dengan `/chunky continue`.

## Catatan

- Komputer kurang kuat: matikan shader (tombol di Video Settings → Shader Packs) dan kecilkan
  jarak render Distant Horizons.
- **Grand Teleport** adalah port NeoForge tidak resmi. Installer memperbaiki satu baris nomor versinya
  supaya bisa dimuat. Kalau bikin masalah, hapus jar-nya dari `mods`.
- Semua mod, pack, dan shader milik pembuatnya masing-masing, dengan lisensi masing-masing.
