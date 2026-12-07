# API SPECIFICATION — BACKEND BUNGSU CELL (`API_SPECH.md`)

**Base URL:** `http://localhost:3000/api`  
**Format Payload:** `application/json`  
**Autentikasi:** Belum diaktifkan pada v0.1.0.

---

## Format Response Standar

### Sukses
```json
{
  "success": true,
  "data": {}
}
```
Atau untuk operasi pembuatan/pembaruan dengan pesan:
```json
{
  "success": true,
  "message": "Keterangan singkat",
  "data": {}
}
```

### Error (`400` / `404` / `409` / `500`)
```json
{
  "success": false,
  "error": {
    "code": "VALIDATION_ERROR",
    "message": "Deskripsi error yang jelas"
  }
}
```

---

## 1. Health & Dashboard

| Method | Path | Deskripsi |
|---|---|---|
| `GET` | `/health` | Cek status server Express dan koneksi pool MySQL. |
| `GET` | `/dashboard/summary` | Ringkasan penjualan, stok menipis, servis aktif, dan ringkasan kas/HP bekas. |

---

## 2. POS & Inventaris (`products`, `sales`, `stock_movements`)

| Method | Path | Deskripsi | Query / Body |
|---|---|---|---|
| `GET` | `/products` | Daftar seluruh produk. | Query opsional: `?category=...&search=...` |
| `GET` | `/products/low-stock` | Daftar produk dengan `stock <= minStock`. | – |
| `GET` | `/products/:id` | Detail satu produk. | – |
| `POST` | `/products` | Tambah produk baru. | `{ code, name, category, price, costPrice, stock, minStock, unit }` |
| `PUT` | `/products/:id` | Ubah data produk. | `{ code, name, category, price, costPrice, minStock, unit }` |
| `POST` | `/products/:id/stock` | Penambahan atau penyesuaian stok (`StockMovement`). | `{ type: "in" | "adjustment", quantity, note }` |
| `GET` | `/stock-movements` | Riwayat mutasi stok. | Query opsional: `?productId=...` |
| `GET` | `/sales` | Riwayat transaksi penjualan beserta itemnya. | Query opsional: `?startDate=...&endDate=...` |
| `GET` | `/sales/:id` | Detail transaksi penjualan & item. | – |
| `POST` | `/sales` | Catat transaksi penjualan baru (atomik: cek stok, potong stok, catat `sales`, `sale_items`, `stock_movements`). | `{ items: [{ productId, quantity }], cashReceived, cashierName }` |

### Aturan Validasi `POST /sales`
- `items` minimal 1 item, masing-masing `quantity > 0`.
- Jika stok salah satu item kurang (`product.stock < quantity`), transaksi **ditolak (`409` / `400`)** dan seluruh perubahan di-rollback.
- `cashReceived` wajib `>= totalAmount`.
- `invoiceNumber` digenerate otomatis unik (`INV-YYYYMMDD-XXX`).

---

## 3. Manajemen Servis (`service_orders`, `service_status_history`)

| Method | Path | Deskripsi | Query / Body |
|---|---|---|---|
| `GET` | `/services` | Daftar order servis beserta `statusHistory`. | Query opsional: `?status=...&search=...` |
| `GET` | `/services/track/:invoiceNumber` | Pelacakan servis publik berdasarkan nomor nota (case-insensitive). | – |
| `GET` | `/services/:id` | Detail order servis berdasarkan ID. | – |
| `POST` | `/services` | Buat order servis baru (otomatis buat `invoiceNumber` `SRV-YYYYMMDD-XXX` dan histori `pengecekan`). | `{ customerName, customerPhone, deviceType, deviceBrand, complaint, estimatedCost, updatedBy? }` |
| `PATCH` | `/services/:id/status` | Perbarui status servis & tambah catatan ke `service_status_history`. | `{ status, note, updatedBy, finalCost? }` |
| `DELETE` | `/services/:id` | Hapus order servis (jika diperlukan koreksi admin). | – |

### Aturan Keamanan Servis
- Dilarang mengirim atau menyimpan field `pin`, `pattern`, `screenLock`, atau kredensial kunci layar pelanggan. Jika terdeteksi di payload, API mengembalikan `400 VALIDATION_ERROR`.

---

## 4. Keuangan PPOB & HP Bekas (`cash_entries`, `used_phones`)

