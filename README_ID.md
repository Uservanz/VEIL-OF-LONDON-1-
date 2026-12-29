# VEIL OF LONDON — Prototype 0.1.0

Prototype awal game 2D side-scrolling supernatural, pixel-art-inspired, offline, berlatar London 1888.

## Fitur yang sudah ada
- Gerak kiri/kanan dan lompat.
- Kamera mengikuti karakter.
- Tombol layar sentuh untuk Android.
- Tiga bentuk awal: Citizen, The Abyss, The Radiant.
- POWER: efek kemampuan sederhana berdasarkan bentuk.
- NPC dengan reaksi sederhana terhadap bentuk pemain.
- Dunia luar diperluas menjadi beberapa distrik yang tersambung tanpa layar loading.
- Distrik Old Market, East Docks, Blackwell Quarter, dan North Gate.
- Interior rumah dipisahkan dari jalur kota agar eksplorasi tetap berkesinambungan.
- Kota dengan gedung, lampu gas, NPC, dan kabut.
- Tidak ada quest wajib.

## Cara menjalankan di PC
1. Pasang Godot Engine 4.4.1.
2. Buka folder proyek ini melalui Project Manager.
3. Tekan tombol Play Project (F6 untuk scene, F5 untuk project).

## Cara build APK melalui GitHub (bisa dikelola dari HP)
1. Buat repository GitHub baru.
2. Upload seluruh isi folder ZIP ini ke root repository.
3. Buka tab Actions dan jalankan workflow `Build VEIL OF LONDON Android APK`.
4. Setelah selesai, buka hasil workflow dan unduh artifact `VEIL-OF-LONDON-Android`.
5. Ekstrak artifact ZIP, lalu pasang APK di Android.

Catatan:
- Workflow membutuhkan image Godot CI yang menyediakan Android export templates/SDK. Jika build gagal karena template Android belum tersedia, kirim log error-nya agar konfigurasi build dapat diperbaiki.
- Ini prototype awal, belum merupakan game final.
- Grafis karakter saat ini berupa placeholder pixel-block yang digambar lewat kode; tahap berikutnya adalah menggantinya dengan sprite sheet pixel art animasi.
- Build APK final dan pengujian perangkat masih perlu dilakukan.
