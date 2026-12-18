# Standalone Qwen-VL checks

These opt-in tests exercise the first validation pieces of the
[native projector plan](PLAN.md). Production image inference still uses
mtmd. The checks run on the CPU and allocate no GPU weights.

From the repository root, use the normal build environment and run

```bash
cmake -S . -B build -DZERO_BUILD_QWEN_VL_TESTS=ON
cmake --build build --parallel 4 --target qwen_vl_config_test qwen_vl_image_format_test \
  qwen_vl_decode_test qwen_vl_grid_test vision_decode_bench
ctest --test-dir build -R '^qwen_vl_' --output-on-failure
# Optional check against a real projector and its language model
build/qwen_vl_config_test "$MMPROJ" "$MODEL"
# Optional pinned 640×488 newspaper JPEG comparison
build/qwen_vl_decode_test tests/vision "$NEWSPAPER_JPEG"
```

[CMake](../../cmake/Wuffs.cmake) downloads the Wuffs v0.4.0-alpha.13
single-file C release into the build tree and verifies its SHA-256.
For an offline build, add `-DZERO_WUFFS_DIR=/path/to/directory` pointing
to the directory containing the same `wuffs-v0.4.c`. Both paths use
the same checksum. See the [Wuffs license](../../licenses/Wuffs-MIT.txt).

[Projector validation](config.cpp) checks the GGUF metadata, all 334
tensor names, shapes, types and spans, and compatibility with the decoder
and tokenizer. The returned configuration owns its values.

[Image inspection](image_format.cpp) reads the compressed bytes in place.
It checks the Wuffs header, supplied MIME type and recognized filename
extension. Inputs are limited to 16 MiB, 32 million pixels and a 200:1
aspect ratio. The tests cover BMP, ETC2, GIF, Handsum, JPEG, NIE, Netpbm,
PNG, QOI, TGA, ThumbHash, WBMP and WebP.

[Pixel decoding](decode.cpp) currently covers PNG, JPEG, GIF and WebP.
It writes packed RGB or straight RGBA to caller-owned RAM. A returned
view is valid until the workspace changes. A header alone cannot validate
the payload or frame count. Use the same full decode on count-only misses
and reject additional frames before using the [grid](grid.cpp). Each
merged grid cell consumes one image pad. The existing prompt builder
checks the total length including surrounding text and control tokens.

The [single-frame GIF](../../tests/vision/single-frame.gif) and
[two-frame GIF](../../tests/vision/two-frame.gif) are original GIF89a
fixtures. Both start with a 2×1 canvas containing red and blue pixels.
They are byte-identical up to the single-frame trailer. After 500 ms,
the second file updates just the right pixel to red. Neither has a loop
extension. Use this pair to check that both token counting and decoding
accept the still and reject the animation even when it plays only once.

## Decode and grid benchmark

```bash
build/vision_decode_bench --repetitions 30 --context 1024 \
  tests/vision/red.png "$NEWSPAPER_JPEG" tests/vision/single-frame.gif tests/vision/still-lossless.webp
```

The [benchmark](../bench/vision_decode.cpp) reads the compressed file
once and measures fresh and reused workspaces separately. It also times
grid calculation in batches of 256 calls. Buffer growth and retained
capacity cover caller-owned pixel and scratch vectors. They exclude
the compressed input, codec-internal storage and transient allocations.
These CPU timings do not measure end-to-end inference.

### First CPU results

On the Core Ultra 7 265H, a local comparison pinned both builds to CPU 3
with GCC 15.2, `-O3 -march=native -ffp-contract=off`. The reference was
the Wuffs alpha.12 RGB helper from llama.cpp revision
`191ce2bbe06fb680b0a962145f38b15ccb3e9212`. It allocates its result for
each call. The native alpha.13 path reused its workspace. Both started
from the same resident bytes and ended when RGB was readable. Check all
RGB bytes outside the timer, alternating order for 31 pairs per wave.
The table gives the median of five wave medians after discarding wave zero.

| Input | Reference µs | Native µs |
| --- | ---: | ---: |
| 128×128 red PNG | 17.78 | 13.79 |
| 128×128 blue PNG | 17.89 | 14.06 |
| 3×1 alpha PNG | 2.000 | 2.052 |
| 640×488 newspaper JPEG | 834.40 | 728.44 |
| 2×1 still GIF | 0.711 | 0.744 |

The color JPEG took 1,478.47 µs with direct RGB8. Four-byte output
enabled Wuffs' vectorized color conversion and kept the RGB bytes exact.
It cost 312,320 extra bytes for this image, with 1,725,440 bytes total
for pixels and scratch. Keep the four-byte stride through the next resize
comparison. Grayscale JPEGs still use RGB8. None of the seven tested
inputs grew either caller buffer over 101 repeated decodes after setup.

The tiny alpha PNG and GIF are still slightly slower. The two 2×1 WebP
fixtures took 38.14 µs lossless and 40.40 µs lossy in the native-only
benchmark. The reference Wuffs build excludes WebP. Larger inputs and
end-to-end measurements remain open before replacing the production path.
