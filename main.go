package main

import (
	"gbase/src/app"
	"gbase/src/core/config"
	"gbase/src/core/logger"
)

// @title API
func main() {
	config.Initialize()
	logger.Initialize()
	logger.Log.Printf("系統已啟動")
	app.StartService()
}
