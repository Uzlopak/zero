#!/usr/bin/env bash
# CPU-only wrapper regression: capture each variant under its own guard and both locks.
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp"/{scripts,build,bin}
cp "$repo/scripts/export_mermaid_mtp.sh" "$tmp/scripts/"
# Private lock files keep this CPU-only test independent of a GPU queue that
# may already surround CTest. The wrapper's locking behavior stays identical.
sed -i "s@/tmp/zero-gpu-benchmark.lock@$tmp/benchmark.lock@g;s@/tmp/zero-arc140t-gpu-@$tmp/gpu-@g" \
  "$tmp/scripts/export_mermaid_mtp.sh"
touch "$tmp/model.gguf" "$tmp/draft" "$tmp/prompt" "$tmp/build/CMakeCache.txt"
export PATH="$tmp/bin:$PATH" ZERO_GGUF="$tmp/model.gguf" ZERO_MTP_WEIGHTS="$tmp/draft" TRACE="$tmp/calls"
export TEST_GPU_LOCK="$tmp/gpu-$UID.lock"
export TEST_BENCH_LOCK="$tmp/benchmark.lock"
cat > "$tmp/bin/cmake" <<'STUB'
#!/usr/bin/env bash
set -eu
for lock in "$TEST_GPU_LOCK" "$TEST_BENCH_LOCK"; do
  if flock -xn "$lock" true; then echo 'Build outside lock' >&2;exit 1;fi
done
STUB
cat > "$tmp/scripts/benchmark_gpu_guard.sh" <<'STUB'
#!/usr/bin/env bash
set -eu
for lock in "$TEST_GPU_LOCK" "$TEST_BENCH_LOCK"; do
  if flock -xn "$lock" true; then echo 'Capture outside lock' >&2;exit 1;fi
done
printf '%s\n' "$*" >> "$TRACE"
printf 'captured\n' > "$2"
STUB
chmod +x "$tmp/bin/cmake" "$tmp/scripts/benchmark_gpu_guard.sh"
cat > "$tmp/scripts/mermaid_mtp_oa_export.sh" <<'STUB'
#!/usr/bin/env bash
set -eu
for lock in "$TEST_GPU_LOCK" "$TEST_BENCH_LOCK";do
  if flock -xn "$lock" true;then exit 1;fi
done
echo "oa $*" >> "$TRACE"
STUB
chmod +x "$tmp/scripts/mermaid_mtp_oa_export.sh"
script="$tmp/scripts/export_mermaid_mtp.sh"
args=(--prompt-file "$tmp/prompt" --output-dir "$tmp/graphs")
"$script" "${args[@]}" >/dev/null
[[ $(wc -l < "$TRACE") == 8 ]]
[[ $(grep -c '^oa ' "$TRACE") == 4 ]]
for rows in 1 2 4 8; do [[ $(grep -c -- "--rows $rows$" "$TRACE") == 1 ]];done
[[ $(grep -c -- '--no-cache-counters' "$TRACE" || true) == 0 ]]
: > "$TRACE"
# Inherited lock descriptions must not deadlock the wrapper.
flock -x "$TEST_BENCH_LOCK" flock -x "$TEST_GPU_LOCK" timeout 5 \
  "$script" "${args[@]}" --rows 2 --no-cache-counters --no-mermaid-global-metrics >/dev/null
[[ $(wc -l < "$TRACE") == 1 ]]
grep -q -- '--rows 2 --no-cache-counters$' "$TRACE"
for invalid in 0 3 9 bad; do
  if "$script" "${args[@]}" --rows "$invalid" >/dev/null 2>&1;then exit 1;fi
done
[[ $(wc -l < "$TRACE") == 1 ]]
[[ $("$script" --dry-run | wc -l) == 8 ]]
[[ $("$script" --no-mermaid-global-metrics --dry-run | wc -l) == 4 ]]
