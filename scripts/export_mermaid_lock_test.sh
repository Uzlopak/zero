#!/usr/bin/env bash
# Standalone integration test on the shared lock. Uses stub build and GPU commands.
set -euo pipefail
repo=$(cd -- "$(dirname -- "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
mkdir -p "$tmp"/{scripts,build,bin}
cp "$repo"/scripts/export_mermaid*.sh "$tmp/scripts/"
touch "$tmp/model.gguf" "$tmp/prompt"
export PATH="$tmp/bin:$PATH" ZERO_GGUF="$tmp/model.gguf" TRACE="$tmp/calls"
export TEST_GPU_LOCK="/tmp/zero-arc140t-gpu-$UID.lock"
unset CMAKE_BUILD_PARALLEL_LEVEL

cat >"$tmp/bin/cmake" <<'STUB'
#!/usr/bin/env bash
set -eu
if flock -xn "$TEST_GPU_LOCK" true; then echo 'CMake started outside the GPU lock' >&2; exit 1; fi
if [[ $1 == --build ]]; then [[ " $* " == *' --parallel 2 '* ]]; fi
echo cmake >>"$TRACE"
STUB
cat >"$tmp/build/zero" <<'STUB'
#!/usr/bin/env bash
set -eu
if flock -xn "$TEST_GPU_LOCK" true; then echo 'Model started outside the GPU lock' >&2; exit 1; fi
printf '%s\n' '1 dispatches, 0 vkCmdPipelineBarrier2 calls GRF=1' 'startup_wall_ms=1 cumulative_allocated_bytes=1' >"$4"
echo model >>"$TRACE"
STUB
cat >"$tmp/scripts/mermaid_oa_export.sh" <<'STUB'
#!/usr/bin/env bash
set -eu
if flock -xn "$TEST_GPU_LOCK" true; then echo 'OA replay started outside the GPU lock' >&2; exit 1; fi
echo "oa $(basename -- "$1")" >>"$TRACE"
STUB
chmod +x "$tmp/bin/cmake" "$tmp/build/zero" "$tmp/scripts/mermaid_oa_export.sh"
all="$tmp/scripts/export_mermaid_all.sh"
[[ $("$all" --dry-run | grep -c -- '--mermaid-global-metrics') == 4 ]]
quick=$("$all" --no-mermaid-global-metrics --dry-run)
[[ $quick != *--mermaid-global-metrics* ]]
script="$tmp/scripts/export_mermaid.sh"
"$script" --output "$tmp/direct.mmd" >/dev/null
# An external benchmark queue may already hold this exact open file description.
flock -x "$TEST_GPU_LOCK" timeout 5 "$script" --output "$tmp/nested.mmd" >/dev/null
"$all" --prompt-file "$tmp/prompt" --output-dir "$tmp/graphs" >/dev/null
[[ $(wc -l <"$TRACE") == 25 ]]
diff -u <(printf 'oa %s.mmd\n' startup decode prefill expert_prefill) <(grep '^oa ' "$TRACE")
