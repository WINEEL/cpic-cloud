-- CPIC: Certificate-less Public Integrity Checking of Group Shared Data on Cloud Storage
-- Database schema for MySQL 8.4+.  Run as an admin user:  mysql -u root < database/schema.sql
-- WARNING: this drops and recreates the `cpic` database.

DROP DATABASE IF EXISTS cpic;
CREATE DATABASE cpic CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE cpic;

-- Cloud server, public verifier and group manager accounts.
CREATE TABLE staff (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  role          ENUM('server', 'verifier', 'manager') NOT NULL,
  username      VARCHAR(64)  NOT NULL,
  password_hash VARCHAR(255) NOT NULL,
  UNIQUE KEY uq_staff (role, username)
);

-- Groups; each has a random AES-256 key that encrypts the group's shared files.
CREATE TABLE user_groups (
  id        INT AUTO_INCREMENT PRIMARY KEY,
  name      VARCHAR(100) NOT NULL UNIQUE,
  group_key CHAR(44)     NOT NULL           -- Base64 of 32 random bytes
);

-- Group users. They can log in once the group manager has approved them.
CREATE TABLE users (
  id            INT AUTO_INCREMENT PRIMARY KEY,
  username      VARCHAR(64)  NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  email         VARCHAR(255) NOT NULL,
  mobile        VARCHAR(20),
  dob           DATE,
  gender        VARCHAR(16),
  address       VARCHAR(500),
  location      VARCHAR(100),
  group_id      INT NOT NULL,
  status        ENUM('Waiting', 'Authorized') NOT NULL DEFAULT 'Waiting',
  photo         MEDIUMBLOB,
  photo_type    VARCHAR(50),
  public_key    TEXT,                       -- Ed25519, Base64 X.509
  private_key   TEXT,                       -- Ed25519, Base64 PKCS#8 (demo: kept server-side)
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_users_group FOREIGN KEY (group_id) REFERENCES user_groups (id)
);

-- The data owner's own copy of each uploaded file (used to restore an attacked cloud copy).
CREATE TABLE owner_files (
  id           INT AUTO_INCREMENT PRIMARY KEY,
  owner        VARCHAR(64)  NOT NULL,
  file_name    VARCHAR(255) NOT NULL,
  ciphertext   MEDIUMTEXT   NOT NULL,       -- Base64(iv || AES-GCM ciphertext)
  content_hash CHAR(64)     NOT NULL,       -- SHA-256 of the plaintext
  tag          CHAR(64)     NOT NULL,       -- SHA-256 of the ciphertext
  signature    VARCHAR(255) NOT NULL,       -- owner's Ed25519 signature of the tag
  uploaded_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_owner_file (owner, file_name)
);

-- Files as stored on the (untrusted) cloud server.
CREATE TABLE cloud_files (
  id             INT AUTO_INCREMENT PRIMARY KEY,
  owner          VARCHAR(64)  NOT NULL,
  group_id       INT          NOT NULL,
  file_name      VARCHAR(255) NOT NULL,
  ciphertext     MEDIUMTEXT   NOT NULL,
  content_hash   CHAR(64)     NOT NULL,
  tag            CHAR(64)     NOT NULL,
  signature      VARCHAR(255) NOT NULL,
  access_key     CHAR(32)     NOT NULL,     -- per-file secret key needed to download
  download_count INT          NOT NULL DEFAULT 0,
  status         ENUM('Not Verified', 'Verified') NOT NULL DEFAULT 'Not Verified',
  uploaded_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_cloud_file (owner, file_name),
  KEY ix_cloud_group_hash (group_id, content_hash),
  CONSTRAINT fk_cloud_group FOREIGN KEY (group_id) REFERENCES user_groups (id)
);

CREATE TABLE transactions (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  username   VARCHAR(64)  NOT NULL,
  file_name  VARCHAR(255) NOT NULL,
  task       VARCHAR(32)  NOT NULL,         -- Upload, Download, Restored
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE attacks (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  attacker   VARCHAR(64)  NOT NULL,
  owner      VARCHAR(64),
  file_name  VARCHAR(255) NOT NULL,
  type       VARCHAR(64)  NOT NULL,         -- Malicious Data Attack, Wrong Credentials
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE verifier_logs (
  id         INT AUTO_INCREMENT PRIMARY KEY,
  owner      VARCHAR(64)  NOT NULL,
  file_name  VARCHAR(255) NOT NULL,
  result     ENUM('Verified', 'Failed') NOT NULL,
  details    VARCHAR(255) NOT NULL,
  created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Upload performance, shown as the time-delay and throughput charts.
CREATE TABLE upload_metrics (
  id              INT AUTO_INCREMENT PRIMARY KEY,
  owner           VARCHAR(64)  NOT NULL,
  file_name       VARCHAR(255) NOT NULL,
  bytes           INT          NOT NULL,
  time_ms         DOUBLE       NOT NULL,
  throughput_kbps DOUBLE       NOT NULL,
  created_at      DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Application login used by the web app (see Db.java). Change the password outside local development.
CREATE USER IF NOT EXISTS 'cpic'@'localhost' IDENTIFIED BY 'cpic';
GRANT SELECT, INSERT, UPDATE, DELETE ON cpic.* TO 'cpic'@'localhost';
