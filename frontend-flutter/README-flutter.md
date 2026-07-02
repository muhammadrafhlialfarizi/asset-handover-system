# Asset Handover System — Flutter Web Frontend

Dokumentasi teknis frontend sistem IT Asset Handover & Inspection berbasis Flutter Web dengan GetX state management.

---

## Daftar Isi

1. [Prasyarat](#prasyarat)
2. [Struktur Proyek](#struktur-proyek)
3. [Instalasi & Setup](#instalasi--setup)
4. [Konfigurasi](#konfigurasi)
5. [Arsitektur Aplikasi](#arsitektur-aplikasi)
6. [Fitur & Halaman](#fitur--halaman)
7. [Alur Penggunaan](#alur-penggunaan)
8. [Menjalankan Aplikasi](#menjalankan-aplikasi)
9. [Catatan Penting WSL2](#catatan-penting-wsl2)

---

## Prasyarat

| Komponen | Versi |
|---|---|
| Flutter SDK | Stable (3.x) |
| Dart | 3.0+ |
| Browser | Google Chrome |
| OS | Ubuntu 24.04 / WSL2 |
| Backend | Frappe Backend (harus berjalan di `http://asset.localhost:8000`) |

---

## Struktur Proyek

```
~/frappe/
└── flutter-2-asset/
    ├── lib/
    │   ├── main.dart
    │   ├── app/
    │   │   ├── routes/
    │   │   │   ├── app_routes.dart       ← konstanta nama route
    │   │   │   └── app_pages.dart        ← definisi halaman & binding
    │   │   └── bindings/
    │   │       ├── auth_binding.dart
    │   │       ├── device_binding.dart
    │   │       ├── device_management_binding.dart
    │   │       ├── employee_binding.dart
    │   │       ├── employee_management_binding.dart
    │   │       ├── handover_binding.dart
    │   │       └── inspection_binding.dart
    │   ├── core/
    │   │   ├── network/
    │   │   │   └── api_client.dart       ← setup Dio + CORS + error interceptor
    │   │   └── services/
    │   │       └── api_service.dart      ← semua method pemanggilan API Frappe
    │   ├── features/
    │   │   ├── auth/
    │   │   │   ├── controllers/auth_controller.dart
    │   │   │   └── views/login_view.dart
    │   │   ├── dashboard/
    │   │   │   └── views/dashboard_view.dart
    │   │   ├── device/
    │   │   │   ├── controllers/
    │   │   │   │   ├── device_controller.dart           ← (tidak digunakan aktif, digantikan device_management_controller)
    │   │   │   │   ├── device_management_controller.dart
    │   │   │   │   └── device_type_controller.dart
    │   │   │   └── views/
    │   │   │       ├── device_list_view.dart            ← (lama, tidak aktif)
    │   │   │       ├── device_management_views.dart     ← list + create + edit
    │   │   │       └── device_type_views.dart           ← list + create + edit
    │   │   ├── handover/
    │   │   │   ├── controllers/handover_controller.dart
    │   │   │   └── views/
    │   │   │       ├── handover_list_view.dart
    │   │   │       ├── handover_create_view.dart
    │   │   │       └── handover_detail_view.dart
    │   │   ├── inspection/
    │   │   │   ├── controllers/inspection_controller.dart
    │   │   │   └── views/inspection_form_view.dart
    │   │   └── employee/
    │   │       ├── controllers/
    │   │       │   ├── employee_controller.dart          ← untuk one-time link karyawan
    │   │       │   └── employee_management_controller.dart
    │   │       └── views/
    │   │           ├── employee_form_view.dart           ← halaman karyawan (one-time link)
    │   │           ├── employee_list_management_view.dart
    │   │           └── employee_form_management_view.dart
    │   └── shared/
    │       ├── models/      ← (reserved, belum digunakan)
    │       └── widgets/     ← (reserved, belum digunakan)
    └── pubspec.yaml
```

---

## Instalasi & Setup

### 1. Install Flutter

```bash
cd ~
git clone https://github.com/flutter/flutter.git -b stable
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.bashrc
source ~/.bashrc
flutter --version
flutter config --enable-web
```

### 2. Buat project

```bash
cd ~/frappe
flutter create flutter_2_asset --platforms=web --project-name=flutter_2_asset
mv flutter_2_asset flutter-2-asset
cd flutter-2-asset
```

### 3. Tambahkan dependencies

Edit `pubspec.yaml`, tambahkan di bagian `dependencies`:

```yaml
dependencies:
  flutter:
    sdk: flutter
  get: ^4.6.6
  get_storage: ^2.1.1
  dio: ^5.7.0
  signature: ^5.4.0
  cupertino_icons: ^1.0.8
```

Lalu jalankan:

```bash
flutter pub get
```

### 4. Buat struktur folder

```bash
mkdir -p lib/app/routes
mkdir -p lib/app/bindings
mkdir -p lib/core/network
mkdir -p lib/core/services
mkdir -p lib/features/auth/controllers
mkdir -p lib/features/auth/views
mkdir -p lib/features/dashboard/views
mkdir -p lib/features/device/controllers
mkdir -p lib/features/device/views
mkdir -p lib/features/handover/controllers
mkdir -p lib/features/handover/views
mkdir -p lib/features/inspection/controllers
mkdir -p lib/features/inspection/views
mkdir -p lib/features/employee/controllers
mkdir -p lib/features/employee/views
mkdir -p lib/shared/models
mkdir -p lib/shared/widgets
```

### 5. Salin semua file source ke folder masing-masing

Salin seluruh file dari folder `lib/` sesuai struktur di atas.

---

## Konfigurasi

### Base URL Backend

Buka `lib/core/network/api_client.dart`, ubah nilai `baseUrl` jika port atau hostname Frappe berbeda:

```dart
static const String baseUrl = 'http://asset.localhost:8000';
```

### CORS

Flutter Web berjalan di `http://asset.localhost:5000`. Pastikan konfigurasi CORS di Frappe (`sites/asset.localhost/site_config.json`) sudah sesuai:

```json
{
  "allow_cors": "http://asset.localhost:5000",
  "allow_cors_credentials": true
}
```

Keduanya harus menggunakan hostname **`asset.localhost`** — bukan `localhost` biasa — agar cookie session Frappe bisa dikirim lintas port (same-site, different port).

---

## Arsitektur Aplikasi

### State Management — GetX

Aplikasi menggunakan **GetX** untuk tiga hal sekaligus:

| Fungsi GetX | Digunakan untuk |
|---|---|
| State management (`Rx`, `Obx`) | Reaktivitas UI terhadap perubahan data |
| Dependency injection (`Get.put`, `Get.find`) | Menyediakan controller ke seluruh widget |
| Routing (`Get.toNamed`, `GetPage`) | Navigasi antar halaman |

### Pola Controller–View

Setiap fitur memiliki pasangan:
- **Controller** (`GetxController`) — berisi state dan logic, berkomunikasi dengan `ApiService`
- **View** (`GetView<Controller>`) — hanya menampilkan data dari controller, tidak punya business logic

### Binding

Setiap route memiliki **Binding class** yang mendaftarkan controller ke GetX sebelum halaman dibuka. Ini menggantikan `BindingsBuilder` yang tidak reliable di Flutter Web:

```dart
class AuthBinding extends Bindings {
  @override
  void dependencies() {
    Get.put<AuthController>(AuthController());
  }
}
```

### API Client

Semua request HTTP menggunakan **Dio** dengan konfigurasi:
- `withCredentials: true` — wajib untuk Flutter Web agar browser mengirim session cookie Frappe
- **Interceptor error** — menangkap pesan error dari format response Frappe (`_server_messages`) dan menampilkannya sebagai snackbar
- `Content-Type: application/json` untuk semua request

---

## Fitur & Halaman

### Halaman Login (`/login`)
- Input username dan password
- Login menggunakan endpoint `/api/method/login` Frappe (form-encoded)
- Deteksi role berdasarkan username: Administrator/manager → `isManager = true`
- Session disimpan via `GetStorage` untuk persistent login

### Dashboard (`/dashboard`)
Menampilkan menu berbeda berdasarkan role:

**IT Manager & Administrator:**
- Operasional: Data Perangkat, Formulir Penyerahan
- Manajemen Data: Data Karyawan, Jenis Perangkat

**IT Staff:**
- Operasional saja: Data Perangkat, Formulir Penyerahan

### Data Perangkat (`/devices`, `/devices/create`, `/devices/edit`)
- Daftar semua perangkat dengan status berwarna
- Tambah perangkat baru (Satuan atau Gabungan)
- Edit kondisi, status, jenis perangkat
- Hapus perangkat (hanya yang Tersedia dan tidak punya riwayat transaksi)
- Validasi kategori ditangani backend (`device.py`)

### Formulir Penyerahan (`/handovers`, `/handovers/create`, `/handovers/detail`)
- Daftar semua formulir penyerahan dengan status
- Buat formulir baru: pilih karyawan + tambah perangkat dari daftar
- Detail formulir: info transaksi + daftar perangkat + tombol aksi
- Generate One-Time Link untuk karyawan
- Submit formulir (validasi pengecekan dilakukan di backend)

### Formulir Pengecekan (`/inspection`)
- Pilih perangkat yang akan diperiksa dari formulir penyerahan
- Poin inspeksi muncul otomatis dari template jenis perangkat
- Pilih OK / Tidak OK per poin dengan ChoiceChip
- Pilih Hasil Keseluruhan (Lolos / Tidak Lolos)
- Simpan hasil

### Data Karyawan (`/employees`, `/employees/create`, `/employees/edit`)
- Daftar karyawan dengan status (Active/Mutasi/Resign)
- Tambah karyawan baru
- Edit data karyawan (ID tidak bisa diubah setelah dibuat)
- Hapus karyawan (hanya yang tidak memegang perangkat)

### Jenis Perangkat (`/device-types`, `/device-types/create`, `/device-types/edit`)
- Daftar jenis perangkat
- Tambah jenis baru dengan poin inspeksi (toggle wajib/tidak wajib per poin)
- Edit jenis perangkat — poin inspeksi diganti seluruhnya

### Halaman Karyawan — One-Time Link (`/employee?token=xxx`)
- Diakses via URL token tanpa login
- Menampilkan data formulir penyerahan dan daftar perangkat
- Canvas tanda tangan digital (package `signature`)
- Submit tanda tangan (dikirim sebagai base64 PNG)
- Setelah submit: token tidak bisa digunakan kembali, halaman menampilkan konfirmasi sukses

---

## Alur Penggunaan

### Alur Penyerahan Perangkat (IT Staff/Manager)

```
1. Login
2. Dashboard → Formulir Penyerahan → Buat Baru
3. Pilih karyawan + tambah perangkat → Simpan (status: Draft)
4. Buka detail formulir → Buat Formulir Pengecekan
5. Pilih perangkat → isi hasil poin → Simpan Hasil
6. Kembali ke detail formulir → Generate Link Karyawan
7. Kirim URL ke karyawan (WhatsApp/Email)
8. Setelah karyawan tanda tangan → Submit Formulir
9. Status perangkat otomatis berubah: Tersedia → Dipegang Karyawan
```

### Alur Karyawan (One-Time Link)

```
1. Karyawan buka URL dari IT Staff
2. Halaman formulir muncul dengan data perangkat
3. Karyawan tanda tangan di canvas
4. Klik "Kirim & Tandatangani Formulir"
5. Muncul halaman sukses — URL tidak bisa dibuka lagi
```

---

## Menjalankan Aplikasi

### Mode Development (debug, bisa lihat error di layar)

```bash
cd ~/frappe/flutter-2-asset
flutter run -d web-server --web-hostname asset.localhost --web-port 5000
```

Buka di Chrome Windows: `http://asset.localhost:5000`

> Pesan `DevHandler: Failed to create WebSocket` di terminal bisa diabaikan — itu hanya gagalnya koneksi hot-reload debugger di WSL2, tidak mempengaruhi fungsi aplikasi.

### Mode Production (build statis, lebih stabil)

```bash
cd ~/frappe/flutter-2-asset
flutter build web --release
cd build/web
python3 -m http.server 5000 --bind asset.localhost
```

Buka di Chrome Windows: `http://asset.localhost:5000`

> Mode ini tidak punya hot-reload. Setiap perubahan kode memerlukan `flutter build web --release` ulang.

---

## Catatan Penting WSL2

| Masalah | Penyebab | Solusi |
|---|---|---|
| `No supported devices found with name 'chrome'` | Chrome Windows tidak bisa diakses dari WSL2 | Gunakan `web-server` device, buka manual dari Chrome Windows |
| Session cookie tidak terkirim / 403 error | Flutter (`localhost:5000`) dan Frappe (`asset.localhost:8000`) dianggap cross-site oleh browser | Jalankan Flutter dengan `--web-hostname asset.localhost`, akses via `http://asset.localhost:5000` |
| Layar putih saat akses `http://asset.localhost:5000` | Flutter belum jalan atau build belum selesai | Tunggu output `Serving at http://asset.localhost:5000` di terminal WSL2 |
| `asset.localhost` tidak resolve di Chrome Windows | Hostname belum didaftarkan di hosts Windows | Tambahkan `127.0.0.1 asset.localhost` di `C:\Windows\System32\drivers\etc\hosts` (buka Notepad as Administrator) |
| Halaman crash saat di-refresh di route detail | GetX tidak menyimpan arguments saat full page reload | Navigasi kembali ke halaman list, buka ulang dari sana |
