# Review of `src/audio`

Date: 2026-12-26, against `405bc548`. Covers all 4 `.cpp` files (`wav.cpp`, `wav_file.cpp` and their tests) and
both headers. No source file was changed.

"Reproduced" means a program built from the current sources with ASan and UBSan showed the behaviour.

## Status

Fixed on 2026-12-26, after this review. The text below describes the code as it was.

| Finding | Now |
|---------|-----|
| B1 | The 40-byte extensible PCM16 `fmt` chunk is read. miniaudio decodes it to the same samples. |
| T1 | `ctest` runs both audio tests in every build. |
| Checks no test would miss | `wav_test.cpp` and `wav_file_test.cpp` now fail when any of the four is removed. `discard` is run over a file of several pages. |
| `errno`, file names, directories | A failed system call says why, every refusal names the file, and a directory is reported as not a regular file. |
| Error code of the frame limit | `validation`. HTTP still answers 400. |
| Repeated format rule | `supported_pcm` in `wav.hpp`, also used by `resample.cpp`. That file is not in the build, so it was only syntax-checked against stub soxr declarations. |
| Includes in `wav.hpp` | `wav.hpp` includes `<cstdint>`, and `wav.cpp` `<string_view>`. |

The four files under "Stricter than miniaudio" are still refused: the review found that deliberate.

## Summary

The parser is sound. No input found makes it read out of bounds or return the wrong samples. There is one bug,
and the larger problem is that the standard test run does not include these tests.

| # | Severity | Where | Issue |
|---|----------|-------|-------|
| B1 | Low | `wav.cpp:25` | A valid PCM16 file in the `WAVE_FORMAT_EXTENSIBLE` layout is refused |
| T1 | Medium | `cmake/MediaValidation.cmake` | `ctest` runs neither audio test in a default build |

## Bug

### B1. Extensible PCM16 files are refused (reproduced)

`WAVE_FORMAT_EXTENSIBLE` (tag `0xFFFE`, 40-byte `fmt` chunk, PCM sub-format GUID) is a standard way to write
PCM. `check_format` accepts only 16 or 18 bytes, so a 16 kHz mono PCM16 file in this layout gets:

```
invalid WAV: invalid PCM format chunk size
```

The file is valid and holds exactly what the message elsewhere asks for. It affects `zero asr` and
`/v1/audio/transcriptions`. miniaudio, which llama.cpp uses to decode audio, reads it. Accept the 40-byte form
when the extension size is 22, the valid bits are 16 and the sub-format is PCM.

## Stricter than miniaudio

These are refused here and read by miniaudio (reproduced). All break the format or add bytes after it, and
`wav_test.cpp` requires the size checks, so this looks deliberate.

| File | Message |
|------|---------|
| Sizes left as `0xFFFFFFFF`, as written to a pipe | RIFF size disagrees with the file length |
| Bytes after the RIFF chunk, such as an appended tag | RIFF size disagrees with the file length |
| RIFF size set to the whole file length | RIFF size disagrees with the file length |
| No pad byte after an odd-sized last chunk | chunk or pad byte extends past RIFF |

The first two are the ones a user is most likely to meet.

## Tests

### T1. Not part of the standard run

Both tests are added inside `if(ZERO_BUILD_QWEN_ASR_TESTS)`, which is off by default and off in the current
`build/`. `ctest -N` there lists no `qwen_asr_` test, so the gates in `AGENTS.md` pass whatever happens to this
code. The WAV tests need no model or GPU. Register them unconditionally.

The same block holds the other `qwen-asr` and `cli/asr` tests, which I did not check.

### Checks no test would miss

With each of these removed, the tests still pass (reproduced):

| Removed | What it prevents | Why no test notices |
|---------|------------------|---------------------|
| `bytes.size() < 12` | a read past a 5 to 11 byte buffer | `wav_test.cpp:96` passes prefixes of a longer buffer, so the bytes past the end exist |
| channel count | 3 channels, or 0 channels and then a division by zero | no case has consistent byte rate and alignment for another count |
| `rate < 8000` | rates below the range | the only rate change tried also breaks the byte rate |
| `rate > 192000` | rates above the range, and `rate*stride` wrapping | same |

For the first, copy each prefix into its own vector. For the others, build headers whose other fields agree.

`S_ISREG` and `st_size<12` in `wav_file.cpp` can also be removed, but `mmap` and `parse_wav` catch those cases.

`wav_file_test.cpp` uses a one-frame file, so `discard` is never run across pages. I ran 1,504 ranges on a
5,000-frame file in mono and stereo: no error, and the samples were unchanged.

## Code smells

| Where | Smell |
|-------|-------|
| `wav_file.cpp:30` | The `errno` from `open` is dropped, so a missing file and a denied one give the same message. |
| `wav_file.cpp:41` | Parse errors do not name the file. |
| `wav_file.cpp:34` | A directory is reported as "invalid RIFF file or length". |
| `wav.cpp:72` | The frame limit fails with `invalid_argument`; the other refusals are `validation` or `unsupported`. |
| `wav.cpp:29-30` | The rate range and channel rule are written again in `qwen-asr/resample.cpp:31` and `:98`. |
| `wav.hpp` | Gets `uint32_t` and `std::string_view` through `core/status.hpp`. |

No use of `throw`, `try`, `catch`, `<stdexcept>`, `.at()` or `std::sto*` was found in `src/audio`.

## What was checked

| Check | Result |
|-------|--------|
| Both audio tests under ASan and UBSan | pass |
| 2,000,000 corrupted inputs: accepted views stay inside the buffer and hold whole frames | 416,094 accepted, no violation |
| The same accepted inputs decoded with miniaudio | same rate, channels and samples |
| Eight hand-made variants against miniaudio | B1 and the four above |
| Each check removed in a copy, tests rerun | the gaps above |

The corruptions were random, not coverage-guided. I had no ffmpeg here, so the files named as written by other
tools were built by hand. A review cannot show that no bug is left.
