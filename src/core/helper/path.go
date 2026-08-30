package helper

import (
	"gbase/src/core/config"
	"os"
	"path/filepath"
	"strings"
)

// GetRuntimeBasePath 回傳程式執行時應使用的基準路徑，或執行檔所在目錄。
// release 版使用執行檔所在目錄；非 release 版使用目前工作目錄。
func GetRuntimeBasePath() (string, error) {
	if IsRelease() {
		if appImagePath := strings.TrimSpace(os.Getenv("APPIMAGE")); appImagePath != "" {
			return filepath.Dir(appImagePath), nil
		}

		executablePath, err := os.Executable()
		if err == nil {
			return filepath.Dir(executablePath), nil
		}
	}

	return os.Getwd()
}

// GetWritableRuntimeBasePath 優先回傳可寫入的執行基準路徑；若不可寫，則退回使用者設定目錄。
func GetWritableRuntimeBasePath() (string, error) {
	basePath, err := GetRuntimeBasePath()
	if err == nil && isWritableDir(basePath) {
		return basePath, nil
	}

	userConfigDir, configErr := os.UserConfigDir()
	if configErr == nil {
		return filepath.Join(userConfigDir, appConfigDirName()), nil
	}

	if err != nil {
		return "", err
	}

	return basePath, nil
}

func appConfigDirName() string {
	name := strings.TrimSpace(config.App.Name)
	if name != "" {
		return name
	}

	return "gbase"
}

func isWritableDir(path string) bool {
	info, err := os.Stat(path)
	if err != nil || !info.IsDir() {
		return false
	}

	testFile, err := os.CreateTemp(path, ".write-test-*")
	if err != nil {
		return false
	}

	testPath := testFile.Name()
	_ = testFile.Close()
	_ = os.Remove(testPath)

	return true
}
