# Mellow untuk PortMaster (Powkiddy RGB30), eksperimental
Belum pernah di-build atau dites di perangkat.
Sumber aplikasi: https://github.com/Userwithaname/mellow (GPL-3.0)

## Build
1. Buat repo GitHub baru, upload SEMUA isi folder ini (termasuk `.github`).
2. Tab Actions > build-port > Run workflow.
3. Unduh artifact `mellow-rgb30`, ekstrak untuk mendapat `mellow.zip`.

## Pasang
Ekstrak `mellow.zip` ke folder `ports` di SD card (Mellow.sh sejajar dengan folder mellow/).
Taruh lagu di `roms/music`. Update PortMaster ke versi terbaru.

## Tombol
| Tombol | Fungsi |
|---|---|
| Stik kiri / A | Gerak kursor / klik |
| R2 | Klik kanan |
| B | Kembali (Esc) |
| X | Play/Pause |
| Y | Buka/tutup panel |
| L1 / R1 | Lagu sebelumnya / berikutnya |
| L2 | Cari di library |
| Stik kanan | Page Up / Down |
| Select+Start | Keluar |

## Kalau gagal
Kirim isi `ports/mellow/log.txt`.
Teks terlalu kecil/besar: ubah GDK_DPI_SCALE di `mellow/run.sh` (hanya berpengaruh di mode X11).
