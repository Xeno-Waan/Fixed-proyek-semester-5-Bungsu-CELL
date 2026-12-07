-- ============================================================================
-- Schema Database MySQL - Bungsu Cell Backend
-- Engine: MySQL 8.0+ (tanpa ORM, digunakan bersama mysql2/promise)
-- Referensi domain: src/types/index.ts & docs/PRD.md
-- Catatan keamanan: Tidak ada kolom PIN/pola kunci layar pada service_orders.
-- ============================================================================

CREATE DATABASE IF NOT EXISTS bungsu_cell
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE bungsu_cell;

-- ----------------------------------------------------------------------------
-- 1. POS & Inventaris
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS products (
  id VARCHAR(36) PRIMARY KEY,
  code VARCHAR(50) NOT NULL UNIQUE,
  name VARCHAR(150) NOT NULL,
  category ENUM(
    'aksesoris',
    'casing',
    'charger',
    'tempered_glass',
    'kartu_perdana',
    'voucher_fisik'
  ) NOT NULL,
  price BIGINT UNSIGNED NOT NULL,
  cost_price BIGINT UNSIGNED NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  min_stock INT NOT NULL DEFAULT 5,
  unit VARCHAR(30) NOT NULL DEFAULT 'pcs',
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  CHECK (stock >= 0),
  CHECK (min_stock >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS sales (
  id VARCHAR(36) PRIMARY KEY,
  invoice_number VARCHAR(50) NOT NULL UNIQUE,
  date DATETIME(3) NOT NULL,
  total_amount BIGINT UNSIGNED NOT NULL,
  cash_received BIGINT UNSIGNED NOT NULL,
  change_amount BIGINT UNSIGNED NOT NULL,
  cashier_name VARCHAR(100) NOT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS sale_items (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  sale_id VARCHAR(36) NOT NULL,
  product_id VARCHAR(36) NOT NULL,
  product_name VARCHAR(150) NOT NULL,
  category ENUM(
    'aksesoris',
    'casing',
    'charger',
    'tempered_glass',
    'kartu_perdana',
    'voucher_fisik'
  ) NOT NULL,
  unit_price BIGINT UNSIGNED NOT NULL,
  quantity INT UNSIGNED NOT NULL,
  subtotal BIGINT UNSIGNED NOT NULL,
  CONSTRAINT fk_sale_items_sale
    FOREIGN KEY (sale_id) REFERENCES sales(id) ON DELETE CASCADE,
  CONSTRAINT fk_sale_items_product
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE RESTRICT,
  CHECK (quantity > 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stock_movements (
  id VARCHAR(64) PRIMARY KEY,
  product_id VARCHAR(36) NOT NULL,
  type ENUM('in', 'out', 'adjustment') NOT NULL,
  quantity INT NOT NULL,
  previous_stock INT NOT NULL,
  current_stock INT NOT NULL,
  note VARCHAR(255) NOT NULL,
  timestamp DATETIME(3) NOT NULL,
  CONSTRAINT fk_stock_movements_product
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
  CHECK (current_stock >= 0)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 2. Manajemen Servis
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS service_orders (
  id VARCHAR(36) PRIMARY KEY,
  invoice_number VARCHAR(50) NOT NULL UNIQUE,
  customer_name VARCHAR(120) NOT NULL,
  customer_phone VARCHAR(30) NOT NULL,
  device_type VARCHAR(120) NOT NULL,
  device_brand VARCHAR(80) NOT NULL,
  complaint TEXT NOT NULL,
  estimated_cost BIGINT UNSIGNED NOT NULL,
  final_cost BIGINT UNSIGNED NULL,
  status ENUM('pengecekan', 'proses_perbaikan', 'selesai', 'dibatalkan') NOT NULL DEFAULT 'pengecekan',
  received_date DATETIME(3) NOT NULL,
  completion_date DATETIME(3) NULL,
  technician_note TEXT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS service_status_history (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  service_order_id VARCHAR(36) NOT NULL,
  status ENUM('pengecekan', 'proses_perbaikan', 'selesai', 'dibatalkan') NOT NULL,
  timestamp DATETIME(3) NOT NULL,
  note TEXT NOT NULL,
  updated_by VARCHAR(100) NOT NULL,
  CONSTRAINT fk_status_history_order
    FOREIGN KEY (service_order_id) REFERENCES service_orders(id) ON DELETE CASCADE
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 3. Keuangan PPOB & Perdagangan HP Bekas
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS cash_entries (
  id VARCHAR(36) PRIMARY KEY,
  date DATETIME(3) NOT NULL,
  cash_type ENUM('counter', 'ppob') NOT NULL,
  flow ENUM('in', 'out') NOT NULL,
  amount BIGINT UNSIGNED NOT NULL,
  admin_fee BIGINT UNSIGNED NULL,
  category VARCHAR(100) NOT NULL,
  description VARCHAR(255) NOT NULL,
  reference_id VARCHAR(64) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS used_phones (
  id VARCHAR(36) PRIMARY KEY,
  brand VARCHAR(80) NOT NULL,
  model VARCHAR(150) NOT NULL,
  condition_description TEXT NOT NULL,
  purchase_price BIGINT UNSIGNED NOT NULL,
  repair_sparepart_cost BIGINT UNSIGNED NOT NULL DEFAULT 0,
  target_selling_price BIGINT UNSIGNED NOT NULL,
  actual_selling_price BIGINT UNSIGNED NULL,
  is_sold BOOLEAN NOT NULL DEFAULT FALSE,
  purchase_date DATETIME(3) NOT NULL,
  sold_date DATETIME(3) NULL,
  net_profit BIGINT NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- 4. SPK Rekomendasi Smartphone (SAW)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS saw_criteria (
  code VARCHAR(10) PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  attribute ENUM('cost', 'benefit') NOT NULL,
  description TEXT NOT NULL,
  scale_type ENUM('raw_numeric', 'scale_1_5') NOT NULL,
  default_weight DECIMAL(5,4) NOT NULL,
  CHECK (default_weight >= 0)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS smartphones (
  id VARCHAR(36) PRIMARY KEY,
  brand VARCHAR(80) NOT NULL,
  model VARCHAR(150) NOT NULL,
  condition_type ENUM('baru', 'bekas_mulus', 'bekas_minus_ringan') NOT NULL,
  price BIGINT UNSIGNED NOT NULL,
  ram INT UNSIGNED NOT NULL,
  storage INT UNSIGNED NOT NULL,
  battery INT UNSIGNED NOT NULL,
  camera_description VARCHAR(255) NOT NULL,
  chipset VARCHAR(120) NOT NULL,
  camera_quality_rating TINYINT UNSIGNED NOT NULL,
  camera_design_rating TINYINT UNSIGNED NOT NULL,
  condition_rating TINYINT UNSIGNED NOT NULL,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  image_url VARCHAR(500) NULL,
  created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
  updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3) ON UPDATE CURRENT_TIMESTAMP(3),
  CHECK (camera_quality_rating BETWEEN 1 AND 5),
  CHECK (camera_design_rating BETWEEN 1 AND 5),
  CHECK (condition_rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

-- ----------------------------------------------------------------------------
-- Index tambahan untuk query pencarian & filter
-- ----------------------------------------------------------------------------
CREATE INDEX idx_products_category ON products(category);
CREATE INDEX idx_sales_date ON sales(date);
CREATE INDEX idx_service_orders_status ON service_orders(status);
CREATE INDEX idx_cash_entries_date_type ON cash_entries(date, cash_type);
CREATE INDEX idx_used_phones_is_sold ON used_phones(is_sold);
CREATE INDEX idx_smartphones_active_cond ON smartphones(is_active, condition_type);
