//go:build !windows

package main

import (
	"os"
)

func confirmReplace(string) bool                    { return false }
func fail(message string)                           { _, _ = os.Stderr.WriteString(message + "\n"); os.Exit(1) }
