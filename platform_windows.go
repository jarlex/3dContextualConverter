//go:build windows

package main

import (
	"os"
	"syscall"
	"unsafe"
)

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
