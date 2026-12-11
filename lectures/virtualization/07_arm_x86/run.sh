#!/usr/bin/env bash
set -euo pipefail

uname -m
file /usr/local/bin/orders-amd64 /usr/local/bin/orders-arm64
case "$(uname -m)" in
    x86_64)  qemu-aarch64 /usr/local/bin/orders-arm64 -arch ;;
    aarch64) qemu-x86_64 /usr/local/bin/orders-amd64 -arch ;;
    *) echo "Ожидается Linux x86_64 или aarch64" >&2; exit 1 ;;
esac
