# 01 — Audit Hardware & Strategi Partisi Dual-Boot

Dokumen ini mencatat kondisi aktual `nvme0n1` pada **ASUS VivoBook X415KA** sebelum instalasi Arch Linux dimulai.

---

## 1. Layout Disk Aktual (`KINGSTON OM8PDP3256B-AB1` — 238.5 GiB)

| Partisi | Ukuran | Filesystem | Status / Fungsi | Tindakan Saat Instalasi |
| :--- | :--- | :--- | :--- | :--- |
| `/dev/nvme0n1p1` | `100M` | `vfat` (FAT32) | EFI System Partition (ESP) Windows (terpakai `37M`, sisa **`60M`**) | **JANGAN DIFORMAT.** Mount ke `/mnt/efi`. |
| `/dev/nvme0n1p2` | `16M` | — | Microsoft Reserved Partition (MSR) | **JANGAN DISENTUH.** |
| `/dev/nvme0n1p3` | `150G` | `ntfs` | Partisi Windows | **JANGAN DISENTUH.** |
| `/dev/nvme0n1p4` | `87.7G` | `ext4` | Partisi Linux Mint lama | **FORMAT (`mkfs.ext4`)** sebagai `/` Arch Linux. |
| `/dev/nvme0n1p5` | `642M` | `ntfs` | Windows Recovery Partition | **JANGAN DISENTUH.** |

---

## 2. Alasan Teknis Menggunakan GRUB + Mount `/efi`

Karena ESP bawaan Windows (`nvme0n1p1`) hanya berukuran **100 MiB** dengan sisa ruang **~60 MiB**:
- Jika memakai `systemd-boot` atau me-mount ESP langsung ke `/boot`, file `vmlinuz-linux` + `initramfs-linux.img` + `initramfs-linux-fallback.img` + `intel-ucode.img` akan melebihi `60 MiB` dan gagal update kernel.
- Dengan me-mount `nvme0n1p1` ke **`/efi`** dan memakai **GRUB**, folder `/boot` (kernel & initramfs) tetap berada di partisi `/` (`nvme0n1p4`, `87.7G`). Di dalam ESP `/efi` hanya tersimpan binary GRUB (`grubx64.efi`, < 1 MiB) bersama Windows Boot Manager.
- Pastikan membersihkan folder sisa distro lama di `/efi/EFI/` (misalnya `ubuntu` atau `linuxmint`) hanya setelah yakin tidak terpakai dan tanpa menyentuh `/efi/EFI/Microsoft` atau `/efi/EFI/Boot`.

---

## 3. Strategi Swap: `zram` (Tanpa Swap Partition / Swapfile)

- RAM terpasang adalah **7.5 GiB (~8 GB)**.
- Gunakan **`zram-generator`** (`zram` dengan kompresi `zstd`, ukuran ~4 GiB) agar:
  1. Tidak memakan ruang NVMe.
  2. Mengurangi *wear* pada SSD Kingston 256 GB.
  3. Memberi performa swap lebih cepat saat membuka banyak tab browser/dokumen.
