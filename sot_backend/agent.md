# agent.md — BACKEND BUNGSU CELL

## Project Authority

Dokumen Source of Truth (SOT) resmi backend:
1. `docs/prd.md`
2. `docs/API_SPECH.md`
3. `docs/implementation_plan.md`
4. `db/schema.sql` dan `db/seed.sql`

Baca seluruh dokumen SOT sebelum menulis atau mengubah kode. Jika ada instruksi yang bertentangan dengan SOT, hentikan perubahan yang terdampak dan minta klarifikasi kepada pengguna.

---

## Technology Constraints

- **Runtime & Framework:** Node.js LTS + Express.js.
- **Database:** MySQL menggunakan driver `mysql2/promise` (Connection Pool).
- **Tanpa ORM:** Dilarang menggunakan Prisma, Sequelize, TypeORM, Knex, atau ORM/query builder lainnya. Semua query ditulis sebagai SQL eksplisit dengan parameterized placeholders (`?`).
- **Environment:** Kredensial DB dibaca dari `.env` melalui `dotenv`. Jangan pernah commit `.env` ke Git.

---

## Implementation Rules

1. **Sequential Phase Execution:** Ikuti urutan fase dalam `docs/implementation_plan.md` (Phase A → B → C → D → E → F). Implementasikan **hanya** fase yang sedang disetujui.
2. **Layering Jelas:**
   - `routes/` — routing & binding middleware validasi.
   - `controllers/` — parse request, panggil service/model, kirim response JSON standar.
   - `models/` — query SQL murni menggunakan `mysql2/promise` (tidak ada logic bisnis berat di route).
   - `services/` — logika bisnis & perhitungan SAW murni.
3. **Database Transactions:** Operasi multi-tabel yang harus atomik (`POST /api/sales`, `POST /api/services`, `PATCH /api/services/:id/status`) wajib menggunakan `connection.beginTransaction()`, `commit()`, dan `rollback()` pada `catch`.
4. **SQL Injection & Mapping:** Selalu gunakan placeholder `?`, mapping kolom `snake_case` MySQL ke JSON `camelCase` sesuai `docs/API_SPECH.md` (`change_amount` → `change`, `condition_type` → `condition`, objek nested `specs` & `criteria`).
5. **Security & Privacy Guard:** Tolak dan jangan pernah menyimpan PIN, pattern, atau kredensial kunci layar pelanggan pada endpoint servis.
6. **No Mockup Claims:** Jangan mengklaim endpoint selesai jika masih hardcode array dummy tanpa query MySQL.

---

## SAW Integrity Rules

- Terapkan rumus SAW persis sesuai `docs/prd.md` dan `src/lib/saw.ts` di frontend:
  - `C1` (Harga) adalah `cost` (`min / x_ij`); `C2`–`C7` adalah `benefit` (`x_ij / max`).
  - Pembulatan `r_ij`, `weighted`, dan `finalScore` ke 4 angka desimal.
  - Validasi bobot: tidak boleh negatif/NaN, dan total bobot harus `> 0`.
  - Alternatif tidak aktif (`is_active = false`) tidak diikutsertakan; alternatif aktif dengan nilai invalid (`NaN`, `< 0`, atau `C1 == 0`) dimasukkan ke `excluded` dengan alasan eksplisit.
  - Tangani pembagi nol (`max = 0` atau `min = 0`) dengan mengembalikan `0` tanpa `NaN`/`Infinity`.
  - Tie-breaker ranking harus deterministik berdasarkan `smartphoneId` menaik (`localeCompare`).

---

## Quality Gate

Sebelum menyatakan suatu fase selesai:
1. Verifikasi syntax/lint (jika dikonfigurasi).
2. Jalankan seluruh unit test & integration test yang relevan untuk fase tersebut.
3. Uji endpoint secara aktual terhadap MySQL (atau test suite) dan catat hasilnya.
4. Laporkan file yang dibuat/diubah, perintah yang dijalankan, hasil aktual, dan keterbatasan yang ada.
5. Jangan mengklaim pemeriksaan berhasil jika belum dijalankan.

---

## Sequential Approval Gate

Setelah exit gate fase terpenuhi, laporkan hasil dan **berhenti**. Jangan melanjutkan ke fase berikutnya sebelum pengguna memberikan persetujuan eksplisit.
