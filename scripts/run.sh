#!/usr/bin/env bash
# Menu launcher for `zero serve`. Extra arguments are passed on to zero.
# Without a terminal it starts directly with the last saved settings.
set -euo pipefail

root=$(cd "$(dirname "$0")/.." && pwd)
model_dir="$HOME/models/Qwen4-35B-A3B-GGUF"
dflash2_dir="$HOME/models/Qwen4-35B-A3B-DFlash2"
# The engram (PLE) table is required. Every one found in the model folder is offered.
tables=$(cd "$model_dir/engram" && echo *.gguf_file)
saved="${XDG_CONFIG_HOME:-$HOME/.config}/zero/run.conf"

keys=(mmproj think draft engram context parallel kv experts cache port)
declare -A label=(
  [mmproj]="Image input (mmproj)" [think]="Thinking" [draft]="Drafting" [engram]="Engram table" [context]="Context size"
  [parallel]="Parallel slots" [kv]="KV cache type" [experts]="Experts in RAM per layer" [cache]="Prompt cache (MiB)" [port]="Port")
declare -A choices=(
  [mmproj]="on off" [think]="on off" [draft]="off mtp dflash2 ngram ngram+mtp ngram+dflash2" [engram]="$tables" [context]="8192 16384 32768 65536 131072 262144 524288 1048576"
  [parallel]="1 2 3 4 5 6 7 8" [kv]="nvfp4 f32" [experts]="all 32 64 128" [cache]="0 512 1024 2048 4096" [port]="8080 8081 8097")
declare -A value=(
  [mmproj]=off [think]=off [draft]=mtp [engram]="${tables%% *}" [context]=131072 [parallel]=1 [kv]=nvfp4 [experts]=all [cache]=2048 [port]=8080)

# Restore the last run. The file is parsed, not sourced, and unknown entries are ignored.
if [[ -r $saved ]]; then
  while IFS='=' read -r key setting; do
    if [[ $key && $setting && ${choices[$key]+known} && " ${choices[$key]} " == *" $setting "* ]]; then
      value[$key]=$setting
    fi
  done <"$saved"
fi
value[context]=${ZERO_CONTEXT:-${value[context]}}

# Image input works only without drafting or with MTP; the row changed last wins.
reconcile() { # changed key
  [[ ${value[mmproj]} == on && ${value[draft]} != off && ${value[draft]} != mtp ]] || return 0
  if [[ $1 == mmproj ]]; then value[draft]=mtp; else value[mmproj]=off; fi
}
reconcile draft

step() { # key, +1 or -1
  local key=$1 list i
  read -ra list <<<"${choices[$key]}"
  for i in "${!list[@]}"; do
    [[ ${list[i]} == "${value[$key]}" ]] && break
  done
  value[$key]=${list[(i + $2 + ${#list[@]}) % ${#list[@]}]}
  reconcile "$key"
}

build_command() { # extra arguments
  cmd=("$root/build/zero" serve
    -m "$model_dir/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf"
    --ple "$model_dir/engram/${value[engram]}")
  if [[ ${value[mmproj]} == on ]]; then cmd+=(--mmproj "$model_dir/mmproj-F16.gguf"); fi
  if [[ ${value[think]} == on ]]; then cmd+=(--think); fi
  case ${value[draft]} in
    mtp) cmd+=(--draft) ;;
    dflash2) cmd+=(--model-draft "$dflash2_dir") ;;
    ngram) cmd+=(--spec-type ngram-mod) ;;
    ngram+mtp) cmd+=(--spec-type ngram-mod,draft-mtp) ;;
    ngram+dflash2) cmd+=(--spec-type ngram-mod,draft-dflash2 --model-draft "$dflash2_dir") ;;
  esac
  if [[ ${value[experts]} != all ]]; then cmd+=(--expert-cache-max-slots "${value[experts]}"); fi
  cmd+=(--parallel "${value[parallel]}" -ctk "${value[kv]}" -ctv "${value[kv]}"
    -c "${value[context]}" --cache-ram "${value[cache]}" --port "${value[port]}" "$@")
}

