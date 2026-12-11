#!/usr/bin/env bash
set -euo pipefail

if [[ ! -c /dev/kvm ]]; then
    echo 'Нужен Linux-хост с /dev/kvm.' >&2
    exit 1
fi

sudo incus launch lecture-debian orders-vm --vm -c limits.cpu=4 -c limits.memory=2GiB
sudo incus list orders-vm
sudo incus config show orders-vm --expanded
ps -eo pid,comm,args | grep '[q]emu-system' | cut -c1-145
