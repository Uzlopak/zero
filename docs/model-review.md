# Review of `src/model`

Date: 2026-12-26, against `405bc548`. Covers all 17 `.cpp` files (8 sources, 9 tests) and the 13 headers.
No source file was changed.

"Reproduced" means a program built from the current sources with ASan and UBSan showed the behaviour.
Everything else comes from reading the code.

## Summary

The loader refuses two kinds of GGUF file that llama.cpp's converter writes and llama.cpp loads. Nothing found
gives wrong output or a crash with a file that does load.

| # | Severity | Where | Issue |
|---|----------|-------|-------|
| B1 | Medium | `config.cpp:124` | A file converted without the draft block does not load |
| B2 | Low | `config.cpp:62` | A file without `ple.image_token_id` does not load |
| B3 | Low | `state_file.cpp:78` | A state file that cannot be looked up is reported as missing |

## Bugs

The llama.cpp references are to the local checkout at `18e1bd7e5`.

### B1. `nextn_predict_layers` is required (reproduced)

`config.cpp:124` reads it with `integer(file,"nextn_predict_layers",0)`, which fails when the key is absent.

The converter writes the key only when it exports the draft (MTP) block: `_QwenMtpMixin.set_gguf_parameters`
in `conversion/qwen.py` returns early under `--no-mtp`, and `Qwen4ExpTextModel` inherits it. llama.cpp reads the
key as optional (`llama-model.cpp:1653`). zero answers:

```
Qwen4 GGUF: missing metadata qwen4exp.nextn_predict_layers
```

zero already supports a count of 0 (`config_test.cpp` checks it). Only the absent key fails. Treat it as 0.

### B2. `ple.image_token_id` is required (reproduced)

`config.cpp:62`. The converter writes the key only when the checkpoint's config has `image_token_id`
(`conversion/qwen4exp.py:152-154`). llama.cpp reads it as optional and hashes the EOS token in its place
(`src/models/qwen4exp.cpp:112-119`), for text-only checkpoints and files written before the key existed.

Default to `ple.eos_token_id`, as llama.cpp does. Image input must still be refused for such a file.

### B3. A state file that cannot be looked up looks missing (reproduced)

`state_file.hpp` says an error is returned "only for a file that cannot be read". `state_file.cpp:78` is:

```cpp
if (!std::filesystem::exists(path,error)) return std::optional<Qwen4StateReader>{};
```

`exists` also returns false without search permission on the directory, and `error` is never read. The effect is
small: a later save to the same directory fails and says so. With `--prompt-cache-ro` nothing is reported.
Check `error` first.

## Limitation

`tensors.cpp` requires `output.weight`. llama.cpp falls back to `token_embd.weight` for tied embeddings
(reproduced: zero refuses such a file). I know of no Qwen4 model with tied embeddings.

## Test gaps

- **Config checks.** With any one of these removed from `config.cpp:127-129`, `config_test` still passes
  (reproduced): `head_dim%32`, `heads%kv_heads`, `rope_dims%2`, `rope_dims>head_dim`, `conv_taps<2`,
  `state_size%32`, `hc_count<2`, `value_heads%key_heads`. `c.hidden%32` can also be removed, but it repeats the
  PLE rule (`hidden == width*heads` with `width%32`).
- **Temporary files.** With `remove(temporary_)` deleted from the writer's destructor, `state_file_test` still
  passes (reproduced). Those files hold private prompts.
- **Shared scratch directory.** `state_file_test` uses the fixed name `zero_state_file_test` and never removes
  it. Two runs at once, or two users, collide.
- B1 and B2 have no test with the key absent.

## Code smells

### Worth a decision

- **Engram rows go through the page cache.** `engram.cpp:35-38` uses `posix_fadvise` and buffered `pread`. The
  project rule is that model weights do not use Linux's page cache. A row is smaller than a page, so
  `read_into` never drops it. This may be a deliberate exception, but nothing says so.
- **Projection code used only by a benchmark.** `projection_batch.hpp` and `projection_cache.hpp` have one user
  outside tests, `bench/vision_mtmd_projector.cpp`. The server uses `qwen-vl/`, which has its own
  `ProjectionCache` class (`zero::vl`).
- **`VisionCacheEntry::acquire` is called only by tests.**

### Per file

