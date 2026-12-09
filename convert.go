package main

import (
	"fmt"
	"os"
	"os/exec"
	"path/filepath"
)

func runConversion(input, output string) error {
	appPath, err := os.Executable()
	if err != nil {
		return fmt.Errorf("cannot determine application path: %w", err)
	}
	assimpPath := filepath.Join(filepath.Dir(appPath), "assimp.exe")
	if _, err := os.Stat(assimpPath); err != nil {
		if os.IsNotExist(err) {
			return fmt.Errorf("Assimp CLI dependency is missing: expected %q beside this application", assimpPath)
		}
		return fmt.Errorf("cannot access Assimp CLI at %q: %w", assimpPath, err)
	}
	cmd := exec.Command(assimpPath, "export", input, output)
	if outputText, err := cmd.CombinedOutput(); err != nil {
		return fmt.Errorf("Assimp conversion failed: %v\n%s", err, outputText)
	}
	return nil
}
