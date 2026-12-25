# NVFP4 prompts: check every attention path, leave f32's where they are

Plan, written 2026-12-25. Nothing here is built; build a stage only when asked.
It extends [decode-unification.md](decode-unification.md) to prompts: NVFP4
comes first, and f32 keeps working as it does today.

## Goal

With NVFP4, a token gets the same bits whichever attention kernels its prompt
piece runs, and the same as when it is generated. The decode plan's comparison of
generation with the CPU reference then covers prompts too.

## Today

Both formats record the same prompt graphs
(`src/runner/prefill_record.cpp`), with the same INT16 and FP16 activations and
the same kernels outside attention. `attn_merge_q16_compact` and `qsa_select`
are shared too. The differences:

| Part | f32 | NVFP4 |
|---|---|---|
| Write and read the cache | `attn_prep`, `attn_g8`, `attn_qsa` | the `_nvfp4` versions |
| Sparse indexer | `qsa_keys`, `qsa_score` | the `_e4m3` versions; `qsa_score_e4m3_pair` in graphs 128 tokens wide or wider |
| Fused attention and merge | none | `attn_full_prefill_nvfp4`, `attn_qsa_prefill_nvfp4` |
| Tokens left over from multiples of eight, and calls under eight | the older graph: 2 to 7 leftovers usually share one verifier pass, otherwise one at a time | one at a time on the width-1 prompt graph |
| 1,024-token pieces in paged slots | cannot yield halfway | yield between two halves |
| Shared prefixes, paired prompts | none | yes |

Image sessions run the vision prompt graphs in both formats, with their own
NVFP4 attention kernels and no fused ones.

So the graphs are already one. The code has drifted only around attention, and
f32 prompts still reach the older graph for their leftovers.

### What that does to f32

Which tokens are left over depends on how a prompt is cut into calls. 12 tokens
in one `prefill()` run the first four on the older graph; 8 and then 4 run the
last four there. The two arithmetics differ, so the same prompt can end in
different state. This is the flaw the decode plan accepts, showing up between
prompts. It follows from `src/runner/prompt.cpp`; no run has measured it.

NVFP4 prompts never use the older graph. Their risk is the number of attention
kernels that have to agree.

## NVFP4's attention paths

`forward()` runs `attn_g8` or `attn_qsa`, then the merge. Every other path has
to give its bits.

| Path | Runs for | Kernel test (ctest) | On the real model |
|---|---|---|---|
| `attn_full_prefill_nvfp4` | dense pieces in eights, up to 2,048 keys, unless the next row takes them | `qwen4_ze_attn_full_prefill` | decode stage 2 |
| `attn_qsa_prefill_nvfp4` | sparse pieces of eight or more; short dense pieces | `qwen4_ze_attn_qsa_prefill` | decode stage 2, see stage 1 below |
| `qsa_score_e4m3_pair` | sparse pieces in graphs 128 wide or wider | `qwen4_ze_qsa_pair` | `qwen4_ze_qsa_pair_check` |
| `attn_prep_split*`, `attn_g8_dual`, `attn_qsa_dual` | shared prefixes | `split_kv`, `qwen4_ze_kv` | agent diagnostics on the `fork` fixture, `--verify --force-shared-kv` |
| `attn_g8` or `attn_qsa` and the merge, over the rows of two prompts | paired prompts | none of its own | `paired_prefill_bench` |
| `vision_attn_*_rows8_nvfp4` | images | `qwen4_ze_kv_attn` | `vision_check --mtp-nvfp4` |

Image attention adds its values in another order, so image sessions are compared
with themselves, not with text.

The real-model tools exist and are opt-in. What is missing is the one-sequence
comparison (decode stage 2) and a few cases in it.

## Stages

Each adds checks or text and changes no kernel or runner code, so none needs a
benchmark. Build and merge uncommitted work on the prompt graphs and their
kernels first, so a failed check has one cause.

### 1. Both sides of the short-piece rule

Decode stage 2 compares `forward()` with `prefill()` at 40, 128 and 1,024
tokens, past 2,048, and across the switch to sparse attention. A 40-token piece
takes one of two kernels by its position (`qwen4_attn_qsa_early`):
`attn_full_prefill_nvfp4` if the sequence is then under 520 tokens,
`attn_qsa_prefill_nvfp4` over every position from 520 on.

- Add one 40-token case on each side of that bound.
- In each case, assert the predicate that picks its kernel. A retuned bound then
  fails the check instead of silently dropping a path from it.

If decode stage 2 is still being written, put these cases straight into it.

**Pass:** identical logits and saved state.

### 2. A baseline run of the other paths

Run the four real-model tools in the table once on the current build, NVFP4, and
record the result. A failure is reported before any fix that changes output
bits.

**Pass:** all four pass.

### 3. Rules, with the decode plan's stage 3

Needs agreement.

- A new or changed NVFP4 prompt attention kernel has a bit comparison with
  `attn_g8` or `attn_qsa` plus the merge, and its real-model check from the
  table. A kernel test is not enough: a dropped wait once corrupted 12 of 80
  prompts while the kernel alone was right in 13,600 rounds
  ([details](../studio/attn_full_prefill_nvfp4/README.md)).
- **The decode plan's copy rule names too few files.** The older graph also loads
  kernels through `src/speculation/verify.cpp`, which runs f32's leftover pass
  and f32 speculation. `ple_conv_batch` and `ple_accept` are loaded there and by
  the prompt graphs, but not by `src/layers/` or `src/runner/record.cpp`. The
  rule must name all three places.
- f32 image sessions run on the prompt graphs, so a change to a prompt graph or
  a vision kernel also runs `vision_check --mtp`.

The f32 cases of `qwen4_ze_prefill_exact_check`, which the decode plan already
requires, cover the leftover pass: their reference side feeds the leftovers one
at a time.

## Why f32 is not moved onto NVFP4's paths

- **Fused kernels for f32** would be two new hand-written kernels for the FP32
  cache, against the rule that f32 gets no new kernels. Their gain is not
  measured. (The dense one gave NVFP4 12 % on pp2048 and 4.4 % on pp1024.)
- **f32 leftovers on the width-1 prompt graph** would make f32 prompts
  independent of how they are cut. It would also change their bits, drop their
  FP32 activations (`AGENTS.md` allows that only on request), likely slow them,
  and stop leftovers from matching generation, which they do today.

## If f32 is reconsidered

See the decode plan. Deleting f32 also removes the leftover pass from prompts.
Unifying would take both changes above.
