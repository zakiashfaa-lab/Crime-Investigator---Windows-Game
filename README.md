# Crime Investigator

Game investigasi misteri berbasis point-and-click, dibuat dengan Godot Engine 4.6. Pemain mengumpulkan barang bukti di tempat kejadian perkara (TKP), memeriksanya di laboratorium forensik, menginterogasi tersangka, lalu menentukan pelaku.

## Fitur

- Tiga kasus dengan latar Dapur SPPG, Apartemen, dan Ruang Arsip SMA.
- Pencarian barang bukti berbatas waktu. Setiap TKP memiliki durasi dan tingkat kesulitan berbeda; pemain mendapat lima kesempatan salah klik.
- Analisis barang bukti di Lab Forensik yang membuka petunjuk untuk penyelidikan dan interogasi.
- Dialog dan catatan interogasi tersimpan selama permainan.
- Sistem bintang, pembukaan TKP berikutnya, simpan otomatis, serta tombol untuk memulai atau melanjutkan permainan.
- Ending penghargaan di kantor polisi setelah kasus terakhir diselesaikan dengan minimal dua bintang. Tiga bintang memberikan hadiah tambahan.

## Menjalankan game

1. Pasang Godot Engine 4.6.
2. Buka Godot Project Manager, pilih **Import**, lalu pilih file `project.godot` di folder proyek ini.
3. Buka proyek dan tekan **F5** untuk menjalankan game dari layar utama.

Proyek menggunakan plugin Dialogic yang sudah disertakan di folder `addons/`. Data progres disimpan otomatis menggunakan `user://save.json` di direktori data pengguna Godot, bukan di folder proyek.

## Kontrol

- Klik kiri mouse untuk memilih menu, mengambil bukti di TKP, dan menggunakan tombol.
- Untuk melanjutkan dialog, klik kiri atau gunakan **Enter**, **Space**, atau **X**. Aksi dialog juga menerima tombol joypad default.

## Alur permainan

1. Mulai permainan baru atau lanjutkan progres dari menu utama.
2. Periksa TKP dan temukan semua barang bukti sebelum waktu habis.
3. Bawa temuan ke Lab Forensik dan mulai analisis yang diperlukan.
4. Gunakan petunjuk dan hasil analisis saat menginterogasi para tersangka.
5. Tentukan pelaku di kantor polisi. Selesaikan kasus dengan tiga bintang untuk membuka TKP berikutnya.

## Struktur proyek

| Lokasi | Isi |
| --- | --- |
| `addons/` | Plugin Dialogic |
| `assets/` | Gambar, audio, latar, dan aset antarmuka |
| `autoload/` | Pengelola progres dan audio serta konfigurasi global |
| `data/` | Data kasus (`kasus_1.json` sampai `kasus_3.json`) dan daftar TKP |
| `scenes/` | Layar menu, hub, TKP, laboratorium, interogasi, kantor polisi, dan ending |
| `scripts/` | Logika permainan dan antarmuka |
| `timelines/` | Timeline dialog Dialogic |

## Teknologi

- Godot Engine 4.6
- GDScript
- Dialogic
