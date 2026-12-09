package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

func main() {
	if len(os.Args) != 2 {
		fail("Usage: 3DConverter.exe <source-file>")
	}
	input := os.Args[1]
	output, err := outputPath(input)
	if err != nil {
		fail(err.Error())
		return
	}
	if _, err := os.Stat(output); err == nil {
		if !confirmReplace(output) {
			return
		}
	} else if !os.IsNotExist(err) {
		fail(fmt.Sprintf("Cannot check output file %q: %v", output, err))
		return
	}
	if err := runConversion(input, output); err != nil {
		fail(err.Error())
		return
	}
}

func outputPath(input string) (string, error) {
	switch strings.ToLower(filepath.Ext(input)) {
	case ".3mf", ".3ds", ".obj":
	default:
		return "", fmt.Errorf("Unsupported input extension %q; supported formats are .3mf, .3ds, and .obj", filepath.Ext(input))
	}
	return strings.TrimSuffix(input, filepath.Ext(input)) + ".stl", nil
}
