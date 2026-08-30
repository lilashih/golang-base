# golang-base

A basic Go project template that provides an extensible project structure and commonly used foundational features. It includes environment variable configuration loading, CORS, Swagger API documentation, daily log rotation, and compression of old logs, along with instructions for Windows packaging, Air live reload, and basic unit testing. During development, follow the existing directory layout and layered structure when adding features to maintain code consistency and maintainability.


## ▍Installation
1. Create environment config file
    ```
    cp .env.dev .env
    ```

2. Install dependencies and run
    ```
    go mod tidy
    go run main.go
    ```

## ▍Start the server
- Run:
    ```
    go run main.go
    ```

- Run hot reload:
    1. Install [Air](https://github.com/cosmtrek/air)
        ```
        go install github.com/air-verse/air@latest
        ```
    2. Start hot reload
        ```
        air
        ```

## ▍Swagger 
1. Install [gin-swagger](https://github.com/swaggo/gin-swagger)

2. Regenerate `API` docs
    ```
    swag init
    ```
3. Only allow access to `/swagger/index.html` when not in `release` mode.


## ▍Build
### Windows
- Build a background executable with Windows file version information

    Run the following command in PowerShell:

    ```powershell
    .\scripts\build.ps1
    ```

    The application name and three-part version are maintained in `src\core\config\app.go`. The output is `release\app.exe`. On the first run, Go may download the pinned version of `goversioninfo`.

    Run
    ```
    start /b release\app.exe
    ```

    Stop
    ```
    taskkill /IM app.exe /F
    ```

- Cross-platform build (run inside Docker)
    ```
    env GOOS=windows GOARCH=amd64 go build -o release/[name]
    ```

### macOS
```
env GOOS=darwin GOARCH=amd64 go build -o release/[name]
```


## ▍Testing
Place test files directly under the `test` directory (do not create subdirectories), then run:
```
go test -v ./test/...
```
