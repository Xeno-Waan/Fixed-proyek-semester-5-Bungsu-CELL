# PRODUCT REQUIREMENTS DOCUMENT (PRD) — BACKEND BUNGSU CELL

**Proyek:** Backend API Sistem Operasional Konter & SPK Pemilihan Smartphone (SAW) — Bungsu Cell  
**Versi:** v0.1.0  
**Status:** APPROVED  
**Arsitektur:** REST API — Express.js + MySQL (tanpa ORM, menggunakan driver `mysql2/promise`)

---

## 1. Ringkasan Produk

Backend Bungsu Cell menyediakan layanan REST API dan persistensi basis data MySQL untuk menggantikan penyimpanan lokal (`localStorage` & data dummy) pada frontend React + Vite Bungsu Cell, mencakup 4 domain utama:

1. **POS & Inventaris** (`products`, `sales`, `sale_items`, `stock_movements`).
2. **Manajemen Servis** (`service_orders`, `service_status_history`).
3. **Keuangan PPOB & HP Bekas** (`cash_entries`, `used_phones`).
4. **SPK Rekomendasi Smartphone berbasis SAW** (`saw_criteria`, `smartphones`).

---

## 2. Tujuan Produk

- Menyediakan persistensi data relasional yang konsisten dan terpusat di MySQL.
- Menjaga atomisitas transaksi kritis (khususnya transaksi POS & pemotongan stok menggunakan MySQL Transaction `BEGIN / COMMIT / ROLLBACK`).
- Memastikan kontrak data dan aturan bisnis backend 100% kompatibel dengan tipe dan logika frontend ([src/types/index.ts](../../src/types/index.ts) dan [src/lib/saw.ts](../../src/lib/saw.ts)).
- Menjalankan perhitungan SAW secara deterministik, terverifikasi, dan tahan terhadap edge case.

---

## 3. Batasan Teknologi

- **Runtime:** Node.js LTS (v20+).
- **Framework HTTP:** Express.js (JavaScript/TypeScript sesuai konfigurasi fase awal).
- **Database:** MySQL 8.0+ menggunakan `mysql2/promise` (Connection Pool).
- **Larangan ORM:** Dilarang menggunakan Sequelize, Prisma, TypeORM, Knex, atau ORM/Query Builder sejenis. Seluruh query ditulis dengan SQL murni dan **prepared statements / parameterized queries** (`?`) untuk mencegah SQL Injection.
- **Autentikasi:** Pada v0.1.0 belum mencakup autentikasi/otorisasi produksi (mengikuti fase awal frontend), namun struktur siap diperluas pada fase lanjutan.

---

## 4. Ruang Lingkup Fungsional

### 4.1 Dashboard & Ringkasan Operasional
- Endpoint agregasi ringkasan operasional (pendapatan penjualan hari ini & total, jumlah servis aktif, produk stok menipis, ringkasan saldo kas konter vs PPOB, serta laba HP bekas).

### 4.2 POS & Manajemen Stok
- CRUD / daftar produk aksesoris, casing, charger, tempered glass, kartu perdana, dan voucher fisik.
- Filter kategori dan pencarian produk berdasarkan nama atau kode/barcode.
- Peringatan stok menipis (`stock <= min_stock`).
- Pencatatan transaksi penjualan (`POST /api/sales`) secara **atomik**:
  - Validasi ketersediaan stok seluruh item sebelum mutasi.
  - Tolak transaksi jika stok tidak mencukupi atau `cashReceived < totalAmount`.
  - Kurangi stok produk, simpan record `sales` & `sale_items`, dan catat `stock_movements` (`type = 'out'`) dalam satu transaksi database.
- Penambahan/penyesuaian stok (`stock_movements` dengan `type = 'in'` / `'adjustment'`).

