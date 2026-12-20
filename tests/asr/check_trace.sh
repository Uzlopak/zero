#!/usr/bin/env bash
# A short stereo PCM16 fixture with a partial STFT hop.
set -euo pipefail
binary=$1
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
# 521 frames of stereo (2084 bytes), 16 kHz, RIFF size 2120.
printf 'RIFF\x48\x08\0\0WAVEfmt \x10\0\0\0\1\0\2\0\x80\x3e\0\0\0\xfa\0\0\4\0\x10\0data\x24\x08\0\0' >"$tmp/audio.wav"
dd if=/dev/zero bs=2084 count=1 status=none >>"$tmp/audio.wav"
"$binary" --audio "$tmp/audio.wav" --trace asr --trace-graph "$tmp/graphs" 2>"$tmp/log" || { cat "$tmp/log" >&2; exit 1; }
file=$tmp/graphs/asr.mmd
grep -q '^flowchart TD$' "$file"
grep -q 'asr: 3 frames,' "$file"
grep -q 'trace asr: 3 frames,' "$tmp/log"
grep -qF '["asr.pcm"]' "$file"
grep -qF '["asr.stft"]' "$file"
grep -qF '["asr.mel"]' "$file"
expected='asr_pcm16_to_f32 asr_stft_power asr_mel_validate asr_mel_log_sparse asr_mel_max_vec4 asr_mel_scale'
actual=$(sed -nE 's/^    b[0-9]+d[0-9]+\["([^<]+)<br.*/\1/p' "$file" | paste -sd ' ')
[[ $actual == "$expected" ]]
if "$binary" --audio "$tmp/audio.wav" --trace asr --trace-graph "$tmp/audio.wav"; then exit 1; fi
if "$binary" --audio "$tmp/log" --trace asr --trace-graph "$tmp/bad"; then exit 1; fi
[[ ! -e "$tmp/bad/asr.mmd" ]]
if [[ -n ${ZERO_ASR_TEST_MODEL:-} ]]; then
  "$binary" --audio "$tmp/audio.wav" --model "$ZERO_ASR_TEST_MODEL/model.safetensors" --trace-graph "$tmp/encoder"
  grep -qF '["asr.stem.0"]' "$tmp/encoder/asr.mmd"
  grep -qF 'encoder rows=1' "$tmp/encoder/asr.mmd"
  actual=$(sed -nE 's/^    b[0-9]+d[0-9]+\["([^<]+)<br.*/\1/p' "$tmp/encoder/asr.mmd" | paste -sd ' ')
  [[ $actual == "$expected asr_stem_input asr_stem_conv2 asr_stem_conv3 asr_stem_project1" ]]
fi
if "$binary" --audio "$tmp/audio.wav" --encoder; then exit 1; fi
if [[ -n ${ZERO_ASR_TEST_MODEL:-} ]]; then
  "$binary" --audio "$tmp/audio.wav" --encoder --model "$ZERO_ASR_TEST_MODEL/model.safetensors" --trace-graph "$tmp/block"
  grep -qF '["asr.encoder.0.window.0"]' "$tmp/block/asr.mmd"
  actual=$(sed -nE 's/^    b[0-9]+d[0-9]+\["([^<]+)<br.*/\1/p' "$tmp/block/asr.mmd" | paste -sd ' ')
  [[ $actual == "$expected asr_stem_input asr_stem_conv2 asr_stem_conv3 asr_stem_project1 asr_encoder_norm asr_encoder_linear asr_encoder_attention asr_encoder_linear" ]]
fi
if "$binary" --audio "$tmp/audio.wav" --block; then exit 1; fi
if "$binary" --audio "$tmp/audio.wav" --model missing --block --encoder; then exit 1; fi
if "$binary" --audio "$tmp/audio.wav" --model missing --block-only; then exit 1; fi
if [[ -n ${ZERO_ASR_TEST_MODEL:-} ]]; then
  "$binary" --audio "$tmp/audio.wav" --block --model "$ZERO_ASR_TEST_MODEL/model.safetensors" --trace-graph "$tmp/ffn"
  grep -qF '["asr.encoder.0.mlp.0"]' "$tmp/ffn/asr.mmd"
  block=$(sed -nE 's/^    b[0-9]+d[0-9]+\["([^<]+)<br.*/\1/p' "$tmp/ffn/asr.mmd" | paste -sd ' ')
  [[ $block == "$actual asr_encoder_norm asr_encoder_up asr_encoder_down" ]]
