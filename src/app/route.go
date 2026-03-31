package app

import (
	"fmt"
	"gbase/src/core/config"
	"gbase/src/core/helper"
	"log"

	docs "gbase/docs"

	"github.com/gin-contrib/cors"
	"github.com/gin-gonic/gin"
	swaggerFile "github.com/swaggo/files"
	ginSwagger "github.com/swaggo/gin-swagger"
)

func StartService() {
	router := SetupRouter()

	routerErr := router.Run(fmt.Sprintf(":%d", config.App.Port))
	if routerErr != nil {
		log.Fatal(routerErr)
	}
}

func SetupRouter() *gin.Engine {
	gin.SetMode(config.App.Mode)
	router := gin.Default()

	corsConfig := cors.DefaultConfig()
	corsConfig.AllowAllOrigins = true
	router.Use(cors.New(corsConfig))
	router.Use(func(c *gin.Context) {
		if c.Request.Method == "OPTIONS" {
			c.Writer.WriteHeader(204)
		}
		c.Writer.Header().Del("X-Powered-By")
	})

	// API文檔路徑: /swagger/index.html
	if !helper.IsRelease() {
		docs.SwaggerInfo.BasePath = "/api"
		router.GET("/swagger/*any", ginSwagger.WrapHandler(
			swaggerFile.Handler,
			ginSwagger.PersistAuthorization(true),
		)) // /swagger/index.html
	}

	return router
}
