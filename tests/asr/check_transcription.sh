#!/usr/bin/env bash
# Real speech checks run only when both fixture paths are supplied.
set -euo pipefail
binary=${1:?usage: check_transcription.sh ZERO_BINARY}
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
"$binary" asr --help >"$tmp/help"
grep -q -- '--audio' "$tmp/help"
if "$binary" asr --audio "$tmp/missing.wav" >"$tmp/out" 2>"$tmp/err"; then
  echo 'ASR accepted missing model' >&2; exit 1
fi
if "$binary" asr --model "$tmp/missing-model" --audio "$tmp/missing.wav" >"$tmp/out" 2>"$tmp/err"; then
  echo 'ASR accepted missing audio' >&2; exit 1
fi
# PCM16 WAV with 44.1 kHz is valid WAV but unsupported by the current CLI.
printf 'RIFF\x26\0\0\0WAVEfmt \x10\0\0\0\1\0\1\0\x44\xac\0\0\x88\x58\1\0\2\0\x10\0data\2\0\0\0\0\0' >"$tmp/rate.wav"
if "$binary" asr --model "$tmp/missing-model" --audio "$tmp/rate.wav" >"$tmp/out" 2>"$tmp/err"; then
  echo 'ASR accepted unsupported sample rate' >&2; exit 1
fi
grep -q '16000' "$tmp/err"
if [[ -z ${ZERO_ASR_TEST_WAV:-} ]]; then
  echo 'ASR real-speech checks skipped (set ZERO_ASR_TEST_MODEL and ZERO_ASR_TEST_WAV)'
  exit 0
fi
if [[ -z ${ZERO_ASR_TEST_MODEL:-} || -z ${ZERO_ASR_TEST_WAV:-} ]]; then
  echo 'Set both ZERO_ASR_TEST_MODEL and ZERO_ASR_TEST_WAV' >&2; exit 1
fi
command -v jq >/dev/null || { echo 'jq is required for the ASR real-speech checks' >&2; exit 1; }
"$binary" asr --model "$ZERO_ASR_TEST_MODEL" --audio "$ZERO_ASR_TEST_WAV" --language English --output text >"$tmp/text"
"$binary" asr --model "$ZERO_ASR_TEST_MODEL" --audio "$ZERO_ASR_TEST_WAV" --language English --output json >"$tmp/result.json"
jq -e '.language == "English" and (.text | type == "string" and length > 0) and .exhausted == false' "$tmp/result.json" >/dev/null
jq -r '.text' "$tmp/result.json" >"$tmp/json-text"
cmp "$tmp/text" "$tmp/json-text"
"$binary" asr --model "$ZERO_ASR_TEST_MODEL" --audio "$ZERO_ASR_TEST_WAV" --language English --output json --max-tokens 1 >"$tmp/short.json"
jq -e '.exhausted == true' "$tmp/short.json" >/dev/null
"$binary" asr --model "$ZERO_ASR_TEST_MODEL" --audio "$ZERO_ASR_TEST_WAV" --language English --max-tokens 1 >"$tmp/short.txt" 2>"$tmp/short.err"
grep -q 'token limit' "$tmp/short.err"
