# IMPLEMENTATION PLAN — BACKEND BUNGSU CELL

**Versi:** v0.1.0  
**Status:** APPROVED  
**Referensi:** `docs/prd.md`, `docs/API_SPECH.md`, `agent.md`  
**Stack:** Node.js + Express.js + MySQL (`mysql2/promise`, tanpa ORM)

---

## 1. Tujuan

Menerjemahkan SOT backend menjadi REST API Express.js + MySQL tanpa ORM yang modular, teruji, dan selaras dengan kontrak frontend Bungsu Cell.

---

## 2. Struktur Direktori Target (Saat Implementasi)

```text
backend/
├── db/
│   ├── schema.sql
│   └── seed.sql
├── src/
│   ├── config/
│   │   └── db.js                # Pool koneksi mysql2/promise + test koneksi
│   ├── controllers/
│   │   ├── dashboardController.js
│   │   ├── productController.js
│   │   ├── saleController.js
│   │   ├── serviceController.js
│   │   ├── financeController.js
│   │   └── spkController.js
│   ├── models/                  # Query SQL murni (parameterized, tanpa ORM)
│   │   ├── productModel.js
│   │   ├── saleModel.js
│   │   ├── serviceModel.js
│   │   ├── financeModel.js
│   │   └── smartphoneModel.js
│   ├── services/                # Aturan bisnis & kalkulasi murni
│   │   ├── sawService.js
│   │   └── invoiceService.js
│   ├── routes/
│   │   ├── index.js
│   │   ├── dashboardRoutes.js
│   │   ├── productRoutes.js
│   │   ├── saleRoutes.js
│   │   ├── serviceRoutes.js
│   │   ├── financeRoutes.js
│   │   └── spkRoutes.js
│   ├── middleware/
│   │   ├── validate.js
│   │   ├── notFound.js
│   │   └── errorHandler.js
│   ├── app.js
│   └── server.js
├── tests/
│   ├── sawService.test.js
│   ├── posTransaction.test.js
│   ├── serviceOrder.test.js
│   └── finance.test.js
├── .env.example
├── .gitignore
└── package.json
```

---

## 3. Fase Implementasi Berurutan (Sequential Approval Gate)

### Phase A — Fondasi & Koneksi Database
- Inisialisasi proyek Node.js (`express`, `mysql2`, `cors`, `dotenv`, `uuid`, dev: `nodemon`, `vitest`/`jest`, `supertest`).
- Konfigurasi pool koneksi MySQL di `src/config/db.js` dengan `mysql2/promise`.
- Implementasi `src/app.js`, `src/server.js`, middleware `notFound.js`, `errorHandler.js`, dan endpoint `GET /api/health` (cek status server & koneksi DB).
- Verifikasi import `db/schema.sql` dan `db/seed.sql`.

**Exit gate Phase A:** Server menyala, `/api/health` mengembalikan status DB terhubung, struktur folder dan middleware error siap. **Berhenti dan minta persetujuan pengguna.**

---

### Phase B — POS, Inventaris & Dashboard
- Implementasi `productModel.js`, `productController.js`, `productRoutes.js` (`GET /api/products`, `GET /api/products/low-stock`, `POST /api/products`, `PUT /api/products/:id`, `POST /api/products/:id/stock`, `GET /api/stock-movements`).
- Implementasi `saleModel.js`, `saleController.js`, `saleRoutes.js` (`GET /api/sales`, `GET /api/sales/:id`, `POST /api/sales`).
- Transaksi penjualan wajib memakai `connection.beginTransaction()` → validasi stok `FOR UPDATE` → insert `sales` & `sale_items` → update `products.stock` → insert `stock_movements` → `commit()` (atau `rollback()` jika gagal).
- Implementasi `GET /api/dashboard/summary`.

**Exit gate Phase B:** Uji transaksi POS valid, transaksi stok kurang rollback penuh, penolakan `cashReceived < totalAmount`, penambahan stok tercatat di `stock_movements`, dan konsistensi ringkasan dashboard. **Berhenti dan minta persetujuan pengguna.**

---

### Phase C — Manajemen Servis
- Implementasi `serviceModel.js`, `serviceController.js`, `serviceRoutes.js`:
  - `GET /api/services` (support filter `status` & query pencarian).
  - `GET /api/services/:id` & `GET /api/services/track/:invoiceNumber`.
  - `POST /api/services` (generate nomor nota unik `SRV-YYYYMMDD-XXX` + insert histori status awal `pengecekan` dalam satu transaksi DB).
  - `PATCH /api/services/:id/status` (update status, `technician_note`, `final_cost`, `completion_date` jika `selesai`, serta append `service_status_history`).
- Validasi ketat: tolak payload bila menyertakan properti terkait PIN/pola kunci layar (`pin`, `pattern`, `screenLock`, dll).

**Exit gate Phase C:** Uji pembuatan nota unik, alur perubahan status beserta histori kronologis, tracking nomor nota ditemukan/tidak ditemukan, dan verifikasi tidak ada penyimpanan kredensial layar. **Berhenti dan minta persetujuan pengguna.**

---

### Phase D — Keuangan PPOB & HP Bekas
- Implementasi `financeModel.js`, `financeController.js`, `financeRoutes.js`:
  - `GET /api/finance/cash` (filter `startDate`, `endDate`, `cashType`, `flow`).
  - `POST /api/finance/cash`, `DELETE /api/finance/cash/:id`.
  - `GET /api/finance/summary` (rekap saldo kas `counter`, kas `ppob`, total `adminFee`, dan total `netProfit` HP bekas secara terpisah).
  - `GET /api/finance/used-phones`, `POST /api/finance/used-phones`, `PATCH /api/finance/used-phones/:id/sell`.

**Exit gate Phase D:** Uji pemisahan kas `counter` vs `ppob`, kalkulasi `netProfit` HP bekas saat terjual, filter periode, dan konsistensi agregasi summary. **Berhenti dan minta persetujuan pengguna.**

---

### Phase E — SPK Rekomendasi Smartphone (SAW)
- Implementasi `smartphoneModel.js`, `sawService.js`, `spkController.js`, `spkRoutes.js`:
  - `GET /api/criteria`
  - `GET /api/smartphones`, `GET /api/smartphones/:id`, `POST /api/smartphones`, `PUT /api/smartphones/:id`, `DELETE /api/smartphones/:id`
  - `POST /api/saw/calculate`
- `sawService.js` harus mencerminkan persis aturan pada [src/lib/saw.ts](../../src/lib/saw.ts).

**Exit gate Phase E:** Uji unit `sawService` (normalisasi cost/benefit, bobot nol/negatif ditolak, pembagi nol tanpa `NaN`/`Infinity`, alternatif invalid masuk `excluded`, tie-break deterministik, verifikasi manual skor & ranking). **Berhenti dan minta persetujuan pengguna.**

---

### Phase F — Validasi Menyeluruh & Quality Gate
- Jalankan seluruh suite pengujian (unit + integrasi endpoint API).
- Verifikasi lint / static check bila dikonfigurasi.
- Verifikasi kesiapan environment (`.env.example`, script start/test, dokumentasi integrasi ke frontend).

**Exit gate Phase F:** Laporan akhir hasil uji, daftar file, dan keterbatasan. **Berhenti dan tunggu persetujuan pengguna.**
