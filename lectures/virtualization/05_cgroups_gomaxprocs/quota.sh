#!/usr/bin/env bash
set -euo pipefail

stat -fc %T /sys/fs/cgroup                 # need cgroup2fs
systemctl set-property --runtime orders-demo.service CPUQuota=200% CPUQuotaPeriodSec=100ms MemoryMax=256M
group=$(systemctl show -p ControlGroup --value orders-demo.service)
cg=/sys/fs/cgroup$group
cat "$cg/cgroup.procs"
cat "$cg/cpu.max" "$cg/memory.max"
cat "$cg/cpu.stat"
