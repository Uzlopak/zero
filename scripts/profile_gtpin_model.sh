#!/usr/bin/env bash
# Capture attachment evidence. A successful application exit is not proof of instrumentation.
set -euo pipefail
model= prompt= output=
while (($#)); do
  (($# >= 2)) || { echo 'Missing option value' >&2; exit 2; }
  case $1 in
    --gguf) model=$2 ;;
    --prompt-file) prompt=$2 ;;
    --output-dir) output=$2 ;;
    *) echo "Unknown option: $1" >&2; exit 2 ;;
  esac
  shift 2
done
[[ -f $model && -f $prompt && -n $output ]] || {
  echo 'usage: profile_gtpin_model.sh --gguf FILE --prompt-file FILE --output-dir DIR' >&2
  exit 2
}
repo=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
gtpin_bin=${ZERO_GTPIN_BIN:-/home/aras/opt/gtpin-5.0.0/Profilers/Bin/gtpin}
gtpin_tool=${ZERO_GTPIN_TOOL:-/home/aras/opt/gtpin-5.0.0/Profilers/Examples/intel64/opcodeprof.so}
[[ -x $gtpin_bin && -f $gtpin_tool && -x $repo/build/model_fusion_bench ]] || {
  echo 'Missing GTPin, opcode profiler, or built model_fusion_bench' >&2; exit 2;
}
model=$(realpath -- "$model")
prompt=$(realpath -- "$prompt")
mkdir -p -- "$output"
output=$(realpath -- "$output")
[[ ! -e $output/gtpin.log ]] || { echo 'Use a new output directory' >&2; exit 2; }
mkdir -p -- "$output/work"
[[ -e $output/work/build ]] || ln -s -- "$repo/build" "$output/work/build"
[[ $(realpath -- "$output/work/build") == "$repo/build" ]] || exit 2
command=("$gtpin_bin" -t "$gtpin_tool" --msgon all --msg_file "$output/gtpin.log" --
         "$repo/build/model_fusion_bench" --gguf "$model" --prompt-file "$prompt" --iterations 1)
{
  printf '#!/usr/bin/env bash\nset -euo pipefail\ncd -- %q\n' "$output/work"
  printf '%q ' "${command[@]}"
  printf '\n'
} > "$output/command.sh"
{
  printf 'scope=diagnostic_only; no timing acceptance or instrumentation claim\n'
  printf 'cwd=%s\n' "$output/work"
  id
  printf 'driver='; readlink /sys/class/drm/card1/device/driver
  sha256sum -- "$gtpin_bin" "$gtpin_tool" "$repo/build/model_fusion_bench" "$repo"/build/*.spv
} > "$output/manifest.txt"
set +e
(cd -- "$output/work" && "${command[@]}") > "$output/stdout.log" 2> "$output/stderr.log"
status=$?
set -e
printf 'benchmark_exit=%s\ninstrumentation_verified=unknown\n' "$status" > "$output/status.txt"
cat "$output/status.txt"
printf 'Capture: %s\n' "$output"
exit "$status"
