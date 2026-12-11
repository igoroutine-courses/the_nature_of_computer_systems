//go:build linux && (amd64 || arm64)

package main

import (
	"fmt"
	"log"
	"os"
	"syscall"
)

// linux/kvm.h: _IO(KVMIO, 0x00) и _IO(KVMIO, 0x01).

const (
	kvmGetAPIVersion = 0xAE00
	kvmCreateVM      = 0xAE01
)

func run() error {
	kvm, err := os.OpenFile("/dev/kvm", os.O_RDWR, 0)

	if err != nil {
		return err
	}

	defer kvm.Close()

	version, _, errno := syscall.Syscall(syscall.SYS_IOCTL, kvm.Fd(), kvmGetAPIVersion, 0)

	if errno != 0 {
		return fmt.Errorf("KVM_GET_API_VERSION: %w", errno)
	}

	fmt.Printf("KVM API version: %d\n", version)

	if version != 12 {
		return fmt.Errorf("expected KVM API version 12, got %d", version)
	}

	// 0 выбирает стандартную VM этой архитектуры.
	vmFD, _, errno := syscall.Syscall(syscall.SYS_IOCTL, kvm.Fd(), kvmCreateVM, 0)

	if errno != 0 {
		return fmt.Errorf("KVM_CREATE_VM: %w", errno)
	}

	fmt.Printf("KVM_CREATE_VM: vm_fd=%d\n", vmFD)
	return syscall.Close(int(vmFD))
}

func main() {
	if err := run(); err != nil {
		log.Fatal(err)
	}
}
