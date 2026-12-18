#!/usr/bin/env bash
# Run from the repository root under benchmark_gpu_guard.sh with a frozen ZERO binary.
set -euo pipefail
: "${ZERO:?set ZERO to the frozen executable}" "${MODEL:?set MODEL}" "${PLE:?set PLE}"
umask 077
work=$(mktemp -d build/server-bench.XXXXXXXX)
api="http://127.0.0.1:${PORT:-19748}"
cleanup() {
  if [[ -n ${pid:-} ]]; then
    kill -INT "$pid" 2>/dev/null || true
    wait "$pid" || true
  fi
  rm -rf -- "$work"
}
trap cleanup EXIT
trap 'exit 1' TERM INT
key=$(od -An -N 24 -tx1 /dev/urandom | tr -d ' \n')
echo "$key" >"$work/key"
echo "Authorization: Bearer $key" >"$work/auth"
"$ZERO" serve -m "$MODEL" --ple "$PLE" -c 2048 --temp 0 --expert-cache-max-slots "${SLOTS:-96}" \
  --cache-disk "$work/cache" --cache-disk-max-size 1024 --ctx-checkpoints 1 --cache-ram 256 \
  --slot-save-path "$work/slots" --sleep-idle-seconds 2 --api-key-file "$work/key" --port "${PORT:-19748}" >&2 &
pid=$!
until curl -sf --max-time 1 -H "@$work/auth" "$api/props" >/dev/null; do kill -0 "$pid"; sleep 0.2; done
post() {
  local elapsed
  elapsed=$(curl -fsS --max-time 60 -H "@$work/auth" -H 'Content-Type: application/json' \
    -d "$3" "$api/$2" -o "$work/response" -w '%{time_total}')
  jq -c --arg name "$1" --argjson wave "$wave" --argjson seconds "$elapsed" \
    '{name:$name,wave:$wave,wall_ms:($seconds*1000),cached:.usage.prompt_tokens_details.cached_tokens,
      prompt:.usage.prompt_tokens,output:.usage.completion_tokens,timings,n_saved,n_written,pending,n_erased}' "$work/response"
}
wave=0
post warmup v1/completions '{"prompt":"Warm up the model.","max_tokens":1}'
for wave in 1 2 3; do
  request=$(jq -nc --arg i "$wave" '{prompt:($i+("A!"*160)),max_tokens:1,seed:42}')
  file="{\"filename\":\"session-$wave.bin\"}"
  post cold v1/completions "$request"
  jq -e '.usage.prompt_tokens>=256 and .usage.prompt_tokens_details.cached_tokens==0' "$work/response" >/dev/null
  jq '.choices[0].text' "$work/response" >"$work/expected"
  check_hit() {
    jq -e --slurpfile ref "$work/expected" \
      '.usage.prompt_tokens_details.cached_tokens==.usage.prompt_tokens-1 and .choices[0].text==$ref[0]' "$work/response" >/dev/null
  }
  post ram v1/completions "$request"
  check_hit
  post save 'slots/0?action=save' "$file"
  # With one retained checkpoint the save contains exactly the current prompt.
  # Append a token so that the saved prefix is strictly shorter than the request.
  continued=$(jq -c '.prompt+="A"' <<<"$request")
  post extended v1/completions "$continued"
  jq '.choices[0].text' "$work/response" >"$work/extended"
  post erase 'slots/0?action=erase' '{}'
  post index 'slots/0?action=restore' "$file"
  post restored v1/completions "$continued"
  jq -e --slurpfile ref "$work/extended" \
    '.usage.prompt_tokens_details.cached_tokens==.usage.prompt_tokens-1 and .choices[0].text==$ref[0]' "$work/response" >/dev/null
  other=$(jq -nc --arg i "$wave" '{prompt:("B"+$i+("B!"*160)),max_tokens:1,seed:42}')
  post evict v1/completions "$other"
  post disk v1/completions "$request"
  check_hit
  until curl -sf --max-time 2 "$api/health" | jq -e '.sleeping' >/dev/null; do kill -0 "$pid"; sleep 0.2; done
  post wake v1/completions "$request"
  check_hit
done
