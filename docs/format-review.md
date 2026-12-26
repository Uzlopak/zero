# Review of `src/format`

Date: 2026-12-26, against `405bc548`. Covers all 15 `.cpp` files (8 sources, 7 tests) and their headers.
No source file was changed.

"Reproduced" means a small program built from the current sources with ASan and UBSan showed the behaviour.
Everything else comes from reading the code.

## Status

Fixed on 2026-12-26, after this review. The text below describes the code as it was, and its line numbers are those
of `405bc548`.

| Finding | Now |
|---------|-----|
| B1 | `read_npy` opens with `open_regular_file` and reads with `pread_exact`, so a directory, a pipe or a read error is returned. |
| B2 | `screen_scores` clamps with `fmin(fmax())`, as the screen_pack kernel does: a NaN becomes -127 on both. A failed call leaves the output unchanged. |
| B3 | Kept: a file with an unknown type still opens. `GgufTensor` says so, and the projector size estimate in `cli/launch.cpp` now fails instead of counting it as nothing. |
| B4 | An offset that is not a multiple of the alignment is refused, and so are overlapping tensors. Gaps and any directory order stay allowed. The 20 local GGUF files open. |
| B5 | All three readers look for a zero dimension before multiplying. |
| B6 | The first candidate step is taken even when its error is infinite. No other result changes. |
| B7 | The test makes a directory of its own with `mkdtemp`. |
| B8 | Each rejection is checked by its message and error code. |
| `gguf.cpp` | Split into `gguf.cpp`, `gguf_parse.cpp` and `gguf_inspect.cpp`. The metadata types are `GgufMetadata::Type`; the callers use the names. |
| `qwen4_decode` | Now `gguf_decode`, with the block sizes of `gguf_block`. |
| `screen_scores` | Moved to `reference/base/screen.cpp`, out of `zero_core`. |
| Shared code | `core/unique_fd.hpp`, `open_regular_file` in `core/file_read.hpp` (used by all three readers and `ReadAhead`), `format/fp16.hpp`. |
| Found while fixing | If the buffer for `ReadAhead::ahead` could not be allocated, a later `get` of one of its ranges waited forever. Fixed, with a test. |
| Not covered | The buffered fallback of `ReadAhead` has no test: every local file system, tmpfs included, accepts `O_DIRECT`. |

## Summary

No defect found that affects a normal model load. The Q8_0 packers and the Q4_K, Q5_K, Q6_K and IQ4_XS
decoders showed no layout or indexing error on reading (K-quant and IQ4_XS layouts compared with ggml's from
memory, not against its source).

| # | Severity | Where | Issue |
|---|----------|-------|-------|
| B1 | Medium | `npy.cpp:71` | `read_npy` of a directory aborts the process |
| B2 | Low | `screen_codec.cpp:60` | Tiny activations cause undefined behaviour and a garbage score |
| B3 | Low | `gguf.cpp:176` | A tensor of unknown type is accepted with `byte_size` 0 |
| B4 | Low | `gguf.cpp:370` | Tensor offsets are not checked for alignment or overlap |
| B5 | Low | `npy.cpp:48`, `gguf.cpp:166`, `safetensors.cpp:44` | A shape with a zero dimension is accepted or rejected by dimension order |
| B6 | Low | `screen_codec.cpp:31` | Very large finite weights give a silent all-zero block |
| B7 | Low | `read_ahead_test.cpp:16` | Fixed temporary file name; concurrent runs collide |
| B8 | Low | `gguf_test.cpp` | Several rejection tests pass even with their check removed |

## Bugs

### B1. `read_npy` aborts on a read error (reproduced)

`npy.cpp:71-74`. `std::istreambuf_iterator` reads the `filebuf` directly. On a read error libstdc++ throws
`std::ios_base::failure`, which in a `-fno-exceptions` build terminates the process. Opening a directory
succeeds, so `read_npy(".")` does this:

```
terminate called after throwing an instance of 'std::__ios_failure'
```

The `file.bad()` check on line 74 cannot catch it, because the iterators never set stream state. This breaks
the AGENTS.md rule that file errors are returned. The callers are check tools.

Fix: read through `read_text` (`core/file_read.hpp`), which uses `istream::read` and reports `badbit`.

### B2. `screen_scores` converts NaN to `int` (reproduced)

`screen_codec.cpp:60-62`. For a block whose peak is below about `127 / FLT_MAX` (3.7e-37), `127.f/peak` is
infinite. Every zero element then becomes `0 * inf = NaN`, which `std::clamp` passes through:

