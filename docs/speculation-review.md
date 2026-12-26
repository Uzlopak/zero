# Review of `src/speculation`

Date: 2026-12-26, against `405bc548`. Covers all 33 `.cpp` files and the 7 headers, with the callers in
`src/runner`. No source file was changed.

"Reproduced" means a program built from the current sources showed the behaviour.

## Summary

The central promise holds in every run tried: speculative output equalled one-token decoding's. The problems found
are on paths those runs do not reach. All are low severity, and none of the three bugs was reproduced: they come
from reading the code.

| # | Severity | Where | Issue |
|---|----------|-------|-------|
| B1 | Low | `dflash.cpp:55`, `propose.cpp:20-22` | A DFlash 2 drafter with a short block is read past its end |
| B2 | Low | `speculate.cpp:133` | A failed grammar count leaves unverified drafts in the sequence |
| B3 | Low | `dflash_accept.cpp:34` | `GENERATE` accepts trailing text such as `64x` |

## Bugs

### B1. A short drafter block is read past its end

The drafter returns `block_size - 1` ids and confidences. The loader accepts any block of 2 or more
(`dflash2/model.cpp:23`), and `Dflash2ZeDraft::check` does not limit it. The callers assume there are at least as
many as the drafts per step, which is 7 by default with a drafter:

| Where | Out of range when |
|-------|-------------------|
| `dflash.cpp:55`, `path.begin()+kept` | adaptive width is off |
| `propose.cpp:20`, `confidence.first(cap)` | a batched step, adaptive or not |
| `dflash_accept.cpp:67`, `path[prefix]` | always, as the tool fixes `drafts=7` |

With adaptive width on, the single-sequence path is safe: `dflash.cpp:48` bounds the slice. The drafters found
here use a block of 8, so this needs a different drafter. Refuse `block_size - 1 < drafts` in
`initialize_dflash2`, or clamp the drafts to it.

### B2. A failed grammar count leaves the sequence extended

`verify_drafts` appends the unverified drafts to `tokens_` at line 102. Later failures either set `failed_` or
shorten `tokens_` again. This one does neither:

```cpp
ZERO_ASSIGN(prefix,verify.constrained_acceptance()); accepted=prefix;
```

The sequence then holds tokens the model never produced. With DFlash 2 or `ngram` alone the next call carries on
from them with no error. With the MTP block it fails on the block's position check, with a message that the block
"fell behind". It needs the GPU to return a count of `width` or more, so it takes a kernel or device fault to
reach. Pass the error through `failed()`.

### B3. A tool accepts a malformed count

`from_chars` checks the error but not where parsing stopped, so `64x` is read as 64. `dflash_check.cpp` and
`taps_check.cpp` check both.

## Test gaps

- **No `ctest` test runs a speculative step.** `verify_drafts`, `follow_accepted`, `propose_joint` and the joint
  verifier are covered only by manual programs that need the model. `draft_test.cpp` tests `mtp_join_m`, not
  `draft.cpp`.
- **`packed_check.cpp` passes even if no draft is accepted.** It compares whatever was returned.
  `mtp_prefill_check.cpp` does require passes that accept 2 and 3.
- **`dflash_check.cpp` with `ROUNDS` 0 succeeds**, having compared nothing (`0 of 0`, line 79).
- **Two parts of the draft rule can be removed** without the test noticing (reproduced): the decay of old windows
  (`draft_rule.cpp:27`) and the index bound in `qwen4_draft_keep` (line 19).
- **Batched speculation was not run** by me: every run below is one sequence.

## Code smells

### Worth a decision

- **Draft acceptance runs on the CPU** for unconstrained steps (`speculate.cpp:145`, `runner/joint.cpp:150`).
  *Open: noted on 2026-12-26, not decided.*
  `AGENTS.md` puts per-token acceptance on the GPU and asks before adding a CPU path. No reason is recorded. It
  came in with the first Qwen4 speculative step (`ab1bf992`). The host needs the count at once, to shorten the
  sequence, commit and catch up the MTP block, and it already waits for the verify pass to read the picks, so
  moving at most seven comparisons would gain no speed. The constrained path counts on the GPU, in
  `grammar_commit`.
  Either let `AGENTS.md` allow the host to compare GPU-picked ids, or move the count into a kernel.
  `docs/server.md:676` also says that proposing, checking, accepting and committing run in one GPU submission,
  which this code does not do.
