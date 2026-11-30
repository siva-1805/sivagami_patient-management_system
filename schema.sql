CREATE DATABASE IF NOT EXISTS patient_management_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE patient_management_db;

CREATE TABLE IF NOT EXISTS users (
  id varchar(36) NOT NULL PRIMARY KEY,
  email varchar(255) NOT NULL UNIQUE,
  password_hash varchar(255) NOT NULL,
  full_name varchar(120) NOT NULL,
  created_at datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
    ON UPDATE CURRENT_TIMESTAMP(6)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS patients (
  id varchar(36) NOT NULL PRIMARY KEY,
  name varchar(120) NOT NULL,
  age smallint NOT NULL CHECK (age BETWEEN 0 AND 125),
  gender varchar(10) NOT NULL CHECK (gender IN ('female', 'male', 'other')),
  phone varchar(30) NOT NULL,
  email varchar(255),
  address text,
  created_at datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  KEY patients_name_idx (name),
  KEY patients_created_at_idx (created_at)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS bills (
  id varchar(36) NOT NULL PRIMARY KEY,
  patient_id varchar(36) NOT NULL,
  service_description varchar(500) NOT NULL,
  amount decimal(12, 2) NOT NULL CHECK (amount > 0),
  tax decimal(5, 2) NOT NULL DEFAULT 0 CHECK (tax BETWEEN 0 AND 100),
  total_amount decimal(12, 2) NOT NULL CHECK (total_amount > 0),
  status varchar(20) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending', 'paid')),
  created_at datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  updated_at datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6)
    ON UPDATE CURRENT_TIMESTAMP(6),
  KEY bills_patient_id_idx (patient_id),
  KEY bills_status_idx (status),
  CONSTRAINT bills_patient_fk FOREIGN KEY (patient_id)
    REFERENCES patients(id) ON DELETE RESTRICT
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS payments (
  id varchar(36) NOT NULL PRIMARY KEY,
  bill_id varchar(36) NOT NULL,
  razorpay_order_id varchar(100) NOT NULL UNIQUE,
  razorpay_payment_id varchar(100) UNIQUE,
  amount decimal(12, 2) NOT NULL,
  status varchar(20) NOT NULL DEFAULT 'created'
    CHECK (status IN ('created', 'paid', 'failed')),
  created_at datetime(6) NOT NULL DEFAULT CURRENT_TIMESTAMP(6),
  KEY payments_bill_id_idx (bill_id),
  CONSTRAINT payments_bill_fk FOREIGN KEY (bill_id)
    REFERENCES bills(id) ON DELETE CASCADE
) ENGINE=InnoDB;
