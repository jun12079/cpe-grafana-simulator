# CPE Grafana Simulator

## 專案簡介
本專案提供一個用 MySQL 與 Grafana 為基礎的模擬環境，作為 CPE 資料視覺化的基本範例。

## 啟動方式
1. 安裝 [Docker](https://www.docker.com/) 與 [Docker Compose](https://docs.docker.com/compose/)。
2. 從專案根目錄執行：
   ```sh
   docker-compose up -d
   ```
3. Grafana 介面預設 [http://localhost:3000](http://localhost:3000)
    - 預設帳號密碼：`admin` / `admin`
4. MySQL 預設 `localhost:3306`，
    - 預設帳號密碼：`root` / `mysecretpassword`
5. phpMyAdmin 介面預設 [http://localhost:8080](http://localhost:8080)
    - 伺服器 (Server)：`mysql-db`
    - 帳號密碼同 MySQL
6. **Dashboard**：系統啟動後會自動匯入 `grafana/provisioning/dashboards/` 下的 JSON 檔案，無需手動匯入。

## 系統架構與配置說明
本專案透過 `docker-compose.yml` 定義了三個主要服務，各服務的配置細節如下：

### 1. MySQL 資料庫服務 (`mysql`)
負責儲存 CPE 設備資料與模擬數據。
- **自動初始化機制**：
  - 透過 Volume 掛載 `./db:/docker-entrypoint-initdb.d`，容器首次啟動時會自動執行此目錄下的 `.sql` 檔案。
  - **檔案命名規則**：SQL 檔名建議以數字開頭（如 `01_schema.sql`, `02_data.sql`），MySQL 會依照檔名順序執行，確保資料表先建立後再寫入資料或建立程序。
- **Event Scheduler**：
  - 啟動指令中加入了 `--event-scheduler=ON`，以支援資料庫內的排程事件（Event），用於定期生成模擬數據。
- **Ports**：
  - 開放 `3306` 埠，方便從本機使用 SQL Client (如 Workbench) 連線。

### 2. Grafana 監控服務 (`grafana`)
負責資料視覺化與儀表板展示。
- **自動配置 (Provisioning)**：
  - 透過 Volume 掛載 `./grafana/provisioning:/etc/grafana/provisioning`，實現「基礎設施即程式碼 (IaC)」。
  - **Datasources**：`datasources/mysql.yml` 定義了資料庫連線。注意密碼需設定在 `secureJsonData` 區塊中。
  - **Dashboards**：`dashboards/dashboard.yml` 指示 Grafana 自動載入 `dashboards/` 目錄下的 JSON 檔案。
- **注意事項**：
  - 透過 Provisioning 匯入的儀表板被視為「受管資源」，無法在 Grafana UI 中直接刪除（會顯示 "provisioned dashboard cannot be deleted"）。若需手動管理，請移除 `dashboard.yml` 後重啟。
  - 資料源設定檔中的 `uid` 必須與 Dashboard JSON 中的 `uid` 一致，否則會發生連線錯誤。
- **Ports**：
  - 開放 `3000` 埠作為網頁介面入口。

### 3. PhpMyAdmin 管理介面 (`phpmyadmin`)
提供 Web 版的 MySQL 管理工具。
- **Ports**：
  - 開放 `8080` 埠，方便開發者在瀏覽器中直接查看資料庫狀態、執行 SQL 或除錯。

## 目錄結構
```
cpe-grafana-simulator/
├── docker-compose.yml        # 定義服務、連接、時區設定
├── README.md                 # 專案說明與啟動指南
└── db/                       # 資料庫初始化腳本 (命名必須是數字開頭)
    ├── 01_schema_data.sql    # 建立 Tables 和 Devices 模擬資料
    └── 02_procs_events.sql   # 建立 Trigger、Procedure、Event Scheduler
└── grafana/                  # Grafana 自動配置檔案
    └── provisioning/
        ├── dashboards/
        │   ├── dashboard.yml       # 定義如何載入儀表板的配置檔
        │   └── cpe_dashboard.json  # Grafana JSON 設定檔
        └── datasources/
            └── mysql.yml           # MySQL 配置
```