- **The acceptance rule is written twice**, in `verify_drafts` and in `speculate_batch`. The two already differ:
  with the MTP block and `ngram`, a batched step drafts at most 3 tokens and a single one up to 7. The batch's
  8-row limit may be the reason; nothing says so.
- **An early failure leaves the MTP block ahead.** If `vision_verifier` fails (line 88), the block has already
  taken the position, so the next `speculate` reports that it "fell behind". `forward` or a reset recovers, and
  the current callers do one of those.

### Per file

| Where | Smell |
|-------|-------|
| `verify.cpp`, `verify_record.cpp`, `draft.cpp` | 276, 270 and 256 lines, over the 60 to 180 guideline. `record_layer` is 203. |
| `verify.hpp` | Includes `cli/model_sampler.hpp`, so the engine depends on the CLI. |
| `ngram.cpp:31` | `ngram_draft` is public and does not clamp `limit` to the 8 ids its buffer holds. Callers pass 7 or less. |
| `propose.cpp`, `verify_joint*.cpp` | Several statements to a line, which hides early returns. |
| `taps_check.cpp:56` | `ZERO_TAPS_VERBOSE` assumes a hidden size of 2,048. |
| `verify.cpp:79` | `ZERO_ZE_ROUTES=0` also turns the route log on. |

No use of `throw`, `try`, `catch`, `<stdexcept>` or `std::sto*` was found. The `.at()` calls use fixed internal
names, which `AGENTS.md` allows.

## What was checked

| Check | Result |
|-------|--------|
| The 9 speculation tests in `ctest` | pass |
| Draft rule test under ASan and UBSan | pass |
| `packed_check`, MTP block and DFlash 2 | continuation logits identical |
| `qwen4_ze_check --speculate`, sampled: MTP with `ngram`, and DFlash 2 with `ngram` (NVFP4) | same tokens as one at a time |
| `qwen4_ze_check --speculate`, greedy, all drafts (FP32) | same tokens as one at a time |
| `mtp_prefill_check`, FP32 and NVFP4 | trunk and draft logits bit-identical |

The three `qwen4_ze_check` runs used `--qsa 64` and a short code prompt, so decoding crossed from dense to sparse
attention during speculation. These are correctness runs, not timing runs.

The other kernel tests, image input, constrained output, penalties and shared or paged KV were not run. A review
cannot show that no bug is left.

## Status

Fixed on 2026-12-26, on `f5907667`. Line numbers above are those of the reviewed commit.

| # | Fix |
|---|-----|
| B1 | A drafter whose block is shorter than the drafts per step is refused before anything is loaded. |
| B2 | A verify step that fails for any reason before its commit takes its drafts out of the sequence and ends it. |
| B3 | `GENERATE` must be a whole number. |

Test gaps:

- `qwen4_ze_speculation` is a new `ctest` test. It runs the whole engine on a synthetic Qwen4 (real geometry and
  formats, random weights, 16 experts, 2,048 tokens) and compares the MTP block, the block with `ngram`, and
  batched speculation with one-token decoding, greedy, sampled and penalized.
- `packed_check` fails when no draft is accepted, and `dflash_check` refuses `ROUNDS` 0.
- The draft rule test covers the decay and the index bound.
- DFlash 2 and constrained output are still not run by `ctest`: the synthetic model has no drafter and no
  vocabulary of text. B2 has no test, as the grammar count only fails on a device fault.

Code smells:

- `verify.cpp`, `verify_record.cpp` and `draft.cpp` are split; `record_layer` is one function per mixer.
- `model_sampler` moved from `src/cli` to `src/runner`.
- `ngram_draft` clamps its limit to the ids its buffer holds (the new test drafts from a 30-token repeat).
- The acceptance rule is one function, `qwen4_accepted`, and `joint.cpp` says why a batched step drafts fewer
  `ngram` tokens.
- A step refused before it runs gives the MTP block its position back.
- `propose.cpp` and the joint verifier have one statement a line, `ZERO_TAPS_VERBOSE` takes the hidden size from
  the taps, and only `ZERO_ZE_ROUTES=1` turns the route log on.
- `docs/server.md` no longer says that a step is one submission; its paragraph also named two flags that no longer
  exist.

Not changed: **draft acceptance stays on the CPU**, open as noted above.

Checked: the new test fails with each of B1, the `ngram` clamp, the penalty rewind, the returned draws or the
acceptance rule broken. On the real model, `packed_check` (MTP and DFlash 2) and `qwen4_joint_check` (NVFP4; MTP
with grammar and penalties, and DFlash 2) give identical tokens and logits.
