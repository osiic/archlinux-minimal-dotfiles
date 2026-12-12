# 04 — Kustomisasi Rose Pine, Optimasi, & Pengujian Akhir (Tahap 7–11)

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
5. Pertahankan `XF86MonBrightnessUp` & `XF86MonBrightnessDown` dengan `brightnessctl`.
6. Terapkan palet warna **Rose Pine** pada border window `i3` dan `bar {}`.

### C. Skema Warna Rose Pine (Main Palette)
Gunakan palet resmi Rose Pine secara konsisten di `i3`, `i3blocks`, `alacritty.toml`, `rofi`, dan `dunst`:
- **Base:** `#191724`
- **Surface:** `#1f1d2e`
- **Overlay:** `#26233a`
- **Muted:** `#6e6a86`
- **Text:** `#e0def4`
- **Love:** `#eb6f92`
- **Gold:** `#f6c177`
- **Rose:** `#ebbcba`
- **Pine:** `#31748f`
- **Foam:** `#9ccfd8`
- **Iris:** `#c4a7e7`

### D. `alacritty` (`~/.config/alacritty/alacritty.toml`)
- Gunakan font `JetBrainsMono Nerd Font` ukuran `10.5` atau `11`.
- Matikan efek transparansi/blur agar ringan di Intel UHD Graphics Jasper Lake.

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
3. **Optimasi Firefox untuk Celeron N4500 (2C/2T):**
   - Pastikan hardware video acceleration VA-API aktif (`intel-media-driver`).
   - Hindari ekstensi browser yang berlebihan.

---

## 3. Checklist Pengujian Akhir (Tahap 10 & 11)

- [ ] **Konsumsi RAM Idle:** Jalankan `free -h` setelah boot ke `i3` (target jauh lebih rendah dari ~3.0 GiB baseline Mint XFCE).
- [ ] **Wi-Fi & Bluetooth:** Stabil terhubung dan kembali normal setelah `systemctl suspend`.
- [ ] **Audio (`ALC897`):** Output speaker, jack 3.5mm, dan mikrofon berfungsi via PipeWire.
- [ ] **Touchpad & Hotkey:** Tap-to-click, scroll, `Fn` brightness, dan tombol volume berfungsi.
- [ ] **Suspend (`deep`):** Tutup lid / `systemctl suspend` masuk ke S3 sleep dan bangun dengan mulus.
- [ ] **Dual-Boot:** Pastikan Windows Boot Manager masih bisa di-boot dari GRUB tanpa kendala.
