# archlinux-minimal-dotfiles (`~/.dotfiles`)

Blueprint instalasi dan repositori dotfiles **Arch Linux minimal** untuk laptop **ASUS VivoBook X415KA**, menggunakan pendekatan **Minimal components, maximum usability** (prinsip 80/20).

Repo ini terletak di `~/.dotfiles` dan dikelola secara modular dengan **GNU Stow** + **Git submodules** serta skema warna **Catppuccin Mocha**.

- **Referensi Desain Desktop:** [kurealnum/dotfiles](https://github.com/kurealnum/dotfiles) (diadaptasi dan disederhanakan; tidak dipakai mentah)
- **Target Skema Boot:** Dual-Boot **Windows + Arch Linux** (UEFI)
- **Tema Utama:** **Catppuccin Mocha**
- **Instalasi Umum (Tanpa SSH):** Clone via HTTPS (`git clone --recursive https://github.com/osiic/archlinux-minimal-dotfiles.git ~/.dotfiles`) lalu jalankan `sync.sh` / `install.sh` (setup SSH tetap terpisah & opsional)

---

## Spesifikasi Hardware Teraudit (ASUS VivoBook X415KA)

| Komponen | Hasil Audit Aktual | Driver / Catatan Arch Linux |
| :--- | :--- | :--- |
| **Boot Mode** | UEFI, Secure Boot `disabled` | Siap untuk instalasi Arch standar |
| **CPU** | Intel Celeron N4500 (2 Core / 2 Thread) | Pasang `intel-ucode` |
| **RAM** | 7.5 GiB (~8 GB DDR4) | Gunakan `zram-generator` (hindari swapfile berat di NVMe) |
| **GPU** | Intel JasperLake UHD Graphics (`8086:4e55`) | Driver kernel `i915` + `mesa` |
| **Wi-Fi** | Realtek RTL8821CE (`10ec:c821`) | Driver mainline `rtw88_8821ce` + `linux-firmware` |
| **Bluetooth** | IMC Networks (`13d3:3557`) | `bluez` + `bluez-utils` (opsional jika dipakai) |
| **Audio** | Intel Jasper Lake HD Audio (`8086:4dc8`), Codec `ALC897` | Driver `snd_hda_intel` + `pipewire` |
| **Touchpad** | `ASUE1301:00 04F3:3128 Touchpad` + `Asus WMI hotkeys` | Didukung kernel mainline + `libinput` |
| **Suspend** | `s2idle [deep]` | Mode **S3 (`deep`)** aktif secara default |
| **Storage** | Kingston NVMe 238.5 GiB (`nvme0n1`) | Dual-boot aktual: `/` di `nvme0n1p6` (`80G`), ESP `/boot` di `nvme0n1p4` (`500M`), swap di `nvme0n1p7` (`7.2G`) + `zram` |

---

## Prinsip Setup (80/20)

1. Stabilitas dan responsivitas lebih diutamakan daripada *rice* visual yang berat.
2. Setiap paket dan service harus punya fungsi yang jelas.
3. Konsumsi RAM saat idle dibuat serendah mungkin.
4. Verifikasi setiap tahap sebelum lanjut ke tahap berikutnya.
5. Gunakan dokumentasi resmi **ArchWiki** sebagai acuan utama.

---

## Struktur Panduan & Task

1. **[TASKS.md](TASKS.md)** — Master checklist berurutan untuk AI agent / eksekusi bertahap.
2. **[docs/01-hardware-and-partitioning.md](docs/01-hardware-and-partitioning.md)** — Layout partisi dual-boot & strategi ESP `100M`.
3. **[docs/02-base-installation-tasks.md](docs/02-base-installation-tasks.md)** — Tahap 4 & 5: Base system, kernel, microcode, GRUB, jaringan, audio, power management.
4. **[docs/03-desktop-and-packages-tasks.md](docs/03-desktop-and-packages-tasks.md)** — Tahap 6: Paket Xorg + i3 minimal & pemetaan adaptasi dari `kurealnum/dotfiles`.
5. **[docs/04-customization-and-optimization-tasks.md](docs/04-customization-and-optimization-tasks.md)** — Tahap 7–11: Tema Catppuccin Mocha, sinkronisasi sub-repo & Stow (`alacritty`, `starship`, `vim`, `i3`, `btop`, `fastfetch`), `install.sh` terpadu, optimasi service/RAM, dan pengujian stabilitas.

---

## Quick Start (Mesin Arch Linux Baru)

**One-liner langsung (otomatis install `git`, clone repo + submodules, install paket & AUR, lalu Stow):**

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/osiic/archlinux-minimal-dotfiles/main/install.sh)
```

Atau clone manual terlebih dahulu:

```bash
git clone --recursive https://github.com/osiic/archlinux-minimal-dotfiles.git ~/.dotfiles && ~/.dotfiles/install.sh
```

Opsi tambahan:

```bash
~/.dotfiles/install.sh --no-aur     # lewati paket AUR (Edge & antigravity-cli)
~/.dotfiles/install.sh --sync-only  # hanya sync symlink tanpa install paket
```

---

## Keybind `i3` (`$mod` = tombol `Super / Windows`)

Navigasi disesuaikan ke gaya Vim (`h/j/k/l`).

| Shortcut | Aksi | Keterangan |
| :--- | :--- | :--- |
| `Super + Enter` / `Super + t` | Buka terminal (`alacritty`) | — |
| `Super + b` | Buka browser (`microsoft-edge-stable`) | Default browser |
| `Super + e` | Buka file manager (`thunar`) | Floating & terpusat |
| `Super + Space` | Buka launcher (`dmenu`) | Ketik nama aplikasi lalu Enter *(gantikan `Super + d`)* |
| `Super + v` | Buka riwayat clipboard (`dmenu`) | Simpan riwayat teks **&** gambar (`screenshot:` / `image:`) |
| `Alt + Shift + s` | Menu screenshot (`maim` + `dmenu`) | Pilih Area/Layar Penuh → Clipboard saja atau File + Clipboard |
| `Print` | Screenshot layar penuh (`maim`) | Otomatis masuk clipboard & `~/Pictures/Screenshots/` |
| `Super + Shift + q` | Tutup window yang aktif | Quit window |
| `Super + Shift + x` | Kunci layar (`i3lock`) | Layar Catppuccin Mocha base |
| `Super + h / j / k / l` | Pindah fokus kiri / bawah / atas / kanan | Bisa juga pakai tombol panah |
| `Super + Shift + h / j / k / l` | Geser posisi window aktif | Bisa juga pakai `Shift` + panah |
| `Super + Ctrl + h` | Split horizontal (kiri ↔ kanan) | Tentukan arah belah untuk window **berikutnya** |
| `Super + Ctrl + v` | Split vertical (atas ↕ bawah) | Tentukan arah belah untuk window **berikutnya** |
| `Super + Ctrl + e` | Toggle arah split | Membalik susunan window yang sudah ada (kiri-kanan ↔ atas-bawah) |
| `Super + Ctrl + s` / `w` | Layout `stacking` / `tabbed` | Mengubah container jadi bertumpuk / tab seperti browser |
| `Super + f` | Toggle fullscreen | Layar penuh untuk window aktif |
| `Super + Shift + Space` | Toggle floating / tiling | Drag floating window pakai `Super + Klik Kiri` |
| `Super + Ctrl + Space` | Ganti fokus tiling ↔ floating | *(pindahan dari `Super + Space`)* |
| `Super + a` | Fokus ke parent container | Berguna untuk atur layout/geser satu grup window |
| `Super + r` lalu `h / j / k / l` | Mode resize ukuran window | Tekan `Enter` atau `Esc` untuk keluar mode |
| `Super + 1..0` | Pindah ke workspace 1–10 | `0` = workspace 10 |
| `Super + Shift + 1..0` | Pindahkan window ke workspace 1–10 | — |
| `Super + Shift + c` | Reload konfigurasi `i3` | Muat ulang perubahan config ringan |
| `Super + Shift + r` | Restart `i3` in-place | Terapkan seluruh perubahan config tanpa tutup aplikasi |
| `Super + Shift + e` | Keluar dari sesi `i3` | Muncul prompt konfirmasi di atas layar |
| `F1` / `F2` / `F3` (`XF86Audio*`) | Mute / Vol Down / Vol Up | Pakai `wpctl` (`Fn + Esc` untuk toggle Fn-Lock ASUS) |
| `F4` / `F5` (`XF86MonBrightness*`) | Turunkan / Naikkan kecerahan layar | Pakai `brightnessctl` (`+/- 5%`) |
