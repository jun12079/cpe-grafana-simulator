-- 01_schema_data.sql

CREATE DATABASE IF NOT EXISTS cpe_monitoring;
USE cpe_monitoring;

-- 1. 建立設備清單 (Metadata)
CREATE TABLE IF NOT EXISTS devices (
    device_id VARCHAR(50) PRIMARY KEY,
    model VARCHAR(50),
    firmware_version VARCHAR(20),
    status VARCHAR(20),   -- 'Online', 'Offline'
    location VARCHAR(50),
    -- 用於 Trigger 存放最新狀態的欄位
    last_cpu_usage DOUBLE,
    last_temperature DOUBLE,
    last_rssi INT,
    last_seen TIMESTAMP
);

-- 2. 建立監控數據表 (Time Series Data)
CREATE TABLE IF NOT EXISTS device_metrics (
    id INT AUTO_INCREMENT PRIMARY KEY,
    device_id VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    cpu_usage DOUBLE,       -- 百分比
    temperature DOUBLE,     -- 攝氏
    rssi INT,               -- dBm
    download_speed DOUBLE,  -- Mbps
    upload_speed DOUBLE,    -- Mbps
    INDEX idx_device_time (device_id, created_at) -- 加速 Grafana 查詢
);

-- 3. 插入 10 台模擬用設備資料
INSERT IGNORE INTO devices (device_id, model, firmware_version, status, location) VALUES
('CPE-001', 'CPE-X1000', 'v1.2.0', 'Online', 'Taipei'),
('CPE-002', 'CPE-X1000', 'v1.1.5', 'Online', 'Taichung'),
('CPE-003', 'CPE-Z500',  'v2.0.0', 'Online', 'Kaohsiung'),
('CPE-004', 'CPE-X1000', 'v1.2.1', 'Online', 'Hsinchu'),
('CPE-005', 'CPE-Z500',  'v2.0.0', 'Online', 'Tainan'),
('CPE-006', 'CPE-LITE',  'v1.0.0', 'Offline', 'Taipei'),
('CPE-007', 'CPE-X1000', 'v1.2.0', 'Online', 'Taoyuan'),
('CPE-008', 'CPE-LITE',  'v1.0.2', 'Online', 'New Taipei'),
('CPE-009', 'CPE-Z500',  'v2.1.0', 'Online', 'Keelung'),
('CPE-010', 'CPE-PRO',   'v3.0.0', 'Offline', 'Taipei');