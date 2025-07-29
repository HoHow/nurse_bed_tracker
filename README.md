# README

This README would normally document whatever steps are necessary to get the
application up and running.

Things you may want to cover:

* Ruby version

* System dependencies

* Configuration

* Database creation

* Database initialization

* How to run the test suite

* Services (job queues, cache servers, search engines, etc.)

* Deployment instructions

* ...

## 專案安全與敏感資訊管理

### 1. 敏感資訊與檔案

本專案為了安全與團隊協作，以下檔案/資料夾**請勿 commit 到 git**：

- 資料庫檔案：`/db/*.sqlite3`、`/db/*.db`、`/db/*.sqlite3-journal`
- 本地設定檔：`config/database.yml`、`.env`、`.env.*`
- Rails 金鑰：`config/master.key`、`config/secrets.yml`
- 上傳檔案：`/storage/*`（保留 `/storage/.keep`）
- 暫存與日誌：`/log/*`、`/tmp/*`（保留 `.keep`）

### 2. Example 檔案

- `config/database.yml.example`：資料庫設定範例，請複製為 `config/database.yml` 並填入自己的資料庫帳密。
- `db/schema.rb.example`：資料庫結構範例，clone 下來後請執行 migration 產生自己的 `db/schema.rb`。

### 3. clone 專案後的安全步驟

1. 複製設定檔：
   ```
   cp config/database.yml.example config/database.yml
   ```
2. 建立資料庫與結構：
   ```
   bin/rails db:create db:migrate
   ```
3. （可選）載入預設資料：
   ```
   bin/rails db:seed
   ```

### 4. 重要提醒

- **請勿 commit 任何本地密碼、金鑰、.env、master.key 等敏感資訊！**
- 若需新增設定檔，請先建立 `.example` 範本供團隊參考。
- 若有第三方 API 金鑰，請用 `Rails.application.credentials` 或環境變數管理。

---
