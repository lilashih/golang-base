package config

const (
	AppName    = "App"
	AppVersion = "1.0.0"
)

type AppConfig struct {
	Name    string
	Version string
	Mode    string `env:"APP_MODE" envDefault:"release"` // release, debug, test

	Port int `env:"APP_PORT" envDefault:"8000"`

	BasePath string `env:"APP_BASE_PATH" envDefault:"./"`
}
