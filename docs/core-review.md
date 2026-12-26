# Review of `src/core`

Date: 2026-12-26, against `405bc548`. Covers all 25 `.cpp` files and 24 headers, with their callers. No source
file was changed.

"Reproduced" means a program built from the current sources showed the behaviour.

## Status

Fixed on 2026-12-26, after this review. The text below describes the code as it was, and its line numbers are those
of `405bc548`.

| Finding | Now |
|---------|-----|
| B1 | rapidyaml is built with `RYML_USE_ASSERT=1`, and a failed assertion during a parse returns an error. That covers the bare carriage return, so nothing is filtered out of the input. |
| B2 | The destructor restores the terminal only from the foreground. |
| B3 | `inactive_file` (v1: `total_inactive_file`) is subtracted from each group's usage. |
| B4 | The legend states the rule the tags follow. Both use the constants in `dispatch_label.hpp`. |
| Grammar tests | `grammar_test.cpp` (`ctest` name `byte_grammar`) breaks each rule of both validators alone. Removing any one of 20 checks now fails it. |
| `KeyInput`, `terminal_size` | `terminal_test.cpp` runs them on a pseudo-terminal. |
| YAML and memory tests | Cover anchors, tags, carriage returns, the crash inputs and file cache. |
| Lost line and column | A parse error gives both. |
| Wrong access to a tree | Still ends the process; `yaml.hpp` says so. |
| `nan`, `inf`, `1e-39` | `parse_number` refuses floats that are not finite, and a repeat penalty must be at least the smallest normal FP32. |
| Unreadable cgroup files | An error. A missing file still means no limit. |
| Thread creation | `parallel_ranges` uses `pthread_create` and carries on with the threads it got. |
| Ctrl+\, hangup, Ctrl+Z | The terminal modes are restored, and raw mode is set again after `fg`. |
| `stage`, `occupancy_percent`, sampler order, Windows branches | Removed, moved, written once, removed. |
| Server and runner types in `core` | The seven headers are in `src/runner`. |
| `ple_accept/bench/1g.yaml` | Has its `variants` key and parses. |
| `enable_shared_from_this` | **The finding was wrong.** `runner/grammar.cpp` uses it through `weak_from_this`; the base stays. |

On Ctrl+\ or a hangup only the terminal modes are restored. A screen that a view had switched (alternate screen,
hidden cursor, mouse reporting) stays switched, as before.

After the changes: the full build and all 540 `ctest` tests pass; 1.2 million generated YAML inputs, all of which
reached the parser, gave no sanitizer report, abort or leak; all 569 YAML files under `studio/` and all 255 kernel
binaries read the same with assertions on as with them off.

## Summary

| # | Severity | Where | Issue |
|---|----------|-------|-------|
| B1 | Medium | `yaml.cpp:41` | Malformed YAML overflows the stack in the parser and crashes instead of returning an error |
| B2 | Low | `terminal.cpp:81` | `~KeyInput` in a background job stops the process |
| B3 | Low | `memory.cpp:108` | Under a cgroup limit, reclaimable file cache counts as used memory |
| B4 | Low | `dispatch_trace.cpp:110` | The graph's legend misstates the `[MEM-BOUND]` tags when counters are on |

B1 to B3 are reproduced. B4 comes from reading the code.

## Bugs

### B1. `parse_yaml` can crash on malformed input

`yaml.hpp` says parse errors are returned as a `Result`. The fault is in the pinned rapidyaml 0.16.0: a Release
build defines `NDEBUG`, which turns off the library's own bounds assertions.

| Input | With the shipped library |
|-------|--------------------------|
| The eight lines `&a1` to `&a8` | segmentation fault; AddressSanitizer reports a stack buffer overflow write |
| `&\n&\n&` | writes past a two-entry array, then returns `too many anchors` |
| `!\n\t:` or `&\n\t:` | runs into `C4_UNREACHABLE()`, which is undefined; an error happens to come back |

Only local files reach this today: the `.ze_info` of kernel binaries (`ze/zebin_info.cpp:16`, written by `ocloc`)
and kernel studio cases (`studio/spec.cpp:39`). No request or model file does. It becomes serious if `parse_yaml`
is ever given such input.

A fix that held up needs both of these:

1. Build rapidyaml with `RYML_USE_ASSERT=1` (`cmake/RapidYaml.cmake`). The assertions then reach the error
   callback.
2. In `parse_yaml`, refuse a carriage return that is not followed by `\n` or `\r`. With assertions on, one in the
   middle of a line **aborts** the process, so step 1 alone is not enough.

With both, 1.2 million generated inputs, of which step 2 let about 710,000 reach the parser, gave no sanitizer
report, abort or leak. All 569 YAML files under `studio/` parsed or failed as they do now. I tried this on `yaml.cpp` and the library, not on a whole-project
build, and did not check whether a newer rapidyaml fixes it.

### B2. A background job stops when `KeyInput` is destroyed

