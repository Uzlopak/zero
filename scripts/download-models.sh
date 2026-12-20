#!/usr/bin/env bash
set -euo pipefail

root=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
repo=unsloth/Qwen4-35B-A3B-GGUF
revision=${1:-main}
model_dir="$root/models/Qwen4-35B-A3B-GGUF"
zero="$root/build/zero"

if [[ ! -x "$zero" ]]; then
  echo "Build zero first: $zero not found" >&2
  exit 1
fi

for file in \
  UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf \
  UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf \
  engram/Qwen4-35B-A3B-engram-BF16.gguf_file \
  mmproj-F16.gguf; do
  output="$model_dir/$file"
  mkdir -p "$(dirname "$output")"
  if [[ -e "$output" || -L "$output" ]]; then
    echo "Already exists: $output"
    continue
  fi
  "$zero" download --repo "$repo" --revision "$revision" --file "$file" --output "$output"
done

asr_dir="$root/models/Qwen3-ASR-0.6B"
mkdir -p "$asr_dir"
for file in model.safetensors config.json generation_config.json preprocessor_config.json \
  vocab.json merges.txt tokenizer_config.json; do
  output="$asr_dir/$file"
  if [[ -e "$output" || -L "$output" ]]; then
    echo "Already exists: $output"
    continue
  fi
  "$zero" download --repo Qwen/Qwen3-ASR-0.6B --file "$file" --output "$output"
done
