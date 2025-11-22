-- 02_procs_events.sql

USE cpe_monitoring;

-- 1. 建立 Trigger (自動更新 devices 表格的最新狀態)
DELIMITER $$
CREATE TRIGGER update_device_current_status
AFTER INSERT ON device_metrics
FOR EACH ROW
BEGIN
    UPDATE devices 
    SET 
        last_cpu_usage = NEW.cpu_usage,
        last_temperature = NEW.temperature,
        last_rssi = NEW.rssi,
        last_seen = NEW.created_at
    WHERE device_id = NEW.device_id;
END$$
DELIMITER ;

-- 2. 建立 Stored Procedure (產生單筆即時數據)
DELIMITER $$
CREATE PROCEDURE generate_live_data()
BEGIN
    -- 1. 建立臨時表，存放要插入的 Online 設備列表 (解決 #1442 鎖定問題)
    CREATE TEMPORARY TABLE IF NOT EXISTS temp_online_devices AS 
    SELECT device_id 
    FROM devices 
    WHERE status = 'Online'; 

    -- 2. 針對所有 'Online' 的設備，插入一筆現在時間 (NOW) 的數據
    -- 3. 插入數據到 device_metrics 表格
    INSERT INTO device_metrics (device_id, created_at, cpu_usage, temperature, rssi, download_speed, upload_speed)
    SELECT 
        tmp.device_id,
        NOW(), -- 使用當前時間
        -- CPU: 產生 10~60 之間的隨機數
        ROUND(10 + (RAND() * 50), 2), 
        -- Temp: 產生 40~60 之間的隨機數
        ROUND(40 + (RAND() * 20), 1),
        -- RSSI: -50 ~ -110 dBm
        ROUND(-50 - (RAND() * 40)),
        -- Download: 10 ~ 100 Mbps
        ROUND(10 + (RAND() * 80), 2),
        -- Upload: 5 ~ 40 Mbps
        ROUND(5 + (RAND() * 30), 2)
    FROM temp_online_devices tmp;
    
    -- 4. 清理臨時表
    DROP TEMPORARY TABLE IF EXISTS temp_online_devices;
    
    -- 5. 因為是模擬用，所以定期自動清理舊資料 (保留 24 小時)
    DELETE FROM device_metrics WHERE created_at < NOW() - INTERVAL 24 HOUR;
END$$
DELIMITER ;

-- 3. 建立 Event (每 5 秒自動執行)
CREATE EVENT IF NOT EXISTS simulate_iot_traffic
ON SCHEDULE EVERY 5 SECOND
STARTS CURRENT_TIMESTAMP
DO
    CALL generate_live_data();