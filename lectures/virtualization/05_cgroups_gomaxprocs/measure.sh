#!/usr/bin/env bash
set -euo pipefail

service=orders-demo.service
url=http://127.0.0.1:8080
case "${1:-AB}" in
    AB) modes=(A B) ;;
    BA) modes=(B A) ;;
    *) echo "Usage: $0 [AB|BA]" >&2; exit 1 ;;
esac
cg=/sys/fs/cgroup$(systemctl show -p ControlGroup --value "$service")
if [[ ! -f "$cg/cpu.max" || $(<"$cg/cpu.max") != '200000 100000' ]]; then
    echo 'Сначала запустите службу и примените quota.sh.' >&2
    exit 1
fi

env_file=/run/orders-demo.env
if [[ -s "$env_file" ]]; then
    echo "Для эксперимента нужен пустой или отсутствующий $env_file" >&2
    exit 1
fi
results=$(mktemp -d)
cleanup() {
    rm -rf -- "$results"
    if [[ -s "$env_file" ]]; then
        : >"$env_file"
        systemctl restart "$service"
    fi
}
trap cleanup EXIT

measure() {
    systemctl restart "$service"
    curl --retry 10 --retry-connrefused -fsS "$url/who"
    ab -q -n 100 -c 12 "$url/work" >/dev/null
    cp "$cg/cpu.stat" "$results/before"
    ab -q -n 1200 -c 12 "$url/work" >"$results/ab"
    cp "$cg/cpu.stat" "$results/after"
    grep -E 'Failed requests|Non-2xx responses|Requests per second|95%|99%' "$results/ab"
    awk 'NR==FNR {before[$1]=$2; next} $1 ~ /^(nr_periods|nr_throttled|usage_usec)$/ {print $1, $2-before[$1]}' \
        "$results/before" "$results/after"
}

for mode in "${modes[@]}"; do
    if [[ $mode == A ]]; then
        echo 'A: учёт квоты в Go выключен'
        printf 'GODEBUG=containermaxprocs=0\n' >"$env_file"
    else
        echo 'B: настройки Go по умолчанию'
        : >"$env_file"
    fi
    measure
done