### 4.3 Manajemen Servis
- Penerimaan unit servis baru dengan nomor nota unik (`SRV-YYYYMMDD-XXX`).
- Pembaruan status pengerjaan (`pengecekan` → `proses_perbaikan` → `selesai` / `dibatalkan`) yang otomatis menambah entri kronologis di `service_status_history`.
- Pelacakan status servis berdasarkan nomor nota (`GET /api/services/track/:invoiceNumber`).
- **Batasan Keamanan Ketat:** Sistem **dilarang keras** menerima, memproses, atau menyimpan PIN, password, atau pola kunci layar perangkat pelanggan di tabel mana pun.

### 4.4 Keuangan PPOB & Perdagangan HP Bekas
- Pencatatan arus kas masuk/keluar (`cash_entries`) dengan pemisahan eksplisit `cash_type` (`counter` vs `ppob`) serta `admin_fee` opsional.
- Filter laporan kas berdasarkan rentang tanggal (`startDate`, `endDate`) dan `cashType`.
- Kas operasional PPOB **tidak boleh** otomatis dianggap sebagai pendapatan bersih.
- Pencatatan pembelian HP bekas (`used_phones`), biaya sparepart/perbaikan, target harga jual, serta pencatatan penjualan (`PATCH /api/finance/used-phones/:id/sell`) yang menghitung otomatis:
  `netProfit = actualSellingPrice - (purchasePrice + repairSparepartCost)`.

### 4.5 SPK Rekomendasi Smartphone (SAW)
- CRUD katalog alternatif smartphone baru dan bekas beserta 7 nilai kriteria (`C1`–`C7`).
- Pengambilan daftar kriteria default (`GET /api/criteria`).
- Endpoint perhitungan SAW (`POST /api/saw/calculate`) yang menerima preferensi pelanggan (`weights` untuk `C1`–`C7`, serta filter opsional `minRam`, `maxPrice`, `preferredCondition`):
  - Hanya memproses alternatif `is_active = true`.
  - Mengeluarkan alternatif dengan data kriteria tidak valid (`NaN`, `< 0`, atau `C1 == 0`) ke daftar `excluded` beserta alasannya.
  - Menormalisasi bobot sehingga totalnya = `1`.
  - Normalisasi Cost (`C1`): `r_ij = min(x_j) / x_ij` (aman dari pembagian nol).
  - Normalisasi Benefit (`C2`–`C7`): `r_ij = x_ij / max(x_j)` (jika `max = 0`, hasilnya `0` tanpa `NaN`/`Infinity`).
  - Skor akhir: `V_i = Σ(w_j × r_ij)` dibulatkan 4 desimal.
  - Pengurutan menurun (`finalScore DESC`), dengan tie-breaker deterministik berdasarkan `smartphoneId` menaik (`ASC`).

---

## 5. Kebutuhan Nonfungsional

- **Integritas Data:** Foreign key, `CHECK` constraint, dan MySQL Transaction untuk operasi multi-tabel.
- **Keamanan:** Parameterized query (`mysql2`), validasi payload input eksplisit, CORS terkontrol, dan bebas kredensial sensitif di repository (`.env` di-ignore).
- **Error Handling Konsisten:** Middleware terpusat mengembalikan format JSON seragam dengan kode HTTP yang tepat (`400`, `404`, `409`, `500`).
- **Testabilitas:** Logika bisnis dan perhitungan SAW dipisahkan dari layer routing/DB sehingga dapat diuji secara unit maupun integrasi.

---

## 6. Kriteria Penerimaan

- Seluruh tabel di `db/schema.sql` dan data awal di `db/seed.sql` dapat diimpor bersih ke MySQL.
- Seluruh endpoint pada [API_SPECH.md](./API_SPECH.md) berfungsi sesuai kontrak request/response.
- Transaksi POS dengan stok kurang melakukan `ROLLBACK` penuh tanpa mengubah stok.
- Perhitungan SAW backend menghasilkan skor, ranking, dan daftar `excluded` yang identik dengan [src/lib/saw.ts](../../src/lib/saw.ts).
- Tidak ada kolom atau field PIN/pola kunci layar pada skema maupun API servis.