```
screen_codec.cpp:62: -nan is outside the range of representable values of type 'int'
screen_codec.cpp:71: signed integer overflow: 3 * -2147483648
```

The call returns success with a wrong score. Only the screen tests call `screen_scores`, but it is the CPU
reference for the screen kernels. Fix: divide (`x/peak*127.f`), or treat a peak below a threshold as zero.
Check what the kernels do at that edge before changing the reference.

### B3. Unknown tensor types are accepted with size 0 (reproduced)

`gguf.cpp:176-183`. For a type missing from `kTensorFormats`, `open` leaves `type=Unknown` and `byte_size=0`,
so the range check at the end of `open` always passes. A raw type of 99 is accepted.

`ze/qwen4_fit.cpp`, `qwen-vl/weights.cpp` and `runner/weights.cpp` reject such a tensor. `cli/launch.cpp:89`
sums `byte_size` and so counts it as nothing. Every new consumer has to remember the check. Accepting unknown
types may be intended (to inspect files); if so, say it on `GgufTensor`.

### B4. Tensor offsets are not validated against each other

`gguf.cpp:370`. The GGUF specification requires each offset to be a multiple of `general.alignment`. A tensor
at offset 1 is accepted (reproduced). Overlapping tensors are accepted too, unlike in `safetensors.cpp`, which
rejects overlaps and gaps. `inspect_gguf` prints `aligned=` but nothing enforces it.

### B5. Zero dimensions depend on order

`npy.cpp:48` accepts shape `(0, 1000)` and rejects `(1000, 0)` as "shape exceeds the data" (reproduced).
`gguf.cpp:166-171` and `safetensors.cpp:41-46` similarly reject `[huge, huge, 0]` as overflow but accept
`[0, huge, huge]`. Fix: notice a zero dimension first, then run the size checks.

### B6. `screen_fit` can return a zero block for finite input (reproduced)

`screen_codec.cpp:31-34`. With weights of 1e20 the squared error is infinite for all six candidate steps, so
`error<least` is never true and the default block (step 0) is returned as success. Decoded model weights are
far below that, so this is a gap in the function's contract only. Fix: accumulate the error in `double`.

### B7. `read_ahead_test` uses a fixed path

`read_ahead_test.cpp:16` always writes `<tmp>/zero_read_ahead_test.bin`. Two test runs at once (two build
directories, two sessions) can overwrite or delete each other's file. Use `mkstemp`, as `gguf_test.cpp` does.

In the same test: the write is not checked, `fd` is never closed, and the throwing overloads of
`std::filesystem::temp_directory_path` and `remove` are used, which terminate under `-fno-exceptions`.

### B8. Rejection tests that do not test their check

`gguf_test.cpp:106-110` asserts only that `open` failed. These fixtures end right after the bad field, so
they would fail as truncated even without the check they name:

- line 136, excessive tensor rank: no dimensions follow the rank of 65;
- line 138, overflowing tensor size: no type or offset follows the dimensions;
- line 120, overflowing array length: no elements follow;
- line 114, overflowing string length: no string follows.

Fix: assert on the error message, or make each fixture valid apart from the one field.

## Code smells

### `gguf.cpp`, `gguf.hpp`, `gguf_read.cpp`

- `gguf.cpp` is 417 lines and holds parsing, typed accessors and inspection printing. AGENTS.md aims for
  60–180 lines and one responsibility; inspection is a natural split.
- `inspect_gguf` has one caller (`main.cpp`), which passes `full_model=true`. The `false` default and its
  branches in `inspected_tensor` and `write_value` are unused.
- In the unused branch, `name.find("layer.6")` also matches `layer.60` to `layer.69`.
- `inspect_gguf` escapes string values but prints metadata keys and tensor names raw, so a crafted file can
  send control sequences to the terminal.
- `MetadataType` is private to the `.cpp`, so callers compare `type` and `array_type` with bare numbers
  (`model/config.cpp`, `bench/tokens.cpp`, `serve/backend.cpp` and others). Publish the enum.
- `run_gguf_tests()` is declared in the production header (also `run_safetensors_tests()`).
- `gguf.hpp` packs several declarations per line, the private members on line 58 above all.
- A file shorter than 24 bytes reports `ErrorCode::io`; it is a validation failure.
- The result of `madvise(MADV_HUGEPAGE)` is ignored without the "only advice" note `read_ahead.cpp` has.
- `strings.reserve(count)` is bounded only by the file size, so a crafted multi-gigabyte file can request
  enough memory to abort the process.
- `open` on a FIFO blocks before the `S_ISREG` check can reject it (`O_NONBLOCK` avoids that). The same holds
  in `safetensors.cpp` and `open_read_only`.
