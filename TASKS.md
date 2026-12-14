# Master Task Checklist (AI Execution Guide)

Panduan ini disusun berurutan untuk dieksekusi **satu fase per waktu** oleh AI agent atau operator di atas sistem target (**ASUS VivoBook X415KA**).

> **Aturan Eksekusi untuk AI Agent:**
> - Jangan lewati verifikasi antar fase.
> - Jelaskan perintah yang bersifat destruktif (`mkfs`, partisi disk, edit GRUB) sebelum dijalankan.
> - Jangan menginstal paket tambahan di luar daftar tanpa alasan yang jelas.
> - Referensi desain desktop berasal dari `kurealnum/dotfiles`, **tetapi jangan salin konfigurasi mentah** (khususnya `xrandr` multi-monitor desktop, `kitty`, dan `xset s 0 0`).

---

## Fase A: Persiapan Partisi & Base System (Dari Arch Live ISO)
Detail teknis: [docs/01-hardware-and-partitioning.md](docs/01-hardware-and-partitioning.md) & [docs/02-base-installation-tasks.md](docs/02-base-installation-tasks.md)

- [x] Verifikasi boot mode UEFI (`ls /sys/firmware/efi/efivars`) di Live ISO.
- [x] Hubungkan jaringan & sinkronkan waktu sistem (`systemd-timesyncd` aktif).
- [x] Verifikasi layout disk `lsblk -f /dev/nvme0n1` — **`nvme0n1p3` (Windows)** dan **`nvme0n1p5` (Recovery)** tetap utuh.
- [x] Siapkan partisi Arch aktual: `nvme0n1p6` (`80G`, `ext4` sebagai `/`), `nvme0n1p4` (`500M`, `vfat` ESP terpisah sebagai `/boot`), dan `nvme0n1p7` (`7.2G`, `swap`).
- [x] Install paket base minimal (`base`, `linux`, `linux-firmware`, `intel-ucode`, `networkmanager`, `sudo`, `git`, `vim`, `base-devel`).
- [x] Generate `/etc/fstab` (`nvme0n1p6` -> `/` dan `nvme0n1p4` -> `/boot`).

---

## Fase B: Konfigurasi Sistem, Bootloader, Audio, & Power (`arch-chroot`)
Detail teknis: [docs/02-base-installation-tasks.md](docs/02-base-installation-tasks.md)

- [x] Set timezone (`Asia/Jakarta`), locale (`en_US.UTF-8`), hostname (`archlinux`), dan password `root`.
- [x] Buat user non-root (`developer`) dengan akses grup `wheel` (`sudo`).
- [x] Install & konfigurasi **GRUB** (`grub`, `efibootmgr`) ke `/boot` (`Boot0004* UEFI OS`).
- [ ] Install `os-prober`, aktifkan `GRUB_DISABLE_OS_PROBER=false` di `/etc/default/grub`, generate ulang `/boot/grub/grub.cfg`, dan verifikasi entry **Windows Boot Manager** muncul di menu GRUB *(opsional jika ingin pilih Windows lewat GRUB; entry UEFI `Boot0000` Windows masih ada)*.
- [x] Aktifkan `NetworkManager` (`systemctl enable NetworkManager`).
- [x] Install & konfigurasi **zram** (`zram-generator`, `/dev/zram0` `zstd` ~3.8 GiB).
- [x] Install **PipeWire** (`pipewire`, `pipewire-pulse`, `pipewire-alsa`, `wireplumber`) dan pastikan service user aktif.
- [x] Install **Bluetooth** (`bluez`, `bluez-utils`) dan aktifkan `bluetooth.service`.
- [x] Install power management (`power-profiles-daemon` sudah terpasang & `enabled`).
- [x] Boot masuk ke Arch Linux sebagai user `developer` dengan koneksi jaringan & zram aktif.

---

