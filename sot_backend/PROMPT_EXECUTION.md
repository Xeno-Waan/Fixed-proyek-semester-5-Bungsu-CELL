# PROMPT EXECUTION — BACKEND BUNGSU CELL

## Cara Menggunakan
Gunakan prompt ini untuk mengarahkan agen AI membangun backend Express.js + MySQL (tanpa ORM) berdasarkan paket SOT di folder `sot_backend/`. Pastikan seluruh file berikut tersedia sebelum memulai:
- `sot_backend/agent.md`
- `sot_backend/docs/prd.md`
- `sot_backend/docs/API_SPECH.md`
- `sot_backend/docs/implementation_plan.md`
- `sot_backend/db/schema.sql`
- `sot_backend/db/seed.sql`

Prompt ini menerapkan **Sequential Approval Gate**: kerjakan **1 fase saja** per persetujuan pengguna, jangan langsung melompat menyelesaikan semua fase sekaligus.

---

## Prompt Fase Awal (Phase A — Fondasi & Database)

Bertindaklah sebagai senior backend engineer yang mengimplementasikan backend **Bungsu Cell** menggunakan **Express.js + MySQL (driver `mysql2/promise`, tanpa ORM)** berdasarkan SOT resmi di `sot_backend/`.

### Referensi Wajib
- `sot_backend/agent.md`
- `sot_backend/docs/prd.md`
- `sot_backend/docs/API_SPECH.md`
- `sot_backend/docs/implementation_plan.md`
- `sot_backend/db/schema.sql`
- `sot_backend/db/seed.sql`

### Target Phase A
Implementasikan hanya **Phase A**:
1. Inisialisasi proyek backend Node.js (folder `backend/` atau sesuai konfirmasi lokasi proyek) beserta `package.json`, `.env.example`, dan `.gitignore`.
2. Pasang dependensi inti: `express`, `mysql2`, `dotenv`, `cors`, `uuid` (serta `nodemon`, `vitest`/`jest`, `supertest` untuk dev/test).
3. Buat struktur folder `src/` (`config/`, `routes/`, `controllers/`, `models/`, `services/`, `middleware/`).
4. Konfigurasikan pool koneksi MySQL (`mysql2/promise`) di `src/config/db.js`.
5. Implementasikan `src/app.js`, `src/server.js`, middleware `notFound.js` & `errorHandler.js`, serta endpoint `GET /api/health` untuk memverifikasi koneksi MySQL.
6. Pastikan `db/schema.sql` dan `db/seed.sql` siap dijalankan di MySQL.

### Batasan Ketat
- **Jangan** mengimplementasikan endpoint domain Phase B–E (POS, Servis, Keuangan, SAW) di fase ini.
- **Jangan** menggunakan ORM (Prisma, Sequelize, TypeORM, Knex, dll.).
- **Jangan** menyertakan kredensial database asli atau commit file `.env`.
- **Jangan** mengubah kontrak API atau skema SQL di SOT tanpa persetujuan pengguna.

### Prosedur Kerja
1. Baca seluruh file SOT di `sot_backend/` terlebih dahulu.
2. Periksa versi Node.js dan ketersediaan MySQL di lingkungan lokal.
3. Implementasikan target Phase A saja.
4. Jalankan pemeriksaan (`npm test` / pengecekan `/api/health` / lint jika ada).
5. Laporkan file yang dibuat, perintah yang dijalankan, hasil aktual, dan kendala jika MySQL belum terkonfigurasi.
6. **Berhenti setelah Phase A** dan tunggu persetujuan eksplisit pengguna sebelum melanjutkan ke Phase B.

---

## Prompt Untuk Fase Berikutnya (Phase B → C → D → E → F)

Setelah pengguna menyetujui fase sebelumnya, baca kembali seluruh SOT di `sot_backend/` dan implementasikan **hanya fase berikutnya** sesuai `sot_backend/docs/implementation_plan.md`:
- **Phase B:** POS (`products`, `sales`, `sale_items`, `stock_movements` dengan MySQL transaction atomik) + `GET /api/dashboard/summary`.
- **Phase C:** Manajemen Servis (`service_orders`, `service_status_history`, tracking nomor nota, tolak field PIN/pola kunci layar).
- **Phase D:** Keuangan PPOB (pemisahan kas `counter` vs `ppob`) & Perdagangan HP Bekas (kalkulasi `netProfit`).
- **Phase E:** SPK Smartphone & Kalkulator SAW (`C1`–`C7`, normalisasi cost/benefit, bobot, `excluded`, tie-break deterministik).
- **Phase F:** Validasi menyeluruh, regression test semua endpoint, dan laporan akhir.

Penuhi seluruh exit gate fase tersebut, jalankan pengujian relevan, laporkan hasil aktual secara jujur, lalu **berhenti dan minta persetujuan** sebelum melangkah ke fase berikutnya.