`read` checks `in_foreground` before touching the terminal; the destructor calls `tcsetattr` without checking.
From a background process group that raises `SIGTTOU`, which stops the process.

`zero serve` holds a `KeyInput` while its statistics view is up, which is the default. After Ctrl+Z, `bg` and then
`kill %1`, the server leaves its loop and stops in this destructor, before it saves the prompt cache. It stays
stopped until `fg`. A test program with a real terminal reproduced the stop; I did not run it on `zero serve`.

Restore the settings only when `in_foreground(stdin)` is true. In the background the shell has the terminal and
its own settings.

### B3. The cgroup budget counts file cache as used

The remaining budget is `memory.max - memory.current`, and `memory.current` includes file cache that the kernel
would reclaim. The host figure, `MemAvailable`, already leaves that out, and `memory.hpp` promises the bytes
"that can still be taken".

In a scope limited to 2 GiB, writing a 1 GiB file took the reported remainder from 2,141 MB to 1,038 MB, with
`inactive_file` at 1,074 MB. Model weights are read with `O_DIRECT`, so they do not cause this, but other file
traffic does, and growth checks can then refuse memory that is there. This needs a memory limit (a container or
`MemoryMax`). Subtract `inactive_file` from `memory.stat`.

### B4. The graph legend is wrong with counters on

The legend says `[MEM-BOUND]` means `weight_bw` of 70% or more, otherwise `[LATENCY/LAUNCH-BOUND]`. When counters
are present, `dispatch_label.cpp:57-61` decides from all measured traffic, and there is also a `[COMPUTE-BOUND]`
tag that the legend does not mention.

## Test gaps

- **The grammar validator is barely tested.** `ByteGrammar` guards what the GPU follows. I removed its checks one
  at a time, and `gbnf` and `cli_schema` still passed for 8 of 10: the exclusion ranges, the flags and count of a
  token instruction, its range count, an instruction running past the end, three kinds of branch target and the
  size limit. Only two programs are tested as invalid.
- **`KeyInput` and `terminal_size` have no test.**
- **`yaml_test.cpp`** has no input with anchors, tags or a bare carriage return.
- **`memory_test.cpp`** gives its cgroups no file cache.

## Code smells

| Where | Smell |
|-------|-------|
| `yaml.cpp:58` | The error drops the line and column: the message can be just `invalid YAML: parse error`. |
| `yaml.cpp:60` | The returned tree has the default callbacks, so a wrong access aborts. Both callers check types first. |
| `grammar.hpp:11` | `enable_shared_from_this` is never used. (Wrong, see Status.) |
| `loading_progress.cpp:23` | `stage` is called only by its test. |
| `dispatch_trace.hpp:37` | `occupancy_percent` is defined in `dispatch_label.cpp`. |
| `advanced.hpp:11,16-17`, `advanced.cpp:11` | The default sampler order is written three times. |
| `penalties.cpp:14` | A repeat penalty of `1e-39` is accepted; its reciprocal overflows FP32. |
| `status.hpp:27` | `parse_number` accepts `nan` and `inf` for floats, so each caller must check. The `zero` and server options do. |
| `memory.cpp:56-94` | If the cgroup files cannot be opened, the limit is silently ignored. |
| `parallel.cpp:29` | A thread that cannot be created ends the process. |
| `terminal.cpp` | Ctrl+\ or a hangup leaves the terminal raw, and raw mode is not set again after Ctrl+Z and `fg`. |
| `terminal.cpp` | Has Windows branches, while other files in `core` are Linux only. |
| `cache_trace.hpp`, `checkpoint_*.hpp`, `growth_*.hpp`, `decode_batch.hpp`, `restore_selector.hpp` | Server and runner types in `core`. |

No `throw`, `try`, `catch`, `<stdexcept>` or `std::sto*` was found. `yaml.cpp` uses `longjmp` to leave the parser
on an error; LeakSanitizer found no leak from it.

## What was checked

| Check | Result |
|-------|--------|
| 16 `ctest` tests for these units, plus `gbnf` and `cli_schema` | pass |
| YAML fuzz under ASan and UBSan, as shipped | the failures in B1 |
| Grammar stack programs: 400,000 generated and mutated, 110,556 accepted | a C++ copy of the kernel's walk stayed in range |
| Grammar tables: 200,000 generated and mutated, 61,838 accepted | every edge in range |
| `KeyInput` destroyed in a background job | stops with `SIGTTOU` |
| Memory budget inside a limited systemd scope | B3 |
| Sampler flags against llama.cpp (`18e1bd7e5`) | `--samplers` also runs unlisted filters, as `docs/advanced-sampling.md` says |

The grammar walk was a copy written for the test, not the kernel on the GPU. A review cannot show that no bug is
left.

## Found on the way

`studio/ple_accept/bench/1g.yaml`, outside `src/core`, does not parse: its variants sit under `args` with no
`variants` key.
