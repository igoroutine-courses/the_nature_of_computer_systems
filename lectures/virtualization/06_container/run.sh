#!/usr/bin/env bash
set -euo pipefail

build_dir=$(mktemp -d)
trap 'rm -rf -- "$build_dir"' EXIT
cp "$(dirname "$0")/Containerfile" "$build_dir/Containerfile"
cp /usr/local/bin/orders-demo "$build_dir/orders"
podman build -t localhost/orders:lecture "$build_dir"
podman run -d --name orders-box --hostname orders-box --cpus=2 --memory=256m \
    -p 127.0.0.1:18080:8080 localhost/orders:lecture
curl --retry 5 --retry-connrefused -fsS http://127.0.0.1:18080/who
pid=$(podman inspect -f '{{.State.Pid}}' orders-box)
awk '/^NSpid:/' /proc/"$pid"/status
cat /proc/"$pid"/cgroup
readlink /proc/1/ns/net /proc/"$pid"/ns/net
