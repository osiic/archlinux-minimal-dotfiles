# 03 — Paket Desktop Minimal & Pemetaan Adaptasi (Tahap 6)

Daftar paket di bawah ini dipilih secara ketat berdasarkan prinsip **Minimal components, maximum usability** dan kebutuhan penggunaan harian (browsing, Google Docs, PDF, belajar, coding ringan, terminal, Git).

---

## 1. Daftar Paket Minimal (Official Arch Repos)

### A. Display Server, GPU, & Window Manager
| Paket | Fungsi | Status & Catatan |
| :--- | :--- | :--- |
| `xorg-server` | Display server X11 | **[Sudah]** Terpasang |
| `xorg-xinit` | Menjalankan sesi `startx` (`~/.xinitrc`) | **[Sudah]** Terpasang |
| `xorg-xinput` | Pengaturan touchpad/input runtime | **[Sudah]** Terpasang |
| `mesa` | Driver userspace OpenGL/Vulkan Intel `i915` | **[Sudah]** Terpasang (wajib akselerasi GUI) |
| `intel-media-driver` | Hardware video decoding (VA-API) Jasper Lake | **[Sudah]** Terpasang |
| `i3-wm` | Tiling window manager | **[Sudah]** Terpasang |
| `i3blocks` | Status bar ringan berbasis skrip (interaktif klik/scroll) | **[Sudah]** Terpasang & dikonfigurasi via Stow |
| `i3lock` | Screen locker | **[Sudah]** Terpasang |
| `xss-lock` | Auto-lock saat suspend / idle | **[Belum]** Opsional (saat ini manual lock via `$mod+Shift+x` `i3lock`) |
| `dex` | XDG autostart | **[Belum]** Opsional (tidak dipakai agar sesi minimal) |

### B. Aplikasi Inti, Editor, & Utilitas
| Paket | Fungsi | Status & Catatan |
| :--- | :--- | :--- |
| `alacritty` | Terminal emulator (GPU-accelerated) | **[Sudah]** Terpasang + ada sub-repo `osiic/alacritty` |
| `microsoft-edge-stable-bin` | Web browser utama (AUR via `paru`) | **[Sudah]** Terpasang + flags VA-API/dark & `mimeapps.list` |
| `antigravity-cli` | AI coding CLI companion (`agy`, AUR via `paru`) | **[Sudah]** Terpasang + otomatis di `install.sh` |
| `xdg-utils` | `xdg-open` & `xdg-settings` untuk default browser | **[Sudah]** Terpasang (`microsoft-edge.desktop`) |
| `vim` | Text editor terminal utama | **[Sudah]** Terpasang + sub-repo `osiic/vim` |
| `neovim` (`nvim`) | Text editor modern | **[Belum]** Opsional (editor utama saat ini `vim`) |
| `btop` | System resource monitor | **[Sudah]** Terpasang + tema Catppuccin Mocha via Stow |
| `fastfetch` | System info ringkas di terminal | **[Sudah]** Terpasang + config Catppuccin Mocha via Stow |
| `starship` | Shell prompt cepat & modular | **[Sudah]** Terpasang + sub-repo `osiic/starship` (aktif di `.bashrc`) |
| `dmenu` | Application launcher ringan | **[Sudah]** Dipilih sebagai launcher utama (menggantikan `rofi`) |
| `clipmenu` | Riwayat clipboard berbasis `dmenu` (`Super+v`) | **[Sudah]** Terpasang (~14 KiB, pakai `clipnotify`) |
| `dunst` | Notification daemon ringan | **[Sudah]** Terpasang + sub-repo `osiic/dunst` (Catppuccin Mocha) |
| `libnotify` | Utilitas `notify-send` untuk `dunst` | **[Sudah]** Terpasang |
| `maim` + `xclip` | Screenshot ringan & clipboard (`Alt+Shift+s`) | **[Sudah]** Terpasang |
| `feh` | Wallpaper setter & image viewer ringan | **[Belum]** — |
| `thunar` (+ `gvfs`, `gvfs-mtp`, `thunar-volman`, `tumbler`) | File manager grafis ringan + automount USB/HP | **[Sudah]** Terpasang + tema Catppuccin Mocha |
| `brightnessctl` | Kontrol kecerahan layar laptop | **[Sudah]** Terpasang + `i3blocks` & `i3` |
| `pavucontrol` | GUI pengatur audio PipeWire | **[Sudah]** Terpasang (klik kanan volume `i3blocks`) |
| `bluetui` | TUI pengatur Bluetooth | **[Sudah]** Terpasang (klik kiri bluetooth `i3blocks`) |

### C. Font & Tema
| Paket | Fungsi | Status & Catatan |
| :--- | :--- | :--- |
| `ttf-jetbrains-mono-nerd` | Font terminal (`alacritty`) & ikon `i3bar` (`i3blocks`) | **[Sudah]** Terpasang (UI lain pakai default `Sans`) |
| `noto-fonts` (+ `cjk` / `emoji`) | Fallback font web (Edge / Google Docs) | **[Sudah]** Terpasang |

> **Display Manager (Opsional):**
> Untuk konsumsi RAM paling rendah, jalankan `startx` langsung dari tty atau auto-login tty. Jika teman membutuhkan layar login grafis, gunakan `ly` (TUI display manager sangat ringan) — hindari GDM/SDDM/LightDM+Webkit.

---

## 2. Pemetaan Adaptasi dari Repo Referensi (`kurealnum/dotfiles`)

| Komponen di Repo Referensi | Keputusan | Alasan |
| :--- | :--- | :--- |
| `kitty` | **Ganti → `alacritty`** | Lebih sederhana dan sesuai rencana kustomisasi |
| `i3` + `i3blocks` | **Pertahankan & Sederhanakan** | Hapus `xrandr` 3-monitor desktop (`DP-0`, `DP-2`, `DP-4`), hapus `xset s 0 0` |
| `rofi` | **Ganti → `dmenu`** | Sudah terpasang dan lebih minimal sesuai preferensi pengguna |
| `dunst` | **Pertahankan** | Notifikasi minimal |
| `feh` | **Pertahankan** | Wallpaper ringan |
| `picom` | **Opsional (Tunda)** | Jangan dipasang dulu; hanya pasang jika terjadi *screen tearing* di N4500 |
| `redshift` | **Buang** | Kurangi background process jika tidak diminta |
| `starship` | **Dipakai (Sub-repo)** | Sudah terpasang dan punya repo `osiic/starship` |
| `nnn` | **Ganti → `thunar`** | Pengguna lebih nyaman dengan file manager grafis ringan |
| `flameshot` | **Opsional** | Pasang hanya jika butuh screenshot anotasi; alternatif lebih ringan: `maim` + `xclip` |
| `zathura` | **Opsional** | Pasang hanya jika tidak ingin membaca PDF langsung di browser (Edge) |
| `sysmaintenance.sh` | **Buang** | Gunakan manajemen paket manual/terkontrol agar aman |

---

## 3. Konfigurasi Dasar Touchpad (X11 `libinput`)

Buat file `/etc/X11/xorg.conf.d/30-touchpad.conf` agar *tap-to-click* dan *natural scrolling* aktif secara konsisten:

```text
Section "InputClass"
    Identifier "touchpad"
    Driver "libinput"
    MatchIsTouchpad "on"
    Option "Tapping" "on"
    Option "NaturalScrolling" "true"
EndSection
```
