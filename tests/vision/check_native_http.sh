#!/usr/bin/env bash
# Run against a local Qwen4 vision server. Two slots exercise concurrent uploads.
set -euo pipefail
url=${ZERO_URL:-http://127.0.0.1:19283}
fixtures=$(cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
curl -fsS "$url/props" | jq -e '.modalities.vision == true' >/dev/null
post() {
  curl -fsS --max-time 120 -H 'Content-Type: application/json' --data-binary @"$1" "$url$2"
}
request() {
  local name=$1
  jq -nc --arg a "$(base64 -w0 "$fixtures/$2.png")" --arg b "$(base64 -w0 "$fixtures/$3.png")" '
    def image($data): {type:"image_url",image_url:{url:("data:image/png;base64,"+$data)}};
    {temperature:0,seed:42,max_tokens:16,messages:[{role:"user",content:[
      image($a),image($b),image($a),
      {type:"text",text:"Name the colors of the three pictures in order. Use only three words."}
    ]}]}' >"$work/$name"
}
check() {
  local name=$1 answer=$2 count
  count=$(post "$work/$name" /v1/chat/completions/count_tokens | jq -er .prompt_tokens)
  post "$work/$name" /apply-template | jq -e '
    (.prompt | [scan("<[|]vision_start[|]>")] | length) == 3' >/dev/null
  post "$work/$name" /v1/chat/completions >"$work/$name.reply"
  jq -ce --arg answer "$answer" --argjson count "$count" '
    select(.usage.prompt_tokens == $count and
      (.choices[0].message.content | ascii_downcase | [scan("[a-z]+")] | join(" ")) == $answer) |
    {answer:.choices[0].message.content,tokens:.usage.prompt_tokens,cached:.timings.cache_n}
    ' "$work/$name.reply" || { cat "$work/$name.reply" >&2; return 1; }
}
request aba red blue
request bab blue red
check aba 'red blue red' &
first=$!
check bab 'blue red blue' &
second=$!
wait "$first"
wait "$second"
check aba 'red blue red'
jq --slurpfile reply "$work/aba.reply" '
  .messages += [$reply[0].choices[0].message,{role:"user",content:"What color was the middle picture? One word."}]
  ' "$work/aba" >"$work/continue"
post "$work/continue" /v1/chat/completions >"$work/continue.reply"
jq -ce 'select(.timings.cache_n > 0 and (.choices[0].message.content|ascii_downcase|contains("blue"))) |
  {answer:.choices[0].message.content,cached:.timings.cache_n}' "$work/continue.reply" ||
  { cat "$work/continue.reply" >&2; exit 1; }
printf '%s' '{"temperature":0,"max_tokens":3,"messages":[{"role":"user","content":"Say hello."}]}' >"$work/text"
post "$work/text" /v1/chat/completions | jq -e '.usage.completion_tokens > 0' >/dev/null
