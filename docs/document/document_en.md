
# golang-base Development

## ▍Packages

| Package | Description |
| :----------- | :----------- |
| [caarlos0/env](https://github.com/caarlos0/env) | Parse environment variables into structs. |
| [golobby/dotenv](https://github.com/golobby/dotenv) | Load `.env` configuration files. |
| [gin-gonic/gin](https://github.com/gin-gonic/gin) | HTTP framework. |
| [gin-contrib/cors](https://github.com/gin-contrib/cors) | CORS middleware for Gin, used to configure cross-origin requests. |
| [swaggo/swag](https://github.com/swaggo/swag) | Automatically generates Swagger documentation from code comments. |
| [swaggo/gin-swagger](https://github.com/swaggo/gin-swagger) | Integrates Swagger UI into Gin. |


## ▍Directory Structure
```
.
├── .air.toml
├── .env.dev
├── go.mod
├── go.sum
├── main.go                  # Application entry point
├── docs/                    # Swagger and other documentation
├── release/                 # Deployed build output
│   └── app.exe              # Go-compiled binary
├── src/                     # Main backend development directory
│   ├── app/                 # Application bootstrap
│   │   └── route.go         # Routes, mounts all module routes
│   └── core/                # Core components
│       ├── config/          # Environment configuration
│       ├── def/             # Definitions (errors/messages/time, etc.)
│       ├── helper/          # Common helper functions
│       └── logger/          # System logging
└── storage/                 # Local storage (log/, etc.)
```


## ▍Environment Variables
All configurations are located in [src/core/config](/src/core/config), initialized automatically by [src/core/config/main.go](/src/core/config/main.go), and loaded from `.env`.

- Example:
  ```go
  import (
    "fmt"
    "gbase/src/core/config"
  )

  fmt.Println(config.App.Name)
  ```

### Common Environment Variables (.env)

| Name | Purpose | Default (Production) | Notes |
|---|---|---|---|
| `APP_PORT` | HTTP server port | `8000` | |
| `APP_MODE` | Runtime mode (`release` / `debug` / `test`) | `release` | Use `release` in production to avoid affecting Gin mode and Swagger |

### Security Notes
- `.env` must NOT be committed to version control (add to `.gitignore`).
- `APP_MODE=debug` should only be used in development.


## ▍Logging
| Logger | Purpose | File Name | Environment Behavior |
|---|---|---|---|
| `logger.Log` | General system logs | `log-YYYY-MM-DD.log` | In `release` mode, logs are written to file only; otherwise also output to console. |

- Generated log path: the application automatically creates the `log` directory under `storage` in the project root (default: `./storage/log`), and the filename format is `log-YYYY-MM-DD.log`.
- Features:
  - New log file generated daily (with `UTF-8 BOM`).
  - `logger.Log` is actually a wrapper for `*log.Logger` (the standard library), so you can directly use the methods and behaviors of log:
    - You can directly use methods such as `Print/Printf/Println`, `Fatal/Fatalf`, and `Panic/Panicf`.
    - By default, it uses the flags `log.LstdFlags | log.Lshortfile` (includes a timestamp and the calling source file:line number).
   - The implementation uses `io.MultiWriter` to output to both the file and stdout simultaneously (in `non-release` modes, it outputs to the console as well).
  - Expired logs are automatically compressed to `.gz` to save disk space.
  - If you need to change the format or add a log rotate strategy, you can modify it directly in [src/core/logger](/src/core/logger).
- Example:  
  ```go
  import "gbase/src/core/logger"

  logger.Log.Println("Server started")
  logger.Log.Printf("user=%s id=%d", username, userID)
  ```


## ▍API Documentation (Swagger)
Swagger (OpenAPI) docs are generated using `Swag`.  
[src/app/route.go](src/app/route.go) mounts Swagger routes in non-`release` mode.

1. Install `swag` CLI (see [gin-swagger](https://github.com/swaggo/gin-swagger) documentation).

2. Write annotations following `Swag` format (see [Swag README](https://github.com/swaggo/swag/blob/master/README.md) or [OpenAPI spec](https://github.com/OAI/OpenAPI-Specification/blob/master/versions/3.0.2.md)).

3. Generate docs:
  ```bash
  swag init
  ```
4. Access at `/swagger/index.html` (non-`release` mode only).



## ▍Build and Packaging

The project uses the native Go compiler to produce executable files. For Windows builds, use [scripts/build.ps1](../../scripts/build.ps1). The script cleans previous build artifacts, reads the application name and version information from `src/core/config/app.go`, and creates `release/app.exe` with Windows file version metadata.

### Windows Build
Run the following command from the project root in PowerShell:

```powershell
.\scripts\build.ps1
```

After the build completes, the artifact is located at `release/app.exe`. On the first run, Go may download the pinned version of the `goversioninfo` tool. To start the packaged application:

```bach
start /b release\app.exe
```

### Cross-platform Build
Use `GOOS` and `GOARCH` to select the target operating system and CPU architecture:

```shell
GOOS=windows GOARCH=amd64 go build -o release/app.exe
GOOS=darwin GOARCH=amd64 go build -o release/app
```

Choose the platform and architecture according to the deployment environment. For production deployments, use `APP_MODE=release`; this disables the Swagger route and writes logs to files only.
