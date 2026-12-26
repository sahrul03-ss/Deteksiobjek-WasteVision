# wastevision

A new Flutter project.

## Getting Started
# WasteVision

Aplikasi Android untuk **deteksi dan klasifikasi jenis sampah** dari foto kamera atau galeri, memakai **YOLOv8n** yang dijalankan langsung di ponsel (TensorFlow Lite, tanpa internet).

Tugas UAS **Pengolahan Citra Digital** · Program Studi Sistem Informasi · Universitas Trunojoyo Madura · Dosen: Fitri Damayani, S.Kom., M.Kom

## Cara memasang di HP (Android)

Aplikasi ini berbentuk APK dan **tidak tersedia di Play Store**, jadi dipasang manual.

**Persyaratan:** HP Android dengan Android 7.0 (API 24) atau lebih baru dan ruang kosong sekitar 100 MB.

### Langkah 1: Unduh APK
1. Buka halaman **[Releases](https://github.com/sahrul03-ss/Deteksiobjek-WasteVision/releases)** repository ini lewat browser HP.
2. Pada rilis terbaru, ketuk berkas **`app-release.apk`** di bagian *Assets* untuk mengunduhnya.
3. Bila muncul peringatan "berkas ini dapat membahayakan perangkat", pilih **Tetap unduh**. Peringatan ini muncul pada semua APK di luar Play Store.

### Langkah 2: Izinkan pemasangan dari sumber lain
1. Buka berkas yang sudah diunduh (dari notifikasi atau aplikasi **File/Unduhan**).
2. Bila muncul pesan *"Untuk keamanan, ponsel Anda tidak diizinkan memasang aplikasi dari sumber ini"*, ketuk **Setelan**.
3. Aktifkan **Izinkan dari sumber ini** untuk browser yang dipakai (Chrome, atau aplikasi File).
4. Kembali ke berkas APK.

Letak menu ini berbeda tiap merek HP. Pada Xiaomi/Redmi/Poco, buka **Setelan → Aplikasi → Izin → Instal aplikasi dari sumber tidak dikenal**. Pada HP lain, buka **Setelan → Keamanan → Instal aplikasi tidak dikenal**.

### Langkah 3: Pasang
1. Ketuk **Instal** lalu tunggu sampai muncul **Selesai** atau **Buka**.
2. Pada Xiaomi atau Realme mungkin muncul pemindaian keamanan. Pilih **Lanjutkan instal**.
3. Ketuk **Buka**, atau cari ikon **WasteVision AI** di layar utama.

### Langkah 4: Pakai
1. Saat dibuka pertama kali, tunggu bar pemuatan model selesai.
2. Buka tab **Kamera** di tengah. Saat diminta izin kamera, pilih **Saat aplikasi digunakan**.
3. Arahkan ke sampah lalu ketuk tombol bulat besar untuk memotret, atau ketuk ikon galeri untuk memilih foto.
4. Hasil deteksi muncul berupa kotak, jenis sampah, dan persen keyakinan. Geser slider **Confidence threshold** untuk mengatur sensitivitas.
5. Ketuk **Simpan ke riwayat** bila ingin dicatat. Data muncul di Dashboard, Riwayat, dan Analitik.

Aplikasi berjalan **tanpa internet**. Foto tidak dikirim ke server dan diproses sepenuhnya di HP.

### Memperbarui atau menghapus
- **Memperbarui:** pasang APK versi baru di atas versi lama. Riwayat tetap ada selama aplikasi tidak dihapus dulu.
- **Menghapus:** tahan ikon aplikasi, pilih **Info aplikasi → Copot pemasangan**. Riwayat ikut terhapus.

### Bila gagal
| Masalah | Penyebab dan solusi |
|---|---|
| "Aplikasi tidak terpasang" | Ada versi lama dengan tanda tangan berbeda. Hapus versi lama, lalu pasang ulang. |
| "Gagal mengurai paket" | Unduhan tidak lengkap atau Android terlalu lama (di bawah 7.0). Unduh ulang dan cek versi Android. |
| Tombol Instal tidak bisa diketuk | Izin sumber tidak dikenal belum aktif (Langkah 2). |
| Layar putih lama saat dibuka | Model sedang dimuat, tunggu beberapa detik. |
| Kamera tidak muncul | Buka **Info aplikasi → Izin → Kamera → Izinkan**. |
| Deteksi terasa lambat | Normal pada HP dengan spesifikasi rendah. Deteksi berjalan di prosesor. |

### Alternatif: pasang lewat kabel USB (untuk pengembang)
1. Di HP, aktifkan **Opsi pengembang** (ketuk *Nomor build* 7 kali), lalu aktifkan **Debugging USB**.
2. Colok ke laptop, pilih **Izinkan** pada pop-up di HP.
3. Jalankan di laptop:
```bash
flutter devices
flutter run --release -d <ID_HP>
```
## Fitur
- Deteksi banyak objek sampah sekaligus dengan bounding box, label, dan confidence score
- Pengambilan foto lewat kamera atau pilih dari galeri
- Slider confidence threshold (bawaan 0,20)
- Riwayat deteksi tersimpan di SQLite
- Dashboard statistik dan grafik analitik
- Berjalan offline

## Kelas
`BIODEGRADABLE` · `CARDBOARD` · `GLASS` · `METAL` · `PAPER` · `PLASTIC`

Aplikasi tidak memiliki kelas "bukan sampah", sehingga benda non-sampah bisa tetap diberi salah satu label.

## Teknologi
| Bagian | Teknologi |
|---|---|
| Model | YOLOv8n (Ultralytics, PyTorch) |
| Pelatihan | Python, Google Colab (GPU Tesla T4) |
| Model di ponsel | TensorFlow Lite (`waste_model.tflite`, 12,2 MB) |
| Aplikasi | Flutter, Dart (Material 3) |
| Database | SQLite (`sqflite`) |
| Grafik | `fl_chart` |
| Konfigurasi | YAML (`data.yaml`, `pubspec.yaml`) |

## Dataset
Gabungan dua sumber, menjadi **5.758 citra** (4.036 latih, 1.147 validasi, 575 uji):
- **Mendeley Data**, Trash Detection Dataset (5.078 citra, format YOLO)
- **TACO**, Trash Annotations in Context (680 citra terpakai, format COCO, 60 kategori dipetakan ke 6 kelas; 8 kategori dibuang)

Dataset tidak disertakan di repository ini karena ukurannya besar. Skrip penyiapan ada di `model_training/prepare_dataset.py`.

## Hasil pada data uji (575 citra)
| Precision | Recall | F1 | mAP@0.50 | mAP@0.50:0.95 |
|---|---|---|---|---|
| 0,623 | 0,433 | 0,511 | 0,462 | 0,318 |

Kelas terbaik: METAL dan BIODEGRADABLE. Kelas terlemah pada data uji: GLASS. Pembahasan lengkap ada di laporan.



## Cara menjalankan
Prasyarat: Flutter SDK, perangkat Android (atau emulator) dengan USB debugging.

```bash
git clone https://github.com/sahrul03-ss/Deteksiobjek-WasteVision.git
cd Deteksiobjek-WasteVision
flutter pub get
flutter run --release
```

Membuat APK:
```bash
flutter build apk --release
```
Hasil ada di `build/app/outputs/flutter-apk/app-release.apk`.

Catatan: `tflite_flutter` tidak mendukung web, jadi jalankan di perangkat Android, bukan di Chrome.

## Struktur
```
lib/                  kode aplikasi (screens, services, models, theme, widgets)
assets/models/        waste_model.tflite
assets/labels/        classes.txt
model_training/       skrip penyiapan data, notebook pelatihan, konfigurasi, hasil
```

## Keterbatasan
- Recall 0,433, sehingga banyak objek terlewat
- Kelas GLASS lemah pada data uji, dan BIODEGRADABLE minim data lapangan
- Kotak ganda pada satu objek (NMS per kelas)
- Hanya foto, belum real-time

## Anggota
- Arifur Rohman
- Hasyim Asrofi
- Sahrul

## Lisensi dan sumber data
Dataset mengikuti lisensi masing-masing sumber (Mendeley Data dan TACO). Model dasar YOLOv8 dari Ultralytics.
This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.


