#!/usr/bin/env bash
# Run against an otherwise idle single-slot server. Each output row is one raw timing.
set -euo pipefail
if ! [[ ( $# == 3 && $1 != --* ) || ( $# == 2 && ( $1 == --replay || $1 == --tails ) ) ]]; then
  echo "usage: $0 RED.png BLUE.png NEWSPAPER.jpeg | --replay RED.png | --tails RED.png" >&2
  exit 2
fi
url=${ZERO_URL:-http://127.0.0.1:19283}
repeats=${REPEATS:-3}
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
request() {
  local name=$1 file=$2 question=$3 type=png
  if [[ $file == paper ]]; then type=jpeg; fi
  jq -nc --rawfile data "$work/$file" --arg mime "$type" --arg text "$question" \
    '{temperature:0,seed:42,max_tokens:3,messages:[{role:"user",content:[
      {type:"image_url",image_url:{url:("data:image/"+$mime+";base64,"+$data)}},
      {type:"text",text:$text}]}]}' >"$work/$name.json"
}
ask() {
  local name=$1 input=$2
  curl -fsS --max-time 120 "$url/v1/chat/completions" -H 'Content-Type: application/json' \
    --data-binary @"$work/$input.json" >"$work/reply"
  curl -fsS "$url/requests" | jq -ce --arg name "$name" --argjson round "$i" --slurpfile r "$work/reply" '
    .[0] | select(.request_id == $r[0].id and .queue_ms == 0) |
    {name:$name,round:$round,prompt_tokens,cached_tokens,wait_ms,ttft_ms,
     prompt_ms:$r[0].timings.prompt_ms,completion_tokens,decode_tps,content:$r[0].choices[0].message.content}'
}
if [[ $1 == --tails ]]; then
  base64 -w0 "$2" >"$work/red"
  question='Describe the image in one sentence.'
  for ((n=0;n<8;n++)); do
    request "tail$n" red "$question"
    question+=' A'
  done
  for ((i=0;i<=repeats;i++)); do
    for ((n=0;n<8;n++)); do
      ask "tail$n" "tail$n"
    done
  done
  exit
fi
if [[ $1 == --replay ]]; then
  base64 -w0 "$2" >"$work/red"
  request color red 'Which color is this? Reply with one English word.'
  jq '.max_tokens=16 | del(.seed)' "$work/color.json" >"$work/first.json"
  for ((i=0;i<=repeats;i++)); do
    ask first first
    jq -c --slurpfile r "$work/reply" '.messages += [$r[0].choices[0].message,
      {role:"user",content:"Repeat that color."}]' "$work/first.json" >"$work/replay.json"
    ask replay replay
  done
  exit
fi
base64 -w0 "$1" >"$work/red"
base64 -w0 "$2" >"$work/blue"
base64 -w0 "$3" >"$work/paper"
request aligned red 'Describe the image in one sentence.'
request adjacent red 'Describe the image in one sentence. A'
request medium paper 'Describe the image in one sentence.'
request changed blue 'Describe the image in one sentence.'
for ((i=0;i<=repeats;i++)); do
  ask aligned aligned
  ask adjacent adjacent
  ask medium medium
  jq -c --slurpfile r "$work/reply" '.messages += [$r[0].choices[0].message,
    {role:"user",content:"Read the headline."}]' "$work/medium.json" >"$work/follow.json"
  ask follow follow
  ask changed changed
done
