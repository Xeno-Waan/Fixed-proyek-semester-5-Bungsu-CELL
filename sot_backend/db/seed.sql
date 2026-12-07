-- ============================================================================
-- Seed Data Dummy MySQL - Bungsu Cell Backend
-- Sumber data:
--   - src/data/products.ts (initialProducts)
--   - src/data/smartphones.ts (sawCriteria, initialSmartphones)
--   - src/data/finance.ts (initialCashEntries, initialUsedPhones)
--   - src/data/services.ts (initialServices)
-- ============================================================================

USE bungsu_cell;

-- ----------------------------------------------------------------------------
-- 1. Produk POS & Inventaris (src/data/products.ts)
-- ----------------------------------------------------------------------------
INSERT INTO products (id, code, name, category, price, cost_price, stock, min_stock, unit)
VALUES
  ('prd-001', 'ACS-001', 'Casing Silikon Matte iPhone 13/14', 'casing', 35000, 18000, 24, 5, 'pcs'),
  ('prd-002', 'CHG-001', 'Fast Charger Robot 20W Type-C', 'charger', 85000, 52000, 3, 5, 'unit'),
  ('prd-003', 'TG-001', 'Tempered Glass Full Cover Samsung A54', 'tempered_glass', 25000, 10000, 15, 5, 'pcs'),
  ('prd-004', 'SIM-001', 'Kartu Perdana Telkomsel 14GB', 'kartu_perdana', 45000, 38000, 12, 5, 'pcs'),
  ('prd-005', 'VCH-001', 'Voucher Kuota Indosat 10GB 30 Hari', 'voucher_fisik', 32000, 28500, 2, 5, 'pcs')
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  category = VALUES(category),
  price = VALUES(price),
  cost_price = VALUES(cost_price),
  stock = VALUES(stock),
  min_stock = VALUES(min_stock),
  unit = VALUES(unit);

-- ----------------------------------------------------------------------------
-- 2. Kriteria SAW (src/data/smartphones.ts)
-- ----------------------------------------------------------------------------
INSERT INTO saw_criteria (code, name, attribute, description, scale_type, default_weight)
VALUES
  ('C1', 'Harga', 'cost', 'Harga unit smartphone dalam Rupiah. Semakin murah, nilai semakin tinggi.', 'raw_numeric', 0.2500),
  ('C2', 'RAM', 'benefit', 'Kapasitas RAM dalam Gigabyte (GB). Semakin besar, performa multitasking semakin tinggi.', 'raw_numeric', 0.1500),
  ('C3', 'Penyimpanan Internal', 'benefit', 'Kapasitas ROM dalam Gigabyte (GB). Semakin besar, kapasitas simpan semakin tinggi.', 'raw_numeric', 0.1500),
  ('C4', 'Kualitas Kamera', 'benefit', 'Rating kualitas foto & sensor dalam skala 1–5.', 'scale_1_5', 0.1500),
  ('C5', 'Desain Modul Kamera', 'benefit', 'Estetika modul kamera yang compact, tipis, dan subtle dalam skala 1–5.', 'scale_1_5', 0.1000),
  ('C6', 'Kapasitas Baterai', 'benefit', 'Kapasitas baterai dalam mAh. Semakin besar, ketahanan semakin tinggi.', 'raw_numeric', 0.1000),
  ('C7', 'Kondisi Unit', 'benefit', 'Kondisi fisik unit (Baru=5, Bekas Mulus=4, Bekas Minus Ringan=3).', 'scale_1_5', 0.1000)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  attribute = VALUES(attribute),
  description = VALUES(description),
  scale_type = VALUES(scale_type),
  default_weight = VALUES(default_weight);

-- ----------------------------------------------------------------------------
-- 3. Alternatif Smartphone SPK SAW (src/data/smartphones.ts)
-- ----------------------------------------------------------------------------
INSERT INTO smartphones (
  id, brand, model, condition_type, price,
  ram, storage, battery, camera_description, chipset,
  camera_quality_rating, camera_design_rating, condition_rating, is_active, image_url
)
VALUES
  ('sp-001', 'Xiaomi', 'Redmi Note 13 (8/256)', 'baru', 2499000, 8, 256, 5000, 'Triple camera 108MP + 8MP ultra-wide + 2MP macro', 'Snapdragon 685 (6nm)', 4, 4, 5, TRUE, NULL),
  ('sp-002', 'Samsung', 'Samsung Galaxy A15 (8/128)', 'baru', 2699000, 8, 128, 5000, 'Triple 50MP + 5MP + 2MP Super AMOLED', 'Helio G99', 4, 5, 5, TRUE, NULL),
  ('sp-003', 'Infinix', 'Infinix Note 40 (8/256)', 'baru', 2399000, 8, 256, 5000, '108MP Super-Zoom, Active Halo Lighting', 'Helio G99 Ultimate', 4, 3, 5, TRUE, NULL),
  ('sp-004', 'Xiaomi', 'Redmi Note 10 Pro (8/128) - Bekas', 'bekas_mulus', 1850000, 8, 128, 5020, 'Quad 108MP Samsung HM2, 120Hz AMOLED', 'Snapdragon 732G', 4, 4, 4, TRUE, NULL)
ON DUPLICATE KEY UPDATE
  brand = VALUES(brand),
  model = VALUES(model),
  condition_type = VALUES(condition_type),
  price = VALUES(price),
  ram = VALUES(ram),
  storage = VALUES(storage),
  battery = VALUES(battery),
  camera_description = VALUES(camera_description),
  chipset = VALUES(chipset),
  camera_quality_rating = VALUES(camera_quality_rating),
  camera_design_rating = VALUES(camera_design_rating),
  condition_rating = VALUES(condition_rating),
  is_active = VALUES(is_active);