## Fase C: Instalasi Desktop Minimal (Xorg + i3)
Detail teknis: [docs/03-desktop-and-packages-tasks.md](docs/03-desktop-and-packages-tasks.md)

- [x] Install display server & window manager inti: `xorg-server`, `xorg-xinit`, `xorg-xinput`, `i3-wm`, `i3lock`, `i3status`, `dmenu`, `mesa`.
- [ ] Install komponen desktop pelengkap yang masih belum terpasang:
  - [x] Status bar interaktif: `i3blocks` sudah terpasang & dikonfigurasi (`[suhu, cpu, ram, rom, kecerahan, volume, bluetooth, baterai, wifi, jam]`).
  - [x] Utilitas status bar, screenshot, & clipboard terpasang: `bluetui`, `pavucontrol`, `dunst`, `libnotify`, `thunar`, `maim`, `xclip`, `clipmenu`.
  - [ ] Paket pelengkap lain: `xdg-utils`, `intel-media-driver`, `feh`.
- [x] Install aplikasi yang sudah dipakai saat ini: `alacritty`, `microsoft-edge-stable-bin` (pengganti `firefox`), `vim`, `btop`, `starship`, `tmux`, `paru`.
- [ ] Install `neovim` *(jika tetap ingin menggunakan `nvim` selain `vim`)*.
- [x] Install font: `ttf-jetbrains-mono-nerd`, `noto-fonts`, `noto-fonts-cjk`, `noto-fonts-emoji`.
- [x] Konfigurasi awal `~/.xinitrc` (`exec i3`) *(catatan: file masih default Xorg dan dimiliki `root:root`, perlu dirapikan ke dotfiles)*.
- [ ] Konfigurasi touchpad `libinput` (`/etc/X11/xorg.conf.d/30-touchpad.conf`) untuk *tap-to-click* & *natural scrolling* *(menggantikan `xinput set-prop 10 304 1` hardcoded di `i3/config`)*.
- [x] Uji masuk ke sesi `i3` (`startx`), buka `alacritty`, dan browser (`microsoft-edge-stable`).

---

## Fase D: Sinkronisasi Dotfiles, Kustomisasi Tema, Optimasi, & Pengujian Akhir
Detail teknis: [docs/04-customization-and-optimization-tasks.md](docs/04-customization-and-optimization-tasks.md)

- [x] **Langkah 1 — Fondasi `~/.dotfiles`, Stow, & Alur SSH:**
  - [x] Pindahkan repo ke `~/.dotfiles` dan rapikan struktur awal (`sync.sh`, `.gitignore`, dokumentasi **Catppuccin Mocha**).
  - [x] Install GNU Stow (`stow` `2.4.1-1` terpasang).
  - [x] Pisahkan total dari `~/.ssh` agar `~/.dotfiles` bersifat general & bisa di-clone via HTTPS tanpa SSH key.
- [x] **Langkah 2 — Integrasi Sub-repo (`alacritty`, `starship`, `vim`, `dunst`):**
  - [x] Jadikan `osiic/alacritty`, `osiic/starship`, `osiic/vim`, dan `osiic/dunst` sebagai Git submodules (URL HTTPS publik) di `~/.dotfiles/submodules/` dan symlink via `stow` (`sync.sh`).
- [x] **Langkah 3 — Shell & X11 (`bash`, `xinit` + rapikan `starship`):**
  - [x] Rapikan `submodules/starship/install.sh` & `README.md` (`osiic/starship`, `--config-only`, fix `.zshrc`/`.bashrc` init).
  - [x] Buat Stow package `bash` (`.bashrc` mengaktifkan `eval "$(starship init bash)"`, `.bash_profile`) dan `xinit` (`.xinitrc` menjalankan `exec i3`), lalu sync via `sync.sh`.
  - [x] Rapikan `~/.bashrc` (aktifkan `eval "$(starship init bash)"`), `~/.xinitrc`, dan biarkan konfigurasi Git user diatur terpisah oleh masing-masing pengguna.
