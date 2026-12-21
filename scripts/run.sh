#!/bin/sh
set -eu

model_dir="$HOME/models/Qwen4-35B-A3B-GGUF"
exec ./build/zero serve \
  -m "$model_dir/UD-IQ4_XS/Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf" \
  --ple "$model_dir/engram/Qwen4-35B-A3B-engram-BF16.gguf_file" \
  --mmproj "$model_dir/mmproj-F16.gguf" \
  -ctk nvfp4 -ctv nvfp4 \
  --draft \
  --expert-cache-max-slots 64 \
  -c "${ZERO_CONTEXT:-131072}" "$@"
