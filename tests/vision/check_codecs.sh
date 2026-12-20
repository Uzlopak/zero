#!/usr/bin/env bash
# Run against a local Zero server started with --mmproj and all experts resident.
set -euo pipefail
url=${ZERO_URL:-http://127.0.0.1:19283}/v1/chat/completions
fixtures=$(cd -- "$(dirname -- "$0")" && pwd)
work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
request() {
  jq -nc --rawfile data "$work/data" --arg mime "image/$1" \
    '{temperature:0,seed:42,max_tokens:2,messages:[{role:"user",content:[
      {type:"image_url",image_url:{url:("data:"+$mime+";base64,"+$data)}},
      {type:"text",text:"Describe the image."}]}]}' >"$work/request"
}
post() {
  local status
  status=$(curl -sS --max-time 120 -o "$work/reply" -w '%{http_code}' \
    -H 'Content-Type: application/json' --data-binary @"$work/request" "$url$1")
  if [[ $status != "$2" ]]; then
    echo "$file $1 expected $2, got $status" >&2
    cat "$work/reply" >&2
    exit 1
  fi
}
reject() {
  post /count_tokens 400
  post '' 400
}
check() {
  local file=$1 mime=$2 wrong=png
  if [[ $mime == png ]]; then wrong=jpeg; fi
  base64 -w0 "$file" >"$work/data"
  request "$wrong"
  reject
  request "$mime"
  post /count_tokens 200
  local tokens
  tokens=$(jq -er .prompt_tokens "$work/reply")
  for state in cold warm; do
    post '' 200
    jq -ce --arg file "${file##*/}" --arg state "$state" --argjson count "$tokens" \
      'select(.usage.prompt_tokens == $count and .usage.completion_tokens > 0) |
       {file:$file,state:$state,tokens:$count,content:.choices[0].message.content}' "$work/reply"
    jq -c '.choices[0].message' "$work/reply" >"$work/$state"
    post /count_tokens 200
    jq -e --argjson count "$tokens" '.prompt_tokens == $count' "$work/reply" >/dev/null
  done
  cmp "$work/cold" "$work/warm"
  request "$wrong"
  reject
  head -c 6 "$file" | base64 -w0 >"$work/data"
  request "$mime"
  reject
}
cd "$fixtures"
check red.png png
if [[ -n ${JPEG:-} ]]; then check "$JPEG" jpeg; fi
check single-frame.gif gif
for file in still-*.webp; do check "$file" webp; done
for file in animated.webp two-frame.gif; do
  base64 -w0 "$file" >"$work/data"
  request "${file##*.}"
  reject
done
cd extra-formats
check alpha-v4.bmp bmp
check rgb-rle.tga x-tga
check endpoints-16.pgm x-portable-graymap
check pattern-640x480.ppm x-portable-pixmap
check unhinted-alpha.qoi qoi
check pattern-640x480.wbmp vnd.wap.wbmp
check alpha-cropped.pkm x-pkm
check bricks-color.c3q2.handsum x-handsum
check pattern-640x480-p4.nie x-nie
check upstream.thumbhash x-thumbhash
