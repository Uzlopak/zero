#!/usr/bin/env bash
set -uo pipefail
if (($#<3)); then
  echo 'usage: benchmark_gpu_guard.sh LABEL LOG COMMAND [ARG...]' >&2
  exit 2
fi
mkdir -p build/benchmark-gpu
label=$1
log=$2
shift 2
printf 'START %s\n' "$label" > build/benchmark-gpu/current-gpu-step.txt
sync -f build/benchmark-gpu/current-gpu-step.txt
setsid "$@" > "$log" 2>&1 &
test_pid=$!
minimum_available=999999999
peak_rss=0
started=$SECONDS
stopped=0
while kill -0 "$test_pid" 2>/dev/null; do
  available=$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)
  rss=$(awk '/^VmHWM:/ {print $2}' "/proc/$test_pid/status" 2>/dev/null || true)
  rss=${rss:-0}
  if ((available<minimum_available)); then minimum_available=$available; fi
  if ((rss>peak_rss)); then peak_rss=$rss; fi
  if ((available<4194304 || SECONDS-started>180)); then
    printf 'Stopped test: available_kib=%s elapsed_s=%s\n' "$available" "$((SECONDS-started))" >> "$log"
    kill -TERM -- "-$test_pid" 2>/dev/null || true
    sleep 1
    kill -KILL -- "-$test_pid" 2>/dev/null || true
    stopped=1
    break
  fi
  sleep 0.25
done
wait "$test_pid"
test_status=$?
printf '{"exit":%s,"stopped":%s,"minimum_mem_available_bytes":%s,"peak_host_rss_bytes":%s}\n' \
  "$test_status" "$stopped" "$((minimum_available*1024))" "$((peak_rss*1024))" > "$log.memory.json"
sync -f "$log"
exit "$test_status"
