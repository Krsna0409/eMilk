-- ============================================================
--  eMilk ATM System — Database Schema
--  Database: emilk_db
--  Run this script once to create all tables.
-- ============================================================

CREATE DATABASE IF NOT EXISTS emilk_db 
    CHARACTER SET utf8mb4 
    COLLATE utf8mb4_unicode_ci;

USE emilk_db;

-- ============================================================
-- 1. customers — Companies/organizations that own ATM machines
-- ============================================================
CREATE TABLE IF NOT EXISTS customers (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    name         VARCHAR(100) NOT NULL,
    contact_name VARCHAR(100),
    email        VARCHAR(100) NOT NULL UNIQUE,
    phone        VARCHAR(20),
    address      TEXT,
    city         VARCHAR(50),
    state        VARCHAR(50),
    is_active    TINYINT(1) NOT NULL DEFAULT 1,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- 2. machines — Individual milk ATM units
-- ============================================================
CREATE TABLE IF NOT EXISTS machines (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    machine_code VARCHAR(30) NOT NULL UNIQUE,
    location     VARCHAR(200),
    customer_id  INT NOT NULL,
    capacity_ltr DECIMAL(10, 2) NOT NULL DEFAULT 100.00,
    status       ENUM('ACTIVE','INACTIVE','MAINTENANCE') NOT NULL DEFAULT 'ACTIVE',
    installed_on DATE,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_machine_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ============================================================
-- 3. users — Admin / Manager / Operator accounts
-- ============================================================
CREATE TABLE IF NOT EXISTS users (
    id           INT AUTO_INCREMENT PRIMARY KEY,
    full_name    VARCHAR(100) NOT NULL,
    email        VARCHAR(100) NOT NULL UNIQUE,
    password     VARCHAR(255) NOT NULL,        -- BCrypt hashed
    role         ENUM('IDMC_ADMIN','CUST_ADMIN','USER') NOT NULL DEFAULT 'USER',
    customer_id  INT,                           -- NULL for IDMC_ADMIN
    is_active    TINYINT(1) NOT NULL DEFAULT 1,
    last_login   TIMESTAMP NULL,
    created_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at   TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_user_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ============================================================
-- 4. transactions — Milk dispensing events
-- ============================================================
CREATE TABLE IF NOT EXISTS transactions (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    machine_id      INT NOT NULL,
    customer_id     INT NOT NULL,
    quantity_ltr    DECIMAL(10, 3) NOT NULL,
    rate_per_ltr    DECIMAL(10, 2) NOT NULL,
    amount          DECIMAL(10, 2) NOT NULL,
    payment_mode    ENUM('CASH','UPI','CARD','RFID') NOT NULL DEFAULT 'UPI',
    payment_status  ENUM('SUCCESS','FAILED','PENDING') NOT NULL DEFAULT 'SUCCESS',
    txn_ref         VARCHAR(100),               -- Razorpay / mock txn ID
    txn_time        TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_txn_machine  FOREIGN KEY (machine_id)  REFERENCES machines(id),
    CONSTRAINT fk_txn_customer FOREIGN KEY (customer_id) REFERENCES customers(id)
);

-- ============================================================
-- 5. reports — Monthly reconciliation snapshots
-- ============================================================
CREATE TABLE IF NOT EXISTS reports (
    id              INT AUTO_INCREMENT PRIMARY KEY,
    customer_id     INT NOT NULL,
    report_month    DATE NOT NULL,              -- first day of the month, e.g. 2025-03-01
    total_quantity  DECIMAL(12, 3) NOT NULL DEFAULT 0,
    total_revenue   DECIMAL(12, 2) NOT NULL DEFAULT 0,
    txn_count       INT NOT NULL DEFAULT 0,
    generated_at    TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_report_customer FOREIGN KEY (customer_id) REFERENCES customers(id),
    UNIQUE KEY uq_report_month (customer_id, report_month)
);

-- ============================================================
-- Seed Data — default IDMC Admin account
-- Password: Admin@1234  (BCrypt hashed with 10 rounds)
-- ============================================================
INSERT IGNORE INTO users (full_name, email, password, role, customer_id)
VALUES (
    'IDMC Administrator',
    'admin@emilk.com',
    '$2a$10$N9qo8uLOickgx2ZMRZoMyeIjZAgcfl7p92ldGxad68LJZdL17lXWC',
    'IDMC_ADMIN',
    NULL
);

-- Sample customer
INSERT IGNORE INTO customers (name, contact_name, email, phone, city, state)
VALUES ('Demo Dairy Ltd.', 'Rajesh Sharma', 'rajesh@demodairy.com', '9876543210', 'Mumbai', 'Maharashtra');

-- Sample machine
INSERT IGNORE INTO machines (machine_code, location, customer_id, capacity_ltr, status, installed_on)
VALUES ('ATM-MUM-001', 'Andheri West, Mumbai', 1, 200.00, 'ACTIVE', '2025-01-15');

-- Customer admin for Demo Dairy
-- Password: Cust@1234  (BCrypt)
INSERT IGNORE INTO users (full_name, email, password, role, customer_id)
VALUES (
    'Demo Dairy Admin',
    'admin@demodairy.com',
    '$2a$10$8K1p/a0dLn7Q1bPn9SKyNua2mwlAXMjQjR8BMz6LjQ/x3gHoOapZe',
    'CUST_ADMIN',
    1
);
