# MutasiKu

Aplikasi mobile untuk pengajuan dan pemantauan **mutasi (perpindahan) aset internal** PT Bank Sulteng, Divisi Umum dan Aset: dari pengajuan oleh pegawai, pemeriksaan kelengkapan, verifikasi Bagian Aset, persetujuan pimpinan, sampai konfirmasi akhir dan pembaruan data aset.

Setiap mutasi punya nomor tiket unik, riwayat yang bisa ditelusuri, dan notifikasi di setiap tahap.

> **Status branch:** branch ini (`revisi/alur-mutasi`) memakai **alur revisi** yang mengikuti alur Mutasi Aset Portum. Branch `main` masih memakai alur lama.

---

## Daftar Isi

1. [Alur Mutasi (Revisi)](#alur-mutasi-revisi)
2. [Role dan Hak Akses](#role-dan-hak-akses)
3. [Status Mutasi](#status-mutasi)
4. [Aturan Bisnis Penting](#aturan-bisnis-penting)
5. [Tumpukan Teknis](#tumpukan-teknis)
6. [Struktur Repository](#struktur-repository)
7. [Menjalankan Project](#menjalankan-project)
8. [Akun Demo](#akun-demo)
9. [Menjalankan Test](#menjalankan-test)
10. [Ringkasan API](#ringkasan-api)
11. [Dokumentasi](#dokumentasi)
12. [Batasan](#batasan)

---

## Alur Mutasi (Revisi)

Alur ini terdiri dari **6 tahap**:

```text
1. Pemohon mengajukan mutasi
  • memilih aset terdaftar miliknya (dari "Pilih Aset Terdaftar")
  • memilih lokasi tujuan
  • menjawab "Aset ikut saya pindah?"
  • melampirkan SK SDM (wajib, PDF)
  • menulis alasan mutasi
        ↓  status: diajukan
2. Operator memeriksa kelengkapan
  • memeriksa kelengkapan berkas & SK SDM
  • bila tidak lengkap → DITOLAK (alasan wajib, status final)
  • bila lengkap → diteruskan ke Bagian Aset
        ↓  status: menunggu_verifikasi_bagian_aset
3. Bagian Aset memverifikasi keabsahan data aset
  • hanya memverifikasi dan meneruskan ke Pemimpin Divisi
  • TIDAK bisa menolak dan TIDAK bisa mengembalikan (403)
  • bila PIC baru masih kosong, Bagian Aset wajib memilihnya
    sebelum meneruskan (422 bila PIC masih kosong)
        ↓  status: menunggu_approval_pemimpin_divisi
4. Pemimpin Divisi (approval final, selalu dilibatkan)
  ├── tolak (alasan wajib) → ditolak (final)
  └── setuju
        ↓  status: menunggu_konfirmasi_pemohon
5. Pemohon mengonfirmasi
  • hanya mengonfirmasi Sesuai
  • "Tidak Sesuai" sudah tidak tersedia (422)
        ↓  status: selesai
6. Selesai
  • lokasi dan PIC aset diperbarui di database dalam satu transaksi
  • riwayat mutasi tercatat, pemohon diberi notifikasi "Mutasi Selesai"
```

**Yang sudah tidak ada di alur revisi:**
- Tidak ada loop "Tidak Sesuai" kembali ke Bagian Aset. Setelah Kadiv menyetujui, pemohon hanya mengonfirmasi Sesuai.
- Tidak ada pengembalian pengajuan ke pemohon. Pengajuan yang berakhir hanya berstatus `ditolak` atau `selesai`.
- Operator **bisa** menolak pengajuan yang datanya tidak lengkap. Bagian Aset **tidak bisa** menolak.

Pengajuan yang **ditolak** berstatus final (pengajuan berakhir). Pemohon harus membuat pengajuan mutasi baru untuk aset tersebut.

---

## Role dan Hak Akses

Hanya ada **5 role**. Tidak ada `superadmin`.

| Role | Tugas |
|---|---|
| **Admin** | Mengelola user, role, lokasi/unit, kategori aset, dan data aset |
| **Pemohon** | Mengajukan mutasi aset miliknya, mengonfirmasi hasil mutasi |
| **Operator** | Memeriksa **kelengkapan** berkas & SK SDM, meneruskan ke Bagian Aset, atau menolak bila data tidak lengkap |
| **Bagian Aset** | Memverifikasi **keabsahan** data aset, menentukan PIC baru bila kosong, meneruskan ke pimpinan |
| **Pemimpin Divisi** | Approval final untuk semua pengajuan yang lolos verifikasi |

Satu user memiliki satu role aktif. Pembatasan akses dicek di server, bukan hanya di tampilan aplikasi.

---

## Status Mutasi

| Status | Arti |
|---|---|
| `diajukan` | Menunggu pemeriksaan kelengkapan Operator |
| `menunggu_verifikasi_bagian_aset` | Sudah lengkap, menunggu verifikasi Bagian Aset |
| `menunggu_approval_pemimpin_divisi` | Lolos verifikasi, menunggu keputusan pimpinan |
| `ditolak` | Ditolak Operator (data tidak lengkap) atau Pemimpin Divisi (final) |
| `menunggu_konfirmasi_pemohon` | Disetujui, menunggu konfirmasi Pemohon |
| `selesai` | Pemohon mengonfirmasi Sesuai dan data aset sudah diperbarui |

---

## Aturan Bisnis Penting

- **Aset harus terdaftar.** Pemohon memilih aset dari "Pilih Aset Terdaftar". Input aset bebas (ketik manual) tidak didukung.
- **Pemohon hanya bisa mengajukan mutasi untuk aset yang PIC-nya dirinya sendiri.** Aset yang PIC-nya orang lain tidak muncul di daftar pilihan pemohon, dan pengajuannya ditolak server.
- **Satu aset hanya boleh punya satu mutasi aktif.** Aset terkunci selama memiliki pengajuan aktif. Setelah pengajuan sebelumnya berstatus final (`selesai` atau `ditolak`), aset otomatis terbuka dan dapat diajukan kembali melalui pengajuan baru.
- **SK SDM wajib** (file PDF) pada setiap pengajuan.
- **Aturan PIC** (ditegakkan server, nilai dari client diabaikan):
  - Aset ikut pemohon pindah (*Ya*) → PIC baru otomatis Pemohon.
  - Aset tertinggal (*Tidak*) → PIC baru dikosongkan dan dipilih Bagian Aset saat verifikasi. Meneruskan ke Kadiv tanpa PIC ditolak server (422).
- **Pemimpin Divisi selalu terlibat**, tanpa syarat nilai aset.
- **Data aset (lokasi dan PIC) hanya berubah saat Pemohon mengonfirmasi Sesuai.** Sebelum itu data lama tetap berlaku, termasuk saat pimpinan menyetujui.
- Semua perubahan lokasi dan PIC menghasilkan **riwayat**.
- Transisi status dibungkus transaksi database. Jika salah satu langkah gagal, semua perubahan dibatalkan.
- Transisi status yang tidak sah ditolak server (`409`), role yang salah ditolak (`403`).
- **Nomor mutasi** berformat `KATEGORI-TAHUN-NOURUT`, contoh `TI-2026-0001`. Kode kategori diambil dari kategori aset (default `MUT` bila kategori tidak punya kode).

---

## Tumpukan Teknis

**Aplikasi mobile**
- Flutter (Dart SDK `^3.13`)
- State management: Riverpod (`flutter_riverpod`)
- Routing: go_router
- Token disimpan aman: `flutter_secure_storage`
- HTTP client (`http`), `shared_preferences`, `file_picker`, `google_fonts`
- Arsitektur: *feature-first* + Clean Architecture ringan (`presentation` → `domain` → `data`)

**Backend API**
- Laravel `^13` dengan PHP `^8.3`
- Autentikasi token: Laravel Sanctum
- Database: MySQL (pengembangan lokal bisa memakai SQLite sesuai `.env.example`)
- Notifikasi: Laravel Notification (kanal database)

---

## Struktur Repository

```text
.
├── lib/                      # Kode Flutter
│   ├── app/                  # Tema, router, route guard
│   ├── core/                 # Widget bersama, network, storage, error handling
│   └── features/             # admin, asset, auth, bagian_aset, dashboard,
│                             # kadiv, mutation, notification, operator,
│                             # pemohon, profile
├── test/                     # Test Flutter
├── mutasiku-backend/         # Backend Laravel (API)
│   ├── app/                  # Model, controller API v1, form request
│   ├── database/             # Migration dan seeder
│   ├── routes/api.php        # Daftar endpoint
│   └── tests/                # Test backend
├── dosc/                     # Dokumen produk dan desain (PRD, role flow, dll.)
├── android/ ios/ web/ ...    # Platform Flutter
└── README.md
```

> Folder bernama `dosc` (bukan `docs`). Nama ini sengaja dipertahankan karena dirujuk dokumen lain.

---

## Menjalankan Project

### Prasyarat

- Flutter SDK (Dart `^3.13`) dan emulator atau perangkat
- PHP `^8.3` dan Composer
- Git

### 1. Backend (Laravel)

```bash
cd mutasiku-backend

composer install

# salin konfigurasi
cp .env.example .env          # Windows: copy .env.example .env
php artisan key:generate

# migrasi dan data awal (role, kategori, lokasi, user demo, aset)
php artisan migrate --seed

# jalankan server
php artisan serve
```

Server berjalan di `http://127.0.0.1:8000`. Jika Laravel menanyakan apakah file database SQLite boleh dibuat, jawab **yes**.

Untuk mengulang dari awal (menghapus semua data, hanya untuk pengembangan):

```bash
php artisan migrate:fresh --seed
```

### 2. Aplikasi Flutter

```bash
# dari root repository
flutter pub get
flutter run
```

**Alamat server (`API_BASE_URL`):**

| Perangkat | Alamat | Cara |
|---|---|---|
| Emulator Android | `http://10.0.2.2:8000` | Otomatis, tidak perlu diatur |
| Web / Desktop | `http://127.0.0.1:8000` | Otomatis |
| HP fisik | `http://<IP-LAN-komputer>:8000` | Lihat di bawah |

Untuk HP fisik, jalankan backend agar bisa diakses dari jaringan, lalu beri alamatnya ke Flutter:

```bash
# backend
php artisan serve --host=0.0.0.0 --port=8000

# flutter
flutter run --dart-define=API_BASE_URL=http://192.168.1.10:8000
```

Ganti `192.168.1.10` dengan IP komputer kamu. HP dan komputer harus berada di jaringan yang sama.

---

## Akun Demo

Semua akun dibuat oleh seeder. Password awal: **`password`**. Sistem akan meminta ganti password saat login pertama.

| Role | Email |
|---|---|
| Admin | `admin@mutasiku.test` |
| Pemohon | `pemohon@mutasiku.test` |
| Operator | `operator@mutasiku.test` |
| Bagian Aset | `aset@mutasiku.test` |
| Pemimpin Divisi | `pemimpin@mutasiku.test` |

Pemohon tambahan untuk uji banyak pengguna: `budi.santoso@mutasiku.test`, `ahmad.fauzi@mutasiku.test`, `siti.nurhaliza@mutasiku.test`, `dewi.lestari@mutasiku.test`, `rizky.pratama@mutasiku.test`, `anisa.aulia@mutasiku.test`.

> Akun dan password ini **hanya untuk pengembangan**. Jangan dipakai di server sungguhan.

### Skenario uji cepat (satu siklus penuh)

1. Login **Pemohon** → ajukan mutasi (pilih aset, lokasi tujuan, jawab "Aset ikut saya pindah?", lampirkan PDF).
2. Login **Operator** → buka pengajuan → teruskan (atau tolak bila data tidak lengkap).
3. Login **Bagian Aset** → verifikasi, pilih PIC baru bila diminta → teruskan.
4. Login **Pemimpin Divisi** → setujui (atau tolak).
5. Login **Pemohon** → konfirmasi **Sesuai** → status `selesai`, lokasi dan PIC aset berubah.

Coba juga skenario lain: pengajuan ditolak Operator karena data tidak lengkap, lalu pemohon membuat pengajuan baru; dan pengajuan ditolak Pemimpin Divisi.

---

## Menjalankan Test

```bash
# Backend
cd mutasiku-backend
php artisan test

# Flutter (dari root repository)
flutter test
```

Test backend mencakup autentikasi, pembatasan akses per role, seluruh transisi status, aturan PIC, validasi SK SDM, riwayat, notifikasi, dan CRUD Admin. Test Flutter mencakup route guard, RBAC, form pengajuan, dan alur tiap role.

---

## Ringkasan API

Prefix: `/api/v1`. Semua endpoint, kecuali login, memakai header `Authorization: Bearer <token>`.

| Kelompok | Endpoint & Perilaku |
|---|---|
| Auth | `POST /auth/login`, `GET /auth/me`, `POST /auth/logout`, `POST /auth/change-password` |
| Master data | `GET /locations`, `GET /asset-categories`, `GET /assets`, `GET /assets/{id}`, `GET /assets/{id}/history` |
| Mutasi | `GET /mutations`, `POST /mutations` (pengajuan baru), `GET /mutations/{id}`, `GET /mutations/{id}/document` |
| Operator | `POST /mutations/{id}/forward` (teruskan ke Bagian Aset jika data & SK lengkap, 422 bila tidak lengkap), `POST /mutations/{id}/reject-by-operator` (tolak, alasan wajib, status final), `POST /mutations/{id}/verify` (jalur verifikasi Operator) |
| Bagian Aset | `POST /mutations/{id}/verify-asset` (teruskan ke Pemimpin Divisi; reject/return → 403) |
| Pemimpin Divisi | `POST /mutations/{id}/approve` (setujui mutasi), `POST /mutations/{id}/reject` (tolak mutasi, alasan wajib, status final) |
| Pemohon | `POST /mutations/{id}/confirm` (konfirmasi Sesuai saja; "Tidak Sesuai" → 422), `POST /mutations/{id}/report-discrepancy` (dinonaktifkan, 410 Gone) |
| Notifikasi | `GET /notifications`, `POST /notifications/{id}/read`, `POST /notifications/read-all` |
| Admin | `/admin/users`, `/admin/roles`, `/admin/locations`, `/admin/asset-categories`, `/admin/assets` (CRUD) |

Endpoint lama `POST /mutations/{id}/return-by-operator`, `/reject-by-asset`, dan `/return-by-asset` masih ada di route, tetapi selalu mengembalikan 403 (alur lama sudah ditutup).

Daftar lengkap ada di `mutasiku-backend/routes/api.php`.

---

## Dokumentasi

Dokumen produk dan desain ada di folder `dosc/`:

| Dokumen | Isi |
|---|---|
| `PRD V1.1.md` | Kebutuhan produk, role, status, aturan bisnis |
| `ROLE-FLOW.md` | Alur kerja per role |
| `SCREEN-SPEC.md` | Spesifikasi tiap layar |
| `DESIGN.md`, `WIREFRAME.md` | Design system dan wireframe |
| `TECHNICAL-DESIGN.md`, `PROJECT-SETUP.md` | Arsitektur dan setup teknis |

> **Perhatian:** dokumen di `dosc/` masih menjelaskan **alur lama** (sebelum revisi) dan belum diperbarui. Bila ada perbedaan, **README ini** yang dipakai sebagai acuan untuk alur revisi.

---

## Batasan

- Sistem masih **pra go-live** (belum ada pengguna nyata).
- **Tidak ada SLA atau tenggat** untuk mutasi, dan **tidak ada tiket** di MutasiKu.
- **Tidak ada auto-close** konfirmasi Pemohon. Pengajuan yang sudah disetujui Kadiv menunggu konfirmasi Pemohon sampai dikonfirmasi.
- **Mode offline dan sinkronisasi** (database lokal) belum diimplementasikan.
- **Alur disposal aset**, mutasi massal, dan integrasi ERP di luar cakupan MVP.
