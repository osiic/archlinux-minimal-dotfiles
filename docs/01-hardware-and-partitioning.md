# 01 — Audit Hardware & Strategi Partisi Dual-Boot

Dokumen ini mencatat kondisi aktual `nvme0n1` pada **ASUS VivoBook X415KA** sebelum instalasi Arch Linux dimulai.

---

## 1. Layout Disk Aktual (`nvme0n1` — 238.5 GiB)

> **Catatan Status:** Arch Linux sudah terpasang dengan membuat ESP terpisah `500M` (`nvme0n1p4`) yang di-mount ke `/boot`, sehingga ESP Windows `100M` (`nvme0n1p1`) tetap aman tidak tersentuh.

| Partisi | Ukuran | Filesystem | Status / Fungsi Aktual | Catatan |
| :--- | :--- | :--- | :--- | :--- |
| `/dev/nvme0n1p1` | `100M` | `vfat` (FAT32) | EFI System Partition (ESP) Windows (`Boot0000`) | **Tidak disentuh.** |
| `/dev/nvme0n1p2` | `16M` | — | Microsoft Reserved Partition (MSR) | **Tidak disentuh.** |
| `/dev/nvme0n1p3` | `150G` | `ntfs` | Partisi Windows | **Tidak disentuh.** |
| `/dev/nvme0n1p4` | `500M` | `vfat` (FAT32) | EFI System Partition Arch (`Boot0004`, sisa `414.7M`) | Mount di `/boot`. |
| `/dev/nvme0n1p5` | `642M` | `ntfs` | Windows Recovery Partition | **Tidak disentuh.** |
| `/dev/nvme0n1p6` | `80G` | `ext4` | Root `/` Arch Linux | Terpakai ~9% (`67.4G` tersedia). |
| `/dev/nvme0n1p7` | `7.2G` | `swap` | Linux Swap Partition | Aktif bersama `zram0` (`3.8G`). |

---

## 2. Catatan Bootloader (`/boot` Terpisah vs ESP Windows `100M`)

- Pada rencana awal, ESP Windows (`nvme0n1p1`, `100M`) akan di-mount ke `/efi`. Pada instalasi aktual, dibuat ESP tersendiri **`500M` (`nvme0n1p4`)** yang di-mount ke **`/boot`**, sehingga ruang untuk kernel + initramfs + microcode lega (`414.7M` free).
- **Yang masih perlu dicek (jika ingin menu Windows di GRUB):** paket `os-prober` belum terpasang dan `GRUB_DISABLE_OS_PROBER=false` di `/etc/default/grub` masih dikomentari. Saat ini dual-boot Windows tetap ada di UEFI (`Boot0000* Windows Boot Manager`).

---

## 3. Strategi Swap: `zram` (Tanpa Swap Partition / Swapfile)

- RAM terpasang adalah **7.5 GiB (~8 GB)**.
- Gunakan **`zram-generator`** (`zram` dengan kompresi `zstd`, ukuran ~4 GiB) agar:
  1. Tidak memakan ruang NVMe.
  2. Mengurangi *wear* pada SSD Kingston 256 GB.
  3. Memberi performa swap lebih cepat saat membuka banyak tab browser/dokumen.
