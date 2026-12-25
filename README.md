# wastevision_ai

A new Flutter project.

## Getting Started
# WasteVision AI

Aplikasi Android untuk **deteksi dan klasifikasi jenis sampah** dari foto kamera atau galeri, memakai **YOLOv8n** yang dijalankan langsung di ponsel (TensorFlow Lite, tanpa internet).

Tugas UAS **Pengolahan Citra Digital** · Program Studi Sistem Informasi · Universitas Trunojoyo Madura · Dosen: Fitri Damayani, S.Kom., M.Kom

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

## Tangkapan layar
<!-- Tambahkan gambar: Dashboard, Kamera, Hasil Deteksi, Riwayat, Analitik -->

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