- A mapped file that is truncated while in use raises `SIGBUS` (also `safetensors.cpp`). This is usual for
  `mmap` but not stated.
- `load_le` handles big-endian hosts, while the rest of the folder assumes little-endian (`safetensors.cpp`
  asserts it). Pick one.
- `gguf_read.cpp:16-17`: `uint64_t(page)` casts a value that already is `uint64_t`.

### `npy.cpp`

- The header is parsed by substring search (`entry`), so a key name inside another value would match. This is
  acceptable for NumPy's own output; the reader is not a general parser.
- The dtype is compared as a string twice (to get the width, then per element). Decide it once.
- The `<f4` path copies element by element where one `memcpy` would do.

### `safetensors.cpp`

- The descriptor is closed by hand on three paths. A small RAII owner would serve this file,
  `open_read_only` and `TensorReader::open`.
- A non-regular file reports "cannot stat"; `gguf.cpp` names it correctly.

### `read_ahead.cpp`, `read_ahead.hpp`

- `Block` owns memory and has a destructor but keeps the implicit copy operations. Nothing copies it today; a
  copy would free twice. Delete them.
- `open_read_only` returns a raw descriptor that the caller must close.
- `ahead` and `get` are not safe to call from several threads, and the header does not say so.
- `TensorReader::ahead` with only empty tensors still calls `ReadAhead::ahead`, which drops the older set.
- `get` finds a read-ahead range only on an exact offset and length match, by linear search. A sub-range is
  silently read again.
- The buffered fallback at line 102 applies to any `O_DIRECT` open error, and read errors drop `errno`, so
  failures are hard to diagnose.
- Thread creation failure in `std::jthread` terminates the process under `-fno-exceptions` (also
  `parallel_ranges`).
- "Two threads are enough" rests on a measurement in a comment, while `runner/weights.cpp` chooses its own
  limit; the two policies are in different places.

### `q8_codec.cpp`

- The `reinterpret_cast` to a byte span is repeated four times, and `pack_q8_rows` and `pack_q8_tiles`
  duplicate the allocation. One helper for each would remove both.
- The tile strides (`256`, `1024`, `128`, `16`, `8`) are bare numbers. The header comment explains them, but
  named constants would tie the code to it.

### `qwen4_decode.cpp`

- `qwen-image` uses it too, so the `qwen4_` prefix is misleading.
- Its format table repeats `kTensorFormats` in `gguf.cpp`; the two can drift. `layout` returns `{0,0}` as a
  sentinel, and its `default:` hides missing enumerators from `-Wswitch`.
- `qwen4_decode_row` picks the format with an `if` chain inside the per-block loop, so F32 and F16 rows go
  one value per iteration. The final `else` assumes IQ4_XS.
- `k45(block, bool five, y)` uses a boolean parameter to select the format.

### `screen_codec.cpp`

- The row size `34` and block size `32` are bare numbers that `q8_codec` also defines.
- Only tests call `screen_scores`, but it is compiled into `zero_core`; `reference_ops` may suit it better.
- A non-finite decoded weight fails part way, leaving `output` partly written.

### Across the folder

- FP16 is decoded three ways: by hand (`q8_codec.cpp`), with `_Float16` (`qwen4_decode.cpp`) and with
  `std::float16_t` (`screen_codec.cpp`).
- The Q8_0 block constants are defined or written out in four files.

## Tests

| File | Gaps and smells |
|------|-----------------|
| `gguf_test.cpp` | B8. Reads `/tmp` directly. |
| `npy_test.cpp` | No coverage of `read_npy`, format 2.0, `<i4`, `\|u1`, or an integer above 2^24. The helper silently truncates a header over 255 bytes. |
| `q8_codec_test.cpp` | `check` duplicates `test_require`; `<iostream>` is unused. |
| `qwen4_decode_test.cpp` | One block per row only, so the per-block stride is never checked. The second half of a Q6_K block is untested. |
| `read_ahead_test.cpp` | B7. No coverage of a read failure (file shortened after `create`) or the buffered fallback. |
| `safetensors_test.cpp` | `TempFile` is copyable and would close twice. Only this gate prints its own `PASS` line. |
| `screen_codec_test.cpp` | `test_value` on a `Status` where `test_ok` is meant. No test for B2 or B6. |

## Suggested order

1. B1: a small fix for a real rule violation.
2. B8 and B7: make the tests trustworthy.
3. B2, B5 and B6, each with a test first.
4. Decide whether B3 and B4 should reject or only be documented.
5. Split `gguf.cpp` and publish its metadata type enum.
