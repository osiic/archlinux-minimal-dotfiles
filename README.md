# archlinux-minimal-dotfiles (`~/.dotfiles`)

Konfigurasi **Arch Linux minimal** untuk **ASUS VivoBook X415KA** dengan pendekatan **Minimal components, maximum usability** (prinsip 80/20).

Dikelola secara modular menggunakan **GNU Stow** + **Git submodules** dengan tema seragam **Catppuccin Mocha** dan **100% public via HTTPS** (tanpa dependensi SSH key atau repo private).

---

## Quick Start (Mesin Arch Linux Baru)

**One-liner langsung** (otomatis install `git`, clone repo + seluruh submodules, install paket resmi & AUR, backup config lama, symlink via GNU Stow, pasang config sistem, dan aktifkan service):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/osiic/archlinux-minimal-dotfiles/main/install.sh)
```

Atau clone manual:

```bash
git clone --recursive https://github.com/osiic/archlinux-minimal-dotfiles.git ~/.dotfiles && ~/.dotfiles/install.sh
```

Opsi tambahan:

```bash
~/.dotfiles/install.sh --no-aur     # lewati paket AUR (Edge & antigravity-cli)
~/.dotfiles/install.sh --sync-only  # hanya init submodules, backup, & symlink Stow
```

> Setup SSH pribadi / identitas Git dikelola terpisah oleh masing-masing pengguna (tidak disimpan di repo ini).

---

## Struktur Repositori

```text
~/.dotfiles/
├── install.sh          # Installer terpadu Arch Linux (one-line curl / local)
├── sync.sh             # Wrapper GNU Stow untuk submodules & packages
├── submodules/         # Sub-repo standalone (URL HTTPS publik)
│   ├── alacritty/      # osiic/alacritty (Catppuccin + JetBrainsMono Nerd Font)
│   ├── starship/       # osiic/starship (Catppuccin Mocha prompt)
│   ├── vim/            # osiic/vim (native IDE + Vim 9.2 clipboard_provider)
│   └── dunst/          # osiic/dunst (notifikasi Catppuccin Mocha, font Sans 10)
├── bash/               # .bashrc (Starship, $BROWSER=edge, $EDITOR) & .bash_profile
├── xinit/              # .xinitrc (session xinitrc.d + exec i3)
├── i3/                 # config i3 + scripts/{screenshot,clippicker}
├── i3blocks/           # status bar interaktif + scripts/ (toggle popup & klik/scroll)
├── gtk/                # GTK3 & GTK4 Adwaita prefer-dark + Catppuccin Mocha CSS
├── browser/            # microsoft-edge-stable-flags.conf (VA-API/dark) & mimeapps.list
├── btop/               # btop.conf (vim_keys) & tema catppuccin_mocha.theme
├── fastfetch/          # config.jsonc (layout ringkas Catppuccin Mocha)
├── xorg/               # /etc/X11/xorg.conf.d/30-touchpad.conf
├── modprobe/           # /etc/modprobe.d/asus_wmi.conf (fnlock_default=N)
├── zram/               # /etc/systemd/zram-generator.conf (zstd)
├── TASKS.md            # Checklist setup & status aktual
└── docs/               # Dokumentasi detail tahap 01–04
```

---

## Fitur Utama

- **Tema & Font:** Seluruh komponen bertema **Catppuccin Mocha** (`i3`, `i3blocks`, `dmenu`, `alacritty`, `starship`, `dunst`, `gtk-3.0`/`gtk-4.0`, `btop`, `fastfetch`). **`JetBrainsMono Nerd Font`** hanya dipakai di terminal (`alacritty`) dan `i3bar` (`i3blocks`); titlebar `i3`, `dmenu`, `dunst`, `thunar`, dan browser memakai font default **`Sans` / `Adwaita Sans`**.
- **Browser & AI Coding:** `microsoft-edge-stable-bin` (default browser via `xdg-settings` & `mimeapps.list`, flags VA-API + dark mode) dan `antigravity-cli` (`agy`) otomatis di-bootstrap via `paru-bin` di `install.sh`.
- **Clipboard Persisten & Screenshot:** `clipmenud` disimpan di `~/.cache/clipmenu` (maks. **5.000 teks**) + cache gambar di `~/.cache/clip-images` (maks. **500 gambar**). Menu `Super + v` (`dmenu`) menampilkan riwayat teks sekaligus `screenshot:` / `image:` dan bisa di-scroll terus (`↑`/`↓`, `PageUp`/`PageDown`, `Ctrl+n`/`Ctrl+p`).
- **Vim Clipboard Terpadu:** Submodule `osiic/vim` memanfaatkan `+clipboard_provider` Vim 9.2 (`xsel`/`xclip`/`wl`/`mac`) sehingga `y`/`p` menyatu 2 arah dengan clipboard sistem tanpa perlu `gvim`.
- **File Manager & Automount:** `thunar` (floating & terpusat, mode gelap Catppuccin Mocha) lengkap dengan `gvfs`, `gvfs-mtp`, `thunar-volman`, dan `tumbler` untuk deteksi otomatis flashdisk & HP Android (MTP).
- **ASUS VivoBook X415KA Ready:** `30-touchpad.conf` (`Tapping`, `NaturalScrolling`, `DisableWhileTyping`), `asus_wmi.conf` (`fnlock_default=N` sehingga `F1–F5` aktif langsung tanpa tahan `Fn`), dan `brightnessctl -c backlight`.

---

## Keybind `i3` (`$mod` = tombol `Super / Windows`)

Navigasi bergaya Vim (`h / j / k / l`).

| Shortcut | Aksi | Keterangan |
| :--- | :--- | :--- |
| `Super + Enter` / `Super + t` | Buka terminal (`alacritty`) | — |
| `Super + b` | Buka browser (`microsoft-edge-stable`) | Default browser |
| `Super + e` | Buka file manager (`thunar`) | Floating & terpusat |
| `Super + Space` | Buka launcher (`dmenu`) | Ketik nama aplikasi lalu Enter |
| `Super + v` | Buka riwayat clipboard (`dmenu`) | Teks (5.000) & gambar/screenshot (500) |
| `Alt + Shift + s` | Menu screenshot (`maim` + `dmenu`) | Pilih Area/Layar Penuh → Clipboard saja atau File + Clipboard |
| `Print` | Screenshot layar penuh (`maim`) | Masuk clipboard, history, & `~/Pictures/Screenshots/` |
| `Super + Shift + q` | Tutup window yang aktif | Quit window |
| `Super + Shift + x` | Kunci layar (`i3lock`) | Layar Catppuccin Mocha base |
| `Super + h / j / k / l` | Pindah fokus kiri / bawah / atas / kanan | Bisa juga pakai tombol panah |
| `Super + Shift + h / j / k / l` | Geser posisi window aktif | Bisa juga pakai `Shift` + panah |
| `Super + Ctrl + h` | Split horizontal (kiri ↔ kanan) | Arah belah untuk window berikutnya |
| `Super + Ctrl + v` | Split vertical (atas ↕ bawah) | Arah belah untuk window berikutnya |
| `Super + Ctrl + e` | Toggle arah split | Membalik susunan kiri-kanan ↔ atas-bawah |
| `Super + Ctrl + s` / `w` | Layout `stacking` / `tabbed` | Bertumpuk / tab seperti browser |
| `Super + f` | Toggle fullscreen | Layar penuh window aktif |
| `Super + Shift + Space` | Toggle floating / tiling | Drag pakai `Super + Klik Kiri` |
| `Super + Ctrl + Space` | Ganti fokus tiling ↔ floating | — |
| `Super + a` | Fokus ke parent container | — |
| `Super + r` lalu `h / j / k / l` | Mode resize ukuran window | Tekan `Enter` atau `Esc` untuk keluar |
| `Super + 1..0` | Pindah ke workspace 1–10 | `0` = workspace 10 |
| `Super + Shift + 1..0` | Pindahkan window ke workspace 1–10 | — |
| `Super + Shift + c` | Reload konfigurasi `i3` | Muat ulang config ringan |
| `Super + Shift + r` | Restart `i3` in-place | Terapkan seluruh perubahan tanpa tutup aplikasi |
| `Super + Shift + e` | Keluar dari sesi `i3` | Muncul prompt konfirmasi |
| `F1` / `F2` / `F3` (`XF86Audio*`) | Mute / Vol Down / Vol Up | `wpctl` (`Fn + Esc` untuk toggle Fn-Lock ASUS) |
| `F4` / `F5` (`XF86MonBrightness*`) | Turunkan / Naikkan kecerahan | `brightnessctl -c backlight` (`+/- 5%`) |

---

## Status Bar Interaktif (`i3blocks`)

Urutan dari kiri ke kanan: `[suhu, cpu, ram, rom, kecerahan, volume, bluetooth, baterai, wifi, jam, arch]`.  
Semua popup membuka jendela **floating & terpusat** dan **klik kedua menutupnya kembali (toggle)**:

| Modul | Ikon | Klik Kiri | Klik Kanan / Scroll |
| :--- | :--- | :--- | :--- |
| **Suhu / CPU / RAM** | `` `󰍛` `` | Toggle `btop` | — |
| **ROM / Disk** | `󰉉` | Toggle `thunar` | — |
| **Kecerahan** | `󰃠` | Notifikasi `%` | Scroll: `+/- 5%` |
| **Volume** | `` / `` | Toggle mute (`wpctl`) | Klik kanan: toggle `pavucontrol` · Scroll: `+/- 5%` |
| **Bluetooth** | `󰂯` / `󰂱` / `󰂲` | Toggle `bluetui` | Klik kanan: toggle power on/off |
| **Baterai / AC** | `󰁹` / `󰚥` | Ganti power profile (`busctl`) | — |
| **Wi-Fi** | `󰖩` / `󰖪` | Toggle `nmtui` | — |
| **Jam** | `󰥔` | Toggle notifikasi kalender (`cal` + `dunst`) | — |
| **Launcher** | `󰣇` | Buka `dmenu_run` | — |

---

## Spesifikasi Hardware Teraudit (ASUS VivoBook X415KA)

| Komponen | Hasil Audit Aktual | Driver / Catatan Arch Linux |
| :--- | :--- | :--- |
| **Boot Mode** | UEFI, Secure Boot `disabled` | Dual-boot Windows + Arch Linux |
| **CPU** | Intel Celeron N4500 (2 Core / 2 Thread) | `intel-ucode` |
| **RAM** | 7.5 GiB (~8 GB DDR4) | `zram-generator` (`zstd`, `3.8 GiB`) |
| **GPU** | Intel JasperLake UHD Graphics (`8086:4e55`) | `i915` + `mesa` + `intel-media-driver` |
| **Wi-Fi** | Realtek RTL8821CE (`10ec:c821`) | `rtw88_8821ce` + `linux-firmware` |
| **Bluetooth** | IMC Networks (`13d3:3557`) | `bluez` + `bluez-utils` |
| **Audio** | Intel Jasper Lake HD Audio (`ALC897`) | `snd_hda_intel` + `pipewire` / `wireplumber` |
| **Touchpad** | `ASUE1301:00 04F3:3128 Touchpad` | `libinput` (`30-touchpad.conf`) |
| **Suspend** | `s2idle [deep]` | Mode **S3 (`deep`)** aktif |
| **Storage** | Kingston NVMe 238.5 GiB (`nvme0n1`) | `/` di `nvme0n1p6` (`80G`), `/boot` di `nvme0n1p4` (`500M`), swap di `nvme0n1p7` (`7.2G`) |

---

## Prinsip Setup (80/20) & Dokumentasi

1. Stabilitas dan responsivitas lebih diutamakan daripada *rice* visual berat (tanpa `picom`, tanpa display manager berat).
2. Setiap paket dan service punya fungsi jelas (`11` system unit & `4` user unit).
3. Konsumsi RAM rendah dan disk `/` minimal (`~5.7 GiB` terpakai).
4. Panduan detail: **[TASKS.md](TASKS.md)** · **[01-hardware-and-partitioning.md](docs/01-hardware-and-partitioning.md)** · **[02-base-installation-tasks.md](docs/02-base-installation-tasks.md)** · **[03-desktop-and-packages-tasks.md](docs/03-desktop-and-packages-tasks.md)** · **[04-customization-and-optimization-tasks.md](docs/04-customization-and-optimization-tasks.md)**.

- **Referensi Desain Awal:** [kurealnum/dotfiles](https://github.com/kurealnum/dotfiles) (diadaptasi dan disederhanakan; tidak dipakai mentah)