-- ----------------------------------------------------------------------------
-- 4. Catatan Kas Konter & PPOB (src/data/finance.ts)
-- ----------------------------------------------------------------------------
INSERT INTO cash_entries (id, date, cash_type, flow, amount, admin_fee, category, description, reference_id)
VALUES
  ('csh-001', '2026-10-20 08:00:00.000', 'counter', 'in', 500000, NULL, 'Modal Awal Kasir', 'Modal kas kecil konter pagi hari', NULL),
  ('csh-002', '2026-10-20 09:30:00.000', 'ppob', 'in', 10000000, NULL, 'Saldo Agen PPOB', 'Saldo rekening operasional transfer & tarik tunai', NULL),
  ('csh-003', '2026-10-20 10:15:00.000', 'ppob', 'in', 250000, 5000, 'Transfer Uang BRI', 'Simulasi transaksi transfer antar bank oleh pelanggan', NULL)
ON DUPLICATE KEY UPDATE
  date = VALUES(date),
  cash_type = VALUES(cash_type),
  flow = VALUES(flow),
  amount = VALUES(amount),
  admin_fee = VALUES(admin_fee),
  category = VALUES(category),
  description = VALUES(description);

-- ----------------------------------------------------------------------------
-- 5. Perdagangan HP Bekas (src/data/finance.ts)
-- ----------------------------------------------------------------------------
INSERT INTO used_phones (
  id, brand, model, condition_description,
  purchase_price, repair_sparepart_cost, target_selling_price,
  actual_selling_price, is_sold, purchase_date, sold_date, net_profit
)
VALUES
  ('uph-001', 'Xiaomi', 'Redmi Note 10 Pro (8/128)', 'Mulus 95%, bezel ada baret pemakaian halus, LCD original', 1400000, 150000, 1900000, 1850000, TRUE, '2026-10-10 11:00:00.000', '2026-10-18 15:20:00.000', 300000),
  ('uph-002', 'Oppo', 'Oppo Reno 6 5G (8/128)', 'Fullset original, baterai awet, fungsi 100% normal', 2200000, 0, 2700000, NULL, FALSE, '2026-10-15 13:40:00.000', NULL, NULL)
ON DUPLICATE KEY UPDATE
  brand = VALUES(brand),
  model = VALUES(model),
  condition_description = VALUES(condition_description),
  purchase_price = VALUES(purchase_price),
  repair_sparepart_cost = VALUES(repair_sparepart_cost),
  target_selling_price = VALUES(target_selling_price),
  actual_selling_price = VALUES(actual_selling_price),
  is_sold = VALUES(is_sold),
  purchase_date = VALUES(purchase_date),
  sold_date = VALUES(sold_date),
  net_profit = VALUES(net_profit);

-- ----------------------------------------------------------------------------
-- 6. Order Servis & Riwayat Status (src/data/services.ts)
-- ----------------------------------------------------------------------------
INSERT INTO service_orders (
  id, invoice_number, customer_name, customer_phone,
  device_type, device_brand, complaint, estimated_cost, final_cost,
  status, received_date, completion_date, technician_note
)
VALUES
  ('srv-001', 'SRV-20261020-001', 'Ahmad Fauzi', '081234567890', 'Redmi Note 11', 'Xiaomi', 'Layar LCD pecah dan tidak menampilkan gambar', 350000, NULL, 'proses_perbaikan', '2026-10-18 10:30:00.000', NULL, 'Sparepart LCD sudah tiba, sedang dalam proses pemasangan'),
  ('srv-002', 'SRV-20261020-002', 'Dewi Lestari', '085712349988', 'Samsung Galaxy A32', 'Samsung', 'Baterai drop cepat dan kembung', 220000, 220000, 'selesai', '2026-10-17 14:15:00.000', '2026-10-19 16:00:00.000', 'Baterai baru sudah dipasang dan lolos uji charging 100%')
ON DUPLICATE KEY UPDATE
  customer_name = VALUES(customer_name),
  customer_phone = VALUES(customer_phone),
  device_type = VALUES(device_type),
  device_brand = VALUES(device_brand),
  complaint = VALUES(complaint),
  estimated_cost = VALUES(estimated_cost),
  final_cost = VALUES(final_cost),
  status = VALUES(status),
  received_date = VALUES(received_date),
  completion_date = VALUES(completion_date),
  technician_note = VALUES(technician_note);

-- Reset histori status awal untuk idempotensi saat re-seed
DELETE FROM service_status_history WHERE service_order_id IN ('srv-001', 'srv-002');

INSERT INTO service_status_history (service_order_id, status, timestamp, note, updated_by)
VALUES
  ('srv-001', 'pengecekan', '2026-10-18 10:30:00.000', 'Unit diterima dan diperiksa fisik layar pecah', 'Siti (Kasir)'),
  ('srv-001', 'proses_perbaikan', '2026-10-19 09:00:00.000', 'Pemasangan modul layar LCD original OEM', 'Rahmat (Teknisi)'),
  ('srv-002', 'pengecekan', '2026-10-17 14:15:00.000', 'Pengecekan arus pengisian daya', 'Siti (Kasir)'),
  ('srv-002', 'proses_perbaikan', '2026-10-18 11:00:00.000', 'Penggantian modul baterai 5000mAh', 'Rahmat (Teknisi)'),
  ('srv-002', 'selesai', '2026-10-19 16:00:00.000', 'Unit selesai dan siap diambil pelanggan', 'Rahmat (Teknisi)');
