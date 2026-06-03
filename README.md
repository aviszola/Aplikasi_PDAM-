# 💧 PDAM Smart Management

Aplikasi Flutter untuk manajemen sistem PDAM berbasis mobile yang memungkinkan **Admin** dan **Customer** mengelola tagihan air, pembayaran, dan layanan secara digital.

---

## 📑 Daftar Isi

- [Tentang Aplikasi](#tentang-aplikasi)
- [Arsitektur Aplikasi](#arsitektur-aplikasi)
- [Flow Aplikasi (Application Flow)](#flow-aplikasi-application-flow)
- [Struktur Proyek](#struktur-proyek)
- [Teknologi & Dependencies](#teknologi--dependencies)
- [API Endpoints](#api-endpoints)
- [Fitur Lengkap](#fitur-lengkap)

---

## Tentang Aplikasi

**PDAM Smart Management** adalah aplikasi untuk mengelola data pelanggan PDAM, tagihan bulanan, pembayaran, dan layanan. Terdapat dua peran (role) utama:

1. **Admin** — Mengelola sistem secara keseluruhan.
2. **Customer (Pelanggan)** — Melihat tagihan dan melakukan pembayaran.

Aplikasi menggunakan REST API berbasis token JWT dengan backend di `https://learn.smktelkom-mlg.sch.id/pdam`.

---

## Arsitektur Aplikasi

### Pola Arsitektur

Aplikasi menggunakan **modular stateless/stateful widget pattern** dengan **service layer** terpisah:

```
┌─────────────────────────────────────────────────────┐
│                     UI Layer                         │
│  (Screens / Pages / Widgets)                        │
│  - admin_dashboard.dart                             │
│  - customer_dashboard.dart                          │
│  - loginscreen.dart                                 │
│  - splashscreen.dart                                │
│  - etc.                                             │
├─────────────────────────────────────────────────────┤
│                  Service Layer                       │
│  (Business Logic / API Calls)                       │
│  - authServices.dart                                │
│  - bill_service.dart                                │
│  - payment_service.dart                             │
│  - dashboard_service.dart                           │
│  - custumerService.dart                             │
│  - etc.                                             │
├─────────────────────────────────────────────────────┤
│                API / Network Layer                   │
│  - api.dart (Dio config, interceptors)              │
├─────────────────────────────────────────────────────┤
│                  Model Layer                         │
│  - bill_model.dart                                  │
│  - payment_model.dart                               │
│  - loginResponse.dart                               │
│  - profileResponse.dart                             │
│  - registerResponse.dart                            │
│  - service_model.dart                               │
├─────────────────────────────────────────────────────┤
│               Local Storage                         │
│  - shared_preferences (token, role)                 │
└─────────────────────────────────────────────────────┘
```

### Aliran Data

```
User Interaction → Widget (Stateful/Stateless) → Service → Dio (HTTP Client)
                                                             ↓
                                                   API Server (Backend)
                                                             ↓
                                              Response JSON → Model
                                                             ↓
                                             setState() → UI Update
```

---

## Flow Aplikasi (Application Flow)

### 1. Alur Startup (Awal Buka Aplikasi)

```
[Launch App]
     │
     ▼
[SplashScreen]
     │
     ├── Animasi splash (water drop loader) ≈ 3.2 detik
     │
     ├── _checkAuth()
     │     │
     │     ├── Baca token & role dari SharedPreferences
     │     │
     │     ├── Jika token ada:
     │     │     ├── Panggil API GET /admins/me atau /customers/me (validasi token)
     │     │     ├── Jika valid & role == 'ADMIN'    → Dashboard Admin
     │     │     ├── Jika valid & role == 'CUSTOMER' → Dashboard Customer
     │     │     └── Jika invalid (401) → hapus token → LoginScreen
     │     │
     │     └── Jika token tidak ada → LoginScreen
     │
     └── [Navigate] → LoginScreen / AdminDashboard / CustomerDashboard
```

### 2. Alur Login

```
[LoginScreen]
     │
     ├── Input: Username & Password
     │
     └── _handleLogin()
           │
           ├── Validasi form (tidak boleh kosong)
           │
           ├── POST /auth { username, password }
           │
           ├── Jika success:
           │     ├── Simpan token → SharedPreferences
           │     ├── Simpan role → SharedPreferences
           │     ├── Jika role == 'ADMIN'    → AdminDashboard
           │     └── Jika role == 'CUSTOMER' → CustomerDashboard
           │
           └── Jika gagal → Tampilkan error alert (merah)
```

### 3. Alur Registrasi

```
[LoginScreen] → Klik "Daftar di sini"
     │
     ▼
[RoleSelectionScreen]
     │
     ├── Pilih "ADMIN" → RegisterAdminScreen
     │     ├── Form: Username, Password, Nama, No. Telepon
     │     └── POST /admins → RegisterResponse
     │
     └── Pilih "CUSTOMER" → RegisterCustomerScreen
           ├── Form: Username, Password, Nama, No. Telepon, Alamat
           └── POST /customers → RegisterResponse
```

### 4. Alur Admin Dashboard

```
[AdminDashboard]
     │
     ├── Tab 0: Dashboard (Beranda)
     │     ├── Header: Welcome + Notifikasi (bell icon dengan badge)
     │     ├── Stats: Jumlah Customer, Pembayaran perlu verifikasi, Layanan
     │     ├── Quick Actions: Tambah Customer, Buat Tagihan, Kelola Layanan, Verifikasi
     │     ├── Grafik Pemakaian (AdminBillingSummary)
     │     └── Recent Activity
     │
     ├── Tab 1: Kelola Layanan (AdminServicesScreen)
     │     ├── CRUD Layanan PDAM (Gold, Premium, Regular)
     │     └── POST/PATCH/DELETE /services
     │
     ├── Tab 2: Kelola Customer
     │     ├── Search & Filter customer
     │     ├── List customer dengan status (Gold, Premium, Regular, Menunggak)
     │     └── Tap customer → AdminCustomerDetailPage
     │
     ├── Tab 3: Kelola Tagihan
     │     ├── Filter: Semua, Belum Bayar, Perlu Verifikasi, Lunas
     │     ├── Search by nama/ID
     │     ├── Tap tagihan → AdminBillDetailPage
     │     └── FAB → CreateBillSheet (Buat tagihan baru)
     │
     └── Tab 4: Profile
```

### 5. Alur Customer Dashboard

```
[CustomerDashboard]
     │
     ├── Tab 0: Dashboard (Beranda)
     │     ├── WelcomeHeader (nama & nomor PDAM)
     │     ├── BillStatusCard (total tagihan belum dibayar + tombol Bayar)
     │     ├── UsageChartCard (grafik pemakaian 6 bulan terakhir)
     │     └── Recent Payments (3 pembayaran terakhir)
     │
     ├── Tab 1: Tagihan Saya
     │     ├── List semua tagihan
     │     ├── Status: Lunas / Menunggu Verifikasi / Belum Bayar
     │     └── Tap tagihan → DetailTagihanScreen
     │
     ├── Tab 2: Pembayaran
     │     ├── Ringkasan: Terverifikasi / Menunggu
     │     ├── Search transaksi
     │     └── List riwayat pembayaran
     │
     └── Tab 3: Profile
```

### 6. Alur Pembayaran (Customer)

```
[CustomerDashboard]
     │
     ├── Tap "Bayar Sekarang" pada tagihan
     │     └── _showPaymentUploadSheet(bill)
     │
     └── [PaymentUploadSheet]
           │
           ├── Ambil foto / pilih dari galeri (ImagePicker)
           │
           └── Upload:
                 ├── POST /payments (multipart: bill_id + file)
                 ├── Jika sukses:
                 │     ├── Tutup sheet
                 │     ├── Reload dashboard
                 │     └── Tampilkan success dialog
                 └── Jika gagal → Tampilkan snackbar error
```

### 7. Alur Verifikasi Pembayaran (Admin)

```
[AdminDashboard]
     │
     ├── Quick Action "Verifikasi"
     │     └── _showVerifyPaymentsSheet()
     │
     └── [VerifyPaymentsSheet]
           │
           ├── GET /payments → filter unverified
           │
           ├── List pembayaran menunggu verifikasi
           │
           ├── Tap "Setujui":
           │     └── PATCH /payments/{id}/accepted
           │           → Reload dashboard + snackbar sukses
           │
           └── Tap "Tolak":
                 └── PATCH /payments/{id}/rejected
                       → Reload dashboard + snackbar sukses
```

### 8. Alur Notifikasi

#### Admin:
```
[AdminDashboard._loadDashboardData()]
     │
     ├── GET /customers → customer_count
     ├── GET /payments → unverified_payment_count (filter verified == false)
     └── GET /services → service_count
           │
           ▼
     [AdminWelcomeHeader.notificationCount = _unverifiedPaymentCount]
           │
           ├── Jika count > 0 → Badge merah (dot) muncul di bell icon
           ├── Jika count == 0 → Badge tidak muncul
           │
           └── Tap bell icon → _showNotificationDialog()
                 ├── Jika count > 0 → "X pembayaran menunggu verifikasi" (peringatan)
                 └── Jika count == 0 → "Semua pembayaran sudah terverifikasi" (centang hijau)
```

#### Customer:
```
[CustomerDashboard._loadDashboardData()]
     │
     ├── GET /customers/me (profile)
     └── GET /bills/my → hitung _totalUnpaidAmount (tagihan belum dibayar & tidak pending)
           │
           ▼
     [AppBar notification icon]
           │
           ├── Jika _totalUnpaidAmount > 0 → Badge merah (dot) muncul
           ├── Jika _totalUnpaidAmount == 0 → Badge tidak muncul
           │
           └── Tap bell icon → _showNotificationDialog()
                 ├── Jika ada tunggakan → "Total tunggakan Anda: Rp X"
                 └── Jika lunas → "Semua tagihan lunas"
```

### 9. Alur Auto-Logout (401 & 404)

```
[Any API Request (Dio Interceptor)]
     │
     ├── Response status 401 (Unauthorized)
     │     └── Hapus token & role dari SharedPreferences
     │           └── Redirect ke LoginScreen + snackbar "Sesi berakhir"
     │
     └── Response status 404 pada /admins/me atau /customers/me
           └── Hapus token & role dari SharedPreferences
                 └── Redirect ke LoginScreen
```

---

## Struktur Proyek

```
lib/
├── main.dart                          # Entry point aplikasi
│
├── models/                            # Model data (DTO)
│   ├── alertberhasil.dart
│   ├── bill_model.dart
│   ├── custumermodel.dart
│   ├── loginResponse.dart
│   ├── payment_model.dart
│   ├── profileResponse.dart
│   ├── registerResponse.dart
│   └── service_model.dart
│
├── providers/                         # State management (Provider)
│   ├── auth_provider.dart
│   └── profile_provider.dart
│
├── screens/                           # Halaman-halaman aplikasi
│   ├── splashscreen.dart              # Splash + auto-auth check
│   ├── loginscreen.dart               # Login form
│   ├── roleselection.dart             # Pilih peran (Admin/Customer)
│   ├── registeradminscreen.dart       # Registrasi Admin
│   ├── registercustumerscreen.dart    # Registrasi Customer
│   ├── profilescreen.dart             # Profile screen
│   │
│   ├── admin/                         # Admin pages
│   │   ├── admin_dashboard.dart       # Dashboard Admin (main)
│   │   ├── admin_bill_detail.dart     # Detail tagihan (admin)
│   │   ├── admin_customer_detail.dart # Detail customer (admin)
│   │   ├── admin_services_screen.dart # CRUD layanan
│   │   └── widgets/                   # Admin widgets
│   │       ├── admin_welcome_header.dart
│   │       ├── admin_stats_row.dart
│   │       ├── admin_quick_actions.dart
│   │       ├── admin_billing_summary.dart
│   │       ├── admin_recent_activity.dart
│   │       └── admin_bottom_nav.dart
│   │
│   └── customer/                      # Customer pages
│       ├── customer_dashboard.dart    # Dashboard Customer (main)
│       ├── detail_tagihan_screen.dart # Detail tagihan
│       ├── qr_scanner_screen.dart     # QR Scanner
│       ├── qris_payment_screen.dart   # QRIS Payment
│       └── widgets/                   # Customer widgets
│           ├── welcome_header.dart
│           ├── bill_status_card.dart
│           ├── usage_chart_card.dart
│           ├── payment_history_card.dart
│           ├── payment_item.dart
│           ├── bill_list_item.dart
│           ├── dashboard_bottom_nav.dart
│           ├── animated_fab.dart
│           ├── animated_bottom_nav.dart
│           └── filter_chips.dart
│
├── services/                          # Service layer (API calls)
│   ├── api.dart                       # Dio config + interceptors
│   ├── authServices.dart              # Auth (login, register, profile)
│   ├── bill_service.dart              # Bill CRUD
│   ├── custumerService.dart           # Customer CRUD
│   ├── dashboard_service.dart         # Dashboard data aggregation
│   ├── payment_service.dart           # Payment CRUD + upload
│   ├── profile_service.dart           # Profile update
│   ├── app_owner_service.dart         # App owner registration
│   └── pdam_service.dart              # PDAM service
│
└── utils/                             # Utility
    └── receipt_pdf.dart               # Generate PDF struk pembayaran
```

---

## Teknologi & Dependencies

| Package | Versi | Fungsi |
|---------|-------|--------|
| `flutter` | ^3.8.0 | Framework utama |
| `dio` | ^5.9.2 | HTTP client & interceptor |
| `shared_preferences` | ^2.5.3 | Local storage (token, role) |
| `image_picker` | ^1.0.0 | Pilih gambar dari kamera/galeri |
| `fl_chart` | ^0.69.2 | Grafik pemakaian air |
| `provider` | ^6.1.2 | State management |
| `mobile_scanner` | ^6.0.0 | QR Code scanner |
| `pdf` | ^3.11.2 | Generate PDF struk |
| `printing` | ^5.13.4 | Print PDF |
| `path_provider` | ^2.1.5 | Path file lokal |
| `open_filex` | ^4.5.0 | Buka file PDF |

---

## API Endpoints

### Autentikasi
| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | `/auth` | Login (mendapatkan token JWT) |
| GET | `/admins/me` | Profil admin (dengan token) |
| GET | `/customers/me` | Profil customer (dengan token) |

### Admin
| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | `/admins` | Register admin |
| GET | `/admins` | Get all admins |
| GET | `/admins/:id` | Get admin by ID |
| PATCH | `/admins/:id` | Update admin |
| DELETE | `/admins/:id` | Delete admin |

### Customer
| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | `/customers` | Register customer |
| GET | `/customers` | Get all customers |
| GET | `/customers/:id` | Get customer by ID |
| PATCH | `/customers/:id` | Update customer |
| DELETE | `/customers/:id` | Delete customer |

### Tagihan (Bills)
| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | `/bills` | Buat tagihan baru |
| GET | `/bills` | Get all bills |
| GET | `/bills/my` | Get bills customer (dengan token) |
| GET | `/bills/:id` | Get bill by ID |
| DELETE | `/bills/:id` | Hapus tagihan |

### Pembayaran (Payments)
| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | `/payments` | Upload bukti pembayaran |
| GET | `/payments` | Get all payments |
| GET | `/payments/my` | Get payments customer (dengan token) |
| PATCH | `/payments/:id/accepted` | Verifikasi pembayaran (setujui) |
| PATCH | `/payments/:id/rejected` | Verifikasi pembayaran (tolak) |

### Layanan (Services)
| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | `/services` | Buat layanan baru |
| GET | `/services` | Get all services |
| PATCH | `/services/:id` | Update layanan |
| DELETE | `/services/:id` | Hapus layanan |

### App Owners
| Method | Endpoint | Deskripsi |
|--------|----------|-----------|
| POST | `/app-owners` | Register app owner |

---

## Fitur Lengkap

### 🔐 Autentikasi & Keamanan
- Login dengan JWT token
- Auto-logout jika token expired (401)
- Auto-logout jika akun dihapus (404)
- Penyimpanan token lokal menggunakan SharedPreferences
- Role-based routing (ADMIN / CUSTOMER)

### 👤 Admin
- Dashboard dengan statistik real-time (customer, pembayaran, layanan)
- CRUD layanan PDAM (Gold/Premium/Regular)
- CRUD customer
- Buat tagihan bulanan
- Verifikasi bukti pembayaran (setujui/tolak)
- Detail tagihan & detail customer
- Filter dan search customer & tagihan

### 👥 Customer
- Dashboard dengan ringkasan tagihan
- Grafik pemakaian air 6 bulan
- Lihat daftar tagihan
- Upload bukti pembayaran (kamera/galeri)
- Riwayat pembayaran dengan search
- Cetak struk pembayaran (PDF)

### 🔔 Notifikasi
- **Admin**: Badge merah muncul jika ada pembayaran belum diverifikasi
- **Customer**: Badge merah muncul jika ada tagihan belum dibayar
- Dialog notifikasi menampilkan informasi dinamis berdasarkan data real dari API

### 🎨 UI/UX
- Animasi splash screen dengan water drop loader
- Gradient & wave background pada login
- Responsive layout (mobile & tablet/wide screen)
- Animated transitions & micro-interactions
- Modern design dengan warna biru (primary: #007DF1)

---

## Cara Menjalankan

```bash
# Clone repositori
git clone <repo-url>
cd ukl

# Install dependencies
flutter pub get

# Jalankan aplikasi
flutter run
```

> ⚠️ **Catatan**: Ganti `appKey` di `lib/services/api.dart` dengan `owner_token` Anda yang valid dari Postman Register App Owners.

---

© 2026 PDAM Smart Management - UKL Project SMK Telkom Malang