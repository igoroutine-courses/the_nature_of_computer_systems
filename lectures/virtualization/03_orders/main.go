package main

import (
	"crypto/sha256"
	"fmt"
	"log"
	"net/http"
	"os"
	"runtime"
	"time"
)

func main() {
	if len(os.Args) == 2 && os.Args[1] == "-arch" {
		fmt.Println(runtime.GOARCH)
		return
	}

	hostname, err := os.Hostname()
	if err != nil {
		log.Fatal(err)
	}
	addr := os.Getenv("ORDERS_ADDR")

	if addr == "" {
		addr = ":8080"
	}

	server := &http.Server{
		Addr:              addr,
		Handler:           routes(hostname),
		ReadHeaderTimeout: 3 * time.Second,
	}

	log.Printf("orders listening on %s", addr)
	log.Fatal(server.ListenAndServe())
}

func routes(hostname string) http.Handler {
	mux := http.NewServeMux()

	mux.HandleFunc("/who", func(w http.ResponseWriter, r *http.Request) {
		fmt.Fprintf(w, "host=%s pid=%d NumCPU=%d GOMAXPROCS=%d arch=%s\n",
			hostname, os.Getpid(), runtime.NumCPU(), runtime.GOMAXPROCS(0), runtime.GOARCH)
	})

	mux.HandleFunc("/work", func(w http.ResponseWriter, r *http.Request) {
		digest := sha256.Sum256([]byte("order-42"))
		for i := 0; i < 80000; i++ {
			digest = sha256.Sum256(digest[:])
		}
		fmt.Fprintf(w, "%x\n", digest[:4])
	})

	return mux
}
