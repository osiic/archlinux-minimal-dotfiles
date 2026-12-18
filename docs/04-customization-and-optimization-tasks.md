# 04 — Kustomisasi Tema, Sinkronisasi Dotfiles, Optimasi, & Pengujian Akhir (Tahap 7–11)

---

## 1. Adaptasi Konfigurasi (Tahap 7 & 8)

### A. `~/.xinitrc`
Pastikan DBus/environment session berjalan rapi:
```bash
#!/bin/sh
[ -f /etc/X11/xinit/xinitrc.d/50-systemd-user.sh ] && . /etc/X11/xinit/xinitrc.d/50-systemd-user.sh
exec i3
```

### B. `~/.config/i3/config`
Hal-hal yang wajib disesuaikan dari referensi `kurealnum/dotfiles`:
1. **Hapus** perintah `xrandr` hardcoded (`DP-4`, `DP-2`, `DP-0`).
2. **Hapus** `exec_always --no-startup-id xset s 0 0` agar fitur hemat daya layar laptop tetap bekerja.
3. Ganti keybind terminal menjadi `alacritty`.
4. Gunakan `wpctl` (WirePlumber / PipeWire) untuk kontrol volume:
   - `XF86AudioRaiseVolume`: `wpctl set-volume -l 1.0 @DEFAULT_AUDIO_SINK@ 5%+`
   - `XF86AudioLowerVolume`: `wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-`
   - `XF86AudioMute`: `wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle`
   - `XF86AudioMicMute`: `wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle`
5. Pertahankan `XF86MonBrightnessUp` & `XF86MonBrightnessDown` dengan `brightnessctl -c backlight`.
6. Terapkan palet warna **Catppuccin Mocha** pada border window `i3` dan `bar {}`.
7. Hapus `xinput set-prop 10 304 1` hardcoded setelah `/etc/X11/xorg.conf.d/30-touchpad.conf` aktif.
8. Keybind utama disesuaikan: `Super+Enter`/`Super+t` (terminal), `Super+b` (Edge), `Super+e` (Thunar), `Super+Space` (`dmenu`), `Super+Ctrl+Space` (`focus mode_toggle`), `Super+Ctrl+h/v/s/w/e` (split/layout), `Super+v` (clipboard persisten 5.000 teks / 500 gambar), `Alt+Shift+s` (menu screenshot).

### C. Skema Warna & Font: Catppuccin Mocha
Seluruh komponen (`i3`, `i3blocks`, `dmenu`, `alacritty`, `starship`, `dunst`, `gtk`, `btop`, `fastfetch`, `vim`) diseragamkan memakai **Catppuccin Mocha**. **`JetBrainsMono Nerd Font`** hanya digunakan pada terminal (`alacritty`) dan `bar {}` (`i3blocks`), sedangkan titlebar `i3`, `dmenu`, `dunst`, GTK/Thunar, dan browser memakai default **`Sans` / `Adwaita Sans`**:
- **Base / Mantle / Crust:** `#1e1e2e` / `#181825` / `#11111b`
- **Surface0 / Surface1 / Overlay0:** `#313244` / `#45475a` / `#6c7086`
- **Text / Subtext0:** `#cdd6f4` / `#a6adc8`
- **Red / Peach / Yellow / Green / Teal / Blue / Mauve / Lavender:** `#f38ba8` / `#fab387` / `#f9e2af` / `#a6e3a1` / `#94e2d5` / `#89b4fa` / `#cba6f7` / `#b4befe`

### D. Arsitektur Modular (`~/.dotfiles` + GNU Stow + Submodules)
- **General & Tanpa Dependensi SSH:** `~/.dotfiles` memakai URL HTTPS untuk submodules agar bisa di-clone dan dipakai siapa saja tanpa SSH key maupun repo private. (Setup `~/.ssh` pribadi & Git identity tetap dikelola terpisah oleh masing-masing pengguna.)
- **Submodules (`~/.dotfiles/submodules/`):** `osiic/alacritty`, `osiic/starship`, `osiic/vim`, `osiic/dunst`, di-symlink dengan `stow` dan filter `--ignore`.
- **Stow Packages (`~/.dotfiles/<pkg>/`):** `bash`, `xinit`, `i3`, `i3blocks`, `gtk`, `browser`, `btop`, `fastfetch`.

---

## 2. Optimasi Performa & Background Services (Tahap 9)

1. **Audit Systemd Services:**
   - Cek service aktif: `systemctl list-unit-files --state=enabled`
   - Cek waktu boot: `systemd-analyze` & `systemd-analyze blame`
   - Pastikan tidak ada service berat yang tidak terpakai.
2. **Stabilitas Wi-Fi `rtw88_8821ce` (Jika diperlukan):**
   - Uji Wi-Fi setelah resume dari suspend. Jika koneksi sering putus atau lambat akibat PCIe ASPM power saving pada chip Realtek `8821ce`, tambahkan opsi modul kernel di `/etc/modprobe.d/rtw88.conf`:
     ```text
     options rtw88_pci disable_aspm=y
     ```
     *(Hanya terapkan jika memang terbukti ada masalah stabilitas saat pengujian.)*
3. **Optimasi Microsoft Edge untuk Celeron N4500 (2C/2T):**
   - Pastikan hardware video acceleration VA-API aktif (`intel-media-driver`).
   - Hindari ekstensi browser dan tab background yang berlebihan.

---

## 3. Checklist Pengujian Akhir (Tahap 10 & 11)

- [x] **Konsumsi RAM & Swap:** Baseline teraudit `free -h` ~2.5 GiB terpakai (dengan Edge + terminal aktif) dan `zram0` `zstd` 3.8 GiB aktif.
- [x] **Wi-Fi & Bluetooth:** Stabil terhubung dan kembali normal setelah `systemctl suspend`.
- [x] **Audio (`ALC897`):** Output speaker, jack 3.5mm, dan mikrofon berfungsi via PipeWire.
- [x] **Touchpad & Hotkey:** Tap-to-click, scroll, `Fn` brightness, dan tombol volume berfungsi.
- [x] **Suspend (`deep`):** Tutup lid / `systemctl suspend` masuk ke S3 sleep dan bangun dengan mulus.
- [x] **Dual-Boot:** Pastikan Windows Boot Manager masih bisa di-boot (lewat UEFI boot menu atau GRUB setelah `os-prober` aktif).
