package main

import (
	"gbase/src/app"
	"gbase/src/core/logger"
)

// @title API
func main() {
	logger.Log.Printf("系統已啟動")
	app.StartService()
}