- [ ] **Langkah 4 — Desktop Core (`i3`, input, kecerahan, suara, screenshot, notifikasi, file manager):**
  - [x] Pindahkan & adaptasi `~/.config/i3/config` ke `~/.dotfiles/i3/` (tema **Catppuccin Mocha**, `dmenu` Catppuccin Mocha, `wpctl` audio, tanpa `rofi`) dan sync via `stow`.
  - [ ] Touchpad & keyboard: siapkan `xorg/etc/X11/xorg.conf.d/30-touchpad.conf` (sudah di repo + `install.sh`; tinggal copy ke `/etc/X11/xorg.conf.d/30-touchpad.conf`), `00-keyboard.conf` (`us`, `terminate:ctrl_alt_bksp`) terverifikasi, dan fallback `xinput` di `i3/config` sudah dihapus.
  - [x] Kecerahan (`brightnessctl` + keybind `XF86MonBrightness*` + `modprobe/etc/modprobe.d/asus_wmi.conf`), suara (`wpctl`), dan status bar interaktif (`i3blocks` Catppuccin Mocha dengan aksi klik untuk `btop`, `bluetui`, `nmtui`, `pavucontrol`, `thunar`, `cal`+`dunst`, `power-profiles-daemon`).
  - [x] Screenshot (`maim` + `xclip` + `Alt+Shift+s` / `Print`), clipboard (`clipmenu` + `clippicker` gambar/teks di `Super+v`), & notifikasi (`dunst` tema **Catppuccin Mocha**).
  - [x] File manager (`thunar`) + tema GTK3/GTK4 **Catppuccin Mocha** (`gtk-3.0`, `gtk-4.0`) sudah disiapkan & di-stow.
  - [x] Microsoft Edge (`microsoft-edge-stable-flags.conf`, `mimeapps.list` default browser, `$BROWSER`) + `antigravity-cli` sudah dimasukkan langsung ke `install.sh` (dengan auto-bootstrap `paru-bin`).
  - [ ] Automount USB/HP di `thunar` (`gvfs`, `gvfs-mtp`, `thunar-volman`, `tumbler`) & `xdg-utils` + `intel-media-driver` (jika belum diinstall di mesin ini).
- [x] **Langkah 5 — Editor & Monitor (`vim`, `btop`, `fastfetch`):**
  - [x] `vim` (`~/.vimrc`) sudah terpasang & tersinkron via submodule `osiic/vim`.
  - [x] Konfigurasi `btop` (tema **Catppuccin Mocha** + `vim_keys = true`) & `fastfetch` (layout ringkas **Catppuccin Mocha**), lalu sync via `sync.sh`.
- [x] **Langkah 6 — Bootstrap Installer Terpadu (`install.sh`):**
  - [x] Buat `install.sh` terpadu (general tanpa SSH: paket Arch inti + AUR opsional `paru`, `git submodule update --init --recursive`, backup otomatis, `sync.sh`, enable services). *(Akan terus diperbarui saat paket di Langkah 4 bertambah.)*
- [ ] Evaluasi `picom`: **jangan pasang** jika tidak ada *screen tearing* atau artefak visual yang mengganggu.
- [ ] Audit `systemctl --user` dan `systemctl list-unit-files --state=enabled` — matikan service yang tidak perlu.
- [ ] Uji fungsi hardware penuh:
  - [ ] Wi-Fi (`rtw88_8821ce`) stabil setelah reboot & setelah suspend.
  - [ ] Audio (`ALC897` via PipeWire) & tombol volume berfungsi.
  - [ ] Brightness (`Fn` / `brightnessctl`) berfungsi.
  - [ ] Touchpad & keyboard berfungsi.
  - [ ] Suspend (`systemctl suspend`, mode `deep`) & resume berjalan normal tanpa freeze.
- [ ] Catat penggunaan RAM saat idle (`free -h`) dan waktu boot final (`systemd-analyze` saat ini: `14.774s` total).