# Memory needed by the selected settings, from the server's own --fit-dry-run.
estimate() { # extra arguments
  local out slots=${value[experts]}
  [[ -x $root/build/zero ]] || { echo '  no estimate: build/zero is missing'; return; }
  build_command "$@"
  # Naming the expert count makes the preview check this placement instead of choosing one.
  if [[ $slots == all ]]; then slots=0; cmd+=(--expert-cache-max-slots 0); fi
  out=$("${cmd[@]}" --fit-dry-run 2>&1) || true
  awk -v slots="$slots" '
    function after(label,   s) { if (!match($0, label " [0-9.]+")) return 0
      s = substr($0, RSTART + length(label) + 1, RLENGTH - length(label) - 1); return s + 0 }
    function row(name, mib) { printf "    %-28s %6.1f GiB\n", name, mib / 1024 }
    /Host available/ { available = after("usable"); reserve = after("reserve") }
    /Shared weights/ { weights = after("Shared weights"); experts = after("resident experts") }
    /Sequence state/ { state = after("at full context") }
    /Prefill/ { work = after("Prefill") + after("other workspaces") + after("draft buffers") }
    /Checkpoint budget/ { cache = after("Checkpoint budget"); work += after("joint graphs") }
    /Disk-backed experts/ { match($0, /[0-9.]+ mapped/); mapped = substr($0, RSTART, RLENGTH) + 0 }
    /Expert overflow/ { overflow = after("staging") }
    /streaming reserve/ { extra = after("streaming reserve") }
    /peak [0-9]/ { peak = after("peak"); left = after("remaining at peak") }
    /short by [0-9]/ { short = after("short by") }
    /^zero serve:/ { error = $0 }
    END {
      if (!peak && !short) { print "  no estimate: " (error ? error : "unreadable preview"); exit }
      if (slots) experts = mapped ? mapped : experts * slots / 256
      print "  Memory with every slot at full context (estimate)"
      row("model weights", weights)
      row(slots ? "experts in RAM" : "experts in RAM (all)", experts + overflow)
      row("KV cache and slot state", state)
      row("work buffers", work + extra)
      row("prompt cache limit", cache)
      if (short) { row("total needed", available - reserve + short)
        printf "\n  DOES NOT FIT: short by %.1f GiB (keeping %.1f GiB free)\n", short / 1024, reserve / 1024
      } else { row("total needed", peak)
        printf "\n  fits: %.1f GiB left over\n", left / 1024 }
    }' <<<"$out"
}

draw() { # extra arguments
  local i key shown pointer available
  available=$(awk '/^(MemAvailable|GPUReclaim):/ {kib += $2} END {printf "%.1f", kib / 1048576}' /proc/meminfo)
  printf '\n  zero serve    %s GiB of memory available\n\n' "$available"
  for i in "${!keys[@]}"; do
    key=${keys[i]}
    case ${value[$key]} in
      on) shown='[x]' ;;
      off) shown='[ ]' ;;
      *) shown="< ${value[$key]} >" ;;
    esac
    pointer=' '
    if ((i == row)); then pointer='>'; fi
    printf '  %s %-26s %s\n' "$pointer" "${label[$key]}" "$shown"
  done
  printf '\n'
  estimate "$@"
  if [[ ${value[mmproj]} == on ]]; then echo '  image input is not counted: allow about 1 GiB more'; fi
  printf '\n  up/down: move   space, left/right: change   enter: start   q: quit\n'
}

menu() {
  local row=0 input rest frame status
  printf '\e[?1049h\e[?25l\e[H\e[J'
  trap 'printf "\e[?25h\e[?1049l"' EXIT
  trap 'exit 130' INT TERM
  while true; do
    # Written over the last frame, clearing only what is left of each line, so that it does not flicker.
    frame=$(draw "$@")
    printf '\e[H%s\e[K\n\e[J' "${frame//$'\n'/$'\e[K\n'}"
    # Without a key for half a second, draw again so the free memory and the estimate stay current.
    status=0
    IFS= read -rsn1 -t 0.5 input || status=$?
    ((status > 128)) && continue
    ((status == 0)) || exit 1
    if [[ $input == $'\e' ]]; then
      rest=''
      IFS= read -rsn2 -t 0.05 rest || true
      input+=$rest
    fi
    case $input in
      $'\e[A' | k) row=$(((row - 1 + ${#keys[@]}) % ${#keys[@]})) ;;
      $'\e[B' | j) row=$(((row + 1) % ${#keys[@]})) ;;
      $'\e[C' | l | ' ') step "${keys[row]}" 1 ;;
      $'\e[D' | h) step "${keys[row]}" -1 ;;
      '') break ;;
      q) exit 0 ;;
    esac
  done
  printf '\e[?25h\e[?1049l'
  trap - EXIT INT TERM
  mkdir -p "$(dirname "$saved")"
  for key in "${keys[@]}"; do echo "$key=${value[$key]}"; done >"$saved"
}

if [[ -t 0 && -t 1 ]]; then menu "$@"; fi

build_command "$@"

printf '%q ' "${cmd[@]}"
printf '\n'
exec "${cmd[@]}"
