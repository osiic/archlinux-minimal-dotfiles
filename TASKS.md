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

- [ ] Verifikasi boot mode UEFI (`ls /sys/firmware/efi/efivars`) di Live ISO.
- [ ] Hubungkan Wi-Fi via `iwctl` (cek interface `wlan0` / driver `rtw88_8821ce`).
- [ ] Sinkronkan waktu sistem (`timedatectl set-ntp true`).
- [ ] Verifikasi ulang layout disk `lsblk -f /dev/nvme0n1` — pastikan **`nvme0n1p3` (Windows)** dan **`nvme0n1p5` (Recovery)** tidak disentuh.
- [ ] Format **hanya** `nvme0n1p4` sebagai `ext4` (`mkfs.ext4`), lalu mount ke `/mnt`.
- [ ] Mount `nvme0n1p1` (ESP `100M`) ke `/mnt/efi` (**bukan** `/mnt/boot`).
- [ ] Jalankan `pacstrap -K /mnt` dengan paket base minimal (`base`, `linux`, `linux-firmware`, `intel-ucode`, `networkmanager`, `sudo`, `git`, `nano` atau `vim`).
- [ ] Generate `/mnt/etc/fstab` (`genfstab -U /mnt >> /mnt/etc/fstab`).

---

## Fase B: Konfigurasi Sistem, Bootloader, Audio, & Power (`arch-chroot`)
Detail teknis: [docs/02-base-installation-tasks.md](docs/02-base-installation-tasks.md)

- [ ] Set timezone (`Asia/Jakarta`), hardware clock (`hwclock --systohc`), locale (`en_US.UTF-8`), hostname, dan password `root`.
- [ ] Buat user non-root dengan akses `wheel` dan aktifkan `%wheel` di `visudo`.
- [ ] Install & konfigurasi **GRUB** (`grub`, `efibootmgr`, `os-prober`) dengan `--efi-directory=/efi`.
- [ ] Aktifkan `GRUB_DISABLE_OS_PROBER=false` dan generate `/boot/grub/grub.cfg`, lalu verifikasi entry **Windows Boot Manager** terdeteksi.
- [ ] Aktifkan `NetworkManager` (`systemctl enable NetworkManager`).
- [ ] Install & konfigurasi **zram** (`zram-generator`) dengan ukuran `min(ram / 2, 4096)` atau `4G` (`zstd`).
- [ ] Install **PipeWire** (`pipewire`, `pipewire-pulse`, `pipewire-alsa`, `wireplumber`).
- [ ] Install **Bluetooth** (`bluez`, `bluez-utils`) dan aktifkan `bluetooth.service` (hanya jika Bluetooth dipakai).
- [ ] Install power management ringan (`tlp` atau `power-profiles-daemon` — pilih salah satu) + `thermald` (opsional jika suhu CPU tinggi).
- [ ] Keluar chroot, `umount -R /mnt`, reboot, dan uji boot masuk ke Arch Linux + Windows Boot Manager.

---

## Fase C: Instalasi Desktop Minimal (Xorg + i3)
Detail teknis: [docs/03-desktop-and-packages-tasks.md](docs/03-desktop-and-packages-tasks.md)

- [ ] Install display server & window manager: `xorg-server`, `xorg-xinit`, `xorg-xinput`, `i3-wm`, `i3blocks`, `i3lock`, `xss-lock`, `dex`.
- [ ] Install aplikasi inti: `alacritty`, `rofi`, `dunst`, `libnotify`, `feh`, `thunar`, `firefox`, `brightnessctl`, `mesa`.
- [ ] Install font & tema: `ttf-jetbrains-mono-nerd`, tema GTK Rose Pine (`lxappearance` opsional untuk set awal lalu bisa dilepas atau dibiarkan).
- [ ] Konfigurasi `.xinitrc` (`exec i3`) atau display manager sangat ringan (`ly` / auto-login tty — pilih yang paling minim overhead).
- [ ] Konfigurasi touchpad `libinput` (`/etc/X11/xorg.conf.d/30-touchpad.conf`) untuk *tap-to-click* & *natural scrolling* (jika diinginkan).
- [ ] Uji masuk ke sesi `i3` (`startx`), buka `alacritty`, `rofi`, dan `firefox`.

---

## Fase D: Adaptasi Dotfiles (Rose Pine), Optimasi, & Pengujian Akhir
Detail teknis: [docs/04-customization-and-optimization-tasks.md](docs/04-customization-and-optimization-tasks.md)

- [ ] Adaptasi `~/.config/i3/config` untuk layar laptop tunggal (hapus konfigurasi multi-monitor `DP-0/DP-2/DP-4`, ganti `kitty` → `alacritty`, aktifkan keybind audio `wpctl` & `brightnessctl`).
- [ ] Terapkan skema warna **Rose Pine** pada `i3`, `i3blocks`, `alacritty`, `rofi`, `dunst`, dan GTK.
- [ ] Evaluasi `picom`: **jangan pasang** jika tidak ada *screen tearing* atau artefak visual yang mengganggu.
- [ ] Konfigurasi `Bash` (`.bashrc`) yang bersih dan ringan.
- [ ] Audit `systemctl --user` dan `systemctl list-unit-files --state=enabled` — matikan service yang tidak perlu.
- [ ] Uji fungsi hardware penuh:
  - [ ] Wi-Fi (`rtw88_8821ce`) stabil setelah reboot & setelah suspend.
  - [ ] Audio (`ALC897` via PipeWire) & tombol volume berfungsi.
  - [ ] Brightness (`Fn` / `brightnessctl`) berfungsi.
  - [ ] Touchpad & keyboard berfungsi.
  - [ ] Suspend (`systemctl suspend`, mode `deep`) & resume berjalan normal tanpa freeze.
- [ ] Catat penggunaan RAM saat idle (`free -h`) dan waktu boot (`systemd-analyze`) sebagai baseline akhir.
