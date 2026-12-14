# 02 — Task Instalasi Base System, Bootloader, Audio, & Power (Tahap 4 & 5)

Acuan utama: [ArchWiki — Installation guide](https://wiki.archlinux.org/title/Installation_guide).

> **Status Aktual di Sistem:**
> - **Sudah selesai:** Base Arch (`nvme0n1p6` `/`, `nvme0n1p4` `/boot`), `Asia/Jakarta`, `en_US.UTF-8`, user `developer` (`wheel`), `NetworkManager`, `zram-generator` (`zstd` 3.8G), `PipeWire` (`pipewire`, `pipewire-pulse`, `pipewire-alsa`, `wireplumber`), `bluez` (`bluetooth.service`), dan `power-profiles-daemon`.
> - **Belum selesai:** `os-prober` & `GRUB_DISABLE_OS_PROBER=false` di `/etc/default/grub` (jika ingin mendeteksi Windows Boot Manager di menu GRUB).

---

## 1. Persiapan di Arch Live ISO

1. **Verifikasi UEFI:**
   ```bash
   ls /sys/firmware/efi/efivars
   ```
2. **Koneksi Wi-Fi via `iwctl`:**
   - Cek interface wireless (`device list` di prompt `iwctl`), lalu koneksikan ke SSID.
   - Uji koneksi dengan `ping -c 3 archlinux.org`.
3. **Sinkronisasi Jam Sistem:**
   ```bash
   timedatectl set-ntp true
   ```
4. **Cek & Mount Partisi Target:**
   - **PERINGATAN (Destruktif):** Pastikan hanya `/dev/nvme0n1p4` yang diformat. Verifikasi ulang dengan `lsblk -f /dev/nvme0n1` sebelum menjalankan `mkfs.ext4`.
   ```bash
   mkfs.ext4 -L arch_root /dev/nvme0n1p4
   mount /dev/nvme0n1p4 /mnt
   mount --mkdir /dev/nvme0n1p1 /mnt/efi
   ```

---

## 2. `pacstrap` Paket Base Minimal

Instal hanya paket inti yang dibutuhkan oleh ASUS X415KA:

```bash
pacstrap -K /mnt \
  base linux linux-firmware intel-ucode \
  networkmanager sudo git nano \
  grub efibootmgr os-prober \
  zram-generator
```

> **Catatan:**
> - `linux-firmware` mencakup firmware untuk Realtek `RTL8821CE` (`rtw88_8821ce`) dan Intel Jasper Lake.
> - `intel-ucode` wajib untuk Intel Celeron N4500.
> - Jangan pasang `base-devel` dulu kecuali nanti perlu build paket AUR (bisa diinstal menyusul jika diperlukan).

Generate `fstab`:
```bash
genfstab -U /mnt >> /mnt/etc/fstab
```
Verifikasi isi `/mnt/etc/fstab` memastikan hanya `nvme0n1p4` (`/`) dan `nvme0n1p1` (`/efi`) yang terdaftar.

---

## 3. Konfigurasi di Dalam `arch-chroot /mnt`

1. **Timezone & Clock:**
   ```bash
   ln -sf /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
   hwclock --systohc
   ```
2. **Locale & Hostname:**
   - Uncomment `en_US.UTF-8 UTF-8` di `/etc/locale.gen`, jalankan `locale-gen`.
   - Set `/etc/locale.conf`: `LANG=en_US.UTF-8`.
   - Set `/etc/hostname` (misalnya `x415ka-arch`).
3. **User & Sudo:**
   - Set password `root` (`passwd`).
   - Buat user reguler (misal `useradd -m -G wheel -s /bin/bash <username>`), set passwordnya.
   - Aktifkan `%wheel ALL=(ALL:ALL) ALL` melalui `EDITOR=nano visudo`.
4. **Bootloader GRUB (Dual-Boot Windows + Arch):**
   - Edit `/etc/default/grub` dan pastikan baris berikut aktif:
     `GRUB_DISABLE_OS_PROBER=false`
   - Install GRUB ke `/efi`:
     ```bash
     grub-install --target=x86_64-efi --efi-directory=/efi --bootloader-id=ARCH
     grub-mkconfig -o /boot/grub/grub.cfg
     ```
   - **Verifikasi:** Pastikan output `grub-mkconfig` menampilkan `Found Windows Boot Manager on /dev/nvme0n1p1@/EFI/Microsoft/Boot/bootmgfw.efi`.
5. **Jaringan:**
   ```bash
   systemctl enable NetworkManager
   ```
6. **Swap via `zram-generator`:**
   - Buat `/etc/systemd/zram-generator.conf`:
     ```ini
     [zram0]
     zram-size = ram / 2
     compression-algorithm = zstd
     ```
7. **Audio (PipeWire) & Bluetooth:**
   ```bash
   pacman -S --noconfirm pipewire pipewire-pulse pipewire-alsa wireplumber
   ```
   - Jika Bluetooth dibutuhkan:
     ```bash
     pacman -S --noconfirm bluez bluez-utils
     systemctl enable bluetooth
     ```
8. **Power Management (Pilih satu):**
   - Rekomendasi minimal untuk laptop Intel: `tlp` (`pacman -S tlp && systemctl enable tlp`), **atau** `power-profiles-daemon` jika ingin switching profile sederhana. Jangan jalankan keduanya bersamaan.

---

## 4. Uji Boot Pertama
- Keluar chroot (`exit`), `umount -R /mnt`, lalu `reboot`.
- Pastikan menu GRUB menampilkan **Arch Linux** dan **Windows Boot Manager**.
- Login ke Arch sebagai user reguler, verifikasi Wi-Fi (`nmcli device wifi list`), `zramctl`, dan `free -h`.
