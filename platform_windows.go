//go:build windows

package main

import (
	"fmt"
	"os"
	"syscall"
	"unsafe"

	"golang.org/x/sys/windows/registry"
)

const shellRoot = `Software\Classes\SystemFileAssociations\`

func installShellVerb(executable func() (string, error)) error {
	path, err := executable()
	if err != nil {
		return fmt.Errorf("cannot determine application path: %w", err)
	}
	for _, ext := range []string{".3mf", ".3ds", ".obj"} {
		base := shellRoot + ext + `\shell\3DConverter`
		if err := setValue(base, "MUIVerb", "3DConverter"); err != nil {
			return err
		}
		shell := base + `\ExtendedSubCommandsKey\Shell`
		if err := setValue(shell+`\ConvertToSTL`, "MUIVerb", "Convert to STL"); err != nil {
			return err
		}
		if err := setValue(shell+`\ConvertToSTL\command`, "", `"`+path+`" "%1"`); err != nil {
			return err
		}
	}
	notifyAssociationChanged()
	return nil
}

func setValue(keyPath, name, value string) error {
	key, _, err := registry.CreateKey(registry.CURRENT_USER, keyPath, registry.SET_VALUE)
	if err != nil {
		return fmt.Errorf("register shell command: %w", err)
	}
	defer key.Close()
	if err := key.SetStringValue(name, value); err != nil {
		return fmt.Errorf("register shell command: %w", err)
	}
	return nil
}

func uninstallShellVerb() error {
	for _, ext := range []string{".3mf", ".3ds", ".obj"} {
		base := shellRoot + ext + `\shell\3DConverter`
		for _, suffix := range []string{
			`\ExtendedSubCommandsKey\Shell\ConvertToSTL\command`,
			`\ExtendedSubCommandsKey\Shell\ConvertToSTL`,
			`\ExtendedSubCommandsKey\Shell`,
			`\ExtendedSubCommandsKey`,
			"",
		} {
			if err := registry.DeleteKey(registry.CURRENT_USER, base+suffix); err != nil && err != registry.ErrNotExist {
				return fmt.Errorf("remove shell command for %s: %w", ext, err)
			}
		}
	}
	notifyAssociationChanged()
	return nil
}

func notifyAssociationChanged() {
	shell32 := syscall.NewLazyDLL("shell32.dll")
	shell32.NewProc("SHChangeNotify").Call(0x08000000, 0x0000, 0, 0)
}

func confirmReplace(path string) bool {
	return messageBox("Replace existing file?\n\n"+path, "3DConverter", 0x00000004|0x00000020) == 6
}

func fail(message string) {
	messageBox(message, "3DConverter", 0x00000010)
	os.Exit(1)
}

func messageBox(message, title string, flags uintptr) int {
	user32 := syscall.NewLazyDLL("user32.dll")
	proc := user32.NewProc("MessageBoxW")
	text, _ := syscall.UTF16PtrFromString(message)
	caption, _ := syscall.UTF16PtrFromString(title)
	result, _, _ := proc.Call(0, uintptr(unsafe.Pointer(text)), uintptr(unsafe.Pointer(caption)), flags)
	return int(result)
}
