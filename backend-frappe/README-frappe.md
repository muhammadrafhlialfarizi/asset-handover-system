# Asset Handover System — Frappe Backend

Dokumentasi teknis backend sistem IT Asset Handover & Inspection berbasis Frappe Framework v15.

---

## Daftar Isi

1. [Prasyarat](#prasyarat)
2. [Struktur Proyek](#struktur-proyek)
3. [Instalasi & Setup](#instalasi--setup)
4. [DocTypes](#doctypes)
5. [Python Controller Logic](#python-controller-logic)
6. [REST API](#rest-api)
7. [Roles & Permissions](#roles--permissions)
8. [One-Time Link Flow](#one-time-link-flow)

---

## Prasyarat

| Komponen | Versi |
|---|---|
| Ubuntu | 24.04 LTS (atau WSL2) |
| Python | 3.11+ |
| Node.js | 18+ |
| MariaDB | 10.6+ |
| Redis | 6+ |
| Frappe Bench | CLI terbaru |
| Frappe Framework | v15 |

---

## Struktur Proyek

```
~/frappe/
└── frappe-2-asset/        ← bench untuk proyek ini
    ├── apps/
    │   ├── frappe/        ← framework inti (jangan diedit)
    │   └── asset_handover/
    │       └── asset_handover/
    │           ├── asset_handover/
    │           │   └── doctype/
    │           │       ├── device/
    │           │       ├── device_type/
    │           │       ├── device_inspection_point_template/
    │           │       ├── device_handover_form/
    │           │       ├── handover_form_item/
    │           │       ├── device_inspection_form/
    │           │       ├── device_inspection_result/
    │           │       └── form_access_token/
    │           └── api/
    │               ├── __init__.py
    │               ├── device.py
    │               ├── handover.py
    │               ├── inspection.py
    │               ├── token.py
    │               └── management.py
    └── sites/
        └── asset.localhost/
            └── site_config.json
```

---

## Instalasi & Setup

### 1. Inisialisasi bench

```bash
cd ~/frappe
bench init frappe-2-asset --frappe-branch version-15
cd frappe-2-asset
```

### 2. Buat app

```bash
bench new-app asset_handover
# App Title      : Asset Handover
# Description    : IT Asset Handover and Inspection System
# Publisher      : (nama kamu)
# Email          : (email kamu)
# License        : MIT
```

### 3. Buat site

```bash
bench new-site asset.localhost --db-name asset_handover_db
bench --site asset.localhost add-to-hosts
```

### 4. Install app ke site

```bash
bench --site asset.localhost install-app asset_handover
```

### 5. Aktifkan developer mode

```bash
bench use asset.localhost
bench set-config -g developer_mode 1
bench --site asset.localhost clear-cache
```

### 6. Konfigurasi CORS untuk Flutter Web

Edit `sites/asset.localhost/site_config.json`, tambahkan:

```json
{
  "allow_cors": "http://asset.localhost:5000",
  "allow_cors_credentials": true
}
```

### 7. Jalankan

```bash
bench start
```

Akses Frappe Desk: `http://asset.localhost:8000`
Login: username `Administrator`, password yang diset saat `bench new-site`.

---

## DocTypes

Sistem terdiri dari 9 DocType yang dibagi menjadi tiga kelompok.

### Master Data

#### `Device Type` (Jenis Perangkat)
Template jenis perangkat beserta daftar poin inspeksi default.

| Field | Type | Keterangan |
|---|---|---|
| `device_type_name` | Data | Nama jenis, digunakan sebagai ID dokumen |
| `description` | Small Text | Deskripsi opsional |
| `inspection_points` | Table | Child table poin inspeksi |

#### `Device Inspection Point Template` *(child)*
Satu baris poin inspeksi dalam template jenis perangkat.

| Field | Type | Keterangan |
|---|---|---|
| `point_name` | Data | Nama poin, contoh: "Kondisi layar" |
| `description` | Small Text | Penjelasan detail |
| `is_mandatory` | Check | Wajib dicek atau tidak |

#### `Employee` (Karyawan)
Data karyawan yang menerima atau mengembalikan perangkat.

| Field | Type | Keterangan |
|---|---|---|
| `employee_id` | Data | ID unik, digunakan sebagai nama dokumen |
| `employee_name` | Data | Nama lengkap |
| `department` | Data | Departemen |
| `position` | Data | Jabatan |
| `email` | Data | Email karyawan |
| `phone` | Data | Nomor HP |
| `status` | Select | Active / Mutasi / Resign |

#### `Device` (Perangkat)
Data inventaris perangkat elektronik.

| Field | Type | Keterangan |
|---|---|---|
| `device_name` | Data | Nama perangkat |
| `category` | Select | **Satuan** / **Gabungan** |
| `device_type` | Link → Device Type | Jenis perangkat |
| `inventory_no` | Data | Nomor inventaris (unik untuk Satuan) |
| `quantity` | Int | Jumlah stok (hanya untuk Gabungan) |
| `condition` | Select | Baik / Rusak Ringan / Rusak Berat |
| `status` | Select | Tersedia / Dipegang Karyawan / Dalam Perbaikan / Nonaktif |
| `current_holder` | Link → Employee | Pemegang saat ini |
| `purchase_date` | Date | Tanggal pembelian |

#### `Form Access Token`
Token one-time link untuk akses karyawan tanpa login.

| Field | Type | Keterangan |
|---|---|---|
| `token` | Data | String acak 32 karakter hex (auto-generate) |
| `reference_doctype` | Link → DocType | Tipe dokumen yang dirujuk |
| `reference_name` | Dynamic Link | ID dokumen yang dirujuk |
| `is_used` | Check | Sudah digunakan atau belum |
| `expires_on` | Datetime | Waktu kedaluwarsa (default 7 hari) |
| `created_on` | Datetime | Waktu pembuatan (auto-fill) |

---

### Transaksi

#### `Device Handover Form` (Formulir Penyerahan)
Satu formulir mewakili satu transaksi penyerahan atau penerimaan.
**Is Submittable: Ya**

| Field | Type | Keterangan |
|---|---|---|
| `transaction_type` | Select | Penyerahan / Pengembalian |
| `employee` | Link → Employee | Karyawan yang terlibat |
| `transaction_date` | Date | Tanggal transaksi |
| `status` | Select | Draft / Menunggu Tanda Tangan / Selesai / Kedaluwarsa |
| `access_token` | Data | Token one-time link |
| `devices` | Table | Child table daftar perangkat |
| `employee_signature` | Attach Image | Tanda tangan digital karyawan (base64) |
| `signed_on` | Datetime | Waktu penandatanganan |
| `created_by_user` | Link → User | User Frappe yang membuat formulir |

#### `Handover Form Item` *(child)*

| Field | Type | Keterangan |
|---|---|---|
| `device` | Link → Device | Perangkat yang diserahkan |
| `condition_before` | Select | Kondisi sebelum serah terima |
| `notes` | Small Text | Catatan tambahan |

#### `Device Inspection Form` (Formulir Pengecekan)
Satu formulir pengecekan untuk satu perangkat. Satu transaksi bisa punya lebih dari satu formulir pengecekan.

| Field | Type | Keterangan |
|---|---|---|
| `handover_form` | Link → Device Handover Form | Transaksi induk |
| `device` | Link → Device | Perangkat yang diperiksa |
| `inspection_date` | Date | Tanggal pengecekan |
| `overall_result` | Select | Lolos / Tidak Lolos |
| `inspector` | Link → User | User yang melakukan pengecekan |
| `inspection_results` | Table | Child table hasil per poin |

#### `Device Inspection Result` *(child)*

| Field | Type | Keterangan |
|---|---|---|
| `point_name` | Data | Nama poin (di-copy dari template saat insert) |
| `result` | Select | (kosong) / OK / Tidak OK |
| `notes` | Small Text | Catatan per poin |

---

## Python Controller Logic

### `device.py`
**Lifecycle hook:** `validate`

- Perangkat **Satuan**: wajib ada `inventory_no`, dan nilainya harus unik di antara seluruh perangkat Satuan.
- Perangkat **Gabungan**: wajib ada `quantity` minimal 1.

### `device_handover_form.py`
**Lifecycle hooks:** `before_submit`, `on_submit`, `on_cancel`

| Hook | Fungsi |
|---|---|
| `before_submit` | Validasi: semua Perangkat Satuan dalam transaksi wajib memiliki Device Inspection Form dengan `overall_result` terisi |
| `on_submit` | Update `status` dan `current_holder` tiap perangkat sesuai jenis transaksi (Penyerahan → Dipegang Karyawan, Pengembalian → Tersedia) |
| `on_cancel` | Revert status perangkat ke kondisi sebelum transaksi |

### `device_inspection_form.py`
**Lifecycle hook:** `before_insert`

Saat formulir pengecekan pertama kali dibuat, tabel `inspection_results` di-populate otomatis dari `Device Type → inspection_points` milik perangkat yang dipilih. Pemeriksa hanya perlu mengisi kolom `result` per baris.

### `form_access_token.py`
**Lifecycle hook:** `before_insert`

- `token`: di-generate otomatis dengan `frappe.generate_hash(length=32)`
- `created_on`: diisi dengan waktu sekarang
- `expires_on`: diisi 7 hari dari sekarang jika tidak diisi manual

---

## REST API

Base URL: `http://asset.localhost:8000`

Format pemanggilan:
```
GET/POST /api/method/asset_handover.api.<file>.<function>
```

Header untuk endpoint yang butuh login:
```
Authorization: token API_KEY:API_SECRET
Content-Type: application/json
```

Response selalu membungkus data di field `message`:
```json
{ "message": { ... } }
```

---

### `api/device.py`

| Method | Endpoint | Keterangan |
|---|---|---|
| GET | `.device.get_device_list` | Semua perangkat |
| GET | `.device.get_device_detail?device_name=DEV-xxx` | Detail satu perangkat |

---

### `api/handover.py`

| Method | Endpoint | Body / Param |
|---|---|---|
| GET | `.handover.get_handover_list` | — |
| GET | `.handover.get_handover_detail?handover_name=HANDOVER-xxx` | — |
| POST | `.handover.create_handover` | `transaction_type, employee, transaction_date, devices[]` |
| POST | `.handover.submit_handover` | `handover_name` |

Contoh body `create_handover`:
```json
{
  "transaction_type": "Penyerahan",
  "employee": "EMP-001",
  "transaction_date": "2026-06-27",
  "devices": [
    { "device": "DEV-2026-001", "condition_before": "Baik", "notes": "" }
  ]
}
```

---

### `api/inspection.py`

| Method | Endpoint | Body / Param |
|---|---|---|
| GET | `.inspection.get_inspection_list` | `handover_name` (opsional) |
| GET | `.inspection.get_inspection_detail?inspection_name=INSPECT-xxx` | — |
| POST | `.inspection.create_inspection` | `handover_form, device, inspection_date, inspector` |
| POST | `.inspection.save_inspection_results` | `inspection_name, overall_result, results[]` |

Contoh body `save_inspection_results`:
```json
{
  "inspection_name": "INSPECT-2026-001",
  "overall_result": "Lolos",
  "results": [
    { "point_name": "Kondisi layar", "result": "OK", "notes": "" },
    { "point_name": "Baterai berfungsi", "result": "OK", "notes": "" }
  ]
}
```

---

### `api/token.py`

| Method | Endpoint | Auth | Keterangan |
|---|---|---|---|
| POST | `.token.generate_token` | Login | Generate one-time token untuk karyawan |
| GET | `.token.validate_token?token=xxx` | **Guest** | Validasi token, ambil data formulir |
| POST | `.token.submit_employee_form` | **Guest** | Submit tanda tangan karyawan |

Endpoint Guest (`allow_guest=True`) **tidak memerlukan header Authorization**.

Contoh body `submit_employee_form`:
```json
{
  "token": "abc123...",
  "signature_image": "data:image/png;base64,iVBOR..."
}
```

---

### `api/management.py`

Semua endpoint di file ini hanya bisa diakses oleh **Administrator** atau **IT Manager**.

#### User Management

| Method | Endpoint | Body |
|---|---|---|
| GET | `.management.get_user_list` | — |
| POST | `.management.create_user` | `email, full_name, role, password` |
| POST | `.management.update_user_role` | `email, role` |
| POST | `.management.toggle_user_status` | `email, enabled (0/1)` |

Role yang bisa dibuat via API: `IT Manager`, `IT Staff`.
Role `Administrator` hanya bisa dikelola langsung dari Frappe Desk.

#### Device Management

| Method | Endpoint | Body |
|---|---|---|
| POST | `.management.create_device` | `device_name, category, device_type, inventory_no, quantity, condition` |
| POST | `.management.update_device` | `device_name, condition, status, device_type, quantity` |
| POST | `.management.delete_device` | `device_name` |

Catatan delete: perangkat hanya bisa dihapus jika statusnya `Tersedia` **dan** tidak punya riwayat di `Device Inspection Form` maupun `Handover Form Item`.

#### Employee Management

| Method | Endpoint | Body |
|---|---|---|
| GET | `.management.get_employee_list` | — |
| GET | `.management.get_employee_detail?employee_name=EMP-xxx` | — |
| POST | `.management.create_employee` | `employee_name, employee_id, department, position, email, phone` |
| POST | `.management.update_employee` | `employee_name, department, position, email, phone, status` |
| POST | `.management.delete_employee` | `employee_name` |

Catatan delete: karyawan tidak bisa dihapus jika masih memegang perangkat.

#### Device Type Management

| Method | Endpoint | Body |
|---|---|---|
| GET | `.management.get_device_type_list` | — |
| GET | `.management.get_device_type_detail?device_type_name=xxx` | — |
| POST | `.management.create_device_type` | `device_type_name, description, inspection_points[]` |
| POST | `.management.update_device_type` | `device_type_name, description, inspection_points[]` |

Contoh body `create_device_type`:
```json
{
  "device_type_name": "Laptop",
  "description": "Komputer portabel",
  "inspection_points": "[{\"point_name\": \"Kondisi layar\", \"is_mandatory\": 1}]"
}
```

---

## Roles & Permissions

| Role | Akses |
|---|---|
| **Administrator** | Semua fitur termasuk manajemen user |
| **IT Manager** | Semua fitur kecuali pengaturan sistem Frappe |
| **IT Staff** | Read perangkat & karyawan, Create/Edit formulir penyerahan & pengecekan |
| **Karyawan** | Hanya via one-time link (Guest), tidak punya akun Frappe |

Permission per DocType:

| DocType | IT Manager | IT Staff |
|---|---|---|
| Employee | RWCD | R |
| Device | RWCD | R |
| Device Type | RWCD | R |
| Device Handover Form | RWC + Submit + Cancel | RWC |
| Device Inspection Form | RWC | RWC |
| Form Access Token | RWCD | — |

*R=Read, W=Write, C=Create, D=Delete*

---

## One-Time Link Flow

Urutan alur token dari generate hingga karyawan submit:

```
IT Staff/Manager                    Frappe                      Karyawan
     │                                │                              │
     │── POST generate_token ────────>│                              │
     │                                │── Buat Form Access Token     │
     │                                │   token: "abc123..."         │
     │<── { token, url } ────────────│   expires: +7 hari           │
     │                                │                              │
     │── Kirim URL ke karyawan ────────────────────────────────────>│
     │   (WhatsApp/Email)             │                              │
     │                                │                              │
     │                                │<── GET validate_token ───────│
     │                                │    ?token=abc123             │
     │                                │── Cek is_used=0 & belum exp  │
     │                                │── Return data formulir       │
     │                                │──────────────────────────>  │
     │                                │                              │
     │                                │<── POST submit_employee_form─│
     │                                │    token + signature_image   │
     │                                │── Simpan tanda tangan        │
     │                                │── Set is_used = 1            │
     │                                │── Status formulir = Selesai  │
     │                                │──────────────────────────>  │
     │                                │   { status: "signed" }       │
```

Token **tidak bisa digunakan kembali** setelah sekali dipakai (`is_used = 1`).
Token **kedaluwarsa** setelah 7 hari secara default, bisa dikonfigurasi via parameter `expires_days` saat generate.
