//go:build !windows

package main

import (
	"errors"
	"os"
)

func installShellVerb(func() (string, error)) error { return errors.New("shell registration is supported only on Windows") }
func uninstallShellVerb() error                    { return errors.New("shell registration is supported only on Windows") }
func confirmReplace(string) bool                    { return false }
func fail(message string)                           { _, _ = os.Stderr.WriteString(message + "\n"); os.Exit(1) }
