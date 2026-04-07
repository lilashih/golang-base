# golang-base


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
- Regular build
    ```
    go build -o release/[name].exe
    ```

- Build background (no console) version
    ```
    go build -ldflags="-H windowsgui" -o release/[name].exe
    ```

    Run
    ```
    start /b [name].exe
    ```

    Stop
    ```
    taskkill /IM [name].exe /F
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
