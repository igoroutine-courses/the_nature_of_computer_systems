package main

import (
	"fmt"
	"log"
	"os"
	"os/exec"
	"syscall"
)

func main() {
	script := `set -e
mount --make-rprivate /
mount -t proc proc /proc
hostname orders-test
exec /bin/sh -i`
	child := exec.Command("/bin/sh", "-c", script)

	child.SysProcAttr = &syscall.SysProcAttr{
		Cloneflags: syscall.CLONE_NEWPID | syscall.CLONE_NEWUTS | syscall.CLONE_NEWNS,
	}

	child.Stdin, child.Stdout, child.Stderr = os.Stdin, os.Stdout, os.Stderr

	if err := child.Start(); err != nil {
		log.Fatal(err)
	}

	fmt.Printf("PID дочернего shell в родительском namespace: %d\n", child.Process.Pid)

	if err := child.Wait(); err != nil {
		log.Fatal(err)
	}
}
