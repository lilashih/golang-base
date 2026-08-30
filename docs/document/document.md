# golang-base 開發說明


## ▍套件

| 套件 | 功能說明 |
| :----------- | :----------- |
| [caarlos0/env](https://github.com/caarlos0/env) | 解析環境變數到結構體。 |
| [golobby/dotenv](https://github.com/golobby/dotenv) | 載入 `.env` 檔案設定。 |
| [gin-gonic/gin](https://github.com/gin-gonic/gin) | HTTP Framework。 |
| [gin-contrib/cors](https://github.com/gin-contrib/cors) | Gin 的 CORS 中介層，用於跨域請求設定。 |
| [swaggo/swag](https://github.com/swaggo/swag) | 根據註解自動產生 Swagger 文件。 |
| [swaggo/gin-swagger](https://github.com/swaggo/gin-swagger) | 將 Swagger UI 整合進 Gin。 |



## ▍目錄架構
```
.
├── .air.toml
├── .env.dev
├── go.mod
├── go.sum
├── main.go                  # 程式啟動入口
├── docs/                    # Swagger 與其他說明文件
├── release/                 # 打包後部屬的程式
│   └── app.exe              # Go 打包的執行檔
├── src/                     # 主要開發區
│   ├── app/                 # 應用層啟動點
│   │   └── route.go         # 路由，統一掛載各模組路由
│   └── core/                # 核心程式
│       ├── config/          # 環境變數設定
|       ├── def/             # 定義檔（錯誤/訊息/時間等）
│       ├── helper/          # 常用函式
│       └── logger/          # 系統日誌
└── storage/                 # 本地儲存（log/ 等）
```


## ▍環境變數
所有設定位於 [src/core/config](/src/core/config) ，由 [src/core/config/main.go](/src/core/config/main.go) 自動初始化，並載入 `.env`。  

- 使用範例：
  ```go
  import (
    "fmt"
    "gbase/src/core/config"
  )

  fmt.Println(config.App.Name)
  ```

### 常用環境變數 (.env)

| 名稱 | 用途 | 預設值（正式環境） | 備註 |
|---|---|---|---|
| `APP_PORT` | HTTP 伺服器埠號 | `8000` |  |
| `APP_MODE` | 執行模式 (`release` / `debug` / `test`) | `release` | 正式環境請使用 `release`，否則會影響 `Gin` 模式與 `Swagger` 啟用 |

### 安全提醒
- `.env` 禁止加入版本控制（應加入 `.gitignore`）。
- `APP_MODE=debug` 僅限開發環境使用。



## ▍日誌
| Logger | 用途 | 檔名 | 環境行為 |
|---|---|---|---|
| `logger.Log` | 一般系統日誌 | `log-YYYY-MM-DD.log` | `release` 模式僅寫入檔案，其餘模式會同時輸出 `console`。 |

- 產生的日誌檔案路徑：會在專案根目錄的 `storage` 底下自動建立 `log` 目錄（預設為 `./storage/log`）。
- 檔名格式：`log-YYYY-MM-DD.log`，每日產生新檔案（含 `UTF-8 BOM`）。
- 特性：
    - 寫入前自動監測系統日期，跨日就自動換檔。
    - 移除 `ANSI` 顏色控制碼，確保內容為純文字。
    - `logger.Log` 實際上為 `*log.Logger`（標準 `library`）的包裝，因此可以直接使用 `log` 的方法與行為：
        - 可直接使用 `Print/Printf/Println`、`Fatal/Fatalf`、`Panic/Panicf` 等方法。
        - 預設使用 `flags` `log.LstdFlags | log.Lshortfile`（含時間戳與呼叫來源檔案:行號）。   
  - 實作上使用 `io.MultiWriter` 同時輸出到檔案與 `stdout`（在非 `release` 模式會同時輸出到 `console`）。  
  - 過期日誌會自動壓縮為 `.gz` 以節省磁碟空間。  
  - 如需改成不同的格式或新增輪替 `rotate` 策略，可於 [src/core/logger](/src/core/logger) 直接修改。  
- 使用範例： 
  ```go
  import "gbase/src/core/logger"

  // 常見寫法
  logger.Log.Println("Server started")
  logger.Log.Printf("user=%s id=%d", username, userID)
  ```


## ▍API 文件生成（Swagger）
使用 `Swag` 透過註解產生 `OpenAPI` 文件，[src/app/route.go](src/app/route.go) 在非 `release` 模式下會掛載 `Swagger` 路由：

1. 安裝 `swag CLI`，依照 [gin-swagger](https://github.com/swaggo/gin-swagger) 官網安裝

2. 在程式中撰寫註解，需遵循 `swag` 格式，撰寫方式可以查看[這個網站](https://github.com/swaggo/swag/blob/master/README_zh-CN.md)，或者直接參考 [OpenAPI 規範](https://github.com/OAI/OpenAPI-Specification/blob/master/versions/3.0.2.md)。

3. 生成文件  
  ```shell
  swag init
  ```

4. 瀏覽路徑為 `/swagger/index.html`，僅在非 `release` 模式下才能開啟。



## ▍打包機制

使用 Go 原生編譯產生執行檔，Windows 打包建議使用 [scripts/build.ps1](../../scripts/build.ps1)，腳本會清理舊的打包產物，依照 `src/core/config/app.go` 中的應用程式名稱與版本資訊建立 `release/app.exe`，並寫入 Windows 檔案版本資訊。

### Windows 打包
請在專案根目錄使用 PowerShell 執行：

```powershell
.\scripts\build.ps1
```

打包完成後，產物位於 `release/app.exe`，首次執行時，Go 可能需要下載固定版本的 `goversioninfo` 工具。

啟動打包後的程式：

```bach
start /b release\app.exe
```

### 跨平台打包
可透過 `GOOS` 與 `GOARCH` 指定目標作業系統與 CPU 架構：

```shell
GOOS=windows GOARCH=amd64 go build -o release/app.exe
GOOS=darwin GOARCH=amd64 go build -o release/app
```

請依部署環境選擇正確的平台與架構。正式環境建議使用 `APP_MODE=release`，此模式會關閉 Swagger 路由，並只將日誌寫入檔案。