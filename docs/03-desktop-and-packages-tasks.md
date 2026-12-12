# 03 — Paket Desktop Minimal & Pemetaan Adaptasi (Tahap 6)

Daftar paket di bawah ini dipilih secara ketat berdasarkan prinsip **Minimal components, maximum usability** dan kebutuhan penggunaan harian (browsing, Google Docs, PDF, belajar, coding ringan, terminal, Git).

---

## 1. Daftar Paket Minimal (Official Arch Repos)

### A. Display Server, GPU, & Window Manager
| Paket | Fungsi | Catatan |
| :--- | :--- | :--- |
| `xorg-server` | Display server X11 | — |
| `xorg-xinit` | Menjalankan sesi `startx` (`~/.xinitrc`) | Tanpa Display Manager berat |
| `xorg-xinput` | Pengaturan touchpad/input runtime | — |
| `mesa` | Driver userspace OpenGL/Vulkan Intel `i915` | Wajib untuk akselerasi GUI & Firefox |
| `intel-media-driver` | Hardware video decoding (VA-API) Jasper Lake | Meringankan CPU N4500 saat putar video |
| `i3-wm` | Tiling window manager | Ringan, stabil |
| `i3blocks` | Status bar ringan berbasis skrip | — |
| `i3lock` | Screen locker | — |
| `xss-lock` | Auto-lock saat suspend / idle | — |
| `dex` | XDG autostart (opsional jika diperlukan) | — |

### B. Aplikasi Inti & Utilitas
| Paket | Fungsi | Catatan |
| :--- | :--- | :--- |
| `alacritty` | Terminal emulator (GPU-accelerated) | Menggantikan `kitty` |
| `rofi` | Application launcher & power menu | — |
| `dunst` | Notification daemon ringan | — |
| `libnotify` | Utilitas `notify-send` untuk `dunst` | — |
| `feh` | Wallpaper setter & image viewer ringan | — |
| `thunar` | File manager grafis ringan | Tambah `gvfs` hanya jika butuh automount USB |
| `firefox` | Web browser utama | — |
| `brightnessctl` | Kontrol kecerahan layar laptop | — |
| `pavucontrol` | GUI pengatur audio PipeWire (opsional) | Alternatif CLI: `wpctl` |

### C. Font & Tema
| Paket | Fungsi | Catatan |
| :--- | :--- | :--- |
| `ttf-jetbrains-mono-nerd` | Font utama terminal, bar, & UI | Mencakup ikon Nerd Font |
| `noto-fonts` | Fallback font web (Firefox / Google Docs) | Agar teks tidak kotak-kotak |

> **Display Manager (Opsional):**
> Untuk konsumsi RAM paling rendah, jalankan `startx` langsung dari tty atau auto-login tty. Jika teman membutuhkan layar login grafis, gunakan `ly` (TUI display manager sangat ringan) — hindari GDM/SDDM/LightDM+Webkit.

---

## 2. Pemetaan Adaptasi dari Repo Referensi (`kurealnum/dotfiles`)

| Komponen di Repo Referensi | Keputusan | Alasan |
| :--- | :--- | :--- |
| `kitty` | **Ganti → `alacritty`** | Lebih sederhana dan sesuai rencana kustomisasi |
| `i3` + `i3blocks` | **Pertahankan & Sederhanakan** | Hapus `xrandr` 3-monitor desktop (`DP-0`, `DP-2`, `DP-4`), hapus `xset s 0 0` |
| `rofi` | **Pertahankan** | Ringan dan cepat sebagai launcher |
| `dunst` | **Pertahankan** | Notifikasi minimal |
| `feh` | **Pertahankan** | Wallpaper ringan |
| `picom` | **Opsional (Tunda)** | Jangan dipasang dulu; hanya pasang jika terjadi *screen tearing* di N4500 |
| `redshift` | **Buang** | Kurangi background process jika tidak diminta |
| `starship` | **Opsional (Tunda)** | Prompt `bash` standar jauh lebih ringan dan cepat |
| `nnn` | **Ganti → `thunar`** | Pengguna lebih nyaman dengan file manager grafis ringan |
| `flameshot` | **Opsional** | Pasang hanya jika butuh screenshot anotasi; alternatif lebih ringan: `maim` + `xclip` |
| `zathura` | **Opsional** | Pasang hanya jika tidak ingin membaca PDF langsung di Firefox |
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
