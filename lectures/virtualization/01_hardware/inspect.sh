#!/usr/bin/env bash
set -euo pipefail

hostnamectl
lscpu
lsblk -o NAME,TYPE,SIZE,MOUNTPOINT
ip -br address
ip route
if [[ -c /dev/kvm ]]; then
    ls -l /dev/kvm
else
    echo 'No /dev/kvm.'
fi