| File | Smell |
|------|-------|
| `config.cpp` | GGUF value types are bare numbers (lines 16, 17, 29, 40), because the enum is private to `format/gguf.cpp`. |
| `engram_reader.hpp` | `create` takes `const Qwen4Engram&` and keeps a reference, so a temporary compiles and dangles. |
| `state_file.cpp` | The writer allows `UINT32_MAX` tokens, the reader 2^24. No current caller can exceed either: a file holds one sequence's tokens at most. |
| `state_file.cpp` | No `fsync` before the rename, so "a name only ever holds a complete one" does not cover a power cut. |
| `state_file.cpp` | A failed `append` is not latched. No caller retries. |
| `state_file.cpp` | A killed process leaves `.tmp.XXXXXX` files with prompts in them. The disk cache removes its own; I found no cleanup for other state files. |
| `vision.cpp` | Every image request builds a position for every slot of the context: 16 bytes per slot, 512 KB at 32,768. |
| `vision_cache_identity.hpp` | "Validates the complete prompt before moving its backing allocations" does not cover `images`: `create` takes them even when it refuses. |
| `vision_cache_identity.cpp` | 2048 is written out as the device hidden size (line 61). Device buffer sizes are not compared with their grids. |
| `vision_cache_identity.cpp` | Also defines `Projector::prepare_lease`. |
| `vision_fixtures.hpp` | A benchmark helper kept in the model module. |
| `projector.hpp`, `vision.hpp` | Rely on other headers for `std::string` and `uint32_t`. |

### Tests

| File | Smell |
|------|-------|
| `test_support.hpp` | `write` does not check that the fixture was written, so the negative `engram` cases would pass on a full disk. |
| `config_test.cpp` | Two assertion styles. `rejected` accepts any error. |
| `engram_test.cpp` | Has its own copy of the GGUF writer in `test_support.hpp`. |
| `tensors_test.cpp` | `parser_boundary` tests the GGUF parser, not the tensor check. |
| `vision_device_test.cpp` | Only refusals; no device prompt is accepted here. |

No use of `throw`, `try`, `catch`, `<stdexcept>`, `.at()` or `std::sto*` was found in `src/model`.

## What was checked

| Check | Result |
|-------|--------|
| All nine model tests under ASan and UBSan | pass |
| 60,000 random corruptions of a GGUF through config and tensor check | no crash or sanitizer report |
| 60,000 random corruptions of a state file, reading every accepted section | no crash or sanitizer report |
| 117,758 generated `vision_prompt` results given to `VisionCacheEntry::create` | all accepted |
| `engram_test` under ThreadSanitizer | no report |
| n-gram hash against llama.cpp `qwen4exp.cpp`, by reading | same window, EOS cut, mixing and row index |
| Metadata keys and tensor list against llama.cpp's loader, by reading | B1, B2, the limitation above |

Not checked: the hash and positions against the Transformers source, and tensor contents. The corruptions were
random, not coverage-guided. A review cannot show that no bug is left.

## Status

Fixed on 2026-12-26, on `d418ed3e`.

| # | Fix |
|---|-----|
| B1 | `nextn_predict_layers` is optional and read as 0. |
| B2 | `ple.image_token_id` is optional and read as the EOS token. Image input is still refused for such a file, as no projector's pad token matches. |
| B3 | A state file that cannot be looked up is an error. |

Test gaps: every dimension rule is broken alone, and every refusal in `config_test` is pinned to its diagnostic.
The temporary file is checked, each state file test run has its own directory, and both absent keys are tested.

Per-file smells:

- The writer takes no more tokens or sections than the reader, and a failed write cannot be retried or published.
- A killed process's temporary files are removed: those of a `--prompt-cache` file before the next save, and a
  server's slot staging files when the slot directory is opened.
- No `fsync` was added: the header now says what a power cut can leave, and that the size checks and checksum
  refuse it. A sync would make every save wait for the disk.
- `Qwen4EngramReader::create` refuses a temporary table.
- A refused visual prompt keeps its images; device buffers are checked against their grids; the device width is
  `vision_device_width`.
- `prepare_lease` moved to `model/projector.cpp`, `vision_fixtures.hpp` to `qwen-vl/`, and the headers include what
  they use.
- The GGUF type numbers in `config.cpp` had already been replaced by the format fixes.

Tests: the fixture writer checks its file, `config_test` uses one assertion style, `engram_test` shares `put` and
`text`, the parser checks moved to `format/gguf_test.cpp`, and `vision_device_test` accepts a device prompt.

Not changed:

- **Positions for every context slot.** The decoder needs one per slot, so a shorter vector would only move the
  fill to the upload, to save 512 KB per image request.
- **Tied embeddings** (the limitation): no Qwen4 model has them as far as known.
- **The three "worth a decision" items** (engram page cache, projection code used only by a benchmark,
  `VisionCacheEntry::acquire`): open.
