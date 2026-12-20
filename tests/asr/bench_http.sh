#!/usr/bin/env bash
# Real ASR weights and an echo chat backend isolate ASR and verify the exact text handed to chat.
set -euo pipefail
binary=${1:?usage: bench_http.sh ZERO ASR_DIR WAV [RUNS]}
model=${2:?model directory}
wav=${3:?16 kHz PCM16 speech WAV}
runs=${4:-5}
[[ $runs =~ ^[1-9][0-9]*$ ]] || exit 2
tmp=$(mktemp -d)
pid=
cleanup() {
  if [[ -n $pid ]]; then kill "$pid" 2>/dev/null || true; wait "$pid" || true; fi
  rm -rf -- "$tmp"
}
trap cleanup EXIT
"$binary" serve --fake --asr-model "$model" --port 0 --api-key local-test >"$tmp/out" 2>"$tmp/log" &
pid=$!
for ((i=0;i<600;++i)); do
  grep -q ' on http://' "$tmp/log" && break
  kill -0 "$pid" 2>/dev/null || { cat "$tmp/log" >&2; exit 1; }
  sleep 0.1
done
url=$(sed -n 's|^serving .* on \(http://127.0.0.1:[0-9]*/v1\)$|\1|p' "$tmp/log")
[[ -n $url ]] || { cat "$tmp/log" >&2; exit 1; }
request=(curl --noproxy '*' -fsS -H 'Authorization: Bearer local-test')
"${request[@]}" "$url/models" | jq -e '.data[0].architecture.input_modalities|index("audio")!=null' >/dev/null
for ((i=0;i<runs;++i)); do
  elapsed=$("${request[@]}" -F "file=@$wav;type=audio/wav" -F model=qwen3-asr \
    -o "$tmp/reply" -w '%{time_total}' "$url/audio/transcriptions")
  jq -e '.exhausted==false and (.text|length)>0' "$tmp/reply" >/dev/null
  if ((i==0)); then cp "$tmp/reply" "$tmp/reference"; else cmp "$tmp/reference" "$tmp/reply"; fi
  jq -c --argjson run "$i" --argjson seconds "$elapsed" \
    '{run:$run,seconds:$seconds,language,bytes:(.text|utf8bytelength)}' "$tmp/reply"
done
"${request[@]}" -F "file=@$wav" -F response_format=text "$url/audio/transcriptions" >"$tmp/plain"
jq -j .text "$tmp/reference" | cmp - "$tmp/plain"
base64 -w0 "$wav" | jq -Rs '{messages:[{role:"user",content:[
  {type:"text",text:"before "},{type:"input_audio",input_audio:{format:"wav",data:.}},
  {type:"text",text:" after"}]}],max_tokens:4096}' >"$tmp/chat"
"${request[@]}" -H 'Content-Type: application/json' --data-binary @"$tmp/chat" "$url/chat/completions" |
  jq -e --slurpfile ref "$tmp/reference" '.choices[0].message.content==("before "+$ref[0].text+" after")' >/dev/null
