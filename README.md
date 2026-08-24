# Digituhub

## Aplikasi Penjualan Pupuk Berbasis Flutter

Digituhub adalah aplikasi kasir dan penjualan pupuk yang membantu admin mengelola katalog serta stok produk, sementara customer dapat memilih produk, memasukkannya ke keranjang, melakukan checkout, dan memantau status transaksi. Data autentikasi dan transaksi terhubung dengan Firebase sehingga alur operasional dapat digunakan dari lebih dari satu perangkat.

> Nama package saat ini masih `pusri_app` dan project Firebase yang digunakan adalah `pusri-app`. Nama repository dan nama aplikasi dapat dipisahkan dari identitas teknis tersebut.

## Daftar Isi

- [Fitur Utama](#fitur-utama)
- [Alur Aplikasi](#alur-aplikasi)
- [Tech Stack](#tech-stack)
- [Struktur Data Firestore](#struktur-data-firestore)
- [Prasyarat](#prasyarat)
- [Instalasi](#instalasi)
- [Konfigurasi Firebase](#konfigurasi-firebase)
- [Menjalankan Aplikasi](#menjalankan-aplikasi)
- [Build Release](#build-release)
- [Struktur Proyek](#struktur-proyek)
- [Catatan Pengembangan](#catatan-pengembangan)
- [Kontribusi](#kontribusi)

## Fitur Utama

### Customer

- Splash screen dan login menggunakan email/password.
- Registrasi akun customer baru.
- Melihat katalog produk pupuk beserta harga dan stok.
- Menambahkan produk ke keranjang dan mengatur isi keranjang.
- Mengisi alamat serta nomor telepon.
- Checkout dengan metode Cash, Transfer, Dana, atau QRIS.
- Melihat riwayat transaksi dan status pembayaran.

### Admin

- Login admin melalui akun Firebase dengan email `admin@gmail.com`.
- Melihat ringkasan dashboard: produk, pesanan, transaksi, dan pelanggan.
- Menambah, mengubah, dan menghapus produk.
- Mencari produk di panel admin.
- Melihat data transaksi customer.
- Memverifikasi pembayaran sehingga status transaksi berubah menjadi `Lunas`.
- Melihat visualisasi data menggunakan chart.
- Mencetak laporan penjualan ke PDF melalui dialog print perangkat.

## Alur Aplikasi

Diagram berikut menggambarkan alur utama berdasarkan implementasi saat ini:

```mermaid
flowchart TD
	A([Mulai aplikasi]) --> B[Inisialisasi Firebase]
	B --> C[Splash screen]
	C --> D[Login]
	D -->|Belum punya akun| E[Registrasi customer]
	E --> D
	D -->|Email admin@gmail.com| F[Dashboard admin]
	D -->|Email customer| G[Beranda customer]

	F --> F1[Kelola produk dan stok]
	F --> F2[Lihat transaksi]
	F2 --> F3[Verifikasi pembayaran]
	F --> F4[Lihat chart dan cetak PDF]

	G --> H[Pilih produk]
	H --> I[Keranjang]
	I --> J[Isi alamat dan nomor HP]
	J --> K[Pilih metode pembayaran]
	K -->|QRIS| L[Tampilkan QRIS]
	K -->|Cash / Transfer / Dana| M[Konfirmasi pembayaran]
	L --> N[Kirim transaksi]
	M --> N
	N --> O[(Firestore: transaksi)]
	O --> P[Status menunggu verifikasi]
	P --> Q[Admin memverifikasi]
	Q --> R[Status Lunas]
```

### Ringkasan alur data

1. Aplikasi menginisialisasi Firebase saat startup.
2. Firebase Authentication memvalidasi akun melalui email dan password.
3. Email `admin@gmail.com` diarahkan ke panel admin; akun lain diarahkan ke halaman customer.
4. Admin membaca dan mengelola dokumen pada koleksi `produk`.
5. Customer memilih produk dari katalog, menyusun keranjang, lalu mengirim transaksi ke koleksi `transaksi`.
6. Admin membaca transaksi, memeriksa pembayaran, dan memperbarui status menjadi `Lunas`.

## Tech Stack

| Area | Teknologi | Keterangan |
| --- | --- | --- |
| Client | Flutter | Framework aplikasi multiplatform |
| Bahasa | Dart `^3.9.2` | Bahasa utama aplikasi |
| UI | Material Flutter | Komponen antarmuka dan navigasi |
| Authentication | Firebase Authentication `^6.5.1` | Login dan registrasi email/password |
| Database | Cloud Firestore `^6.0.0` | Produk, transaksi, dan status pembayaran |
| Firebase bootstrap | Firebase Core `^4.9.0` | Inisialisasi Firebase per platform |
| Penyimpanan lokal | Shared Preferences `^2.2.2` | Penyimpanan data lokal pendukung |
| Grafik | FL Chart `^0.68.0` | Visualisasi ringkasan pada dashboard |
| Laporan | PDF `^3.11.0` | Pembuatan dokumen laporan |
| Printing | Printing `^5.13.4` | Preview dan print laporan PDF |
| Media | Image Picker `^1.1.2` | Dependensi pemilihan gambar |
| Ikon | Cupertino Icons `^1.0.8` | Ikon tambahan |
| Platform Android | Android Gradle Plugin `8.9.1`, Kotlin `2.1.0`, Java 11 | Konfigurasi build Android |

## Struktur Data Firestore

### Koleksi `produk`

| Field | Tipe | Keterangan |
| --- | --- | --- |
| `nama` | String | Nama produk pupuk |
| `harga` | Number | Harga satuan |
| `stok` | Number | Jumlah stok tersedia |

### Koleksi `transaksi`

| Field | Tipe | Keterangan |
| --- | --- | --- |
| `nama` | String | Nama produk yang dibeli |
| `jumlah` | Number | Jumlah produk |
| `total` | Number | Total harga transaksi |
| `metode` | String | Cash, Transfer, Dana, atau QRIS |
| `tanggal` | String/DateTime | Waktu transaksi dibuat |
| `status` | String | Contoh: `Menunggu Verifikasi` atau `Lunas` |
| `bukti` | String | Referensi bukti pembayaran |

> Struktur di atas mengikuti field yang dibaca dan ditulis oleh aplikasi. Pastikan Firestore Security Rules membatasi operasi tulis dan verifikasi sesuai peran pengguna sebelum aplikasi digunakan di production.

## Prasyarat

Instal perangkat berikut sebelum menjalankan proyek:

- Flutter SDK dengan Dart SDK yang mendukung `^3.9.2`.
- Android Studio atau Visual Studio Code dengan Flutter/Dart extension.
- Android SDK dan emulator/perangkat Android untuk target Android.
- Akun Firebase dengan project `pusri-app`.
- Git untuk mengambil dan mengelola source code.

Periksa instalasi Flutter dengan:

```bash
flutter doctor
```

## Instalasi

Clone repository dan masuk ke direktori proyek:

```bash
git clone https://github.com/<OWNER>/digituhub.git
cd digituhub
```

Pasang dependency Flutter:

```bash
flutter pub get
```

Pastikan perangkat target terdeteksi:

```bash
flutter devices
```

### Instalasi khusus Android

1. Buka project pada Android Studio atau VS Code.
2. Pastikan `android/app/google-services.json` berasal dari Firebase project yang benar.
3. Gunakan Android emulator atau perangkat fisik dengan USB debugging aktif.
4. Jalankan `flutter run`.

### Instalasi web atau Windows

Konfigurasi Firebase untuk web dan Windows sudah tersedia di `lib/firebase_options.dart`. Jalankan salah satu target berikut setelah device tersedia:

```bash
flutter run -d chrome
flutter run -d windows
```

Konfigurasi iOS, macOS, dan Linux belum tersedia pada `firebase_options.dart`; target tersebut memerlukan konfigurasi FlutterFire tambahan sebelum dapat dijalankan.

## Konfigurasi Firebase

Project ini menggunakan FlutterFire. Untuk menghubungkan project Firebase milik sendiri:

```bash
dart pub global activate flutterfire_cli
firebase login
flutterfire configure
```

Pilih project Firebase dan platform yang diperlukan. Perintah tersebut akan memperbarui `lib/firebase_options.dart` dan konfigurasi platform terkait.

Di Firebase Console, aktifkan:

1. **Authentication > Sign-in method > Email/Password**.
2. **Firestore Database**.
3. Dokumen awal pada koleksi `produk`.
4. Akun admin dengan email `admin@gmail.com` bila ingin mengakses panel admin.

Jangan menaruh password, service account key, atau credential server di repository. API key Firebase client yang dibuat oleh FlutterFire bukan pengganti Firestore Security Rules; keamanan utama tetap harus diatur pada rules dan konfigurasi Authentication.

## Menjalankan Aplikasi

Mode development:

```bash
flutter run
```

Validasi kode dan dependency:

```bash
flutter analyze
flutter test
```

Hot reload tersedia ketika aplikasi berjalan pada emulator/perangkat dan source Dart berubah.

## Build Release

Android APK:

```bash
flutter build apk --release
```

Android App Bundle untuk Google Play:

```bash
flutter build appbundle --release
```

Web:

```bash
flutter build web --release
```

Windows:

```bash
flutter build windows --release
```

Sebelum distribusi release, ganti signing debug pada konfigurasi Android dengan release signing yang aman dan lakukan pengujian end-to-end terhadap Authentication, Firestore, pembayaran, serta printing.

## Struktur Proyek

```text
.
├── android/                  # Konfigurasi native Android dan Firebase
├── assets/images/qris.jpg    # Asset QRIS checkout
├── ios/                      # Konfigurasi native iOS
├── lib/
│   ├── firebase_options.dart # Konfigurasi FlutterFire per platform
│   └── main.dart              # Entry point dan halaman utama aplikasi
├── linux/                    # Runner Linux
├── macos/                    # Runner macOS
├── test/                     # Widget dan unit test
├── web/                      # Entry point web
├── windows/                  # Runner Windows
├── firebase.json             # Metadata konfigurasi FlutterFire
├── pubspec.yaml              # Dependency dan asset Flutter
└── analysis_options.yaml     # Aturan analisis Dart
```

## Catatan Pengembangan

- Implementasi saat ini berpusat di `lib/main.dart`; pemisahan model, service, repository, dan presentation layer dapat menjadi langkah refactor berikutnya.
- Penentuan role admin saat ini menggunakan pencocokan email `admin@gmail.com`. Untuk production, gunakan role berbasis custom claims atau dokumen role di Firestore.
- `SharedPreferences` tersedia sebagai penyimpanan lokal, sedangkan katalog dan transaksi utama dibaca/ditulis melalui Firestore.
- Alamat dan nomor telepon perlu dihubungkan ke penyimpanan persisten bila data tersebut harus digunakan kembali.
- Status pembayaran perlu dilindungi dengan Firestore Security Rules agar hanya admin berwenang yang dapat mengubahnya.
- Test bawaan Flutter masih berupa smoke test template dan perlu disesuaikan dengan alur login, katalog, keranjang, checkout, dan verifikasi transaksi.

## Kontribusi

1. Buat branch fitur dari `main`.
2. Lakukan perubahan sekecil dan sefokus mungkin.
3. Jalankan `flutter analyze` dan `flutter test`.
4. Buat pull request dengan ringkasan perubahan dan langkah pengujian.

## Lisensi

Lisensi belum ditentukan. Tambahkan file `LICENSE` sebelum repository didistribusikan secara publik.
