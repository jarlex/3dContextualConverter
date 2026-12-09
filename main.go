package main

import (
	"fmt"
	"os"
	"path/filepath"
	"strings"
)

func main() {
	if len(os.Args) < 2 {
		fail("Usage: 3dContextualConverter.exe <source-file> | install | uninstall")
	}
	switch strings.ToLower(os.Args[1]) {
	case "install":
		if err := installShellVerb(os.Executable); err != nil {
			fail(err.Error())
			return
		}
	case "uninstall":
		if err := uninstallShellVerb(); err != nil {
			fail(err.Error())
			return
		}
	default:
		if len(os.Args) != 2 {
			fail("Convert exactly one source file at a time.")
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
}

func outputPath(input string) (string, error) {
	switch strings.ToLower(filepath.Ext(input)) {
	case ".3mf", ".3ds", ".obj":
	default:
		return "", fmt.Errorf("Unsupported input extension %q; supported formats are .3mf, .3ds, and .obj", filepath.Ext(input))
	}
	return strings.TrimSuffix(input, filepath.Ext(input)) + ".stl", nil
}
