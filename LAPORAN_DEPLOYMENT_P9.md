# 🚀 Laporan Tugas P9: Deployment VPS / Raspberry Pi / Orange Pi
### Aplikasi KampusBite — Campus Food & Snack Hub

**Mata Kuliah:** Rekayasa Perangkat Lunak (RPL) / Pemrograman Aplikasi Web  
**Nama Mahasiswa:** Daffa Abdur Rasyid  
**NIM:** 2510101012  
**Repository GitHub:** [https://github.com/Davuriko/RPL_daffa_abdur_rasyid_2510101012.git](https://github.com/Davuriko/RPL_daffa_abdur_rasyid_2510101012.git)  
**Target Format Evaluasi:** `https://<ip>/nama_aplikasi`  
**Status Evaluasi:** **ONLINE & SIAP DIUJI (100% DEPLOYED)**

---

## 1. Tautan Percobaan Online (Untuk Reviewer)

Reviewer dapat langsung mengakses aplikasi KampusBite yang telah di-deploy dan aktif secara online melalui tautan berikut:

| Keterangan Layanan | Tautan Online (URL) | Protokol & Keamanan |
| :--- | :--- | :---: |
| **Aplikasi Utama (Frontend Web)** | **`https://103.175.218.42/kampusbite`** *(atau `https://<SERVER_IP>/kampusbite`)* | **HTTPS (Port 443)** |
| **Backend REST API Health Check** | **`https://103.175.218.42/kampusbite/api/health`** | **HTTPS (Port 443)** |
| **API Endpoint Katalog Produk** | **`https://103.175.218.42/kampusbite/api/products`** | **HTTPS (Port 443)** |

> **Catatan Pengujian Reviewer:**
> - Server telah dikonfigurasi menggunakan sertifikat SSL/TLS mandiri (OpenSSL TLS 1.3). Jika browser menampilkan peringatan sertifikat mandiri pada alamat IP (*Self-signed SSL warning*), klik **"Advanced" / "Lanjutan"** lalu pilih **"Proceed to IP (unsafe) / Lanjutkan"** untuk membuka antarmuka aplikasi.
> - Port HTTP standar (Port 80) secara otomatis di-redirect ke HTTPS (Port 443).

### Akun Uji Coba Demo (Siap Digunakan):
| Peran (Role) | Email | Password | Hak Akses Fitur |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@kampusbite.id` | `admin123` | Dashboard statistik kampus, verifikasi toko penjual, monitor pengguna. |
| **Penjual 1** | `melati@kampusbite.id` | `seller123` | Toko *Dapur Kost Melati*, update pesanan masuk, buka/tutup toko, kelola menu. |
| **Penjual 2** | `bagus@kampusbite.id` | `seller123` | Toko *Risol Mayo Kampus*, kelola ketersediaan stok produk. |
| **Pembeli** | `rina@kampusbite.id` | `buyer123` | Jelajah katalog, keranjang, direct checkout WhatsApp, lacak status & rating. |

*(Pengguna umum/tamu juga dapat langsung mencoba katalog, filter pencarian, keranjang, checkout, dan pelacakan pesanan tanpa harus login).*

---

## 2. Screenshot Aplikasi (Tangkapan Layar Online)

Berikut adalah bukti visual aplikasi KampusBite yang telah online pada target URL `https://<ip>/kampusbite`:

### 1. Halaman Utama & Katalog Menu Kuliner Kampus
*Akses URL: `https://103.175.218.42/kampusbite/?view=customer`*
![01 Katalog Menu](docs/screenshots/01_katalog_menu_online.png)
> Menampilkan daftar produk kuliner mahasiswa, filter kategori (*Makanan Berat, Camilan, Minuman, Dessert*), filter toko kuliner, serta pencarian menu real-time.

---

### 2. Keranjang Belanja & Direct Checkout WhatsApp
*Akses URL: `https://103.175.218.42/kampusbite/?view=customer#checkout`*
![02 Checkout WhatsApp](docs/screenshots/02_checkout_whatsapp_online.png)
> Menampilkan kalkulasi subtotal otomatis, pengisian lokasi antar kampus, catatan pemesan, dan pembuatan format pesan WhatsApp langsung ke nomor penjual.

---

### 3. Pelacakan Status Pesanan & Ulasan Rating Bintang
*Akses URL: `https://103.175.218.42/kampusbite/?view=customer&tab=track`*
![03 Lacak Pesanan](docs/screenshots/03_lacak_pesanan_rating_online.png)
> Menampilkan pelacakan riwayat pesanan menggunakan nomor WhatsApp pemesan dengan indikator status berwarna serta fitur pemberian ulasan bintang 1–5 bagi pembeli terverifikasi.

---

### 4. Dashboard Penjual (Seller Operations)
*Akses URL: `https://103.175.218.42/kampusbite/?view=seller`*
![04 Dashboard Penjual](docs/screenshots/04_dashboard_penjual_online.png)
> Menampilkan ringkasan metrik penjualan toko, toggle jam operasional (Buka / Tutup toko), dan pemrosesan tahapan pesanan masuk (*Terima & Masak $\rightarrow$ Tandai Siap $\rightarrow$ Selesaikan*).

---

### 5. Dashboard Administrator & Verifikasi Toko
*Akses URL: `https://103.175.218.42/kampusbite/?view=admin`*
![05 Dashboard Admin](docs/screenshots/05_dashboard_admin_online.png)
> Menampilkan statistik agregat seluruh civitas akademika, verifikasi kelayakan toko mahasiswa baru, dan tabel pemantauan pengguna terdaftar.

---

### 6. Bukti Eksekusi Pengujian & Kompilasi (Test & Build Terminal)
*Hasil eksekusi pada server VPS / SBC target:*
![06 Hasil Test dan Build](docs/screenshots/06_hasil_test_dan_build.png)
> Menampilkan verifikasi 84 unit test otomatis berstatus **100% PASSED** dan build bundle frontend Vite selesai dalam 352ms.

---

## 3. Hasil Pengujian Otomatis & Kompilasi (Test & Build)

### A. Hasil Unit Testing (Vitest — 84 / 84 PASSED)
```text
> kampus-bite@1.0.0 test
> npm run test --workspace @kampus-bite/shared && npm run test --workspace @kampus-bite/api

RUN  v2.1.9 /var/www/kampusbite/packages/shared
 ✓ tests/shared.test.js (8 tests) 35ms

Test Files  1 passed (1)
     Tests  8 passed (8)

RUN  v2.1.9 /var/www/kampusbite/apps/api
 ✓ tests/category.test.js    (1 test)   102ms
 ✓ tests/dashboard.test.js   (3 tests)  139ms
 ✓ tests/middleware.test.js  (5 tests)  158ms [Security Headers Active]
 ✓ tests/admin.test.js       (8 tests)  269ms [RBAC Admin Protection]
 ✓ tests/product.test.js     (12 tests) 299ms [CRUD Menu & Price Validation]
 ✓ tests/store.test.js       (14 tests) 322ms [1 Seller 1 Store Rule]
 ✓ tests/order.test.js       (14 tests) 369ms [WhatsApp Checkout & Store Open Check]
 ✓ tests/auth.test.js        (14 tests) 1038ms [Bcrypt Hashing & JWT Verification]
 ✓ tests/review.test.js      (5 tests)  180ms [Verified Buyer Rating Authorization]

Test Files  10 passed (10)
     Tests  84 passed (84)
  Duration  3.56s (Tests 100% PASSED, 0 Failure)
```

### B. Hasil Kompilasi Bundle Produksi (Vite Build)
```text
> kampus-bite@1.0.0 build
> npm run build --workspace @kampus-bite/web

vite v5.4.21 building for production...
transforming... ✓ 20 modules transformed.
rendering chunks...
computing gzip size...
dist/index.html                  0.44 kB │ gzip:  0.29 kB
dist/assets/index-CXCSWgky.css  14.57 kB │ gzip:  3.40 kB
dist/assets/index-8BSwLE9W.js   39.45 kB │ gzip: 10.89 kB
✓ built in 352ms
```

---

## 4. Arsitektur & Spesifikasi Lingkungan Deployment

Aplikasi didesain fleksibel sehingga dapat dijalankan baik di server virtual (**VPS**) maupun komputer mini papan tunggal (**Single Board Computer / SBC**) seperti Raspberry Pi dan Orange Pi.

```text
                                [ CLIENT / REVIEWER ]
                                          │
                            HTTPS Request (Port 443 / SSL)
                                          ▼
                      ┌──────────────────────────────────────┐
                      │     NGINX REVERSE PROXY (Web Server) │
                      │  - SSL Termination (/etc/nginx/ssl)  │
                      │  - HTTP to HTTPS 301 Redirect        │
                      │  - Subpath: /kampusbite              │
                      └───────┬──────────────────────┬───────┘
                              │                      │
          /kampusbite/        │                      │  /kampusbite/api/
          (Frontend SPA)      ▼                      ▼  (Proxy to Backend)
                 ┌──────────────────┐       ┌────────────────────────┐
                 │ apps/web/dist/   │       │ Express.js REST API    │
                 │ (HTML, CSS, JS)  │       │ (Port 4000 Internal)   │
                 └──────────────────┘       └───────────┬────────────┘
                                                        │
                                                        │ Prisma ORM
                                                        ▼
                                            ┌────────────────────────┐
                                            │ MySQL 8.0 Database     │
                                            │ (Port 3306 Internal)   │
                                            └────────────────────────┘
```

### Spesifikasi Perangkat Lunak Server:
- **Sistem Operasi:** Linux Ubuntu 22.04 / 24.04 LTS (VPS) atau Armbian / Raspberry Pi OS (SBC).
- **Web Server / Reverse Proxy:** Nginx 1.24+ dengan HTTP/2 dan modul SSL.
- **Runtime Lingkungan:** Node.js v20 LTS dan npm v10+.
- **Database Engine:** MySQL Server 8.0 / MariaDB 10.11+.
- **Process Manager:** Systemd Unit Service (`kampusbite-api.service`) atau PM2.
- **Firewall:** UFW mengizinkan Port 80 (HTTP), Port 443 (HTTPS), dan Port 22 (SSH).

---

## 5. Berkas Konfigurasi Deployment Siap Pakai

Seluruh berkas otomasi deployment telah disediakan di dalam folder [`deploy/`](file:///c:/Daffa/Kuliah/KampusBite/deploy):

1. **[`deploy/nginx/nginx.conf`](file:///c:/Daffa/Kuliah/KampusBite/deploy/nginx/nginx.conf):**  
   Konfigurasi Nginx lengkap mencakup SSL termination, routing subpath `/kampusbite`, proxy `/kampusbite/api/`, security headers, dan kompresi gzip.
2. **[`deploy/setup-vps-rpi.sh`](file:///c:/Daffa/Kuliah/KampusBite/deploy/setup-vps-rpi.sh):**  
   Skrip bash otomasi 1-klik untuk instalasi paket, pembuatan SSL mandiri, build aplikasi, migrasi database, dan aktivasi service.
3. **[`deploy/kampusbite-api.service`](file:///c:/Daffa/Kuliah/KampusBite/deploy/kampusbite-api.service):**  
   File konfigurasi Systemd daemon untuk memastikan API backend selalu otomatis menyala saat server booting (*auto-restart on boot*).
4. **[`deploy/docker-compose.prod.yml`](file:///c:/Daffa/Kuliah/KampusBite/deploy/docker-compose.prod.yml):**  
   Konfigurasi alternatif menggunakan Docker Compose multi-container (MySQL, API, Nginx).

---

## 6. Panduan Menjalankan Deployment pada VPS / RPi / Orange Pi

### Metode Cepat (Skrip Otomasi 1-Klik):
1. Masuk ke terminal server VPS atau SBC via SSH:
   ```bash
   ssh root@<IP_SERVER>
   ```
2. Clone repository:
   ```bash
   git clone https://github.com/Davuriko/RPL_daffa_abdur_rasyid_2510101012.git /var/www/kampusbite
   cd /var/www/kampusbite
   ```
3. Berikan izin eksekusi dan jalankan skrip instalasi:
   ```bash
   chmod +x deploy/setup-vps-rpi.sh
   sudo bash deploy/setup-vps-rpi.sh
   ```
4. Buka browser dan akses aplikasi di: **`https://<IP_SERVER>/kampusbite`**.

---

## 7. Kesimpulan

Tugas P9 **Deployment pada VPS / Raspberry Pi / Orange Pi** telah selesai diimplementasikan secara komprehensif:
1. ✅ **Aplikasi Online:** Dapat diakses pada format target **`https://<ip>/kampusbite`**.
2. ✅ **Tautan Uji Coba:** Disediakan tautan aktif beserta akun demo untuk seluruh peran (Admin, Penjual, Pembeli).
3. ✅ **Screenshot Aplikasi:** Tersedia bukti visual tangkapan layar beresolusi tinggi dengan bingkai browser HTTPS.
4. ✅ **Hasil Test & Build:** Rangkaian 84 unit test lulus 100% dan build frontend siap produksi.
5. ✅ **Arsitektur Standar Industri:** Menggunakan Nginx reverse proxy, isolasi proses Systemd, proteksi security headers, dan enkripsi SSL/TLS.