| Method | Path | Deskripsi | Query / Body |
|---|---|---|---|
| `GET` | `/finance/cash` | Daftar entri kas dengan filter. | Query opsional: `?cashType=counter|ppob&flow=in|out&startDate=...&endDate=...&category=...` |
| `POST` | `/finance/cash` | Tambah catatan kas konter atau PPOB. | `{ cashType, flow, amount, adminFee?, category, description, referenceId?, date? }` |
| `DELETE` | `/finance/cash/:id` | Hapus entri kas. | – |
| `GET` | `/finance/summary` | Rekap saldo terpisah kas `counter`, kas `ppob`, total `adminFee`, dan total laba HP bekas. | Query opsional: `?startDate=...&endDate=...` |
| `GET` | `/finance/used-phones` | Daftar stok & riwayat perdagangan HP bekas. | Query opsional: `?isSold=true|false` |
| `POST` | `/finance/used-phones` | Catat pembelian HP bekas baru. | `{ brand, model, conditionDescription, purchasePrice, repairSparepartCost, targetSellingPrice, purchaseDate? }` |
| `PUT` | `/finance/used-phones/:id` | Perbarui data/biaya perbaikan HP bekas sebelum terjual. | `{ conditionDescription?, repairSparepartCost?, targetSellingPrice? }` |
| `PATCH` | `/finance/used-phones/:id/sell` | Tandai HP bekas terjual dan hitung `netProfit`. | `{ actualSellingPrice, soldDate? }` |

### Rumus Laba HP Bekas
```text
netProfit = actualSellingPrice - (purchasePrice + repairSparepartCost)
```

---

## 5. SPK Rekomendasi Smartphone — SAW (`saw_criteria`, `smartphones`)

| Method | Path | Deskripsi | Query / Body |
|---|---|---|---|
| `GET` | `/criteria` | Ambil 7 kriteria SAW (`C1`–`C7`) beserta atribut (`cost`/`benefit`) dan `defaultWeight`. | – |
| `GET` | `/smartphones` | Daftar seluruh unit smartphone katalog SPK. | Query opsional: `?isActive=true|false&condition=...` |
| `GET` | `/smartphones/:id` | Detail smartphone beserta objek `specs` dan `criteria`. | – |
| `POST` | `/smartphones` | Tambah alternatif smartphone baru. | `{ brand, model, condition, price, specs, criteria, isActive?, imageUrl? }` |
| `PUT` | `/smartphones/:id` | Ubah data spesifikasi/kriteria smartphone. | Sama dengan `POST /smartphones` |
| `DELETE` | `/smartphones/:id` | Hapus alternatif smartphone. | – |
| `POST` | `/saw/calculate` | Hitung normalisasi, bobot ternormalisasi, skor akhir, ranking, Top 3, dan `excluded`. | `{ weights: { C1..C7 }, minRam?, maxPrice?, preferredCondition? }` |

### Contoh Request & Response `POST /api/saw/calculate`

**Request:**
```json
{
  "weights": {
    "C1": 25,
    "C2": 15,
    "C3": 15,
    "C4": 15,
    "C5": 10,
    "C6": 10,
    "C7": 10
  },
  "minRam": 8,
  "maxPrice": 3000000,
  "preferredCondition": "all"
}
```

**Response (`200 OK`):**
```json
{
  "success": true,
  "data": {
    "normalizedWeights": {
      "C1": 0.25, "C2": 0.15, "C3": 0.15,
      "C4": 0.15, "C5": 0.1, "C6": 0.1, "C7": 0.1
    },
    "results": [
      {
        "smartphoneId": "sp-004",
        "model": "Redmi Note 10 Pro (8/128) - Bekas",
        "condition": "bekas_mulus",
        "price": 1850000,
        "normalizedScores": { "C1": 1, "C2": 1, "C3": 0.5, "C4": 1, "C5": 0.8, "C6": 1, "C7": 0.8 },
        "weightedScores": { "C1": 0.25, "C2": 0.15, "C3": 0.075, "C4": 0.15, "C5": 0.08, "C6": 0.1, "C7": 0.08 },
        "finalScore": 0.885,
        "rank": 1
      }
    ],
    "top3": [],
    "excluded": []
  }
}
```

---

## 6. Kontrak Mapping Nama Kolom SQL ↔ JSON API

| Tabel MySQL | Kolom SQL (`snake_case`) | Property JSON API (`camelCase`) |
|---|---|---|
| `sales` | `change_amount` | `change` |
| `smartphones` | `condition_type` | `condition` |
| `smartphones` | `ram, storage, battery, camera_description, chipset` | `specs: { ram, storage, battery, cameraDescription, chipset }` |
| `smartphones` | `price, ram, storage, camera_quality_rating, camera_design_rating, battery, condition_rating` | `criteria: { price, ram, storage, cameraQualityRating, cameraDesignRating, battery, conditionRating }` |
| `service_orders` | `service_status_history` (relasi) | `statusHistory: ServiceStatusHistory[]` |