fi
if "$binary" --audio "$tmp/audio.wav" --tower; then exit 1; fi
if "$binary" --audio "$tmp/audio.wav" --record-each; then exit 1; fi
if [[ -n ${ZERO_ASR_TEST_MODEL:-} ]]; then
  "$binary" --audio "$tmp/audio.wav" --tower --model "$ZERO_ASR_TEST_MODEL/model.safetensors" --trace-graph "$tmp/tower"
  graph="$tmp/tower/asr.mmd"
  grep -qF '["asr.encoder.17.mlp.0"]' "$graph"
  grep -qF '["asr.encoder.output.0"]' "$graph"
  [[ $(grep -c '\["asr_encoder_down<br' "$graph") == 18 ]]
  [[ $(grep -c '\["asr_encoder_proj[12]<br' "$graph") == 2 ]]

  # 809 mel frames yield 106 rows: two attention windows in one tower group.
  le32() {
    local value=$1 byte shift
    for ((shift=0; shift<32; shift+=8)); do
      printf -v byte '%03o' "$(( (value >> shift) & 255 ))"
      printf '%b' "\\$byte"
    done
  }
  samples=$((809 * 160))
  bytes=$((samples * 2))
  {
    printf 'RIFF'; le32 "$((bytes + 36))"
    printf 'WAVEfmt \x10\0\0\0\1\0\1\0\x80\x3e\0\0\0\x7d\0\0\2\0\x10\0data'
    le32 "$bytes"
    dd if=/dev/zero bs="$bytes" count=1 status=none
  } >"$tmp/grouped.wav"
  "$binary" --audio "$tmp/grouped.wav" --tower --model "$ZERO_ASR_TEST_MODEL/model.safetensors" --trace-graph "$tmp/grouped"
  graph="$tmp/grouped/asr.mmd"
  grep -qF 'encoder rows=106' "$graph"
  [[ $(grep -c '\["asr_encoder_attention<br' "$graph") == 36 ]]
  [[ $(grep -c '\["asr_encoder_down<br' "$graph") == 18 ]]
  [[ $(grep -c '\["asr_encoder_proj[12]<br' "$graph") == 2 ]]
fi
if "$binary" --audio "$tmp/audio.wav" --decoder; then exit 1; fi
if "$binary" --audio "$tmp/audio.wav" --copy-audio; then exit 1; fi
if "$binary" --audio "$tmp/audio.wav" --cached-step --model missing; then exit 1; fi
if [[ -n ${ZERO_ASR_TEST_MODEL:-} ]]; then
  "$binary" --audio "$tmp/audio.wav" --decoder --model "$ZERO_ASR_TEST_MODEL/model.safetensors" --trace-graph "$tmp/decoder"
  graph="$tmp/decoder/asr.mmd"
  grep -qF '["asr.decoder.0.prefill.0"]' "$graph"
  grep -qF '["asr_decoder_embed<br' "$graph"
  grep -qF '["asr_decoder_down<br' "$graph"
fi
if "$binary" --audio "$tmp/audio.wav" --first-token; then exit 1; fi
if [[ -n ${ZERO_ASR_TEST_MODEL:-} ]]; then
  "$binary" --audio "$tmp/audio.wav" --first-token --model "$ZERO_ASR_TEST_MODEL/model.safetensors" --trace-graph "$tmp/greedy"
  graph="$tmp/greedy/asr.mmd"
  grep -qF '["asr.decoder.27.prefill.0"]' "$graph"
  grep -qF '["asr_decoder_argmax<br' "$graph"
fi
