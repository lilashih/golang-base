# golang-base

這是一個基礎的 Go 專案樣板，提供可直接延伸的專案分層與常用基礎功能，內建環境 `env` 變數設定載入、CORS、Swagger API 文件、每日輪替日誌與舊日誌壓縮等功能，並提供 Windows 打包、Air 熱載入及基本單元測試的使用方式，開發時可依循既有目錄與分層結構新增功能，以維持程式碼的一致性與可維護性。


## ▍初次安裝
1. 建立環境設定檔
    ```
    cp .env.dev .env
    ```

2. 安裝相依套件並執行
    ```
    go mod tidy
    go run main.go
    ```

## ▍啟動
以下啟動方式二擇一

- 執行以下指令
    ```
    go run main.go
    ```

- 啟用熱加載
    1. 安裝 [Air](https://github.com/cosmtrek/air)  
        ```
        go install github.com/air-verse/air@latest
        ```
    2. 執行熱加載
        ```
        air
        ```

## ▍Swagger 文件
1. 安裝 `swag CLI`，依照 [gin-swagger](https://github.com/swaggo/gin-swagger) 官網安裝
   
2. 重新產生 `API` 文件
    ```
    swag init
    ```
3. 在非 `release` 模式下才能開啟開啟 `/swagger/index.html`


## ▍打包

### windows
- 建立含 Windows 檔案版本資訊的背景執行版本

    請使用 PowerShell 執行以下指令：

    ```powershell
    .\scripts\build.ps1
    ```

    應用程式名稱與三段式版本號維護於 `src\core\config\app.go`，產物為 `release\app.exe`。首次執行時，Go 可能會下載固定版本的 `goversioninfo`。

    執行
    ```
    start /b release\app.exe
    ```

    結束
    ```
    taskkill /IM app.exe /F
    ```

- 跨平台打包（於 Docker 內執行）
    ```
    env GOOS=windows GOARCH=amd64 go build -o release/[執行檔名稱]
    ```

### macOS
```
env GOOS=darwin GOARCH=amd64 go build -o release/[執行檔名稱]
```


## ▍測試
測試檔案攤平放在 ``test`` 目錄下，不要建立子目錄，然後執行
```
go test -v ./test/...
```
