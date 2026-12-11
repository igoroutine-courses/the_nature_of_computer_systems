#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"
guest_arch=${1:-$(go env GOARCH)}
case "$guest_arch" in
    amd64|arm64) ;;
    *) echo "Usage: $0 [amd64|arm64]" >&2; exit 1 ;;
esac

export CGO_ENABLED=0 GOOS=linux
mkdir -p bin
for arch in amd64 arm64; do
    GOARCH="$arch" go build -o "bin/orders-$arch" ./03_orders
done
cp "bin/orders-$guest_arch" bin/orders-demo
GOARCH="$guest_arch" go build -o bin/orders-ns ./04_namespaces
GOARCH="$guest_arch" go build -o bin/kvm-create-vm ./02_kvm
