# Where the kernels still have room (2026-12-27)

Eight read-only audits, one per area, went through the kernel folders under `shaders/`. Nothing was built, run or timed for
this document. It is a list of leads, not of results.

**What was read.** A first pass skimmed and was thrown away. In the second, each auditor read the assembly of every kernel of
its area that the engine runs; unrolled copies and sibling blocks were matched by comparison scripts instead. Share of the
instruction lines that appeared in an auditor's tool output, measured from the transcripts (an upper bound, as equal lines
count wherever they were seen):

| attn | dense | MoE | HC, PLE | DeltaNet, drafting | common | Qwen-VL | Qwen-Image, ASR |
|---:|---:|---:|---:|---:|---:|---:|---:|
| 97 % | 83 % | 93 % | 100 % | 91 % | 70 % | 57 % | 92 % |

The rest is repeated blocks and kernels the engine does not run. I did not re-run the comparison scripts for the repeats.

How to read it:

- **Measured** means a number that already exists (a studio README or result file). **Derived** means worked out from bytes,
  counts or a sister kernel. Everything else is unmeasured.
- **Checked** means I looked the claim up again in the sources. The other entries rest on the audit alone.
- Every idea keeps the bits unless it says otherwise. Anything that changes a kernel's loads or waits needs a soak in the
  model before it ships.
- Line numbers are from the files of 2026-12-27. `work/...` paths in the sections are the auditors' comparison scripts in a
  temporary folder; they are not kept.

## Start here

### Built and measured, not shipped

The cheapest gains. Each still needs the shapes the engine uses, a bit check and, where loads change, a soak.

| Kernel | Variant | Measured | Open | Checked |
|---|---|---|---|---|
| `vl_resize`, `vl_resize_patch`, `vl_patch_input` | `simd16`, `sg16`, `sg16` | **1.69x, 1.33x, 1.23x** on the 1 GB cases | engine shapes; images only | yes |
| `vl_mlp_down` | `rows-pass16-dpasw-ahead` | 1.23x at 1,024, 1.26x at 4,096 patches, **0.75x at 32** | the engine would have to pick by size | |
| `dflash2_conv_ze` | `simd16` | 1.28-1.33x | time it at 8 rows | |
| `vl_merger_bias_finite`, `vl_merger_bias`, `vl_merger_pack` | `vec4`, `block8`, `pair4` | 1.17x, 1.15x, 1.07x | engine shapes | yes |
| `hc_low`, `hc_combine`, `hc_up_q6k(_m8)` | studio variants | 1.11x, 1.055x, 1.02x on the 1 GB cases | engine shapes | |
| `q16_pack` | `rows1` when m <= 8 | 1.03-1.10x of those dispatches | host picks by row count | |
| `screen_pair` | `unroll2` | 1.057x | size check; joint drafting only | |
| `vision_embed`, `add`, `tap_copy` | `vec4`, `block8`/`load256`, `vec4` | 1.07x, 1.05x, 1.037x | small cases | |
| `dense_q6k_m8` | `rows2` | 1.023x, about 0.13 ms a head call (against the kernel before the atomic `best`) | **To be reviewed** (2026-12-27): `rows2` and `block4` do not write `best`, which `head_choice` reads, and the studio cases compare only the logits. Do not ship as they are. A port needs a rewrite: all 128 registers are named, and 8 tokens of 2 rows must stay live; expected gain in the model about 0.2 % with MTP at most | |
| `moe_q4k_f16` | `write-back-stores` | 1.7-2 % at 2,048 tokens, nothing below 1,024 | rebase | |
| `moe_iq4xs_joint` | `gather16` | 1.010x on an older kernel | port and time again | |

### Engine changes, little or no kernel work

| Change | Size | Where | Checked |
|---|---|---|---|
| At one token, dispatch `ple_gate` and `ple_conv_batch` for 1 row, not 8 | about 26 us a generated token (studio warm loop) | `src/runner/prefill_record.cpp:97`, `:124` | yes, the dispatch shape; that rows 1-7 are read nowhere is not checked |
| `dense_router_from` 16 to 9: send pieces of 9-15 tokens to `dense_bf16_prefill` | derived about 0.9 ms a piece; a layer takes 59.4 us against 36.1 at 16 tokens, 9-15 not timed | `src/runner/prefill_record.cpp:466` | yes, constant and table |
| f32 decode and MTP check: record `moe_route_decode` instead of `moe_router_decode` + `moe_top` | 0.12 ms a token, measured on the NVFP4 path | `src/layers/moe.cpp:84` | yes |
| Re-measure `long_from = 128`, likely 48-64; it was set before `hc_down_prefill` became the slower matrix-unit kernel | maybe 2.5-5 ms a short prompt piece; the two tables compared come from different sessions | `src/runner/hc_prefill.hpp:15` | yes, the constant |
| Use `sample_mass` / `sample_pick_pairs` in the MTP-check, penalty and grammar paths instead of `sample` modes 3 and 5 | derived 75 us a sampled row, up to 0.6 ms an 8-row round | `src/runner/verify_head.cpp` and callers | |
| Do not record sampler dispatches that return at once (bias without bias, disabled slots, DRY off) | about 4 us each | advanced sampling | |
| Start fewer `qsa_score` groups when few blocks are visible | unmeasured | the group count follows the context capacity | |

### Largest kernel leads

In the order I would try them. None is measured in this form.

| # | Kernel | Idea | Why it might be large | Effort |
|---|---|---|---|---|
| 1 | `attn_qsa_nvfp4` (NVFP4 decode, MTP check, short pieces) | ask for the next values before summing | the same change gave `attn_g8_nvfp4` 1.26-1.58x; checked: each load is waited at once | medium |
| 2 | `vae_attn_scores` | a third grid axis that blocks the query tiles | 2.06 GB read for 19 MB; guess about 10 ms from 31.5. Checked: two-axis grid. In `vae_attn_values` the same step shipped on 2026-12-27 (34.4 to 3.37 ms with `dpasw` and two tiles a thread) | small |
| 3 | `sample`, mode 1 (server default, every sampled token) | own kernel: smaller SLM, load-ahead, histogram in registers | 6 passes over 248,320 logits, derived about 0.75 ms a token | medium |
| 4 | `dense_q6k_screened` (MTP draft, on by default) | **done 2026-12-27** (`204ae55b`): 8 vocabulary rows a thread | 0.205 to 0.080 ms at 3 kept rows | done |
| 5 | `gdn_decode` | **done 2026-12-27**: the state is stored every 9th token a layer (4th at first), the logged updates are replayed in registers | measured at 4: tg +1.3 % with NVFP4 KV, level with FP32 KV; 9 against 4: no difference in `zero bench` | done |
| 6 | `qsa_score_e4m3_pair`, `qsa_score_e4m3` | send the 32 query loads of the setup together; shorter E4M3 decode; load ahead in the single kernel | checked: the setup loads share one token and so run one after another; about 20 % of the loop instructions removable (static count) | small to medium |
| 7 | `attn_g8`, `attn_qsa` (FP32 KV, the CLI default) | key and value rows asked ahead | eight round trips in series a key; matters less if NVFP4 is what you run | medium |
| 8 | `q8_xmx_verify`, `dense_q5k_verify` (MTP check) | load further ahead | one step ahead gave 1.11-1.51x before; 93 registers are free | medium |
| 9 | `asr_decoder_linear` (prompt) | row tiles as the fastest grid axis | all 30 MB of a layer's weights re-read every 16 rows; guess 4.9 to 2.5 ms a layer | small |
| 10 | `asr_decoder_attention` | 8 or 16 keys a time in the value loop, query loaded once in the key loop | one key and two waited loads an iteration; about 170 instead of 1,043 instructions per 8 keys (part needs a bit check) | medium |
| 11 | `dflash2_bf16`, `dflash2_attn_ze`, `dflash2_topk_ze` | swap the grid order; values ahead; a `sel` chain for the top-k insertion | 336 to 42 MB of weight reads an ingest call; up to 1 ms a draft step; 280-420 to about 80 instructions an insert | small, medium, medium |
| 12 | `vl_attention_packed_out`, `vl_qkv_packed64_slm`, `vl_attn_projection_packed` | scores in registers; qkv writes packed V itself; load ahead | the attention is 81 of 221 ms of an encode; rope's V part is a pure repack; about 7 % of the projection | medium |
| 13 | `moe_tile_f16` + `moe_iq4xs_joint` | one FP16 copy of the rows, gather by expert order | derived at most 1.5-3 % of a prompt | large |
| 14 | `conv` + `gdn_prefill` | convolve the value heads inside `gdn_prefill` | derived about 0.9 % of a prompt | large |
| 15 | `dit_rows` mode 4 | read `tanh(gate)` from the factors instead of computing it per element | derived at least 1.6 ms a step and pass | small |
| 16 | `q16_pack` (every prompt chunk) | direct loads, byte regions, shift instead of division | about 60 of 230 instructions a thread | small-medium |

### Noticed on the way, not about speed

- `dflash2_heads_ze` passes `position * frequency` to `math.sin` / `math.cos`, which is wrong beyond 65,536. It only touches draft
  quality, at very long contexts.
- `studio/moe_top/variants/block-load-maxima` has a `"correct": false` record in `results/decode.jsonl`, although its README says it
  never ran. Do not ship it without finding out why (checked).
- The `vl_merger_pack` studio case reports `"correct": false` for the shipped kernel as well (error 9.8e-4, variants equal to
  shipped). Its reference check or tolerance needs a look (checked).
- `qsa_score_e4m3_pair`, shipped the same day, still has 8 `mov`s that zero a register the next `add` overwrites (checked).

## Findings by area

### qwen4-attn

Read-only review (no build, no GPU). Second round: each kernel section states what was read. "Unmeasured" means no number
exists. Instruction counts are static counts, not speed.

#### Claims of the first read that did not hold

- Round one, attn_full_prefill_nvfp4 "several `sync.allwr null` may be stricter than needed": removed, nothing is in flight
  there.
- Round one, attn_full_prefill_nvfp4 and attn_qsa_prefill_nvfp4 "nothing new": wrong, see their sections.
- Round one, qsa_keys finding 4 and rank 15 ("frequency by library `pow`, the long block from line 113"): overstated. The
  executed path is about 130 instructions once per thread, not the whole block; a table is not worth it. Removed.
- Round one, qsa_select_decode "Nothing found": wrong (four items now).
- Round one missed the 32 serial query loads in the setup of qsa_score_e4m3_pair (finding 1 there).
- Round one missed the largest item of qsa_keys/vision_qsa_keys (sin/cos per row, already fixed in the E4M3 siblings).

#### Ranked

| Rank | Kernel | Idea | Why | Expected size | Effort | Bits |
|---:|---|---|---|---|---|---|
| 1 | attn_qsa_nvfp4 | Ask for the next values before summing (`values-ahead` of attn_g8_nvfp4), one scale gather and decode per eight keys | One key at a time, each load waited at once; the scale byte is gathered and decoded per lane although it is uniform | unmeasured; the same change in attn_g8_nvfp4: 1.26-1.58x kernel time | medium | exact |
| 2 | attn_g8, attn_qsa (FP32 KV, the CLI default) | Key rows and value rows asked ahead; coefficients and key indices as block loads | Eight global round trips in series a key, value rows not asked ahead | unmeasured | medium | exact |
| 3 | qsa_score_e4m3_pair | Issue the 32 query loads of the setup together | They run one round trip after another, once a thread, before loops of often 16 or fewer blocks | unmeasured; studio cases exist | small to medium | exact |
| 4 | qsa_score_e4m3_pair, qsa_score_e4m3 | Shorter E4M3 decode and transposed lane reductions | Decode is 128 and reductions 56 of 376 instructions a block | about 20 % of the loop instructions (static); time unmeasured | medium | exact |
| 5 | attn_qsa_prefill_nvfp4 | Drop the key transpose `mov`s, the per-key query scaling `mul`s and the separate HF scale convert | Key loop of long-context prompts | up to about 15 % of the key-loop instructions (static); time unmeasured, two parts need an opcode probe | medium | exact |
| 6 | qsa_score_e4m3 | Load-ahead of the next key block, direct result writes, predicated scalar store | Decode and MTP; the block load is waited a few instructions later | unmeasured; the pair's load-ahead: 1.18-1.19x at 8 rows, 1.00-1.03x at 128+ | medium | exact (a -0 could differ with direct results) |
| 7 | attn_g8, attn_qsa (FP32 KV) | Fused full and sparse prefill kernels, as for NVFP4 | Partial sums, peaks and totals go through memory twice | unmeasured for FP32; NVFP4 full: pp1024 +4.4 %, pp2048 +12.1 % | large | exact if the addition order is kept (verify) |
| 8 | all attention kernels (attn_g8*, attn_qsa*, duals, vision) | Reduce the 8 head sums together and store them with one `d32x8t` | 8 copied reductions with 8 scalar stores a key | about 9-13 % of the key-loop instructions in the compiled kernels, 3 % in the prefill ones; time unmeasured | medium | exact with the same pairing |
| 9 | qsa_score, qsa_score_e4m3 | Limit the busy groups by the visible blocks | Group count comes from context capacity; threads with one block still load the whole query | unmeasured | medium | exact |
| 10 | vision_attn_g8/qsa_rows8_nvfp4 | Key codes by block load and ahead, one scale decode per 8 rows, query loop interchange | Per-lane gathers of contiguous data, uniform values decoded per lane | unmeasured; once per image | large | exact |
| 11 | attn_qsa_dual_nvfp4, attn_g8_dual_nvfp4 | Port the hand-written single-cache loops; value rows ahead; wider query layout in SLM | Compiler output from before the hand tuning | unmeasured; forks and cached prefixes only | large | exact |
| 12 | qsa_select_decode | Mask the window once, better first-pass thresholds, unrolled prefix sum | Recomputed every pass | unmeasured | small to medium | exact |
| 13 | qsa_keys, vision_qsa_keys (barriers also in the E4M3 pair) | sin/cos once per thread and angle as qsa_keys_e4m3 does; one barrier pair a token, not one a row | Same angle computed for 4 head rows | about a quarter of the thread's instructions (static); time unmeasured, kernel is small | medium | exact |
| 14 | qsa_score | Stateful a32, load-ahead of the four key loads | About 35 address instructions a block; loads waited at once | unmeasured | medium | exact |
| 15 | qsa_score_e4m3_pair | Four query rows a thread with 256 registers | One decode for four rows | about 1.3x fewer instructions per query (static estimate); time unmeasured | large | exact |
| 16 | attn_merge_q16_compact | Ask the partial sums ahead; predicated `mad` instead of `sel`/branch | About 16 dependent round trips a thread | unmeasured; about 3 % of prefill before the fused kernel | medium | exact |
| 17 | attn_prep*, vision_attn_prep* | Loads before the barrier, position triple loaded once, stateful a32 | Small groups: waits and address arithmetic | unmeasured, small | small | exact |
| 18 | qsa_score_e4m3_pair | `token * stride` computed once, latch index reused, dead `mov`s and `add 0.0` | Needless instructions a block | about 5 % of the loop instructions together; time unmeasured | small | exact except the sign of zero |
| 19 | attn_g8*, attn_qsa*, duals | Issue the key-copy loads together | Loads serialised with their SLM stores | small | small | exact |
| 20 | kernels with per-thread local ids | Compute the local id from `r0.2` | Saves the per-thread payload load | ple_accept measured 0.4 us a dispatch | small each | exact |

Paths relative to `/home/aras/workspace/zero/shaders/qwen4/attn/<kernel>/.text.<kernel>.asm`; "line N" below means a line
of that file. Static instruction counts are not time.

#### attn_qsa_nvfp4

Runs: sparse gate of every attention layer with NVFP4 KV: every one-token decode step once the token selects (long
contexts), the MTP check and draft block (their sparse path always runs, `src/layers/attn.hpp:63-65`), short prompt
pieces. Grid {kv heads, tokens, runs of 64 keys}, group 128, SIMD8, 128 GRF, SLM 10592 B. Compiled from
`studio/attn_qsa_nvfp4/attn_qsa_nvfp4.cl`.

Read: 1-1504 of 1504; `.ze_info`; the `.cl` shares its body with the vision file read for the vision section.

Hot loop.
- Key loop, lines 216-1060, per key and subgroup (each of 16 subgroups takes every 16th key): 820 instructions
  (332 mad/mul, 175 add, 168 logic, 75 sends, 29 mov): 1 SLM cell offset, 1 `d32x4` code gather and 1 `d16` scale
  gather (32+2 B a lane), 64 `d32x4` query loads from SLM (8 KB, the whole query, again for every key), 8 per-head
  lane reductions (lines 924-1051), 8 scalar score stores.
- Value loop, lines 1205-1266, per key and subgroup: 61 instructions (23 mad/mul, 14 logic, 8 add, 6 mov, 4 sends:
  cell offset, 2 byte gathers, 1 coefficient `d32x8t`).

Waits. Key loop: cell offset 223, waited at 226; codes and scales 232/233, waited at 234/235, at once. Query loads are
used some 30 instructions later. Value loop: offset 1211, waited at 1214; the two gathers 1221/1222, waited at
1229/1230; coefficient 1228, used at 1250. So each key pays one SLM and one global latency in series, with nothing
else in flight.

Registers. Value loop: 97 unused (r17-r102 are all free). Key loop: none to spare (the unused numbers hold the value
sums).

Walk and findings (bit-exact):
1. Lines 1205-1266: unroll to eight keys and ask ahead, as `attn_g8_nvfp4` does since 2026-12-25 (commit 83dc1eba; its
   README: 1.26-1.36x at one token, 1.58x at eight). Here also: load the eight cell offsets with one `d32x8t`, and see
   finding 2. This kernel's asm has not changed since 2026-12-12. Proof: studio one-token and 8-token cases with
   `fill: nvfp4`, output bits equal.
2. Line 1222: the scale gather's address is `row + 128 + tid/8` (line 1213 `shr ... 3`), the same for all 8 lanes: each
   lane fetches the same byte and decodes it (lines 1230-1247, about half of the 61 instructions). With eight keys a
   turn, one gather of the eight rows' scale bytes (lane = key) and one E4M3 decode serve all eight; broadcast with a
   `<0;1,0>` region. Proof: same bits including 0x7F and subnormal scales.
3. Lines 924-1051: eight copies of mov, mov4, add4, add, add, add, goto/join, shl, mul, add, scalar store. Reduce all
   eight heads together in the same pairing (lines 945-949: (0+4)(1+5)(2+6)(3+7), then (0+2)(1+3), then sum) and
   store one `d32x8t`. About 120 instructions of 820 become about 10, and 8 sends become 1. Unmeasured.
4. Lines 416-798 (query loads): a subgroup scores 4 keys of a chunk and reloads the 8 KB query for each. A loop
   interchange (load column block once, apply to 2-4 keys) keeps each key's addition order but needs more score
   registers, which this 128-register code does not have. Effort large, unmeasured.
5. Key-copy phase, lines 116-133: `d32x4` load, waited at line 128, stored to SLM, four times. Issue all four first.
6. Lines 498-500, 508, 514, 525, 536, 540: `add r, x, 0.0`, eight a key. Only the sign of a zero score could change.

#### attn_g8, attn_qsa

Runs: attention with FP32 KV (the CLI default `-ctk f32`): attn_g8 for dense gates, attn_qsa for sparse ones, at decode,
prompts of every size (there is no fused FP32 kernel) and MTP. 128 GRF, SIMD8, SLM 10336 B (g8) / 10592 B (qsa).

Read: attn_g8 1-1010 of 1010. attn_qsa 20-869 and 890-1046; 1-19 and 869-890 are the same sequences as attn_g8 (`cmp.py`,
812 of 1046 lines matched). `.ze_info` of both, `studio/attn_g8/attn_g8.cl`.

Hot loops.
- Key loop (attn_g8 214-445, attn_qsa 240-468), per key and subgroup: 8 turns of 76 instructions each (attn_g8 234-312,
  attn_qsa 261-338: 1 global `d32x4`, 8 SLM `d32x4` query tiles, 32 `mul`/`mad`, 8 `add`, about 29 address instructions),
  then 8 per-head lane reductions (attn_qsa 341-461, about 100 instructions and 8 scalar SLM stores). 1 KB global and
  8 KB SLM per key; a thread scores 4 of the 64 keys of a chunk.
- Value loop (attn_g8 585-695, attn_qsa 604-720), per 4 keys: 4 global `d32x16t` rows, 9 SLM coefficient loads (attn_qsa
  one more for the key indices), 64 `mad`; about 115 instructions; 16 iterations per thread and chunk.

Waits.
- Key loop value row: attn_g8 243, first use 269; attn_qsa 269, first use 295. One global round trip per turn, eight in
  series per key, each covered by about 25 instructions.
- attn_qsa key index: `d32x1t` 247, used 254 (at once). In the value loop `d32x4t` 610, used 613 (at once), and the four
  row addresses wait for it.
- Value rows: attn_g8 593-599, first use at the first `mad` about 30 lines down; attn_qsa 622-629, used 651. The next four
  rows are not asked ahead.
- Softmax scores: attn_g8 474/476 and 514/516, attn_qsa 498/500 and 538/540: at once.

Registers (register scan). Key loop: r100-r123 are dead there (softmax and value-loop temporaries, rewritten after it),
plus r43 and r56-r58. Value loop: the running sums sit in r108-r123, so r76-r91 (the old copy) and r124-r126 are free.

Findings.
1. Key rows one turn at a time (attn_g8:243/269, attn_qsa:269/295). Ask turn `j+1`'s row (4 registers), or the rows of the
   next four turns (16 registers, r108-r123), before turn `j`'s `mad`s. Eight serial global latencies per key become one or
   two. Size unmeasured (other threads of the EU may already hide part of it). Bit-exact.
2. Value rows not asked ahead (attn_g8:593-599, attn_qsa:622-629). Port the values-ahead loop of attn_g8_nvfp4; 8 registers
   per extra group of four keys are free. Same `mad` order per key. Size unmeasured (the NVFP4 loop gained 1.26-1.36x for
   one token, `studio/attn_g8_nvfp4/README.md`; FP32 rows are larger, so bandwidth binds sooner). Bit-exact.
3. 9 SLM messages for 32 contiguous floats (attn_g8:606-623, attn_qsa:634-649, coefficients of 4 keys x 8 heads at SLM
   8192 + 32 i): one `d32x32t` into 4 registers, which also drops the 9 address `add`s; attn_g8_nvfp4 already loads
   `d32x64t` per eight keys. About 17 of 115 instructions per iteration. Bit-exact.
4. attn_qsa key indices (247, 610): the list of 64 is in SLM for the whole chunk. Read it once per chunk into 8 registers
   (one `d32x64t`) instead of one load per key in the key loop and one per four keys in the value loop, both waited at
   once. Size unmeasured. Bit-exact.
5. Lane reductions: eight copies, each about 12 instructions and one scalar store (attn_qsa:341-461). One combined pass with
   the same pairing ((0+4)(1+5)(2+6)(3+7), then (0+2)(1+3)) and one `d32x8t` store is about 35 instructions instead of 100.
   Same finding as in the NVFP4 kernels. Bit-exact if the pairing is kept.
6. Tile addresses: every turn builds eight SLM addresses with 7 `or` and 8 `add` (attn_qsa:262-284). Keep the eight address
   registers and add 128 per turn: about 7 instructions per turn less. Small. Bit-exact.
7. The query tiles (8 KB) are reloaded for every key. Scoring two keys per pass over the tiles (two rows in registers, 8
   more sums in r100-r107) halves the query traffic from SLM; each key keeps its own addition order. Size unmeasured.
   Bit-exact.
8. Setup, once per group: four query loads, each followed by its SLM store under the same token, so they run in series
   (attn_g8:116-147, attn_qsa:118-149). Small.
9. No fused kernel: `attn_full_prefill_nvfp4` / `attn_qsa_prefill_nvfp4` exist only for NVFP4, so an FP32 prompt writes
   the partial sums, peaks and totals to global memory and attn_merge_q16_compact reads them again.

Nothing to do: the epilogue (eight `d64x8t` stores, once per group), softmax loops (8 iterations per chunk and head), the
serial tail loop (at most 3 keys). Stateful a32 addressing, no spills.

#### attn_g8_nvfp4

Runs: dense gate with NVFP4 KV: decode before the token selects, MTP check and prompt pieces under 32 tokens. Grid
{kv heads, tokens, runs of 64 keys}, group 128, SIMD8, 128 GRF, SLM 10592 B. Compiler output with a hand-written value
loop (lines 1157-1466).

Read: 1-1706 of 1706; `.ze_info`; `studio/attn_g8_nvfp4/README.md` (variants).

Hot loop.
- Key loop, lines 191-1019, per key and subgroup: one `d16` scale gather, one `d32x4` code gather, 64 `d32x4` query
  loads from SLM, the E2M1/E4M3 decode, 256 products per lane, 8 per-head lane reductions and 8 scalar stores.
- Value loop, lines 1187-1464: per eight keys, 2 global gathers and 1 SLM `d32x64t`; per key about 30 instructions
  (12 decode, 16 `mad`, compare and `jmpi`).

Waits. Key codes and scales 204/205, used at 206/207: at once (the README records that loading the next key's codes
ahead was level, and that no registers are free). Value loop: eight keys ahead, good. Softmax: score load 1049 used at
1051, and 1090 used at 1091, one per key and head.

Registers. Value loop has many free; the key loop has none (README, confirmed by the register scan).

Walk and findings:
1. The value loop is already good: one scale gather for eight keys (lines 1163-1170 give the address
   `row + 128 + tid/8`), decoded once, values asked ahead. Port these two properties to attn_qsa_nvfp4 and the vision
   kernels.
2. Lines 893-1010: eight separate lane reductions with goto/join and a scalar SLM store each (about 120 instructions
   and 8 sends a key). A combined reduction of the 8 heads in the same pairing and one `d32x8t` store is bit-exact. Not
   among the README's variants. Unmeasured.
3. Lines 1043-1057 and 1085-1101: the softmax passes load one key's score per iteration and wait; 8 iterations twice a
   chunk on the 8 head subgroups while the other 8 wait at the barrier. Issue the loads together. Small, unmeasured.
4. Lines 105-132 (key copy): each `d32x4` load is followed by its store under the same token. Small.
5. Lines 208-640 and on: the `add r, x, 0.0` result moves (494-496, 508, 510, 512, 521); only a -0 could change. Tiny.
6. Epilogue 1479-1686: per head two scalar SLM loads (peak, total); two `d32x8t` loads could serve all eight. Once a
   thread. Tiny.
7. Open in the README: joining the runs inside the kernel (stores set the pace in large slices); `tokens8-slm` needs
   token counts that are multiples of eight.

#### attn_qsa_prefill_nvfp4

Runs: sparse NVFP4 prompts of 8 tokens or more (in the engine: long contexts, and short pieces per `qwen4_attn_qsa_early`).
Group = one token and one key head, 16 threads, 256 registers.
Read: 1-1419 of 1419, `.ze_info` head, `studio/.../attn_qsa_prefill_nvfp4.cl` whole, README.

Hot loop 1 (keys): lines 169-504, one iteration = one key, 4 heads. 326 instructions: 2 sends (128 B codes + 16 B scales),
3 syncs, 163 `mul`/`mad` (128 of them the dot products), 67 shift/logic, 46 add, 44 `mov`, 1 jump. 144 B a key a thread. At
2,048 keys a thread does 256 keys.
Hot loop 2 (values): per chunk of 64 keys, unpack 833-886 (54 instructions per 8 rows, 8 turns), two sum loops 960-1040 and
1072-1152 (81 instructions per 8 rows, 64 of them `mad`). Every thread does all chunks.
Waits: key row sent 200-201, waited 169 of the next turn (one whole turn ahead). Value rows of the next chunk sent 765-772 /
934-941, waited 774-775 after the sums (good). Weights sent 796-803, waited 943 after the unpack. Waited at once: position
list (732/901 -> 737/906), the chunk's decays from SLM (780 -> 781), gates (1185-1192 -> 1193).
Registers: the key loop fills the file (query r64-r191, rows r16-r63, floats r196-r227); free only r253-r255. Sum loops:
r184-r195 and r216-r231 are free.

Findings, loop top to bottom:

1. Lines 171-186: 16 `mov (4)` only transpose the 128-byte block load into (lane, group) order. A SIMD8 `d32x4` gather at
   `row + 16*lane` returns dword k of every lane in one register; the shifts (212-267) can read it as `r248.0<16;8,2>:uw`
   with no `mov` (registers then hold groups 0,2 / 1,3 / ...; the `mad` chain only renames). Saves about 15 of 326. Bit-exact.
   Proof needed: stride-2 integer source on this part, gather against block load timing. Unmeasured.
2. Lines 272-287: 16 `mul (16) ..:hf 0x7400` per key. Multiply the query by 2^14 once after line 110 instead. Bit-exact:
   code (2-bit significand, raw value code*2^-14) times E4M3 scale (4-bit significand) is exact in FP16 with denormals on
   (cr0 0x4C0, line 21), every product is a multiple of 2^-24; `q*2^14` is exact; so each `q'*v'` is the same real number.
   Saves 16 of 326 (5 %). Time unmeasured. The same folding takes `0x5C00` (207-208, 2 more) only together with finding 3.
3. Lines 288-319: `mul hf` by the scale, then `mov` hf->f: 32 instructions. One mixed-mode `mul (16) r:f raw:hf scale:hf`
   does both (16 saved; with 2 and the scale folding 34 of 326, 10 %). Needs an opcode probe: mixed mode with denormal HF
   sources on this part. Unmeasured.
4. Lines 353-356 and 390-397 etc.: the 28 adds of the sums are the required order. Nothing.
5. Lines 482-501: the 8-lane reduction of four heads is 20 instructions (4- and 2-wide). Pack the halves of two heads into
   one register (`mov (8):ud <8;4,1>`), `add (8)`, pack again (`<4;2,1>`), `add (8)`, then the four scalar adds into
   `r[a0.4..7]`: 13 instructions, same pairing (0+4, then +2, then +1), so bit-exact. Saves 7 of 326.
6. Lines 191-199: the next row's address is 8 scalar instructions a key. Turning the 64 positions in r240-r247 into byte
   offsets once a chunk (as the value path does, 744-763) leaves about 5. Saves about 3 a key. Tiny, bit-exact.
7. Lines 112-117 and 618-620: thread pair `t/2` takes chunks in twos (2p, 2p+1, step 16). Up to 32 chunks every chunk is
   its own run (no `twos`), so pairs could take single chunks (p, step 8). Busiest thread: 2 chunks -> 1 for 3-8 chunks
   (129-512 keys, 8 to 14 of 16 threads idle now), 4 -> 3 for 17-24 chunks; unchanged otherwise. Bit-exact (same table
   rows). Only pieces short enough or early enough to have so few keys; at long context the count is about 2,048 and
   nothing changes. Unmeasured.
8. Lines 513-516: `*0.0625` on 64 scores a head a chunk can go into the query scale of finding 2 as well (exact). 0.1 %.
9. Lines 865-872 (value unpack): 8 `mul .. 0x7400` per 8 rows. Store the weights scaled by 2^14 (at 567-570, exact even for
   denormal weights, scaling up never rounds; `total` is taken before) and drop them: 8 of 54 unpack instructions, about
   3-4 % of the value pass per chunk. Bit-exact by the same argument as finding 2. Unmeasured.
10. Lines 964-971 and 1076-1083: 8 `mov` hf->f per 8 rows; `mad` with an HF source in mixed mode would drop them (8 of 81,
    and then 865-880 could stay as they are). Needs a probe: HF source at byte 16 of a register. Unmeasured.
11. Lines 729-737 / 898-907: the next chunk's position list is waited at once, then the gathers leave. It could be asked for
    at the top of the chunk (with the weights, line 796), but r216 is an unpack temporary; needs another target register.
    Tiny, unmeasured. Lines 780-781: same for the decay load (issue a chunk earlier). Tiny.
12. Setup, once per thread: lines 2-35 load the per-thread local ids to get `thread` (computable from `r0.2`); lines 74-108
    load the query in four rounds separated by `sync.allrd` (source-read only, so they do not serialise). The 16 threads of
    a group read the same two query halves; nothing else.
13. Known and open (README): both halves of the heads unpack every key row. Findings 1-3 make that decode cheaper, which
    lowers what a split could gain.

#### attn_full_prefill_nvfp4

Runs: dense NVFP4 prompts of 32 tokens or more, up to 2,048 visible keys, one prompt, no split cache. Group = 8 tokens of
one key head, 16 threads, 256 registers, 32 KB SLM.
Read: 1-1099 of 1099, `.ze_info` via callers, README.

Hot loops: keys, lines 409-617, one turn = one key for four heads of a token: 202 instructions (2 SLM loads of 256 B, 128
`mul`/`mad`, 43 add, 24 `mov` of which 16 are hf->f); 64 turns a chunk a thread. Values, lines 725-811, one turn = 8 rows
x 16 channels: 85 instructions, 64 `mad`; 8 turns x 16 blocks a chunk. Row unpack, lines 141-316: 166 instructions a row,
4 rows a chunk a thread (about 5 % of the key phase).
Waits: SLM key row sent 431-432, waited 409/417 of the next turn; value rows sent 745, waited 730 next turn; global row
sent 176-177, waited 144 next row. All one ahead. Weights at 856-859 and gates at 947-950 are once per group.
Registers: key loop uses r16-r228 nearly whole; free r236-r243, r252-r255. Value loop: r56-r63 and r228-r235 free.

Findings:

1. Lines 595-614: the 20-instruction lane reduction, as attn_qsa_prefill_nvfp4 finding 5. 7 of 202 (3.5 %). Bit-exact.
2. Lines 409-424 and 730-737: 16 (keys) and 8 (values) conversions a turn, 8 % and 9 % of the loop. A mixed-mode `mad` with
   the HF row as source would drop them. Needs a probe (HF source at byte 16). Unmeasured.
3. Lines 717-724: eight `mov acc 0.0` a block could be dropped by making the first row's `mad` a `mul`. The only difference
   is the sign of a zero sum, and `merged` starts at +0, so the stored bits are the same. About 1 % of the value pass.
4. Lines 249-264: `*0x7400` in the row unpack can fold into query and weights as in the sparse kernel; unpack is a small
   part here (under 1 % overall). Only worth it if the decode is shared.
5. Lines 123/700 `sync.allwr null` at loop tops: nothing is in flight that would delay them. Nothing.
6. README, built and not in the engine: `four-tokens` (best for 24-64 tokens, at most 0.1 ms a layer).

#### attn_qsa_dual_nvfp4

Runs: sparse gate of split NVFP4 caches (shared prefix plus private tail: forks and prompt cache in serve),
`src/layers/split_kv.cpp`, `src/runner/kv_prefix.cpp`. Grid {kv heads, tokens, runs}, group 128, 128 registers, SIMD8,
10,624 B SLM. Compiled from `studio/attn_qsa_dual_nvfp4/*.cl` (the single-cache kernels are hand-written).
Read: 1-1410, 1411-1812 and 2242-2540 of 2540; lines 1813-2241 are the second value loop, the same instruction sequence
as 1256-1688 except the flag register names (`diff` after normalising registers, tokens and labels: 4 lines differ,
`f1.0` / `f0.0`). `.cl`, `.ze_info`.

Hot loop 1 (keys): 260-1111, one turn = one key row per thread, 8 query heads. 826 instructions: 2 global loads (128 B
codes, 16 B scales), 64 SLM `d32x4` loads of 128 B (the whole 8 KB query, again for every key), 64 address adds, about 330
`mul`/`mad` (256 dot products), 172 logic (decode), 8 lane reductions each with its own SLM store from lane 0.
Hot loop 2 (values): 1256-1532, one turn = 8 rows x 2 channels a thread, 273 instructions (161 `mul`/`mad`, 64 logic,
12 sends). Then a 4-row form (1534-1683), a one-row form (1742-1795), and the same three again for the tail cache.
Waits: codes and scales sent 289-290, waited 291-292 at once; query loads waited as they are used; SLM scalar loads of the
score maximum and exp loops (1142, 1183) waited at once; values: 9 gathers a turn sent together (1275-1290), waited from
1291, the next turn's only after the 128 `mad`s.
Registers: values loop never uses r0-r3, r5, r7-r9, r17, r27-r45, r50-r55, r57-r84, r88 (some live across it, the old
accumulators r34-r45 are dead there); key loop r0-r3, r7-r9, r34-r45 (live), r50, r66, r79, r81, r83-r84.

Findings:

1. The whole kernel is compiler output of the pre-hand-tuning `.cl`; none of what the single-cache kernels gained since
   (values-ahead, hand-written loops) is in it. The first thing to weigh is porting the single-cache assembly loops with a
   two-surface row address. Unmeasured; matters only for forked and cached-prefix sessions.
2. Lines 427-954: 64 gathers of 16 B a lane for the query. A 32-B-a-lane layout of the SLM query (the copy loop at 121-139
   chooses the layout) makes it 32 or 16 gathers and drops most address adds. Same values, same `mad` order: exact.
   Whether SLM bandwidth or issue limits the loop is unmeasured; the same load of 8 KB a key is a property of the layout
   (8 heads x 256 x 4 B do not fit 128 registers).
3. Lines 959-1105: each head's 8-lane sum (4-wide, then three scalar adds), a `goto` to lane 0 and its own `d32x1t` store:
   123 instructions a key. Reducing two heads in one register and storing all eight scores with one `d32x8t` is about 35.
   Keep the pairing order (0+4)(1+5)(2+6)(3+7), then (0+2)(1+3), then sum: bit-exact. About 10 % of the key loop's
   instructions. Unmeasured.
4. Lines 289-292: the key's codes and scales are waited at once. Asking for the next key's (16 rows on) needs 5 registers
   across the loop; the loop uses almost the whole file, live ranges not worked out.
5. Values loop, 1261-1532: ask for the next turn's 8 code gathers and scale gather before the 128 `mad`s (registers are
   free). Unmeasured; analog values-ahead in attn_g8_nvfp4 1.26-1.58x kernel time.
6. Lines 1293-1347 etc.: 12 instructions a row to decode two E2M1 nibbles a lane (shifts, `bfn`, `mul` by 2^126, `mul` by
   scale) beside 16 `mad`s. See what the hand-written value loops do before changing it here.
7. Lines 121-139: the four query `d32x4` loads are serialised with their SLM stores (rank 13). Once a group; tiny.
8. Lines 1137-1151 and 1178-1194: the per-head maximum and `exp` loops load one score a lane a turn and wait (8 turns).
   Block loads of the lane's scores up front would remove the waits. SLM latency only; small.

#### attn_g8_dual_nvfp4

Runs: dense attention over split NVFP4 caches (`width == 0`), `src/layers/split_kv.cpp:60,228`. Grid {kv heads, tokens,
runs}, group 128, SIMD8. Compiler output of the studio `.cl`.
Read: 1-1280, 1520-1839, 2000-2246 of 2246; 1281-1519 and 1840-1999 are instruction-for-instruction the value loop of
attn_qsa_dual_nvfp4 (`cmp.py`: 1272-1526 = 1273-1527 and 1750-2004 = 1829-2083 of that file, registers and immediates
normalised only).

Hot loop 1 (keys): 207-1072, one key a thread per turn (`r4.3 += 16`), about 840 instructions: 2 global loads, 64 SLM
`d32x4` query loads, 64 address adds, decode, 256 dot `mad`s, 8 reductions with 8 scalar SLM stores. Same shape as
attn_qsa_dual_nvfp4.
Hot loop 2 (values): 1261-1532 and 1739-2012, 8 rows a turn, the same instructions as attn_qsa_dual_nvfp4; one-row loops
1558-1616 and 1641-1701.
Waits: codes and scales 250-251, used 252-253 (at once); query loads consumed as they arrive; score max loop load
1102, used 1104; exp loop load 1143, used 1144 (both at once).
Registers: key loop leaves r0-r3, r6-r21, r50-r51, r84 (23; r8-r21 hold the value sums).

Findings:

1. Findings 1-6 and 8 of attn_qsa_dual_nvfp4 apply line for line (query reload 393-919, lane sums with 8 stores 920-1065,
   codes waited at 252-253).
2. Lines 1193-1224: the decay multiply writes `r25..r41` and 16 `mov`s copy them back to the accumulators; lines
   1537-1552 copy 16 again after each value loop. Multiplying in place removes 16 a chunk and thread. Tiny (once per
   chunk), exact.
3. Lines 2031-2227: the eight heads are written one after another (address `mul`/`mach`, one `d32x2` store, then two
   scalar SLM loads waited at once and one `d32x2t` store on lane 0). Once a group; the scalar loads of 8 heads could be
   two `d32x8t` block loads. Tiny.

#### vision_attn_g8_rows8_nvfp4, vision_attn_qsa_rows8_nvfp4

Runs: vision encoder attention with NVFP4 KV (`src/runner/prefill.cpp:102-103`, `src/bench/vision_kv.cpp:60`); once per image, not in text decode. Compiled from `studio/<kernel>/<kernel>.cl` (VISION_ORDER; qsa also CELLS). Grid {kv heads, tokens, runs}, group 128, SIMD8, 128 GRF, SLM 10592/10336 B, one barrier; 8 query heads x 256 channels.

Read: qsa 1-1476 of 1476. g8 20-290, 463, 595-1269 read; 1-19, 291-594, 1270-1480 proven identical to qsa 1-21, 320-623, 1264-1474 by `work/qwen4-attn/cmp.py` (same opcodes/regions/sends; registers and immediates differ). `.ze_info` and the qsa `.cl` read.

Hot loop (qsa line numbers).
- Key scoring, 244-623, per key (each of 16 subgroups takes every 16th key of a 64-key chunk): 1 SLM load of the cell offset (258), then 4 turns of 267-493 (225 instructions: 20 sends = 2 d32 code gathers, 2 d8u32 scale gathers, 16 d32x4 SLM query loads; 82 mad/mul, 60 logic, 41 add, 7 mov), then 8 copied lane reductions with a scalar store each, 496-616 (about 120 instructions, 8 sends, 8 goto/join). 136 key bytes and 8 KB of SLM query per key.
- Values, 759-1137 per eight rows: 377 instructions (168 mad/mul, 83 logic, 56 mov, 34 add, 25 sends: 16 gathers, 8 coefficient d32x8t, 1 cell d32x8t). Tail rows 1184-1237 one at a time. g8 is the same, with 8 row addresses built by mul/mach/add3 (g8 732-798) instead of the cell load.

Waits. Cell offset 258 -> 266: at once. Code/scale gathers 284-291 (g8 255-262): used right after the query loads; the gathers of the next j turn are not issued before the current turn's arithmetic. Query loads 302-309 (g8 273-280): used at once. Values: all 16 gathers of eight rows are issued together and then waited (g8 740-799 -> 800); the next eight rows are not ahead. Tail: SLM offset 1188 -> 1191, at once, then gathers, then coefficient, all serial. Softmax loops: load at 654 used 656, 693 used 695, once per key and head.

Registers. Key loop: 38 unused (r76-r79, r83-r111, ...). Eight-row loop: 53 unused (r61-r79, r84-r105, ...).

Walk.
- The scale byte of a value row is `row[128 + tid/8]`: the same for the 8 lanes of a subgroup (`.cl` accumulate_row). The kernel still gathers it per lane and runs the E4M3 decode (shl/add/mul/cmp/sel with flag save/restore, g8 800-1074) per lane and per row.
- The key code of lane L in turn j is the 16-bit word `8j+L` of the row, and its scale byte is `(8j+L)/4`: a key is 128 contiguous bytes in lane order plus 8 scale bytes, yet it is read with 8 code and 8 scale gathers.
- The query does not change across keys, but every key reloads it from SLM (64 d32x4 per key).
- Lane reductions are uniform results written by lane 0 one dword at a time.

Findings (all bit-exact; all need hand-written asm replacing compiler output):
1. `vision_attn_g8_rows8_nvfp4/.text...asm:732-1103`: gather the 8 scale bytes of eight rows with one SIMD8 d8u32 (lane = row), decode E4M3 once for the 8 rows (one SIMD8 sequence) and broadcast each by region `<0;1,0>`. 8 sends become 1 and the per-row decode (most of the 83 logic + 56 mov) shrinks about 8x. Same for qsa 773-1096. Size unmeasured. Proof: studio output equality, including NaN (0x7F) and subnormal scale bytes.
2. qsa `.asm:496-616`, g8 `.asm:476-594`: reduce all 8 heads together (SIMD8 adds over adjacent score registers in the same pairing (0+4)(1+5)(2+6)(3+7), then (0+2)(1+3), then sum) and write one d32x8t. About 120 instructions and 8 sends per key become about 10 and 1. Proof: same-bits check.
3. Key codes: one d32x32t block (128 B) and one d32x2t (8 scale bytes) per key instead of 16 gathers; lanes take `:uw` regions, scales are decoded once per key (8 values) and regioned `<1;4,0>`. Issue the next key's blocks before the current key's arithmetic. Proof: same bits; row offsets are 16-byte aligned, so dword blocks are legal.
4. Query reloads (qsa 302-309, 443-450): interchange the loops so a subgroup loads query column j once and applies it to its 4 keys of the chunk (j order per key and head unchanged, so bits are unchanged). 4x fewer query loads; needs 4 x 8 score registers, so register pressure must be checked (perhaps 256 GRF). Effort large. Size unmeasured.
5. g8 `.asm:732-798`: eight row offsets by eight mul/mach/add3 chains (about 40 instructions); one row offset plus `lane * stride` covers all eight. Small.
6. qsa `.asm:1188-1194` and the tail loop: serial load chain per tail row; load the whole tail's offsets once. Small (at most 7 rows per chunk).
7. Epilogue (qsa 1253-1455): 8 heads x (address chain, d32x2 store, two scalar SLM loads, d32x2t store), serial. Once per group. Small.

#### attn_merge_q16_compact

Runs: the merge of prompt paths whose attention kernel does not merge itself: FP32 KV prompts, paired prompts
(`prefill_pair.cpp:48`), joint pieces (`prefill_record.cpp:349`), sparse NVFP4 paths without the fused kernel
(`prefill_record.cpp:428`). One group of 64 per head and token, SIMD8, 128 GRF. Compiler output.

Read: 1-956 of 956; `.ze_info`.

Hot loop. No loop: each thread runs 32 segments straight through (lines 89-825, 645 instructions, about 40 per pair of
segments): per segment one `d32x4` SIMD8 load of the partial sum, 4 `mad`, a scalar `mad` for the total; per pair one
vector `cmp`, 4 `sel` that zero an absent even segment, and for the odd segment a `goto`/`join` with a 4-`mov` zero path.
Then the gate sigmoid, the maximum and the INT16 pack (lines 826-942).

Waits. At most two loads are in flight: 99 used at 105, 120 at 136, 142 at 147, 162 at 178, 184 at 189, and so on to
the last pair; each thread makes about 16 dependent round trips to the partial sums.

Registers. The compiler gives every partial sum a new set of four registers (r83, r114, r111, r110, ...), though only
one set is live; 29 registers are never touched and far more could be free with a hand allocation.

Walk and findings:
1. Issue the partial loads well ahead (lines 99, 120, 142, ...). Eight segments ahead need 32 registers, which a hand
   allocation has (one set of sums instead of one per segment). Same `mad` order. Size unmeasured; the merge and pack
   were about 3 % of prefill in the 2026-12-12 profile, before the fused kernel took over the NVFP4 dense path. Bit-exact.
2. Predicate the `mad`s on "segment present" instead of zeroing with 4 `sel` (even segments) or a branch with 4 `mov`
   (odd segments): the sum starts at +0.0, so skipping an absent term gives the same bits as adding `0 * exp(-inf)`.
   About 8 of 40 instructions per pair. Bit-exact.
3. The 32 scalar `mad`s of the total and the 32 vector `mad`s per channel are dependent chains; changing their order
   changes bits (not proposed).
4. FP32 prompts have no fused attention kernel (see attn_g8), so they pay this pass and the partial-sum traffic.

Nothing else: the exponentials are already vectorized over 8 segments (for example line 98), the epilogue is a few
instructions per lane.

#### attn_merge

Runs: once per layer and token at decode (`src/layers/attn.cpp:138`, one group per head, 128 work-items, SIMD16) and in
the MTP check (`src/speculation/verify_record_mix.cpp:106`). Prompts use attn_merge_q16_compact. Compiler output.

Read: 1-378 of 378; `.ze_info` (128 GRF).

Hot loop: lines 197-358, per iteration 16 channels: 32 `d32` SIMD16 loads (one cache line each, lines 202-288), 32 `and`
masks, 32 `mad`s in one chain, a multiply, a sigmoid (`math.exp`, `add`, `math.inv`), one store. A thread does two
iterations at a head width of 256.

Waits: the 32 loads are all issued before the first use (line 249). Setup: `d32x1t` 24 used at 25, peaks 57/58 used at
65/66: once per group.

Registers: r110-r126 unused; nothing needs them.

Walk: nothing worth doing. The loads are already issued together and each is a full line. The `mad` chain (lines 253-350)
and the 32 serial scalar `mad`s of the total (lines 79-114) wait on each other by construction, and splitting either into
two chains would reorder an FP32 sum (changes bits, needs the user's yes; the gain would be a few hundred cycles per
thread and layer). The about 75 scalar `mov`s of the setup (lines 117-195) run once per thread. Size of the whole kernel
is one short group per head and layer.

#### qsa_score

Runs: FP32 KV only (the default; NVFP4 uses qsa_score_e4m3 / _pair): decode (`src/layers/attn.cpp:126`), MTP check
(`verify_record_mix.cpp:96`, `verify_joint_attn.cpp:41`). Grid {qsa_groups, 1, tokens}, group 128, SIMD8, 128 GRF, no SLM.
Hand-commented bootstrap of the `.cl`.

Read: 1-359 of 359; `.ze_info`; `studio/qsa_score/results/1g.jsonl` and the variant folders (no README).

Hot loop: lines 154-338, one block per iteration and subgroup: about 30 address instructions, 4 `a64` `d32x4` key loads
(512 B per block), 64 `mul`/`mad` and 16 `add`, about 28 scalar instructions for the reduction, one scalar store by lane 0.
Iterations per thread: `visible / (16 * groups)`; with 64 groups and a few thousand blocks only a few, so the setup
(16 query loads and about 60 address instructions per thread, lines 44-151) is paid often.

Waits. Key loads 177, 184, 192, 195; first uses at 199, 207, 220, 238: each is waited as soon as the arithmetic starts.

Registers. The query takes r43-r106. r112-r126 hold setup addresses and are dead in the loop, so the next block's four
loads (16 registers, about) can be kept in flight.

Walk and findings:
1. Load the next block's key ahead (lines 177-195 against 199-238). `b + groups * 16` is known. Size unmeasured;
   for few blocks per thread it matters little. Bit-exact.
2. Group count: the same concern as qsa_score_e4m3 finding 4 (threads that score one or two blocks after loading the
   whole query). Size unmeasured. Bit-exact.
3. Stateless addressing: 35 instructions per block build four 64-bit addresses (lines 154-195); the NVFP4 sibling uses
   stateful `a32`. Usable if the pooled keys and scores stay under 4 GB. Bit-exact.
4. Small: `add x, 0.0` at 242-245 and 316 (the outer `0.0 +` at 316/321 already clears a signed zero), four dead zero
   `mov`s at 279-282, the lane-0 `goto` (309) could be a predicated store. Bit-exact.
5. Long contexts only (a guess, not measured): all pooled FP32 keys are read for every token; above about 16,000 blocks
   they exceed the 8 MB L2.
6. Already tried: a two-block form (`variants/simd8-pair`) was level (0.988x, `results/1g.jsonl`), so pairing is not
   listed here.

#### qsa_score_e4m3

Runs: NVFP4 KV: decode (once a layer a token), MTP check, prompt pieces under 128 tokens. SIMD8, 128 GRF, no SLM.

Read: 1-399 of 399; `.ze_info`.

Hot loop: lines 98-375, one block per iteration and subgroup: one `d32x32t` key load (128 B), about 140 instructions of
E4M3 decode, 64 `mul`/`mad`, about 40 of reduction and lane-0 scalar score, one `d32x1t` store; 255 instructions, 1
load and 1 store send. Iterations per thread `visible / (16 * groups)`.

Waits. Key load 104, first use 112/113: waited at once. Query loads 78-93 are issued together before the loop.

Registers. Query r37-r100; r102-r127 are unused in the loop (register scan), so a second key block (4 registers) fits.

Walk and findings:
1. Load-ahead: request the next block's key (`b + groups * 16`, line 104) before this block's decode. The compiler
   already interleaves the 16 dot chains, so of the pair kernel's two changes this is the one that carries over. Size
   unmeasured. Bit-exact.
2. `add x, 0.0` at lines 256, 257, 261, 271 (the outer `0.0 +` at line 357 clears a signed zero anyway); dead zero
   `mov`s at lines 317, 318, 323, 328. Bit-exact.
3. Lane-0 `goto` at line 351 around one scalar store (line 368); a predicated scalar store avoids the reconvergence.
4. Group count: `qwen4_qsa_groups(stride_)` (`src/layers/attn.hpp:25`) is taken from the context capacity, not from the
   live position: at the default context of 32,768 it is 64 groups of 16 threads. Threads with no block end early (line
   50), but at position 4,000 about 1,000 threads get one block each and every one loads the query first (16 loads,
   2 KB). Capping the busy groups in the kernel (each busy thread at least about 8 blocks) gives the same scores. Cost
   unmeasured; prove it with decode cases at positions 1,000 / 4,000 / 30,000.
5. Decode shortening, lines 105-236: as finding 2 of qsa_score_e4m3_pair (sign through bit 31, NaN test as
   `(abs)v >= 480.0` on the product): 8 instructions a byte to 6, about 32 of 255 a block. Bit-exact. Finding 3 there
   (fold 2^120 into the query, 16 `mul` a block) holds here for |q| < 2^7 (FP32 query).
6. Lane reductions, lines 327-349: four sums transposed over consecutive registers take 4 `add`s instead of about 26
   instructions, same pairing. Bit-exact.

#### qsa_score_e4m3_pair

Runs: NVFP4 prompts of 128 tokens or more (`src/runner/prefill.cpp:61,104`), two query rows a thread. Grid
{8, 1, (live+1)/2}, 128 work-items SIMD8 (16 threads a group), 128 GRF. The kernel itself keeps only
`clamp(visible >> 11, 1, 8)` groups busy (lines 57-66), so below position 16,384 one group does the work and a thread
runs `visible / 16` blocks (16 at position 1,024).

Read: 1-1004 of 1004; `.ze_info`; the studio README.

Hot loop: lines 599-980, one block and two queries per iteration, 376 instructions: 113 logic, 146 `mul`/`mad`, 68 add,
37 mov, 2 `mach`, 3 sends (one `d32x32t` key load, two one-dword stores). Parts: key decode 603-730 (128), dot chains
715-882, lane reductions 883-938 (56), scalar score and stores 941-972, latch 974-980.

Waits. Key load: sent 848 (598 the first time), used 601 (`$2.dst` at 600): a load ahead of about 130 instructions. The
32 query loads before the loop are each waited before the next one (lines 74-478).

Registers. In the loop only r0-r1 and r72 are unused (register scan): a second in-flight key block does not fit at 128 GRF.

Walk and findings:
1. Setup, 32 serial round trips a thread (lines 74-478): each of the 16 query positions loads row A (`sync.allrd` +
   `sync.allwr` right after the send, e.g. 101-102, 127-128) and then row B (waited at once, `{$0.dst}` on the next
   line, 89, 115, ...). `qsa_score_e4m3` issues its 16 loads together (its lines 78-93). Change: issue the 16 A loads back
   to back (16 separate destinations, no extra registers) and the B loads in batches into the registers that are free
   during setup (B's conditions are uniform per thread). Matters most where a thread has few blocks (position below a
   few thousand). Unmeasured; the m1024-p2048 and m8-p4096 studio cases show it. Bit-exact.
2. NaN test and sign in the decode (603-730), 8 instructions a byte (shift, sign test, mask, `mul`, predicated negate,
   `and 127`, `cmp`, `sel`): shift the byte to the top and arithmetic-shift by 4 so the sign arrives at bit 31 (mask
   0x87F00000, no flag and no negate), and test NaN as `(abs)v >= 480.0` on the product (no `and`; the largest finite
   value is 448, the NaN pattern decodes to 480) before the same `sel` with the same qNaN. 6 a byte, about 30 of the 376
   instructions a block. Bit-exact (-0 stays -0); prove over all 256 byte values.
3. The `mul` by 2^120 (16 a block) could move into the query (scale the packed BF16 query once in setup; both products
   are exact scalings of the same value, and denormals are kept by the float mode at line 16). Bit-exact only while
   |q| < 2^8, which the norm keeps in practice but the format does not guarantee; needs that bound stated and tested.
4. Lane reductions 883-938: eight sums, each with `mov` 0, `add`, `mov`, `add(4)` and three scalar adds. Transposed over
   consecutive registers (`add (8) d, rA.0<8;4,1>, rA.4<8;4,1>`, then `<4;2,1>`, then `<2;1,0>`) all eight take 7 adds
   with the same pairing ((0+4)+(2+6))+((1+5)+(3+7)). About 40 of 376 instructions. Bit-exact. The same applies to
   `qsa_score_e4m3` (four sums) and `qsa_score`.
5. Eight dead `(W) mov rN 0x0` (883, 885, 889, 899, 907, 914, 922, 931): overwritten in all 8 lanes by the next `add`.
   Part of finding 4 if that is done.
6. `token * stride` is recomputed for both queries in every iteration (`mul acc0` + `mach`, 943/946 and 959/962) from
   loop constants; compute once and keep it in r3.3 / r3.4, which the loop reads only for this. Four instructions a block.
7. `add x, 0.0` at 944 and 960 (the eight in the chains went with "direct results").
8. The next block's index is computed twice (843-845 and 974-977) from the same values; the latch can reuse f1.1.
9. Two one-dword stores a block and thread (956, 972). Consecutive blocks per thread would give one store of 8 scores
   per query (changes the block split at 974-975, not the values). Unmeasured.
10. Four query rows a thread at 256 GRF: one decode for four rows. Unmeasured, large; halves the threads.
11. Changes bits, needs the user's yes: scoring with `dpas` adds in another order.

The `sync.allwr` before the jump back (979) costs nothing extra: the load it waits for is waited at line 600 anyway.
What carries to the siblings: load-ahead (qsa_score_e4m3, qsa_score), findings 2 and 4. The word moves do not.

#### qsa_keys, qsa_keys_e4m3, vision_qsa_keys, vision_qsa_keys_e4m3

Runs: once per attention layer per chunk (and per decoded token), grid {live, 1, 1}, 16 threads a token, 128 registers,
SIMD8, 1,152 B SLM. The vision pair runs in the vision encoder.
Read: qsa_keys 1-1357 of 1357; qsa_keys_e4m3 1-1372 of 1372; vision_qsa_keys and vision_qsa_keys_e4m3: every range that
differs from the sibling (`work/qwen4-attn/cmp.py`, registers/immediates/labels normalised; 1,171 of 1,293 and 1,147 of
1,284 lines are the same instruction sequence): vision_qsa_keys 1-90, 300-340, 530-989, 1110-1293; vision_qsa_keys_e4m3
40-169, 380-529, 610-699, 912-1071, 1136-1284. `.ze_info` of all four.

Hot loop: the row loop (qsa_keys lines 846-1335, qsa_keys_e4m3 about 1090-1350), one turn = one row of one token: 4 query
heads (only if the token selects) and the pooled key. qsa_keys, per turn: about 15 sends, 2 fence+barrier pairs, a 16-term
scalar sum (932-957), one `math.rsqt`, and the whole sin/cos (975-1297: 36 + 73 static instructions on the fast path,
about 190 more on the Payne-Hanek path 1020-1211 when |angle| > 10,000, that is, long positions). 8 channels (32 B) a
thread a row.
Waits (qsa_keys): pooled rows sent 854-857, waited 858-861 at once; query row sent 880, waited 887 at once; four partial
loads 921/928/929/935 sent together and waited as summed (932-952); weight sent 924, waited 963 (good); `rsqt` 960 waited
961; partner value 1300 waited 1301.
Registers: qsa_keys row loop never uses 66 of 128 (r48-r53, r56-r57, r61, r63-r64, r71-r87, r92-r127); e4m3 more.
Setup, once per thread: local ids (lines 17-36, computable from `r0.2`), step load 44 (waited 45), key load/store 73/93,
the rotary frequency (117-244: about 130 executed instructions with one table load at 173 and one `math.inv`), constants
(737-844).

Findings:

1. qsa_keys lines 975-1297 (vision_qsa_keys: from line 912): sin and cos are recomputed for every row. The four head rows
   use the same angle (`frequency * position`, line 979: position r29.0 for r < 4, start r45.4 for the pooled row), so the
   work is needed twice a thread, not five times. qsa_keys_e4m3 already does this (the "Angle loop", lines 717-1066, results
   in r77-r80), and so does vision_qsa_keys_e4m3 (loop `L8400`, ending in the `jmpi` at line 1019): carry it over. vision_qsa_keys
   also loads the position per row (line 923, waited at 924 at once). About 105 executed instructions a head row saved, 3
   of 5 rows: by static count roughly a quarter of the thread's instructions (more on the Payne-Hanek path). Bit-exact (same
   instructions on the same inputs). Time unmeasured.
2. Weight rows: loaded per row (qsa_keys line 924; e4m3 1196-1209 loads both q_norm and k_norm every row, then selects).
   Load q_norm and k_norm once before the loop; registers are free. Saves 3 (FP32 keys) or 8 (E4M3) loads a thread. Exact.
3. Two fence+barrier rounds a row (905-910 and 968-973; e4m3 1189-1194 and 1250-1255), up to 10 a thread. Rows are
   independent and a thread holds one register per row: compute all rows' partial sums, one barrier, all rows' norms,
   rope and store, one barrier. Needs a normed buffer per row (2.5 KB SLM). Same additions in the same order. Unmeasured.
4. The 16 partials are read with four `d32x4t` loads and four address adds (921-935; e4m3 1205-1216) from one 64-byte,
   64-byte-aligned block: one `d32x16t` load. Exact.
5. Pooled and query rows are waited where they are issued. Load all of them before the row loop (5-9 registers).
6. The pooled row is 4 (FP32 keys) or 8 (E4M3) per-lane gathers; when the four positions are all in the current chunk, or
   all in the cache, half of the E4M3 ones are not needed (uniform per group). Small.
7. qsa_keys line 932 `add .. 0.0`: the operand is a square, never -0: removable, exact. Tiny.
8. The FP32 keys variants use stateless a64 where the E4M3 ones use stateful a32 (address arithmetic only). Small.
9. Size context: the whole kernel was small at decode in an old profile (about 0.10 ms of 56.5 ms a token), so all of the
   above are small in end-to-end terms.

#### qsa_select

Runs: the cell lists of several tokens at once (MTP check and joint attention, `src/layers/attn.cpp:128-129` when
`live>1`, `src/speculation/verify_record_mix.cpp:98`), one group of 128 per token; one-token decode uses
qsa_select_decode. Compiler output of `studio/qsa_select/qsa_select.cl` with `QSA_REPLICATE` and `QSA_PARALLEL_RANK`
(line 1), never hand-edited. 128 GRF, SLM 8416 B.

Read: 1-639 of 639; `.ze_info`; `studio/qsa_select/README.md` and the first 80 lines of the `.cl`.

Hot loop. Count loop lines 208-306, per pass (4 passes) and lane: 4 elements per iteration; 4 `a64` gathers, 4 SLM
`atomic_iinc`, about 13 instructions per element. A thread does `ceil(visible / 512)` iterations, so at a long context
(about 1,600 blocks at 100 k tokens) only 3 or 4 per pass; the barriers and the SLM phases (lines 310-439) are the fixed
cost: 4 fences with barriers per pass plus 2.

Waits. Every gather is waited at once: 221/222, 248/249, 268/269, 288/289 (tail loop 174/175, compaction loop 466/467).

Registers. Nothing above r58 is used except r127; a load ahead has all the room it needs.

Walk and findings:
1. Four gathers in series per iteration (lines 209-303). Issue all four before the first compare. Since the histogram
   is built with atomics, element order is free, so a lane may also take four neighbouring keys with one `d32x4`
   (128 B contiguous per thread) instead of four gathers 512 B apart. Keep the `i < visible` mask per element. Few
   iterations per thread, so the gain is small; unmeasured. Bit-exact.
2. The histogram clear is 8 `d32` SIMD8 stores per lane and pass (lines 138-152); one `d32x64t` block store per thread
   covers the same 256 B. Small. Bit-exact.
3. The register-resident variant (`studio/qsa_select/variants/register-select`, shipped as qsa_select_decode) was
   measured slower than this kernel on prompt cases (1.88x against 2.70x over the old kernel, README), so it is not a
   candidate here as it stands.

Nothing else found: the ranking and compaction phases are short per group, and the `.cl` already clears the next
histogram without a barrier of its own.

#### qsa_select_decode

Runs: decode (one live token), once a layer (`src/runner/prefill_record.cpp:397`). Group = the token, 16 threads, 128
registers, SIMD8, 2,208 B SLM, EU fusion off. The studio README puts it near 4x the old kernel's 54 us a call.
Read: 1-579 of 579, `.ze_info`, `studio/qsa_select/README.md`.

Hot loop: the pass loop (84-502), about 4-6 passes (data dependent, not measured). Per pass: for each group of 32 block
keys, 161-191 (30 instructions: indirect copy, abs, NaN to 0, two range masks) and 193-241 (49: 64 `cmp`, 32 `add3`); 8
groups per 256-key window; then 64 instructions of lane sums (343-406), SLM store, barrier, four 256-byte SLM loads, 17
total adds, the prefix loop (451-457, 6 instructions a preceding thread, up to 90) and the search.
Waits: window loads 145-152 sent together, waited 153; SLM count matrix 423-426 waited 427; position load 63 waited 64
(once). Nothing else is loaded in the loop.
Registers: only r0-r3, r5, r13, r20, r30-r31, r126-r127 are untouched in the loop.

Findings:

1. Lines 171-189: abs, NaN-to-zero and the outside-range `-1` are recomputed for every group in every pass, although the
   window in r32-r63 is kept between passes (`LLOADED`, taken when the range fits one window: up to 4,096 blocks) and the
   masks depend only on the thread's range and `visible`. Apply them once to the window after the load (145-153) and let
   the compares read it indirectly: about 24-28 of about 80 instructions per group per pass after the first. Multi-window
   threads reload each pass and lose nothing. Bit-exact. Time unmeasured.
2. Lines 80-81: the first pass's thresholds are `j * 2^27`, that is 16 binary exponents a bucket; scores of one request
   lie within a few exponents, so the first pass narrows little. Thresholds one exponent apart around the expected range
   (keeping `j = 0` at 0 and `hi` at 0x80000000) would save about one pass. The kept set does not depend on the thresholds
   (exact count, or the tie rule at `hi = lo + 1`), so bit-exact. Size depends on the scores; measure the pass count first.
3. Lines 451-457: the sum of the earlier threads' counts is a counted loop (15 turns for thread 15). Sixteen unrolled
   `add (16)` entered by a computed jump do the same in one instruction a thread. About 75 instructions a pass off the
   slowest thread. Bit-exact.
4. Lines 96-111: 16 `mov (16) 0` a pass only zero the counters; the first group can write them without reading. 2 %. Tiny.
5. Lines 17-33: per-thread local ids loaded for `r8.5` (computable from `r0.2`). Tiny.

#### attn_prep, vision_attn_prep

Runs: FP32 KV: query/key RMS norm, rotary embedding and the K/V cache write, at decode (`src/layers/attn.cpp:120`), MTP
check, joint and short prompt pieces (`prefill_record.cpp:360`); vision_attn_prep is the text path with three-axis
positions (image prompts). One group per head and token, 128 work-items SIMD16, 128 GRF, SLM 32 B, one barrier.
Compiler output.

Read: attn_prep 1-328 of 328; vision_attn_prep 1-353 of 353. `.ze_info` of both.

Hot loop: attn_prep 170-307 (vision 177 to the `jmpi`), 16 columns per iteration and thread, two iterations per thread
at a head width of 256: per column `x` and weight from two `a64` gathers, partner column gather for the rotation, one
`math.exp`, `math.sin`, `math.cos` (frequency and angle), two or three scattered stores.

Waits. Each gather is used within a few instructions (attn_prep 190/207 then 209-211; 236/241 then 250/251). The norm
sum before the loop: 82/83 at 87/88, then the SLM exchange and a chain of 8 scalar `add`s over the subgroup sums
(134-148), whose order fixes the bits.

Registers: highest used about r75 (attn_prep), r95 (vision); plenty free.

Walk: the group is tiny (two iterations per thread), so its cost is dispatch and setup. Small things only:
1. The angles depend on position and column, not on the head; each of the heads + KV heads groups of a token computes
   the same `math.exp` of the column (lines 242-247) again. A table would have to be made by the same `math`
   instructions to keep the bits. Gain unmeasured, likely small.
2. Stateless `a64` addressing costs about 10 instructions per access; stateful `a32` would do if the buffers are under
   4 GB. Small.
3. vision_attn_prep loads the token's position triple (`d32x4t`, line 230, address r86 fixed at lines 174-175) again in
   every iteration; load it once before the loop (registers are free). One load a thread. Tiny, exact.
Nothing else worth doing.

#### attn_prep_nvfp4, vision_attn_prep_nvfp4

Runs: NVFP4 KV: query and key norm and rotary embedding, the BF16 rounding and the NVFP4 cache rows (decode, MTP, joint
and short prompt pieces); vision_attn_prep_nvfp4 is the same with three-axis positions (image prompts). One group per
head and token, 128 work-items SIMD16, 128 GRF, one barrier.

Read: attn_prep_nvfp4 1-613 of 613; vision_attn_prep_nvfp4 1-536 of 536. `.ze_info` of both.

Hot loop: attn_prep_nvfp4 218-589, two iterations per thread (16 columns each, own0 and own1): 1 weight block read, 2
partner reads (block reads, or gathers when unaligned), for KV heads 1 value-row block read, then about 30 compare and
pack instructions for the key codes, the same for values, `d8u32` byte stores from half the lanes (lines 450, 465, 558,
572), or one `d64x8t` store for a query head.

Waits. Weights 232/241 used at 249; partner 298/300 (or 313/318, 327/332) used at 337/339; value row 474 used at 475
(at once). vision_attn_prep_nvfp4 adds a `d32x4t` position read (201) used at 222.

Registers: highest used about r80; plenty free.

Walk and findings:
1. All loads of the loop have addresses known at thread start (weights, partner, value row: `first = i - sublane`, i =
   lane and lane + 128). Issue them before the barrier at 159 or at the top of the iteration; the value row (474) today
   starts only after the keys are written. Size unmeasured, small (two iterations per thread, one group per head and
   token). Bit-exact.
2. Code and scale bytes are written by `d8u32` from 8 of 16 lanes; packing them into dwords and using one block store per
   16 columns would halve the messages' lanes. Small. Bit-exact.
3. vision_attn_prep_nvfp4 loads the token's position triple again in every iteration (line 201, address r38.7 = token
   times 16, set at line 133; used at 222). Load it once before the loop. One load a thread. Tiny, exact.
4. Larger idea (large, unmeasured): the query rows (16 KB a token) are written here and read once by the attention
   kernel; computing the norm and rotation inside attention would remove the traffic.

#### attn_prep_split_nvfp4, attn_prep_split8_nvfp4

Runs: query/key preparation for split NVFP4 caches (forks, prompt cache), `src/layers/split_kv.cpp:62-66,210-211`;
split8 takes eight query heads a group for prompts. Compiler output of the studio `.cl`; SIMD16, 128 registers,
256 B SLM, one barrier. Grid {heads/tile + kv, tokens}, group 128.
Read: split 1-495 of 495; split8 1-1795 of 1795; `.ze_info`, `attn_prep_split8_nvfp4.cl`.

Hot loop: none that is long. split: the block at 172-475 runs twice (lanes +128). split8: straight code, per half the eight
query heads one after another (e.g. 463-477 and the seven copies 508-765; second half 1183-1482).
Waits: split: weights issued early (79-90, good), row blocks waited at first use; partner blocks 228-243 waited at
247-249, the values row 365-366 at once. split8: heads' row blocks 127-143 are sent together (good); the partner
block of every head is sent and waited on the next line (466-467, 485-486, 498-499, 537-541, 575-579, 613-617,
651-655, 689-693 and again in the second half).
Registers: split8 partner section 447-779 never uses r46-r56, r60-r67, r74-r127 (82 registers).

Findings:

1. split8: the eight partner blocks are read one round trip at a time, twice a query group. Sending all eight first
   (16 registers, free) removes seven round trips of eight. Same bits. Per group and only on forked sessions; size
   unmeasured, expected small.
2. split: finding 1 of attn_prep_nvfp4 (partner loads could be issued before the barrier at 118) applies (406 of 488
   instructions are identical after register normalisation).
3. split8 lines 147-269: the eight 16-lane norm sums are dependent chains emitted head after head; interleaving them is
   possible. About 100 instructions once a group: not worth it.

#### Across the area

- Per-thread local ids are loaded by every kernel except attn_merge_q16_compact, qsa_score, qsa_score_e4m3 and
  qsa_score_e4m3_pair. A decode layer runs about four of these dispatches. The `tune-kernel` skill records 0.4 us a
  dispatch from computing the id instead (ple_accept); if the same held here it would be under 0.1 ms a token over all
  layers (estimate from that one number).
- No kernel in the area spills (`.ze_info`).
- The `.text.Intel_Symbol_Table_Void_Program.asm` files beside the four qsa_keys kernels are 22-line empty stubs.
- Every `.text.<kernel>.asm` was read, either line by line or through the named repeats in each section.

### qwen4-dense

Read-only review of the 28 folders in `shaders/qwen4/dense`. Nothing was built or run. Second round: every kernel the engine runs was read in full; where lines are repeats, the section names the `cmp.py` comparison that shows it (`work/qwen4-dense/cmp.py`: same instructions, register numbers and immediates aside). Timings are quoted from the studio READMEs and results files; everything else is marked "unmeasured" or "estimate". Line numbers are those of `shaders/qwen4/dense/<kernel>/.text.<kernel>.asm`. All findings keep the bits unless stated.

Decoding has two graphs, which decides what a decode kernel is worth: with an NVFP4 cache it is the width-1 prompt graph (`prompt.cpp:115-121`: `dense_q5k_row`, `q8_xmx_row`, `pack_decode`), with an f32 cache the per-token graph of `record.cpp` (`dense_q5k_gdn`, `dense_proj_q8`, `dense_bf16_decode`).

#### Claims of the first read that did not hold

Round one, where it was wrong or overstated:

1. `dense_q5k_prefill`, `{Atomic}` dpas macros, ranked third with 1.00-1.05x: the kernel alternates its two row sets on purpose, so a macro has to beat that order. Now "expect little".
2. `shared_down_verify`, `send.dc0` and surfaces: under 1 us a dispatch at best (the dispatch moves 1 MiB of weights).
3. "64-bit pointers and inline arguments" as a general gain for short dispatches (rank 2): only `q8_xmx_row` measured a gain (1.06-1.085x). The same change measured 0.975-0.80x on `dense_q5k_row` (`inline-surfaces`) and 0.98x on `gdn_rates`. It is a per-kernel trial, kept only for `q8_xmx_verify`.
4. `q8_xmx_a16`, two 512-token slices: not a new idea; its README already lists it with these numbers as "Not built".
5. `q8_xmx_row`: the README's loads-ahead test (0.986x) was on the 512-wide diagonal path only, not on the general path.
6. `dense_q6k_screened`, `dense_q5k_gdn` and others judged "from the README" or "structure only" in round one are now read; their sections replace the old ones.

#### Ranked findings

Ranked by what the engine could gain, with NVFP4 and prompts first. "Energy" items move less data or issue fewer instructions where the clock is set by memory.

| # | kernel | idea | why | expected size | effort | bit-exact |
|--:|---|---|---|---|---|---|
| 1 | dense_q6k_screened | **done 2026-12-27** (`204ae55b`): 8 vocabulary rows a thread | `studio/dense_q6k_screened/README.md` | 2.6x at 3-74 kept rows, 1.9x at 519 | done | yes |
| 2 | q8_xmx_verify | load two steps ahead (93 registers are free) | threads still wait for memory in every step | unmeasured; one step ahead gave 1.11-1.51x | medium | yes |
| 3 | dense_q5k_verify | send chunk 0's activations and the next header a block earlier | the two places where a load is waited soon after its send | unmeasured; may be part of the 6 % against `dense_q5k_row` | small-medium | yes |
| 4 | q16_pack | direct loads, byte regions instead of shift and move, a shift instead of the division | up to 65,536 threads a prompt chunk, about 60 of 230 instructions removable | unmeasured | small-medium | yes |
| 5 | dense_bf16_verify | next step's weights ahead; one transposed x load | every MTP verify pass; few threads wait on memory in turn | unmeasured | medium | yes |
| 6 | dense_bf16_decode | next chunk's six loads ahead | f32 decode; 128 rows take 0.021 ms against 0.008 of memory time | unmeasured; part may hide behind other projections | medium | yes |
| 7 | dense_q5k (MTP draft) | vector scale decode, 32-bit offsets, load ahead; add the engine's shapes to the studio | 390 instructions a block, a value at a time | unmeasured; tens of us a draft step at most | medium | yes |
| 8 | q8_xmx_verify | 64-bit pointers and inline arguments | about 190 dispatches of 18-22 us a round | estimate from `q8_xmx_row` (1.06-1.085x); may not transfer | medium | yes |
| 9 | dense_q5k_m8 | prefetch the next block | a memory round trip a block on the draft shapes | at most 1.13-1.18x of those dispatches, unmeasured | small | yes |
| 10 | dense_q5k_gdn_verify | eight rows a thread for 6-8 tokens | a variant exists, never used | about 1.02x, 1.08x, 1.23x at 6, 7, 8 tokens (derived); f32 n-gram/DFlash only | small-medium | yes |
| 11 | q8_xmx_a16 | two 512-token slices for 4,096 inputs | 8.9 MB of activations exceed the 8 MB L2 | 6 % of that shape, 0.3 % of a prompt (measured) | medium | yes |
| 12 | dense_proj_q8_m8 | 32-bit surface offsets; `shared_down_verify` for two shapes at 8 tokens | address work is twice the arithmetic | 1.06-1.09x of those two shapes (measured); offsets about 1.00x | small-medium | yes |
| 13 | f16_pack_tiled | convert into the payload; fuse into a verify up-mix | 40 instructions for 16; a dispatch and barrier a layer | about 0.2 % of an MTP round for the fusion (from the decode figure) | medium | yes |
| 14 | vision_embed | the `vec4` variant | 4 bytes a lane a message | 1.07-1.08x (measured), about 0.3 ms an image | small | yes |
| 15 | q16_pack | `rows1` when m <= 8 | shipped `rows2-staged` is slower there | 1.03-1.10x of 5-6 us dispatches (measured) | small | yes |
| 16 | q8_xmx_row, dense_bf16_prefill, pack_decode | shorter address and copy code; fuse shared gate + up + SiLU pack (`q8_xmx_row`) | instruction count | unmeasured, small; the fusion is large work | small-large | yes, if the sum order is kept |
| 17 | dense_q5k_row, dense_q5k_verify | compute the activation sums once instead of in every thread | half (row: 32 of 64) of the `dpas` repeat one value | energy; kernels are memory bound | medium | yes |
| 18 | dense_q5k_gdn, dense_q6k_head | more rows a thread, so x is read less often | 101 MB of x from cache against 17 MB of weights a layer (gdn) | energy only | medium | yes |

---

#### q8_xmx_a16
Runs: prompt chunks with more than a few live tokens (`prefill_record.cpp:56`): `ssm_out`, `attn_output`, `attn_q` and the small Q8_0 matrices times INT16 activations. SIMD8, 256 GRF, group 128, threads in pairs with `dpasw`; a thread does 16 tokens x 32 rows.

1. Read: 1-500 and 1144-1766 of 1766. Lines 501-1143 by proof: `cmp.py` 171-495 = 496-819 = 820-1143 (322 of 324 instructions equal; only `sync.allwr` token lists differ).
2. Hot loop: `Lloop` 168-1478, four 32-channel blocks a trip, about 1,310 instructions. A block: 8 moves to unpack the weight scales, 4 reload sends, 16 `dpasw.8x8`, 64 `shl` by 8, 64 `:d` to `:f` moves, 64 `mul` of the scales, 64 `mad` (two tiles of eight tokens). Store epilogue 1479-1763, one `cmp`/`jmpi` a token.
3. Waits: weights for the next block are sent at 384-391 and used about 125 instructions later; activations of blocks 2 and 3 are sent at 193-198, hundreds of instructions before use; the next scales at 1161-1171 are consumed at the next trip's block 0. Nothing is waited at once inside the loop.
4. Registers: r150-151 and r248-254 free. No second weight set fits (`two-panel-weights`, another layout of the same idea, was 0.985x).
5. Walk: the int32 high pass, `shl`, low pass is what keeps the sum exact before the one rounding. README: a copy with no float work runs at 0.99x, so the 320 or so instructions a block do not set the time; loads do (all loads free: at most 1.27x). Once a thread: 64 zeroing `mov`, negligible.

Findings:
- `studio/q8_xmx_a16/README.md` "At 1,024 tokens...": for 4,096 inputs, two 512-token dispatches (or slices on grid z, with a token offset) took 1.25 ms against 1.33 ms and read 33 MB against 44.9 MB; the README lists it "Not built", about 0.3 % of a prompt. An earlier grid-z build gave 1.02-1.03x there and 0.95-0.98x on `attn_q`, so slice only the 4,096-input matrices. Same bits.
- `.text...asm:173-180` and in every block: `mov r148:uw` then `mov :f r148:hf` can be one `mov (8|M0) r100:f r112.0<2;1,0>:hf` (the form `dense_q5k_row:105` uses): 4 of about 324 instructions a block. Instructions are not the limit here, so energy only.
- Nothing else: README tried 24 tokens a thread, cache settings, activation load order, per-panel waits, weights a panel earlier.

#### dense_q5k_prefill
Runs: prompt chunks, the Q5_K projections (QKV, gate, delta-net inputs): 64 tokens x 16 rows a thread, groups of 16 threads, SLM tiles with copy-ahead, `dpasw`, 256 GRF, SIMD8.

1. Read: 1-1612 of 1612. Lines 1-819, 1046-1245 and 1549-1612 read; token tiles 2-6 (758-1046) equal tile 1 (700-756) in 57 of 57 instructions and the store blocks 1230-1549 equal 1166-1229 in 64 of 64, by `work/qwen4-dense/cmp.py` (register numbers and immediates aside).
2. Hot loop: `Lstep` 249-1099, one 32-channel step a trip, k / 32 trips. Per trip: 2 weight loads (every 8th also 4 header loads), 2 activation loads from memory, about 46 SLM loads and 2 SLM stores, 1 barrier; about 225 decode instructions for the two sets of rows, then 8 token tiles of about 57 (8 `dpasw`, 16 `mad`, 1 `add`, 5 address adds).
3. Waits: activations copy ahead (330-334, used a step later). Weight nibbles 311/318 are used at 382/497, about 60 and 170 instructions on. SLM tiles are loaded while the tile before is multiplied, except the first of a step (622-636, waited at 637).
4. Registers: the loop uses nearly all 256.
5. Walk: decode and products are what the README's part-removal tests measured; the matrix units set the pace (about 82 % busy), and half the `dpas` compute the rounding errors, which the bits need. Once a thread: 128 `mov` of zeros (78-205; 64 at 16 lanes would do) and 64 stores with 8 scalar instructions each (1100-1610); both are about 1 % of a thread's instructions.

Findings:
- `.text...asm:638-641, 651-654` and their copies: a `dpas` macro (`{Atomic}`) for the value and error products has no variant here (`studio/dense_q5k_prefill/variants`). The kernel alternates the two row sets on purpose so that no product waits for the one it adds to, which a macro would have to beat. `dense_q5k_row` measured the macro at 1.00-1.02x. Unmeasured; expect little.
- Nothing else. The README tried weight prefetch, store cache settings, grid order, staggered starts and more row sets a thread; none gained.

#### dense_q5k_row
Runs: DeltaNet Q, K, V and gate projection when a pass has one live token, that is decoding with an NVFP4 cache (`prefill_record.cpp:233-234`, `prompt.cpp:115-121`), 12,288 x 2,048 Q5_K, one row a lane, matrix units. SIMD8, 128 GRF, group 32.

1. Read: 1-340 and 693-1114 of 1114. Lines 341-692 by proof: `cmp.py` 80-202 = 327-443 (115 equal, two `sync.allwr` tokens differ), 203-326 = 444-567 (123 of 123), 327-443 = 568-692 (the only extra lines, 587-594, are the fifth-bit merge also read at 712-719). Immediates that differ: `ror` 28..31, 0..3 by group, field shifts.
2. Hot loop: `Lloop` 69-1108, one 176-byte block a row (256 channels) in eight groups of 32 channels, about 130 instructions a group: 4 activation loads of 32 B, 4 `dpas.8x1` with a matrix of ones (sum of x), 9-17 header instructions, about 72 weight-decode instructions, 4 `dpas.8x1`, 2 `mad`. 8 trips, 1,536 threads at 12,288 rows.
3. Waits: activations of the next group are loaded while this one runs (88-91 used at 205). Panels 0-2 of the next block are loaded at 836-838 and used about 250 instructions later; header, fifth bits and last panel at 1044-1046, used about 70 later. None is waited at once.
4. Registers: r88-r95 free; a second block (48 registers) does not fit.
5. Walk: header and decode are per lane (different rows), not uniform. The activation-sum `dpas` give every lane, and every thread, the same value. Group 4 rotates by 0 (8 `ror`, around line 620) and group 0 shifts by 0 (97-98). `and 0x10101010` cannot fold into the `bfn`: `mul 257` needs bytes of 31 or less, or it carries. Once a thread: a surface-handle load and setup (README: removing the load was slower).

Findings:
- `.text...asm:82-85` and the same four in every group: 32 of the 64 `dpas` a block compute the sum of the activations, identical in all 1,536 threads. Run those `dpas` once, in a step that already visits every value (at one token `hc_up_mix_gdn_decode` writes `x16`), and load 64 floats here. Same instruction, so same bits. The kernel is at 98 % of the memory limit (README, 68.1 GB/s), so this saves energy, not time.
- Group 4's eight `ror` by 0 can become the `and` itself, and lines 97-98 can go: 10 of about 1,000 instructions a block. Trivial.
- README: pairs, `dpas.8x1`, FP16 add at 16 lanes, `bfe`, `dpas` macro, cache bits and 64-row groups tried. Nothing else found.

#### dense_q5k_verify
Runs: MTP check with an `nvfp4` cache, 2-8 tokens, Q, K, V and gate projections of the delta-net layers (12,288 rows of 2,048). Matrix units, lane = output row, 8 rows a thread, group 32, 256 GRF, EU fusion on.

1. Read: 1-1342 of 1342. Lines 1-479, 815-1074 and 1205-1342 read; 480-814 and 1075-1206 are the same instruction sequences as chunks read (`work/qwen4-dense/cmp.py`: 520-666 equals 233-379 in 146 of 146; 380-519 equals 87-232 except two wait lines; 667-814 is 380-519 plus the eight high-bit instructions 686-693 that 834-841 also has; 986-1133 and 1134-1206 match 815-969 apart from wait and high-nibble lines and the loads).
2. Hot loop: `Lloop` 76-1298, one 256-channel block a trip, 8 chunks of 32 channels. Per chunk: 4 activation loads of 256 B (value and error), 4 `dpas` with a matrix of ones (the sum of x) and 8 `add`, about 60 decode instructions, 4 product `dpas`, 16 `mad`. Weights 176 B a row and trip, 1,408 B a thread.
3. Waits: chunks 1-7 use activations sent one chunk earlier. Chunk 0's are sent at the loop top (81-84) and used four lines later (88-89): waited at once, every block. The next block's header, fifth bits and last panel (1219-1221) are used about 100 instructions later (101, 104); panels 0-2 (981-983) further ahead.
4. Registers: r177-r255 are unused (only r176 holds an address).
5. Walk: decode and products are needed. The four ones-`dpas` give the same sum in all lanes and in every thread of the dispatch. `sync.allrd` after each set of sends waits for the address registers that the next line advances. Epilogue: up to 8 stores of 32 B, once a thread.

Findings:
- `.text...asm:81-88`: send chunk 0's activations at the end of the block before (under the same predicate as 976-983, into r64-r95, which are free by then). Seven waits a thread go away; may be part of the unexplained 6 % against `dense_q5k_row` (README). Unmeasured; same bits.
- `.text...asm:1210-1221`: load the next header, fifth bits and last panel with panels 0-2 into a second set (20 free registers, r180-r199) and copy or alternate. They have the shortest distance to use of all loads. Unmeasured.
- `.text...asm:89-92` and in every chunk: half of the `dpas` of a chunk compute sum(x), identical for every thread. Computed once per dispatch with the same instructions (8 scalars a chunk, 2 KiB) and read as a `<0;1,0>` `mad` source, they cost one small load a chunk instead of 4 `dpas` and 8 `add`. Needs a step before the dispatch or one thread per group and SLM. The kernel is memory bound (61-62 GB/s), so this is probably energy only; unmeasured. Same bits if the sums are added the same way.
- `.text...asm:85, 99` and per chunk: give the next addresses their own registers and drop the `sync.allrd`. Small, unmeasured.
- Tried, no gain: `products-before-sums`, `dpas` macros and alternation, pairs of threads (shipped, 1.02x), README.

#### dense_q5k_gdn
Runs: one-token decoding with an f32 KV cache, the delta net's input projections in all 30 layers: 64 Q8_0 rows and 12,288 Q5_K rows of width 2,048; group 64, 256 GRF, SIMD8, one output row a thread.

1. Read: 1-694 of 694 (685-694 are `illegal` padding).
2. Hot loop: `Lblock` 71-490, 4 trips a row, two 256-channel blocks a trip. Per trip: 20 load sends (12 transposed weight loads of 16-32 bytes, 8 gathers of 256 bytes of x), about 190 arithmetic and move instructions a block, 16 address `add` (8 a block), 4 dependent `add` into r20 a block. 1,408 weight bytes and 4 KiB of x a trip per thread. 12,288 threads.
3. Waits: everything is loaded ahead. Odd weights 72-77 are used at 314; x for the odd block 91-94 at 418; the next even block 294-312 at 81/95 after the whole odd block. No load is waited at once.
4. Registers: r70-r71, r78-r79, r120-r127, r176-r179 and r191-r254 are unused in the loop (about 80).
5. Walk: dequantising `mad` and dot `mad` cannot fuse without changing bits; the gathers of x give the lane-transposed layout the decode uses, a block load would need a transpose; four independent `acc` chains, four fixed-order adds. Setup: line 23 and line 24 compute the same value (row mod 8 times 32) into r183 and r184. Rates path `Lpanels` 529-666 waits its loads at once and has 16 scalar scale moves (544-559), but runs for 64 rows of 12,352.

Findings:
- No speed left: the studio README measured the kernel level with a loop that only reads its weights (70.5-71.2 GB/s against 70.5). The items below are energy only (README: arithmetic and x reads together cost at most about 53 mJ a token).
- `.text...asm:65-68, 91-94, 309-312`: every thread reads all 8 KiB of x, about 101 MB of cache reads a layer against 17.3 MB of weights. Two rows a thread halves that; registers allow it (point 4). README: not built because it cannot gain speed. Size in energy unmeasured. Same bits.
- `.text...asm:82-89, 300-307`: eight `add (8)` can be four `add (16)` (r4-r11 are consecutive). Front-end work only; unmeasured, small.
- `.text...asm:131-153, 177-199, 390-412`: bytes 1-3 take a byte move and then a conversion (24 moves a block), byte 0 converts in one (169). If the EU takes `mov :f <- r.1<4;1,0>:ub` directly, these halve. It may be a region restriction; needs an opcode probe. Energy only.
- Lines 23/24 duplicate value and lines 544-559 (one `mov (16|M0) :f <- <1;2,0>:hf` would do): trivial, not worth a change of their own.

#### dense_q5k_gdn_verify
Runs: f32-KV MTP / DFlash 2 / n-gram checks, QKV+gate of each delta-net layer (12,288 rows x 2,048), 1-8 tokens; grid `(n+15)/16`, group 128, SIMD8, 128 GRF, one row a thread.

1. Read: 1-310 line by line; 302-817 is the same sequence as `dense_q5k_m8` 298-861 (read there), shown by `work/qwen4-dense/cmp.py` over both files: 414 instructions equal, the only differences are the x loads (4 sends of 16 lanes here, 8 of 8 lanes there) and scoreboard tokens. `studio/dense_q5k_gdn_verify/README.md` read.
2. Hot loop: `L1256` 69-666, one block a trip. Weights 3 sends of 16 lanes (192 B), decode 105-248 (about 140 instructions), per token 4 x sends and 40 float instructions.
3. Waits: weights sent 86-88, waited at 102 and 133; x one token ahead (254-261, 307-314).
4. Registers: all in use (two token sets of x, 32 unpacked weight registers).
5. Walk: as `dense_q5k_m8`; the address steps are already 16 lanes wide.

Findings:
- Eight rows a thread for 6-8 tokens: `studio/dense_q5k_prefill/compare/interleaved-32/dense_q5k_m8-eight-rows` reads this weight order. `studio/dense_q5k_prefill/README.md:159-161` measured, against the old one-row kernel, 1.01x, 1.04x, 1.02x for this kernel's loop and 1.03x, 1.12x, 1.25x for eight rows at 6, 7, 8 tokens; the quotient (about 1.02x, 1.08x, 1.23x) is derived, not measured head to head. It would be a second kernel picked at m >= 6 (DFlash 2 / n-gram only; MTP has at most 5). The variant is older than the missing-wait fix (the gdn_verify README warns that older variants may have the gap), so it needs the six waits and the stress test first.
- `weights-ahead` was measured on this loop: 0.98-1.00x. Nothing to gain from loading the next block early at this shape.

#### dense_q5k_m8
Runs: MTP draft `eh_proj` (2,048 x 4,096) and draft cache (`mtp_cache.cpp`, `attn.cpp` `record_cache`), 1-8 tokens; grid `(n+15)/16`, group 128, SIMD8, 128 GRF, one output row a thread.

1. Read: 1-389 and 663-861 line by line; 390-662 are token blocks 2-6, shown equal to blocks 0 and 1 (and 363-421 to 424-662) by `work/qwen4-dense/cmp.py`: they differ only in scoreboard tokens, labels and the flag a jump tests. `.ze_info` and `studio/dense_q5k_m8/README.md` read.
2. Hot loop: `L1256` 66-710, one Q5_K block of 256 weights a trip (8 trips at k = 2,048). Weights 3 sends (176 B); decode 93-236, about 140 instructions (32 of them the scale `mad`); each token 8 x sends of `d32x4` (1 KiB), 8 address adds, 40 float instructions.
3. Waits: the 3 weight sends (70-72) are waited about 20 to 50 instructions later (90, 111, 121), so each block costs a memory round trip. x of token 0 is sent before the decode (82-89) and x of token t+1 before the dot of token t (242-257, 303-318): both are covered.
4. Registers: all 128 are in use in the loop (x of two tokens takes 64, the unpacked weights 32); there is no room for a second set of weight bytes (6 registers) without moving the 8 x address registers into recomputation.
5. Walk: the byte gather and `:ub` to `:f` pairs are needed (bytes 1-3 cannot be converted in place). The sync points at 120, 127, 136, 145, 170, 195, 204 are the fix of the missing-wait bug (README) and stay. Setup: flag bits for the token count once, 8 sum clears. Epilogue about 12 instructions a token.

Findings:
- `.text...asm:66-90`: nothing of block b+1 is in flight. A cache prefetch of the next block's 176 bytes (a load with no destination, so no registers) after line 89 removes the round trip of lines 90-121. Not in the README's "Tried" list. `weights-ahead` on the same loop at 12,288 rows gave 0.98-1.00x (`studio/dense_q5k_gdn_verify/README.md`), so expect nothing where memory sets the pace; the draft shapes are small (two waves of threads), where it was not tried. Upper bound from the README figures: 62.8 GB/s (`eh_proj`, 4 tokens) and 60.3 GB/s (draft cache, 4 tokens) against about 71, so at most 1.13-1.18x; unmeasured, and `dense_q5k_prefill` found nothing from weight prefetch in a different kernel. Same bits.
- Eight rows a thread and a reordered draft weight layout: only from 6 tokens on (README), MTP has at most 5. No.

#### dense_q5k
Runs: the plain Q5_K matrix-vector (`qwen4_ze_dense`), used by the engine for the MTP block's hyper-connection (`src/layers/hc.cpp:60-68`: down product, about 260 rows of 8,192; up product, 8,192 rows of 256) and by tests. 128 GRF, SIMD8, one row a thread, group 128.

1. Read: 1-489 of 489 (477-489 are padding).
2. Hot loop: `L536` 53-446, one 256-channel block a trip (176 weight bytes, 1 KiB of x). 11 load sends; about 390 instructions, of them about 40 of 64-bit address work (67-124), about 80 scalar operations that decode the 8 scales and minimums (128-162 and scattered to 391), the rest nibble unpack and 32+32 `mad`. 32 trips for the down product, 1 for the up product.
3. Waits: header send 66 (used 128), x sends 78-129 (first use 233), fifth bits 106 (165), nibbles 109 (167). All are sent and consumed within one trip; nothing is loaded for the next block.
4. Registers: the loop uses nearly all of the 128 (r2-r127); a load ahead needs 256 GRF.
5. Walk: the bit unpack and `mad` chains are needed; the addition order (acc pairs, then the 4-2-1 lane reduction) fixes the bits. The scale decode is done a value at a time; `dense_q5k_gdn` does the same in 16 instructions (its lines 98-113). Addresses are a64 per lane; the other dense kernels use 32-bit surface offsets.

Findings:
- `.text...asm:128-162, 203-391`: take `dense_q5k_gdn`'s vector decode of scales and minimums: about 60 fewer instructions of about 390 a block, same operations on each value, same bits. Unmeasured; the studio case is near the memory limit (14.5 ms for 1 GB, 69 GB/s).
- `.text...asm:67-124`: 32-bit surface offsets for x instead of 40 address instructions a block. Unmeasured. Needs the bindless form in `dense.cpp`/test arguments.
- The down product has about 260 threads of 32 blocks each, fewer threads than the GPU holds, and each block waits for its own loads. Load one block ahead (256 GRF). The studio's `grf256` variant alone measured 1.032x (`studio/dense_q5k/results/1g.jsonl`), on a 1 GB case that is not the engine's shape; the engine shape needs its own case. Unmeasured; the whole product is about 1.5 MB of weights, so tens of microseconds a draft step at most.
- The studio case (`bench/1g.yaml`, 355,312 rows of 4,096) matches neither engine shape: add cases for 260 x 8,192 and 8,192 x 256 before judging any change.

#### dense_q6k_screened
Runs: MTP draft head, greedy (`src/layers/screen.cpp:133`, on by default): a dispatch over the whole vocabulary, one SIMD8 thread a row; rows within 5 logits of the 2-bit screen's best are scored, every other row gets -inf. 128 GRF, group 128.

1. Read: 1-391 of 391 (378-391 are padding), and `studio/dense_q6k_screened/dense_q6k_screened.cl`.
2. Hot path: the skip path, lines 2-57 and 373-377: the thread payload load, three scalar loads (`best[0]` 18, `screen[pick]` 33, `screen[row]` 35; the first two are the same for every thread), one 4-byte store of -inf (53), end. Scored rows run `L1016` 89-344, 8 blocks of 256 values, about 250 instructions a block.
3. Waits: the three loads are waited at once (19, 36, 38). In the scoring loop every load is consumed in the trip that sends it.
4. Registers: not the limit on the skip path; the scoring loop uses nearly all of the 128.
5. Walk: skip path: every step is needed per thread but not per row. Scoring loop: 8 x-gathers a block with about 60 instructions of a64 address work (90-160), no load ahead; it only runs for kept rows.

Findings:
- `.text...asm:10-57`: test 8 rows a thread, lane per row: one 32-byte load of `screen`, one compare, one 8-lane masked store of -inf; then score the kept rows of the eight one after another with the existing loop. About 248,000 threads become about 31,000, and 3 of 4 messages a row go away. Kept rows that cluster serialise in one thread, which is the risk. Unmeasured: there is no studio case. Proof: a case with a real screen buffer, then the MTP draft time in `zero bench`. Same bits (scoring code unchanged).
- `.text...asm:90-160`: 32-bit surface offsets for x instead of a64 addresses. Only kept rows run it; small.

#### dense_q6k_head
Runs: the vocabulary head of one-token decoding (`head.cpp:40-51`), about 248,000 rows x 2,048 Q6_K, one row a thread, group 64. SIMD8, 256 GRF.

1. Read: 1-463 of 463 (453-463 are padding), `.ze_info`, bench, results. No README.
2. Hot loop: `Lblock` 42-432, four trips of two 212-byte blocks (512 weights): 16 gather sends of x (8 KB, the same in every thread), 8 weight sends; per block about 17 instructions to build signed 6-bit codes, 4 scale shifts, 4 scale converts and 4 `mul`, 28 `mov` to get bytes into FP32 lanes, 16 `mul`/`mad`, 4 chained `mad`.
3. Waits: block 1's weights and the first half of x are sent at 43-58 and waited at 61, once a trip; block 2's weights overlap block 1's work.
4. Registers: r112-r127 and r160-r254 free; all of x (64 registers) could stay resident.
5. Walk: per lane values differ; 12 of the 28 byte moves are two-step (`mov :ub` then `mov :f` from `:b`, lines 112-123 and 132-143) where byte 0 needs one (124-127).

Findings:
- At the memory limit: 1 GB of weights in 13.9 ms, about 72 GB/s (`studio/dense_q6k_head/results/1g.jsonl`); `ocloc-grf128` 0.979x. No instruction change makes it faster.
- Energy only: every thread reads all 8 KB of x again from cache. Keeping x in free registers over several rows a thread would divide those sends; it changes the group and the best-score update. Unmeasured.
- Energy only, needs an opcode probe: `.text...asm:112-143`, a one-step `:b` to `:f` from byte offsets 1-3 would drop 12 of about 90 instructions a block.

#### dense_q6k
The head's fallback only (`head.cpp:51`); this model takes `dense_q6k_head` (`head.cpp:39-40`: width 2,048, vocabulary divisible by 8). No other caller passes a Q6_K matrix (`hc.cpp:64,67` pass Q5_K). Not run. Read all the same: 1-362 of 362. No findings recorded.

#### q8_xmx_row
Runs: one-token decode with packed trunk, every Q8_0 projection; grid `ceil(n / group_rows)`, group 32 (4 threads, EU fusion off), 128 GRF, SIMD8; one output row a thread, and a second path with eight rows a thread for the shared expert's down projection (512 x 2,048).

1. Read: 1-388 of 388.
2. Hot loop: general path `Lloop` 84-236, two panels of 256 channels a trip. Per panel: 6 load sends (activations 1 KiB as INT16, their scales, weights 256 B, weight scales), 2 `dpas.8x8`, 8 `shl`, 8 scalar `mov` of the diagonal, 8 dependent scalar `mad`, 1 `mul`, about 35 instructions of 64-bit address work. 8 panels at k = 2,048. Diagonal path `Dloop` 279-375: 64 channels a step, 9 sends, 4 `dpas.8x1`, 8 steps.
3. Waits: general path loads one panel ahead (sends 117-122 / 193-198, used 100+ instructions later); the first panel waits at once. Diagonal path: sends 320-328 are waited at once (330, 347).
4. Registers (general path): r48-r49, r52-r55 and r102-r123 are unused in the loop (about 28); a further register set needs about 26.
5. Walk: the 8 scalar `mad` keep the addition order and fused rounding; they cannot be merged without changing bits. The address of every per-lane load is rebuilt from offset plus base pointer (5 instructions per 8 lanes); keeping the 64-bit addresses and adding the stride would take 2. `send.dc0` (47, 256) only for y's pointer, waited at the store.

Findings:
- `.text...asm:93-116, 169-192`: running 64-bit addresses instead of offset plus base each panel: about 12 fewer instructions of about 70 a panel. At the memory limit on large shapes; unmeasured, small on the others. Same bits.
- A third register set (load two panels ahead) for the 61 GB/s shapes (2,048 x 512). Fits only just in r52-r55 and r102-r123, or needs 256 GRF. See the finding for `q8_xmx_verify`; unmeasured, not built. The README's loads-ahead test (0.986x) was on the 512-wide diagonal path.
- README "Not tried": fusing the shared expert's gate and up projections with the SiLU pack (`q16_pack`), which saves two dispatches and barriers a layer. Unmeasured; the row maximum for the scale spans all rows, so it needs a second step.

#### q8_xmx_verify
Runs: packed (NVFP4/vision) MTP check, 2-8 tokens, every Q8_0 projection; grid `(n+31)/32`, group 32 (4 threads, EU fusion off), 256 GRF, SIMD8, 8 rows a thread.

1. Read: 1-350 of 350, plus `.ze_info` and `studio/q8_xmx_verify/README.md`.
2. Hot loop: `Lloop` 83-304, two steps of 64 channels a round (16 rounds at k = 2,048... 32 steps). Per step: 6 load sends (activations 1 KiB, weights 512 B, both scale sets), 4 `dpas.8x8`, 16 `shl`, 16 `:d` to `:f` moves, 2 scale picks, 16 `mul`, 16 `mad`, about 14 address instructions, `sync.allrd` on the six sends.
3. Waits: loads for the next step are sent before this step's work (85-90 for the B registers, 196-201 for the A registers), so load-to-use is one step (about 90 instructions); the first step's loads (62-67) are waited at once.
4. Registers: r109-r125 and r180-r255 are never used: 93 free registers. One more register set needs about 51 (16 weights, 32 activations, 2 token scales, 1 weight scale).
5. Walk: `sync.allrd` after the sends (91, 202) only guards the address registers, cheap. `shl` by 8 and the `:d` to `:f` moves could each be 8 instructions of 16 lanes instead of 16 of 8. The scale `mul` changes with every token and lane, needed. Setup: `send.dc0` (8) plus 4 surfaces, 8 sum clears. Epilogue: up to 8 stores of 32 B, each behind a `cmp`/`jmpi`.

Findings:
- `.text...asm:83-304`: load two steps ahead instead of one, with a third register set in r180-r230. The README shows what one step ahead did (1.11x at 2,048 x 512, 1.49-1.51x at 2,048 x 128, 1.16x at 4,096 x 2,048) and explains why: up to 512 rows every thread waits for memory in each of its steps. A step of work (about 90 instructions) does not cover a memory round trip, so part of the wait is probably still there. Not among `variants/`. Same bits. Unmeasured. Proof: the `q8_xmx_verify` bench shapes.
- `.text...asm:8`: `send.dc0` and surfaces, five arguments. `studio/q8_xmx_row/README.md` measured 1.059-1.085x at 18-20 us for 64-bit pointers plus inline arguments; this kernel's small shapes take 18-22 us. About 190 such dispatches a round (estimate).
- `.text...asm:116-123, 137-144, 156-163, 174-181` (and the B copy): `(16|M0)` `shl` and `mov` over register pairs halve 64 instructions a step to 32. Same bits, unmeasured, probably small since the matrix unit runs beside the EU.

#### shared_down_verify
Runs: unpacked (f32) MTP / n-gram check, shared expert down (k = 512, n = 2,048, m = 2..8), once per layer (`verify_record_experts.cpp:52-55`). SIMD8, 256 GRF, group 64 (32 rows), so 512 threads.

1. Read: 1-1861 of 1861, plus `.ze_info`.
2. Hot loop: `Lstep` 92-1607, one pass per 256 inputs (2 steps at k = 512). Two "pieces" (121-857, 858-1605), each: unpack 112 `mov` (122-234), 2 address adds, 2 weight sends, then per token 2 x sends + 68 float instructions (64 `mul`/`mad` in `acc0..3`, 4 `mad` into the sums). Per thread per step: 1 KiB weights, 128 B scales, m KiB of x.
3. Waits: weights sent 89-90 / 239-240 / 987-988, first used after `sync` at 121, 178, 869, 926 (one piece ahead, except the first piece of a thread, waited at once). Scales sent 91 / 110, waited 95 (one step ahead; at once on the first step). x of token t sent in the block of token t-1 (117-118, 247-248, ...), used after the `sync` one token block later. No load in the steady loop is waited at once.
4. Registers: r152-r159 and r224-r254 unused.
5. Walk: unpack is 7 moves per weight GRF (3 byte gathers into a temporary place, 4 `:b` to `:f` converts), 112 per piece against 68 x m float instructions, so at m = 2 the moves are nearly half of the instructions. Address work per token block is 2 `add` + `cmp` (242-248): nothing. 32 sum clears (56-87) once a thread. The `jmpi` conditions are the token count, uniform over the thread group. Epilogue 24 instructions a token (1610-1638), fine.

Findings:
- `.text...asm:56-91`: the two first weight sends and the scale send (89-91) stand behind 32 sum clears; their addresses are ready at line 55. Move 89-91 above line 56: the first piece waits about 32 instructions less. Once a thread of 2 steps; unmeasured, small. Proof: studio A/B, same bits.
- `.text...asm:122-234, 870-982`: the 3+4 move unpack per GRF could be 2+4 (split even and odd bytes into words with one `mov (16) :w <- :b<2;1,0>` and one `asr (16) :w 8`, then `:w` to `:f`), if the region rules allow the `:w` to `:f` move from the odd word. Needs a probe first. About 14 % of the unpack moves; the kernel is near the memory limit, so unmeasured and probably small.
- `.text...asm:14-17`: `send.dc0` for the cross-thread data and four bindless surfaces, as `q8_xmx_row` had before its pointer change (`studio/q8_xmx_row/README.md`: 1.059-1.085x at 18-20 us). Here the dispatch is 1 MiB of weights (at least 15 us); estimate under 1 us a dispatch.

#### dense_proj_q8
Runs: f32-KV decode, attention projections and shared expert gate/up/down, one token; grid `(rows+15)/16`, group 128, SIMD16, 128 GRF, two output rows a thread.

1. Read: 1-376 of 376, plus `.ze_info`.
2. Hot loop: `L552` 77-301, 16 panels of 16 inputs a trip (8 trips at k = 2,048). Sends: 4 x `float4`, 2 weight `uint4`, 2 scale dwords (8). About 33 `mul`/`mad`, about 70 sign-extend and convert moves and shifts, about 55 instructions of 64-bit address work (78-171). 512 B of weights and 1 KiB of x a trip.
3. Waits: every load is sent (116-170) and used in the same trip; the first use is line 168 (`$1.dst`), about 50 instructions after the send. Nothing is loaded ahead.
4. Registers: the two rows' weights, floats and x fill most of 128 GRF; no room for a second trip.
5. Walk: address work is rebuilt from the lane's panel number every trip (`shl`, `addc`, `add3`, `add`, per load); running per-lane addresses would replace about 40 instructions with about 10. Scale dwords: 16 lanes gather 4 distinct dwords. Row reduction (304-350) is 31 scalar instructions per row, once a thread. The row jump uses `goto`/`join` on purpose (line 31).

Findings: nothing that is likely to show. 70.2-70.6 GB/s on the large shapes, 65 GB/s on 2,048 x 512 and 512 x 2,048 (earlier README figures); load-ahead was tried (0.955-1.001x). The address work at 78-171 could be shortened (running pointers or 32-bit surface offsets), unmeasured, expect nothing at the memory limit.

#### dense_proj_q8_m8
Runs: unpacked (f32) MTP / DFlash 2 / n-gram check, all Q8_0 projections except shared down, 2-8 tokens (`verify_record.cpp` `project`). SIMD16, 128 GRF, one row a thread.

1. Read: 1-390 and 624-802 line by line; token blocks 4-7 (397-623) are copies of token 3 (339-396), shown by `work/qwen4-dense/cmp.py` (differences: scoreboard tokens, `{I@n}` counts, which flag the final jump tests). `.ze_info` and `studio/dense_proj_q8_m8/README.md` read.
2. Hot loop: `L1328` 103-631, 16 panels a trip (8 trips at k = 2,048). Trip head: weights 1 send, scales 1, x of token 0 4 sends, 28 unpack moves (169-211). Each further token: 4 x sends, about 30 address instructions (224-260), 17 `mul`/`mad`, 2 flag moves and a jump.
3. Waits: token 0's loads are waited after about 40 instructions (169). Every later token waits its x loads at once: sends 238-261, first use 262 (`{$7.dst}`); the same at 296-320, 354-378 and so on.
4. Registers: r108-r111, r113-r115 and r124-r126 are free in the loop. Not enough to hold a second token's x (32 registers).
5. Walk: the wait per token cannot be removed in 128 GRF; 256 GRF variants (`simd8-two-rows-ahead`, 0.90-1.046x) were tried. Address work outweighs the arithmetic of a token block two to one; `short-addresses` halved it (1.07-1.12x on 512 x 2,048 at 8 tokens, 1.00-1.02x elsewhere, 0.97x at 2 tokens).

Findings:
- `.text...asm:224-260` (and each token block): x is addressed with 64-bit per-lane gathers. With the x buffer as a surface (32-bit offsets, as `shared_down_verify` does) a token block needs about 4 address instructions instead of about 30. Same bits. Expected: no more than the `short-addresses` figures for 2-5 tokens, that is about 1.00x; possibly 1.05-1.1x at 8 tokens. Unmeasured.
- `simd8-four-rows` (shipped as `shared_down_verify`, takes k and n) measured 1.09x on 2,048 x 8,192 and 1.06x on 2,048 x 512 (channels x rows) at 8 tokens, 1.00x or less at 6 and below, 0.73-0.89x on 4,096 x 2,048 (README:20-25). The host could pick it for those two shapes at m = 8. Nothing for MTP's 2-5 tokens. Why it is slow at 4,096 channels is open.

#### dense_bf16_prefill
Runs: prompt chunks, BF16 matrix times FP32 activations: engram key (8,192 rows) and value (2,048), index keys (128) and queries (512) of the attention layers. 8 rows x 4 tokens a thread, 128 GRF, SIMD8, group 64.

1. Read: 1-778 of 778 (763-778 are padding).
2. Hot loop: `LLoop` 148-488, one 64-value step a trip, k / 64 = 32 trips. Per trip: 8 weight loads and 4 value loads of 128 B, 256 `mad` with the packed BF16 word as operand, about 50 scalar address instructions (158-204, 339-353), 3 loop instructions.
3. Waits: values are loaded a step ahead (239, 272, 305, 338 for the second half; 386-485 under f1.0). The weights of a step are sent at its top (150-157) and first used at 207, about 55 dependent address instructions later: not loaded ahead.
4. Registers: none free (r2-r14 addresses, r15-r62 data, r63-r126 sums).
5. Walk: the `mad`s are the work, four apart per sum and 16 instructions between dependent ones. Each 64-bit pointer step is `addc`, `mov`, `add` with carry through `acc0` (12 pointers). Once a thread: 64 `mov` of zeros, and a reduction of about 160 instructions that copies 4-lane pieces with `mov` before adding (512-658) although the `add` could read those regions itself.

Findings:
- `.text...asm:150-157`: prefetch the next step's eight weight blocks to L2/L3 after the current loads (no registers needed). No such variant among the 42 in the studio; the same idea gained nothing on `dense_q5k_prefill`, whose limit is the matrix unit, not this one's. Unmeasured; same bits.
- `.text...asm:158-204`: bind the weights as a surface and step 32-bit offsets: one `add` a row instead of three dependent instructions, about 24 of about 320 instructions a trip. Unmeasured.
- `.text...asm:504-658`: add from the `<4;2,1>` and `<2;1,0>` regions directly instead of moving first; about 60 instructions once a thread against about 10,000 in the loop. Same addition order. Under 1 %.
- README: 256 registers and more rows a thread lose; pointers already move while loads are under way.

#### dense_bf16_verify
Runs: every MTP verify pass: the engram layer's key and value projections and each layer's indexer projections (`verify_record.cpp:36-37`, `verify_record_mix.cpp:82-84`). BF16 rows x FP32 activations, m = 1 to 8 tokens; 128 GRF, SIMD8, two rows a thread, group 128.

1. Read: 1-855 of 855 (840-855 are padding).
2. Hot loop: `L1592` 129-484, one 64-channel step a trip. Per trip: 2 weight loads of 128 B, 16 `shl`/`and` that widen BF16 (167-184), then per token a `goto` block: 4 gathers of 64 B of x, about 13 address instructions, 16 `mad` (8 per row). At m = 8 about 250 instructions a trip; k / 64 = 32 trips.
3. Waits: token 0's x sends (154-168) are used about 30 instructions later (185), tokens 1-7's about 14 later (212 to 226). The weight loads 138-139 are used at 167. Nothing is loaded for the next trip.
4. Registers: in the loop r96-r126 are unused (they only hold the epilogue's sums), so about 30 are free: room for the next step's weights (8).
5. Walk: the zeroing at 98-113 and 52-67 runs once. Widening is needed only because `mad` reads the converted pair; x comes as `d32x2` gathers so that lane l holds channels 2l and 2l+1, the order of the packed BF16 words. Addition order per lane is fixed. Epilogue: each token stores row 0 and row 1 with two 4-byte sends (509, 533, ...) although the two are adjacent in y.

Findings:
- `.text...asm:138-139, 476-484`: load the next step's weights one trip ahead into the free r96-r103. Helps most where the dispatch has few threads (index_k: `iw` rows, each thread 32 trips that wait on memory in turn). Unmeasured; same bits.
- `.text...asm:150-168, 205-225`: replace the 4 gathers a token by one transposed `d32x64` load and read the even and odd channels with a `<8;2>` source region in the `mad`. Removes about 11 instructions and 3 sends a token. The region on `mad`'s first operands needs a trial assembly and test; unmeasured. Same operations, same bits.
- `.text...asm:167-184`: BF16 mixed-mode `mad` (`w:bf` source with stride 2) would remove the 16 widening instructions a trip. Whether the Arc 140T takes a strided BF source in `mad` needs a probe (`studio/_opcodes`). BF16 to FP32 is exact, so same bits.
- Epilogue: one `d32x2` store per token for the two adjacent rows (8 sends a thread fewer). Once a thread; small, unmeasured.
- The studio's case is 1 GiB of weights (memory bound, 63 GB/s shipped; `rows4` 0.99x, `rows4-grf256` 0.65x). None of the above can show there; add a case of the engine's shapes (rows = `iw`, `iq`, engram width) first.

#### q16_pack
Runs: packs a prompt chunk or MTP verify pass as INT16 for the matrix kernels (`prefill_record.cpp:42-44`), 2,048 or 4,096 channels, or 512 with SiLU. SIMD8, 128 GRF, group 128. One thread does two token rows of 32 channels, once, with no loop, so 1,024 x 4,096 is 65,536 threads and every instruction is per 64 values.

1. Read: 1-316 of 316 (301-315 are padding), `.ze_info`, `studio/q16_pack/q16_pack.cl`, README.
2. Hot path: 22-299. Argument loads 9-17; a float-reciprocal division and range check 22-81; 2 loads of 128 B (101), 2 more with SiLU (118-119); SiLU 115-165; block maximum 169-203; scale store 214; quantize and byte split 218-291; 2 stores of 64 B.
3. Waits: the first loads are consumed by the copies at 104-111 right after the send, the second pair by 158-165. Nothing to load ahead in a one-shot thread.
4. Registers: r84-r126 unused in places; no pressure.
5. Walk: the division gives every lane the same quotient, once a thread. 104-111 copy `r7-r14` away only because 118-119 reload `r7`. The byte split goes `shr 8`, then `mov` to `:b` stride 4, then `mov` again into the payload.

Findings (all same bits, hand edits; assemble to check that the byte regions are legal, then measure with the studio cases):
- `.text...asm:100-101,104-111`: send the first loads straight to `r74` and `r80` and delete eight `mov`.
- `.text...asm:250-266`: take both bytes from the INT32 result by region (`r13.0<4;1,0>:b` for the low byte, `r13.1<4;1,0>:b` for the high one, as line 278 already does from a byte register): 8 `shr` and 8 `mov` go. 288-291: build the payload in its send registers, 4 more. Together with the line above 28 of about 230 instructions. Unmeasured.
- `.text...asm:22-67`: `blocks = k / 32` is a power of two for every width the engine passes, so `token = unit / blocks` is a shift: about 35 instructions and a `math.inv` a thread. Needs the host to refuse other widths. Unmeasured.
- README: `rows2-staged` shipped; `rows1` is still 3-9 % faster at 8 tokens and fewer (0.91-0.97x), 1-2 us a call. Choosing `rows1` for MTP verify passes is the only other room measured.

#### f16_pack_tiled
Runs: packs FP32 activations as FP16 value plus error for the Q5_K matrix kernels, in MTP verify passes and in prompts with DFlash taps, vision or paired sequences (`prefill_record.cpp:227-229`). Plain prompts and one-token decoding fuse it into the up-mix. SIMD8, 128 GRF, group 128; a thread does two rows of 32 channels once.

1. Read: 1-176 of 176 (163-175 are padding), `.ze_info`, `studio/f16_pack_tiled/f16_pack_tiled.cl`, README.
2. Hot path: 22-157: the same division as in `q16_pack`, 2 loads of 128 B (98-99), 8 `mov` to FP16 (113-120), 8 `mov` back to FP32 (121-128), 8 subtractions (129-136), 8 `mov` to build the value payload (137-144), 8 `mov` for the error payload (145-152), 4 stores of 64 B (153-157).
3. Waits: the two loads are used at 113 and 117, about 14 instructions after the send. One-shot thread; nothing to load ahead.
4. Registers: plenty free (highest used r73).
5. Walk: each value is converted, widened, subtracted, narrowed and copied. Per lane values differ; the address math is uniform and computed once.

Findings (same bits: `v - hf(v)` is exact in FP32, so where it is rounded to FP16 does not matter):
- `.text...asm:113-152`: convert straight into the payload registers (`mov r64.0:hf`, `r64.8:hf`, ...), subtract with the FP16 value as a mixed-mode source and FP16 destination: 40 instructions become about 16. Mixed mode in `add` on this chip needs an assemble test and the test case. Unmeasured.
- `.text...asm:22-74`: `k / 32` is a power of two, so the float-reciprocal division is a shift, as in `q16_pack`.
- MTP verify: a verify up-mix that writes `x16`/`x16lo` itself, as `hc_up_mix_gdn_decode` does for one token, would remove this dispatch and its barrier. For decoding that saved 3.9-4.3 us a layer (`studio/hc_up_mix_row_x16/README.md`); for 30 layers of a 60-70 ms verify round that is about 0.2 %. A new kernel.
- README: `rows2` shipped over `rows1`; `tile8` and eight rows are slower at 1-8 tokens.

#### pack_decode
Runs: the expert input of a one-token decode step, INT16 tiles and FP16 tiles in one dispatch (`prefill_record.cpp:496-498`). Hand-written, 64 threads of 32 values a layer.

1. Read: 1-112 of 112, README.
2. Hot path: 10-111: addresses 12-51, 1 load of 128 B (26), FP16 copy and store 53-61, block maximum 63-75, quantize and byte split 76-107, 3 stores.
3. Waits: the load is sent at 26 and used at 53, after the other addresses are built. Right as it is.
4. Registers: most are free.
5. Walk: nothing uniform is recomputed. The byte split still goes `shr 8` (91-94), `mov :b` from `:d` (96-103), then `mov` again for bytes 2 and 3 (104-107).

Findings:
- `.text...asm:91-107`: take the bytes from `r50-r53` by byte region (`r50.1<4;1,0>:b`), as lines 104-107 already do from a byte register: 8 of 16 instructions go. Trivial: 64 threads a layer. Nothing else.

#### f16_pack
Loaded at width 1 (`prefill.cpp:70`) but dispatched only as the second half of the fallback for `pack_decode` (`prefill_record.cpp:496-501`), which needs a width other than 2,048. Not run for this model. Read: 1-96 of 96.

#### dense_bf16_decode
Runs: one-token decoding with an f32 KV cache (the CLI default; an NVFP4 cache decodes on the width-1 prompt graph, which takes `moe_router_block` here, `prefill_record.cpp:66-67`), through `Qwen4ZeAttn` (indexer keys, 128 rows, and queries, 512 rows, `attn.cpp:111-118`) and `Qwen4ZePle` (engram key 8,192 rows and value 2,048, `ple.cpp:46-47`). SIMD8, 128 GRF, group 128, two rows a thread, k = 2,048.

1. Read: 1-200 of 200, `.ze_info`, `studio/dense_bf16_decode/dense_bf16_decode.cl`, bench and results.
2. Hot loop: `L736`-`L1712` = 59-137, 32 trips of 64 values: 6 load sends (two weight rows of 128 B, four pieces of x of 64 B), about 25 address moves, 16 `shl`/`and` to widen BF16, 16 `mad` into two chains (`acc0`, `acc1`), loop control.
3. Waits: all six loads are sent at 66-86 and used at 97-104 of the same trip: waited at once. Nothing is loaded ahead.
4. Registers: about half are free.
5. Walk: each chain is 16 dependent `mad` a trip; its order is the result's bits, so it cannot be split. Widening could be folded into the `mad` if a `:bf` source with stride 2 is accepted.

Findings:
- `.text...asm:59-137`: send the next chunk's six loads before this chunk's `mad`s. With 64 threads (128 rows) the kernel is bound by latency: 0.021 ms for 128 x 2,048 (`studio/dense_bf16_prefill/README.md`, table) against about 0.008 ms of memory time at 69.5 GB/s; 512 rows take 0.054 ms against 0.030. The studio case is 1 GiB and sits at the memory limit, so it cannot show this (`rows4` and `grf256` lose nothing and gain nothing there): add the engine's shapes. The indexer projections run beside the attention Q, K, V projections before one barrier, so part of a gain may be hidden. Same bits, unmeasured.
- `.text...asm:97-132`: use the packed BF16 word as a `mad` source (`dense_bf16_prefill` does this with contiguous values) and drop 16 widening instructions a trip. A stride-2 `:bf` source needs an opcode probe.

#### vision_embed
Runs: prompts with images only: copies each image token's projector row into all residual streams (`prefill.cpp:53,241`, grid `{hidden/128, width}`). SIMD8, 128 GRF, group 128.

1. Read: 1-94 of 94 (78-93 padding), `.ze_info`, `studio/vision_embed/vision_embed.cl`, bench, results.
2. Hot loop: `L792` 57-72, one trip per stream: 9 address instructions, 1 store of 32 B (8 lanes x 4 B), branch. One load per thread (52), 32 B.
3. Waits: the load is consumed by the first store (68-71).
4. Registers: nearly all free.
5. Walk: the 64-bit address is rebuilt from the stream index every trip (`mul`, `mach`, `add3`, `shl`, `shr`, `addc`, `add3`) although it grows by a constant; each store writes half a cache line, the other half comes from another thread.

Findings:
- `studio/vision_embed/variants/vec4` (16 B a lane, 128 B a message): 1.07-1.08x in three runs (`results/1g.jsonl`), same bits, not shipped. The kernel costs about 4 ms per 1,024 image tokens by that case, so the gain is about 0.3 ms an image.
- `.text...asm:58-70`: step the address by `streams * hidden * 4` instead of rebuilding it: 5 of 16 instructions a trip. Unmeasured; the writes set the time.

#### dense_iq4xs, dense_q4k
Runs: not run by the engine for this model. Both are `NON_RUNTIME` (`CMakeLists.txt:791`); `dense.cpp:13-14` names them for IQ4_XS and Q4_K matrices, but `qwen4_ze_dense` is only called with Q5_K (`hc.cpp:64,67`) and Q6_K (`head.cpp:51`). Not read.

#### dense_q5k_f16, dense_q8_f16
Runs: not run by the engine (`NON_RUNTIME`, `CMakeLists.txt:791`; loaded by tests only). Not read.

#### Common to several kernels
- Loads that are waited soon after their send, with registers free: `q8_xmx_verify` (93), `dense_bf16_verify` (about 30), `dense_bf16_decode` (about half), `dense_q5k_verify` (80). The first three have no studio case that can show a latency gain: their cases are memory bound or missing.
- 64-bit per-lane address arithmetic where 32-bit surface offsets would do: `dense_q5k`, `dense_bf16_prefill`, `dense_proj_q8`, `dense_proj_q8_m8`, `dense_q6k_screened`, `q8_xmx_row`. Instruction count only; none is measured.
- Two opcode probes would settle several small findings: whether `mov :f` takes a `:ub`/`:b` source at byte offsets 1-3 (`dense_q5k_gdn`, `dense_q6k_head`), and whether `mad` takes a `:bf` source with stride 2 (`dense_bf16_decode`, `dense_bf16_verify`).
- The studio cases of `dense_q5k`, `dense_bf16_decode` and `dense_bf16_verify` are 1 GiB, memory bound, and not the engine's shapes.
- Tried elsewhere and not proposed again: thread pairs, 256 GRF where it halves threads, cache settings on memory-bound kernels, byte-to-FP16 `mov`, `bfe` in the Q5_K decode. `{A@1}` waits and missing `{Compacted}` alone are not worth a change.

### qwen4-moe

Read only: nothing was built or run. Times quoted are from `studio/*/README.md` and `studio/*/results/`. "Derived" figures are bytes against 69.5 GB/s, for 40 layers and about 1.12 s per 1,024 prompt tokens (916 tok/s, commit b1143a0a).

Second round: the assembly of every kernel the engine runs was read line by line; each section says which lines, and which repeats were proven by comparison.

#### Claims of the first read that did not hold

1. moe_router_batch: the first round did not read the assembly. The "shared gate" item was overrated (at most about 3 us a layer); the real item is the dense threshold (new rank 2). "Fuse the gate with the router's pass over x" was not verified and is dropped.
2. moe_iq4xs_m8 and moe_q4k_m8: "loads ahead and uniform header decode are candidates" is wrong for moe_iq4xs_m8, which already does both. moe_q4k_m8 lacks only the next pair's weights.
3. moe_q5k: the evidence "record.cpp sets q5k to false" was wrong; the field defaults to false in moe.hpp:27 and nothing assigns it. The conclusion (not run) holds.
4. moe_route_decode: the 16-lane unpack form `shl (16) r64.0<1>:ud r48.0<1;1,0>:uw` already runs in moe_router_block, so it is not unproven; its size is probably none. The staggered x prefetch was a guess and is dropped.
5. expert_lists, expert_plan, expert_fill, expert_pool_plan: not read line by line in the first round.
6. moe_tile_a16: the gather variant (1.021x, p10 0.997) is not the item; replacing the unpacking with two moves a register is.
7. moe_q4k_f16: the odd step's re-sent header and weight loads were not seen before.

#### Ranked

| rank | kernel | idea | why | expected size | effort | bit-exact |
|---|---|---|---|---|---|---|
| 1 | moe_tile_f16 + moe_iq4xs_joint | One FP16 copy of the rows; joint gathers rows by `order[]` instead of reading a tile per expert | each row is written and read 8 times over; tile writing sets moe_tile_f16's pace | derived upper estimate: 1.5-3 % of a prompt, less added instructions; unmeasured | large | yes (same conversion) |
| 2 | moe_router_batch (host: `dense_router_from` 16 to 9, prefill_record.cpp:466) | send 9-15-token pieces to dense_bf16_prefill | this kernel costs the same for 9 as for 16 tokens: 59.4 us against 34.7-36.1 us a layer | derived about 0.9 ms per such piece (9-15 not measured) | small (host) | yes (same add order) |
| 3 | moe_router_decode + moe_top (f32 KV: decode, MTP check) | record the shipped `moe_route_decode` there too | f32, the CLI default, still launches the old pair | 0.12 ms a token on the NVFP4 path; unmeasured for f32 | small (host) | yes |
| 4 | moe_iq4xs_row + moe_q4k_row | one kernel for both | one launch and gap a layer | README bound: at most 10 us a layer (under 1 %) | large | yes |
| 5 | moe_iq4xs (f32 decode) | load the next step ahead; 16-lane gathers | the only kernel of the group with no load-ahead: all three loads waited at once; its studio case is below the memory limit | unmeasured | medium-large | yes |
| 6 | moe_iq4xs_joint | port `gather16`; `dpasw` macros | gather16 measured 1.0101-1.0107x before pairs and dpasw, never shipped; macros not tried | 0-1 % of this kernel each | medium / small | yes |
| 7 | moe_q4k_f16 | rebase `variants/write-back-stores` | already measured a gain without a loss | 1.7-2 % at 2,048 tokens, 0.3 % at 1,024, nothing below (about 0.1 % of a prompt) | small | yes |
| 8 | moe_iq4xs_joint | activation tiles three ahead in the 16 free registers | README lists it as not tried | unmeasured (check stalls on $12-$15 first) | medium | yes |
| 9 | moe_q4k_f16 | 16-lane and/shr/bfn, 16-lane movs, `dpas` macro pairs | about 100 instructions fewer a pass | at most 0-2 % (memory-paced), likely under 0.5 % | small | yes |
| 10 | moe_top (prompts) | `variants/simd8`; repair `block-load-maxima` | 1.063x on 917,504 tokens, 0.77x on one token; block loads replace 16 gathers but the variant is wrong | about 40 us per 1,024 tokens (simd8) | small / medium | yes (to prove for block load) |
| 11 | moe_group | one block load of the totals; slot words once per bit word; next route gather before the atomics | serial load-wait chains | under 1 us a launch for the first; kernel is 0.31 ms per 4,096 tokens | small-medium | yes |
| 12 | moe_route_decode | 8 one-dword stores into one `d32x8t`; drop `{A@1}` on independent `sel`s | selecting thread is the tail of routing | about 1-2 us a layer at most (derived order) | small | yes |
| 13 | moe_q4k_decode | drop the dead 64 KB global `outputs` store (line 720) | nothing in the engine reads it | at most 1 us a layer | small (test and reference change) | yes |
| 14 | moe_tile_a16 | byte zip with two movs a register; scale load with the others | loop 365 instructions to under 60 | none to small (store-bound; kernel about 0.1 % of a prompt) | small, needs a probe | yes |
| 15 | moe_router_block | time the built `loads-ahead` variants at a decode shape | only timed on a memory-bound 1 GB case | unmeasured | small | yes |
| 16 | moe_iq4xs_row, moe_iq4xs_verify, moe_q4k_row | 16-lane gathers, block store of the eight results, ALU cleanups | all three are at the memory limit | none expected | small-medium | yes |
| 17 | moe_iq4xs_m8, moe_q4k_m8, moe_router_m8 (f32 MTP check only or not run) | interleave the two sums from the first term; next weights ahead | dependent mad runs of 22 | unmeasured | medium | yes |
| 18 | moe_router_decode, moe_combine_decode, moe_sum | 8 `shl(16)` for 16 `shl(8)`; 16 channels a thread; block loads ahead | fewer instructions or threads | unmeasured | small-medium | yes |
| 19 | expert_plan, expert_pool_plan, expert_fill | send the four route gathers before counting; GRF 256 for expert_fill | serial gathers; 1.008x | expert cache only, SSD-paced | small | yes |

#### moe_tile_f16

Runs: prompts and MTP check, every routed layer but the first, `{256, (m+7)/8}` groups of 64 (`prefill_record.cpp:537-539`), with `k = 2048`, `divisor = used = 8`, `swiglu = 0`, so the engine takes the hand-written path (lines 11-236).

Read: 1-1028 of 1028 (1018-1027 padding), studio README and `.cl`. `.ze_info` GRF 128, SIMD8. Lines 237-1012 are the compiled path, reached only with `swiglu`, a divisor that is no power of two, `k >= 16384` or 65,536 rows (test at lines 11-19): not run by the engine.

Hot loop: `Lloop` lines 110-233, two banks a round: per bank 8 `d32x32t` loads (128 B), 32 `mov(8)` f32 to f16, 2 stores of 256 B; 13 address adds. About 54 instructions for 1 KB read and 512 B written; `ceil(2048/32/8/16)` rounds.

Waits: bank B is sent before bank A is converted and A is re-requested before B (ping-pong). No load waited at once. The setup chain (count, start, list; lines 24-58) is serial, once a thread.

Registers: r15-r19 and r120-r126 free in the loop.

Walk: each `mov` fills half a register; a `(16|M0)` `:f` to `:hf` move is wrong on this GPU, so eight lanes it stays. Every thread of a group loads the same count, start and list entries. Empty tiles exit after one load.

Findings:
1. Write fewer bytes: one FP16 copy of the rows in token order, and `moe_iq4xs_joint` gathers rows by `order[]`. README: without stores 4.6x, without loads 1.22x; a call writes 33.6 MB and reads 8.9 MB per 1,024 tokens. Traffic a layer: 8.4 read + 4.2 written + 4.2 to 33.6 read, against 75.6 MB now. Costs: joint needs 4 rows x 4 pieces a step instead of two block loads, and the L2 hit rate of the 4.2 MB next to 185 MB of weights is unknown. Derived upper estimate 1.5-3 % of a prompt, unmeasured; large; bit-exact (same conversion).
2. Grid over the tiles that exist (needs `starts` to give a tile's expert): 32,768 groups for about 1,000-1,300 with entries; README: at most 0.15 % of a prompt.

Nothing else: the kernel is paced by its stores (README, 47 GB/s).

#### moe_iq4xs_joint

Runs: prompts, gate and up projection of the routed experts, every layer but the first (src/runner/prefill_record.cpp:557). The hottest kernel of the area (README: 4,266 us a layer at 1,024 tokens).

Read: 1-1984 of 1984 (.asm; lines 1985 is empty), .ze_info (grf 256, group 32 = 4 threads, barrier 1, slm 1 KB), README, studio bench/results.

Hot loop: L3912..goto at 470-1287, two K steps of 32 channels a pass, 32 passes (K = 2048), per thread 8 output channels of gate and of up over up to 8 tiles of 8 entries (4 tiles at the mean list of 32). Per step: 32 SLM gathers of 32 B (4 waves of 8, lines 526-613), 4 dpasw.8x8 + 16 mad a live tile, 2 activation loads of 128 B a tile (lines 475-484, 624-628 ...), a header load of 2 x 64 B every 8 steps and 2 x 256 B of weight panels every 2 steps (lines 463-469, 908-915). 64 dpasw / 256 mad / 64 gathers a pass at 8 tiles.

Waits: panels (914-915, $10/$11) and headers ($8/$9) are waited at line 493 of the next pass, a full step ahead. Activation tiles 0-1 (477-484, 867-874) are used at 616 / 1037 after the gathers; tiles 2-7 are sent two tiles ahead (627-628 for use at 682). Gathers: each wave waits per SBID for the one before it ({$n.dst}, lines 550-613) because $8-$15 hold the loads, so four SLM round trips a step run one after another.

Registers: 25 unused in the loop (r2, r115-118, r123-127, r197-199, r212-215, r220-223, r247, r253-255); README counts 16 usable since dpasw: exactly two more activation tile buffers.

Walk:
- Setup (lines 10-250) once a group: header, count, codebook written to SLM by four threads, fence, barrier; clearing is up to 128 movs, only live tiles. Nothing against 32 passes.
- Scale decode (lines 497-518, 885-940): about 22 instructions a step, needed.
- Gathers: 64 `shl` and 64 messages a pass; see finding 1.
- dpasw chain: $2 accumulates on r71 after a {$0.dst} wait, needed (FMA order).
- Matrix/mad order is what gives the bits; no change there.
- Epilogue (1296-1965): per live tile 8 mul, math.exp, add, math.inv, 16 mul, 8 mov to :hf, 8 address adds, 8 stores of 16 B at stride 32 B, sync.allrd. Once a group. README: replacing all math with moves ran 0.96-1.03x, so nothing there.

Findings:
1. Lines 526-613 and 947-1034: SIMD8 gathers. `studio/moe_iq4xs_joint/variants/gather16` uses 16-lane gathers, which halves the messages and the serial waves. results/m1024.jsonl: 1.0107, 1.0101, 1.0104x (a fourth run of 5 rounds read 1.12x with p10 0.86, not counted). Measured 2026-12-22/23, before thread pairs and dpasw; README does not mention it. Rebuild on the shipped kernel and time. Expected 0-1 % of this kernel, medium, bit-exact.
2. Lines 624-628 (and the other 6 reload sites): with the 16 free registers, send activation tiles three ahead instead of two (README "not tried"). Size unmeasured, proof: unitrace stall on $12-$15 first. Medium; bit-exact.
3. Already measured and lost: prefetch1/2/4 0.979-0.983x, early-matrix 0.93-0.96x, float-bias scales 1.00x (README).
4. Otherwise memory-paced (README: 67.6 GB/s); no other change of more than noise found.
5. `dpasw` macros: lines 616-621 (and each tile's copy) issue gate, up, gate, up as `$0..$3`; gate and up are independent and share `src1`, so neighbouring pairs can be macros (`{Atomic}` on the first, waits on the removed token restated). Tried elsewhere: 1.05x in `dit_attn_pack`, nothing in four other kernels (tune-kernel skill). Order of additions unchanged; 0 to a few %, unmeasured; small; bit-exact. Not tried on this kernel.

#### moe_q4k_f16

Runs: prompts, expert down projection, once per layer (src/runner/prefill_record.cpp:568). README timing: 2,829 us a layer at 1,024 tokens (studio/moe_q4k_f16/README.md), about a tenth of a prompt layer. One of the hottest kernels of the area.

Read: 1-2057 of 2057 (.asm), .ze_info (grf 256, group 64, fusion on), README, studio .cl (the .cl is CT 2 / TT 3 and does not match the shipped tiling, the asm header at lines 1-7 does: 32 entries by 32 output rows a thread).

Hot loop: Lstep, lines 214-1863, two 32-channel steps a pass, 8 passes a chunk (K = 512), one chunk = 32 entries a thread. Per pass with four live tiles: 32 load sends (per step 4 headers of 128 B, 4 weight panels of 256 B, 2 x 256 B activations for tile 0, 2 more for each of tiles 1-3), 80 dpas.8x8, 512 FP32 mad, about 240 nibble-decode instructions, 64 movs for the tile of ones; 7,168 B loaded a thread a pass, 3,072 B of it header and weights of which 1,536 B are distinct (see finding 1). Stores after the loop: up to 32 sends of 128 B a chunk (lines 1877-2044).

Waits: header and panel loads (lines 240-251) are waited at once (sync.allwr ($4,$8) line 263, first uses lines 265 and 291); the same in the odd step (sends 1051-1062, wait 1074). Activations of tile 0 (254-255) are loaded at step start and used after the decode, fine. Activation reloads (1400-1401, 1538-1539, 1641-1642) are issued about one tile ahead, fine. Route ids at store time (1879) waited at once, once a chunk.

Registers: 255 of 256 used in the loop (only r1 free). No room for a load ahead or for keeping a second panel.

Walk:
- Lines 77-204: 128 `mov (8|M0) 0.0:f` per chunk. 64 movs of 16 lanes do the same; under 1 % of the instructions of a chunk.
- Lines 215-255 and 1026-1066 (odd step): the addresses and all 8 header/panel messages are recomputed and resent with the same values (finding 1).
- Lines 286-289: d and -dmin are converted from :hf by a mov each step, then multiplied. A mixed-mode mul with the :hf source would drop the mov (16 instructions a pass), if the assembler and hardware accept it.
- Lines 291-298, 317-332 (and the copies at 1305-1346, 1414-1455): and/shr/bfn run at 8 lanes on contiguous registers; 16 lanes do the same work bit for bit in half the instructions (about 64 fewer a pass). The mul by 257 (lines 300-315) takes words <2;1,0> and cannot be widened without permuting the DPAS source order.
- Lines 677-684, 780-787, 883-890, 976-983 and 1521-1528, 1624-1631, 1727-1734, 1820-1827 (tile of ones): 8 movs of 8 lanes per tile per step; 4 movs of 16 lanes do it.
- The jumps are uniform (tile count, j), as the README requires for fusion.

Findings:
1. studio/.text lines 1051-1062 vs 240-251: the odd step loads the same four 128 B headers and four 256 B panels again (r2.0 depends on r0.6>>3, r2.2 on r253.4>>1, both equal for steps 2p and 2p+1; lines 1026-1033). No register is free to keep them (the FP16 decode overwrites r100-r163 and the activation reloads overwrite r197/r205). They should be L1 hits, so no DRAM traffic; the cost is 8 sends and a wait a pass. Removing it needs a restructure (e.g. 16 fewer accumulator registers). Size unmeasured, probably none; large; bit-exact.
2. and/shr/bfn at 16 lanes (lines 291-298, 317-332 and copies). README "with pairs, memory sets the pace": a copy without the weight unpacking was only 0-2 % faster, so at most that, realistically under 0.5 %. Small; bit-exact.
3. write-back stores: already measured 1.7-2 % at 2,048 tokens, 0.3 % at 1,024, nothing below (README, variants/write-back-stores), not shipped. It is a gain without a regression; rebase on the shipped 16-lane-add kernel and time again. Small; bit-exact.
4. Tile of ones movs at 16 lanes, zeroing at 16 lanes, mixed-mode mul for d/dmin (lines 286-288): instruction savings of a few percent of the ALU work in a memory-paced kernel; expected gain about zero (unmeasured). Small; bit-exact.

Already tried (README): prefetch-next-panel 0.995-1.000, dpasw 0.993-1.010, compacted nothing with pairs, cache settings 0.98-1.01.
5. `dpas` pair order (lines 1476-1479 and each tile's copy): A-low, A-high, B-low, B-high, where the second of each pair waits on the first's sum. Issue A-low, B-low, A-high, B-high and make each independent pair a macro (`{Atomic}`; both use the same activation tile). Same additions in the same order. Tried elsewhere: 1.05x in `dit_attn_pack`, nothing in four others. Unmeasured, at most about 1 % in a memory-paced kernel; small; bit-exact.

Note: a list over 64 entries takes a second chunk that streams the expert's down weights again (line 2050-2052); they probably still sit in L2 (not proven).

#### moe_tile_a16

Runs: prompts, routed layer 0 only (`prefill_record.cpp:535-537`), `{256, (m+7)/8}` groups of 64, `k = 2048`, `used = 8`.

Read: 1-487 of 487, `.cl`, studio results. `.ze_info` GRF 128, SIMD8.

Hot loop: lines 101-466, one 32-channel block an iteration, every eighth block to a thread (8 iterations): 16 `d32x8t` loads (32 B each), 1 scattered load of 8 scales, 2 stores of 256 B, 1 scattered store; 365 instructions, of them 226 `mov` and 115 other ALU, for 544 B read and 544 B written.

Waits: ten loads are sent (lines 107-138) before the first use (line 141), the other six during the unpacking. The scale load (line 438) is waited at once (lines 462-463).

Registers: r14-r19 and r107-r127 unused in the loop (30 with r0-r1, r21).

Walk: almost the whole loop is the compiled form of `interleave` (`.cl:7-11`): per plane and entry an indirect-register shuffle (`a0` set, `mov r[a0.0]`), four byte `mov`, `sel` by lane parity, and a second pass. Written out, lane `l` gets bytes `2l, 16+2l, 2l+1, 17+2l` of the 32 loaded bytes: the output register is just the byte zip of the loaded register's two 16-byte halves. No data crosses entries (output register `i` is entry `i`). Setup (lines 31-68): division by `used` through `math.inv`, generic though `used` is 8; once a live thread.

Findings:
1. Lines 141-431: replace the unpacking with two moves a register, `mov(16) d.0<2>:ub x.0<1;1,0>:ub` and `mov(16) d.1<2>:ub x.16<1;1,0>:ub`: 32 `mov` for about 330 instructions, loop 365 to under 60. Bit-exact (a pure byte permutation; derived from `.cl:7-11`). Proof: a probe of the 16-lane byte move first (16-lane `:f` to `:hf` is known wrong here), then the studio byte comparison. Speed: none to small, the studio case is paced by its stores (1.1 GB in 18.8 ms, about 60 GB/s; its variant `gather`, 61 instructions fewer, measured 1.023x with p10 0.997). Small.
2. Line 438: send the scale load at the loop top with the others; its address (lines 423, 432) depends on no loaded data. Saves a round trip an iteration; unmeasured; small.
3. The next block's 16 loads could be sent ahead (27 registers are free); unmeasured.

Weight: about 1 ms per 1,024 tokens once a prompt (derived from 35 MB written and about as much read), near 0.1 % of a prompt. Low rank.

#### moe_iq4xs_a16

Runs: prompts, routed layer 0 only (`prefill_record.cpp:546-560`, `i == 0`), INT16 activations. README: about 35 us of a prompt of 1,024 tokens.

Read: 1-1501 of 1501 (all four tile copies and all four epilogue copies), README. `.ze_info` SIMD8, 128 GRF, group 64.

Hot loop: `L3912` lines 304-867, one 32-input block an iteration: 4 header loads; per tile of 8 entries (up to 4): 2 activation loads and 1 scale load, 4 `dpas.8x8` (int8 planes), 16 `mad` with their `mul`/`mov`/`shl`; before the tiles the nibble unpack (6 logic operations a register, then 2 instructions a byte through a table in r8-r23).

Waits: each tile's activation loads are waited for at once (sent lines 476-478, 575-577, 674-676, 773-775; waited right after). The epilogue waits for every `math.exp`, `math.inv` and store by itself (lines 925-939 and each copy).

Registers: r8-r23 table, r87-r102 planes, r103-r118 operands, r119-r126 products; nothing large free.

Walk: once a thread 64 zero `mov`s twice over (lines 57-120, 135-204) and 32 serial SiLU rows and 16-byte stores. In the loop nothing wrong beyond the waits.

Findings: nothing worth doing for speed: about 0.003 % of a prompt (README's 35 us). If ever touched: send the eight `math` operations of a tile together as `moe_iq4xs_verify` does, and the next tile's activation loads ahead.

#### moe_router_batch

Runs: prompt pieces only, f32 and nvfp4 paths (`prefill_record.cpp:464-479`): the router for 2-15 tokens (or FP32 router rows, not the case for the model), and the one-row shared gate of every routed piece.

Read: 1-926 of 926 (917-926 `illegal` padding), README, `.cl`. `.ze_info`: GRF 128, SIMD16.

Hot loop: `Lcompact`, lines 226-308 (BF16 rows): 80 instructions per 32 columns: 10 `send` (2 x `d32x16t` weights, 8 x `d32x32t` x), 30 scalar `addc/mov/add` advancing ten A64 pointers (lines 241-270), 4 `shl`, 32 `mad(16)`, 4 other. 64 iterations per thread; a thread is 2 rows x 8 tokens. Full-FP32 rows: lines 311-385 (16 columns, same shape).

Waits: loads 227-236, first use 271/276 (`$1.dst`, `$3.dst`), about 40 instructions later (the address advance fills it). The next iteration's loads are sent only after all 32 `mad`s (jump at 308): nothing overlaps across iterations.

Registers: r2-4, r7-8, r11, r18-19, r22-23, r26-35, r112-113, r123-127 free in the loop (longest run 10); a second x buffer needs 32+.

Walk: the sums (16 x 2 GRF), x (32 GRF) and order of additions are fixed by the reference; 16-lane `mad` is already used. Epilogue (387-905): per token a 16-to-1 reduction, bounds tests and one scalar `d32` store, once per thread.

Findings:
1. **Host, not kernel: move the dense threshold from 16 to 9 tokens** (`prefill_record.cpp:466`, `dense_router_from`). This kernel's Y grid is `ceil(live/8)`, so 9-15 tokens cost the same as 16: 59.4 us a layer, while `dense_bf16_prefill` takes 34.7-36.1 us at 8 and 16 (README table; 9-15 themselves not measured). Derived about 23 us a layer, 0.9 ms per 9-15-token piece over 40 layers. Same add order, bit-exact (README, `check.cpp`). Effort small. Proof: studio or `check.cpp` timing at m = 9 and 12, `qwen4_tokens_test`.
2. Shared gate (`n = 1`): both rows of the thread are row 0 (`rows[r] = min(first+r, n-1)`), so half of the `mad`s and one of the two weight loads are wasted, and 7 of 8 subgroups exit at once. A one-row variant halves the arithmetic; derived from the README router times about 6 us per layer at 1,024 tokens for the gate, so at most ~3 us of it. Effort small, bit-exact.
3. A32 offsets (`has_4gb_buffers` is set) would replace the 30 A64 address instructions by 10 `add`s; 20 of 80 instructions. It is compiled code, so it means hand-editing; only matters for 2-8 token pieces after finding 1. Unmeasured.

#### moe_top

Runs: prompts `{live, 1, 1}` in both KV modes (`prefill_record.cpp`, after the router) and f32 decode and f32 MTP check (`moe.cpp:92`, `verify_record_experts.cpp`). One SIMD16 subgroup per token.

Read: 1-638 of 638 (630-638 `illegal` padding), `.cl`, README. `.ze_info` GRF 128, SIMD16.

Hot loop: the round loop `L4896` (lines 406-576, 7 rounds): 16 candidate registers, about 10 `cmp`/`sel` per register (lines 410-520, ~110), a 16-to-1 reduction twice (522-535), two scalar `math.exp` (541, 547) and one scalar store. Round 0: lines 162-395.

Waits: the 16 logit loads (168-270) are all in flight before the first use (212, `$0.dst`): no load waited at once.

Registers: r2-r126 hold 16 addresses, 16 logit registers and predicates.

Walk: lane L owns logits L, L+16, ... (`.cl` layout), so each of the 16 `send.ugm (16) d32` gathers 16 dwords 64 bytes apart and touches all 16 cache lines of the token's 1 KB: 256 line requests instead of 16. The scan rebuilds "greater than the previous choice" from two predicates for every candidate every round (lines 410-448 pattern: `cmp eq`, `~cmp lt`, `cmp gt` id, `sel`, `sel` id); masking the chosen entry once per round would leave a plain max and id `sel`.

Findings (all standalone times; the kernel is small):
1. f32 decode and f32 check: do not run it at all, record `moe_route_decode` (finding in the ranked table).
2. Block-load the 256 logits (4 x 256 B) instead of 16 gathers. `studio/moe_top/variants/block-load-maxima` did this and is **wrong** (error 0.134 in `results/decode.jsonl`, the README says it never ran), 5.6 against 10.6 us on one token. Repairing it is the way; bit-exactness is the proof needed. Effort medium.
3. `variants/simd8` is 1.063x on 917,504 tokens (`results/1g.jsonl`: 15.22 to 14.32 ms, p10 the same ratio, output equal to shipped) but 0.77x on one token (10.6 to 13.8 us). For prompts only: derived 16.6 ns a token, 0.7 ms per 1,024-token piece over 40 layers, so about 40 us of it. Effort small (two grids).
4. Masking the chosen candidate to shorten the round: at most about a third of the arithmetic; unmeasured; same choices (bit-exact).

#### moe_group

Runs: routed prompts and the MTP check, once a layer and chunk, one group of 256 (`prefill_record.cpp:524-527`).

Read: 1-460 of 460 (450-460 padding), `studio/moe_group/moe_group.cl`. `.ze_info` GRF 128, SIMD8, 41,472 B SLM.

Hot loop: mark `L2168` (lines 194-244): one route gather (`d32.a64`), about 45 address/mask instructions, two SLM `atomic_or`; 8 rounds a window per work-item at 256 experts and 8 used. Emit `L2992` (268-297): per set bit one SLM slot-word load, one a64 dword store, about 27 instructions; rounds = the longest list in the subgroup.

Waits: the route load (213) is waited at once (214); the two atomics are not. In the emit loop the bit-word load (262) is waited at once (263), and the slot-word load (280) is waited by the shift at 286.

Registers: r18-r26 and r62-r126 free.

Walk: `route/used` is a multiply; the three fence+barrier pairs a window are needed by the source. The closing scan (lines 422-432) loads `totals[s]` one SLM message at a time, each waited, up to 31 for the last subgroup. Lines 73-74 are a dead branch; lines 32-103 compute `2048/experts` and `ceil(2^32/used)` at run time (once).

Findings:
1. Lines 422-432: one block load of the 32 totals (`d32x32t`) and a masked add, instead of up to 31 serial load-wait rounds. Bit-exact; under 1 us a launch, unmeasured; small.
2. Emit loop: gather the 4 slot words of the current bit word once (at 262) and select by `t/8` from registers, instead of one SLM load per set bit (280). Bit-exact; unmeasured; medium.
3. Mark loop: send the next route gather before the two atomics (r18-r26 free). Bit-exact; unmeasured; small.

Whole kernel: 0.31 ms for 4,096 tokens (`results/1g.jsonl`), so about 0.3 % of a prompt over 40 layers (derived). `sg16` 0.93x, `grf256` 1.005x.

#### moe_hc_pack

Runs: every routed prompt piece (`hc_prefill.hpp:61-70`), one group of 16 threads per token.

Read: 1-440 of 440, README. `.ze_info` GRF 128, one barrier, fusion off.

Hot loop: straight line per thread, then `Lstream` (lines 301-399, 4 rounds). Straight part: 18 `send`s reading the eight expert outputs and the shared output (512 B each), 128 `mad(8)` in eight banks of 16 (lines 136-295), 64 `cmp/mul/mov` for the shared gate division (67-130). Per stream: 3 sends (residual 2 x 256 B, one gate dword), about 25 scalar instructions and 3 `math` for the gate, 16 `mad`, 2 stores of 256 B, 16 `mul/mad` for the norm, a reduction and an SLM store.

Waits: the expert loads run one bank ahead of the sum (issued at 133/135, 153/155, 173/175, 195/197, 217/219, 239/241, each waited a bank later): correct. The initial six loads are waited together at line 64. In the stream loop the residual loads (305/306) are waited at line 342 after the gate math; the next stream's loads start only after this stream's stores (361).

Registers: r96-r106 free; r32-r79 free from line 296 except r48-63 during a stream.

Walk: the gate (`exp`, `exp`, `inv`) is uniform over the group and computed by each of the 16 threads for every stream; the `mad` order is `moe_sum`'s and `hc_pack`'s; the norm chains are already four side by side.

Findings: none worth doing. The README measures it at the memory limit (109.5 MB read and 67.2 MB written per 1,024 tokens at 70 GB/s; fused 0.995x, grf256 0.97x), so issuing the residual loads of all four streams early (registers r32-47/r64-79 are free) is not expected to move it. Bytes can only fall by fusion with a neighbour.

#### moe_sum

Runs: the prompt's last layer and layers that cannot fuse (`hc_prefill.hpp:66-80`), tails that miss `moe_combine_decode`, f32 MTP check (`verify_record_experts.cpp:59`).

Read: 1-163 of 163 (154-162 padding), results. `.ze_info` GRF 128, SIMD8.

Hot loop: lines 110-135, 8 rounds: about 17 address instructions for two 64-bit addresses, one per-lane gather of 8 contiguous dwords (`d32.a64`, line 124), one 1-dword weight load (line 125), one `mad`.

Waits: both loads are waited at once (sends 124/125, use 131). No load ahead at all, also not across experts.

Registers: r51-r126 are never used.

Walk: each expert's weight is a separate 4-byte load from `routes[16t+8+s]`, 8 contiguous floats; the row is contiguous but loaded with 8 addresses instead of a block message.

Findings:
1. Load the 8 weights with one block load and the 8 expert rows with block loads before the first `mad`, as `moe_combine_decode` does (lines 90-105 there). The address add is once per expert instead of the carry chain per round. Bit-exact; size unmeasured. In the engine the kernel runs on one layer of a prompt, so little to gain; the f32 MTP check runs it on every layer. The studio's 1 GB case is bandwidth-bound (`results/1g.jsonl` 13.96 ms; grf256 0.66x, sg16 0.98x).

#### moe_route_decode

Runs: decode with NVFP4, every layer, grid `{17,1}`, group 128 (`prefill_record.cpp:452-458`). No studio folder of its own (`studio/moe_router_top`).

Read: 1-409 of 409. `.ze_info` GRF 128, SIMD8, `require_disable_eufusion` (needed: the last-arrival branch, line 233).

Hot loop: row threads `Ltile`, lines 74-169 (8 rounds, two tiles each): per tile 3 `d32x64t.a64` sends, 9 scalar address instructions (`add`/`cmp`/`add` carry triples, lines 78-86), 16 `shl(8)`, 16 `mad(8)`. One thread a token then runs `Lslot` (lines 267-374, 8 rounds of about 100 instructions) and `Lweight` (394-406, 8 rounds).

Waits: tiles are ping-pong, loaded one ahead. In the row epilogue the atomic store's answer and the counter's answer are waited at once (required). The last thread loads the 1 KB of logits and waits for all four (265).

Registers: r1-r3, r7, r12-15, r80-r95 (addresses live in r80-r83), r98-r111 free in `Ltile`.

Walk: 16 `shl(8)` per tile as in `moe_router_decode`; nearly every instruction from line 268 to 406 carries `{A@1}`, including independent ones (lines 269-275 are eight independent `sel(16)`; lines 293-324 reuse one flag, so each `cmp` waits for the previous `mov`).

Findings:
1. Lines 394-406 store the 8 weights one dword a message (8 sends, about 100 instructions); they are already contiguous in r114 and `routes[token*16+8..15]` is contiguous: one `d32x8t` store (keep the loop for `used != 8`). Same for the indices if kept in a register until the end. Bit-exact; under 1 us a layer, unmeasured; small.
2. Drop `{A@1}` between the independent `sel`s of the reduction (268-281) and use four flags in turn in the maximum scan (293-324). The selecting thread is the tail of the layer's routing, so its latency is the launch's. Bit-exact; unmeasured (derived order: about 1-2 us a layer at most); small.
3. Lines 50-65, 89-104, 136-151, 172-187: eight `shl(16)` for sixteen `shl(8)` a tile (as in `moe_router_block`). The row part reads 1 MB a layer, 15 us at the limit, close to the measured 17.5 us of the router alone, so probably no time.
4. A64 carry triples cost 18 instructions a round where `moe_router_decode`'s surface-state addressing costs 6. Same remark as 3.

#### moe_iq4xs_row

Runs: width-1 nvfp4 decode, every routed layer, `{1, 16, 8}` (gate and up projection of eight experts, one token).

Read: 1-679 of 679, README. `.ze_info` SIMD8, 128 GRF, barrier, group 64, 1,152 B SLM.

Hot loop: `Lblock` lines 113-644, eight blocks of 256 channels: 2 activation loads (256 B), 4 weight loads (256 B), 1 header load; per 32 channels 16 `shl`, 16 SIMD8 SLM gathers (`d32`, the two-weight codebook), about 9 scale operations, 2 `dpas.8x1`, 1 `mad`. About 460 instructions a block.

Waits: weights and header run a block or half a block ahead; the activations are waited for in their own block (`activations-ahead` measured nothing, README). The 16 gathers reuse SBIDs `$0-$7`: the second eight are sent only when the first eight have returned (lines 180-195 and each copy), so a group costs two SLM round trips in a row.

Registers: r96-r103 and r105-r111 free in the loop.

Walk: README: 67.5-69.4 GB/s, the memory limit; pairs, a64 pointers and `dpas.8x1` are shipped, cache settings and compaction measured nothing. Left in the loop: a `shr ... 0` (line 141) that does nothing, and the doubled gathers.

Findings:
1. Gathers of 16 lanes: `r112:2` to `r64:2` sends half the messages and needs no SBID wait. `moe_iq4xs_joint/variants/gather16` measured 1.01x there; here the kernel is memory paced, so expected none. Bit-exact; small (mechanical, but 8 copies a block).
2. One dispatch with `moe_q4k_row`: README estimate at most 10 us a layer. Large.

`dpasw.8x1` is the README's open idea (expected about 0 %, needs the user's yes for the probe).

#### moe_q4k_row

Runs: width-1 nvfp4 decode, every routed layer (`prefill_record.cpp:505-506`), `{64, 1, used=8}` groups of 32 (4 threads), 2,048 threads a layer, 8 output rows and 512 channels each.

Read: 1-838 of 838 (1-430 and 431-838, every group body), README. `.ze_info` SIMD8, 128 GRF, group 32.

Hot loop: `Lloop` lines 67-832, two rounds of 256 channels: 1 header load (128 B), 4 weight loads (256 B), 2 activation loads (256 B), about 760 instructions (8 groups of 32 channels: 4 `dpas.8x1`, 2 `mad`, a nibble decode of 56 or 64, 10-14 for scale and minimum). One store after the loop.

Waits: every group of registers is requested a round ahead (lines 76, 260, 436-438, 631, 823-825); only the first round waits for what it just sent. The route id is waited for in setup, as it must be.

Registers: r87-r95 free in the loop.

Walk: README: the kernel runs at 66-68 GB/s with eight experts, so ALU savings are not expected to show. Seen all the same: `shr ... 0` before `and` (lines 83-84, 448) does nothing; scale and minimum are converted again for every group of a round (lines 91-92 and the like); each nibble half takes `and`, two `mul` by 257, two `bfn` (and `shr`) where a byte-source move (`:ub` region `<4;2,1>`) and one operation would do; many `sync.nop {A@1}` between blocks drain the pipeline where `{@N}` on the next instruction would do.

Findings:
1. Nothing that speeds the kernel up while it is memory paced (README: 69.5 us a call of eight experts).
2. ALU only (less traffic of instructions, battery): the items in Walk, about 150-200 of the 1,500 instructions a thread. The byte moves need a probe; bit-exact; speed unmeasured, expected none. Small to medium.
3. The pair with `moe_iq4xs_row` in one dispatch: README's own estimate, at most 10 us a layer. See the table.

#### moe_combine_decode

Runs: decode, every layer (NVFP4), grid `{16,1}`, group 128 (`hc_prefill.hpp:72-75`).

Read: 1-206 of 207 (207 empty). `.ze_info` GRF 128, SIMD8. No studio folder.

Hot loop: none, straight line. A thread owns 8 channels: 16 block loads all sent at once (lines 90-105), gate and four stream sigmoids, 8 expert `mad`s, 4 residual `mad`s, 5 stores.

Waits: loads in order of use, issued together; fine.

Registers: irrelevant (straight line).

Walk: about 100 of 190 instructions are setup: lines 36-88 build 17 addresses with `add`/`cmp`/`add` triples chained on each other's carry (8 expert rows 8,192 bytes apart, 4 residual rows). The gate sigmoid (3 `math`) is computed by all 256 threads.

Findings:
1. 16 channels a thread (`d32x16t`) instead of 8: 128 threads a token instead of 256, the same number of messages a thread. Bit-exact; size unmeasured (the launch carries 112 KB, so thread start and latency are the cost); effort medium.
2. The 12 row addresses at lines 55-88 are `base + k * 8192`: two 8-lane `add`/`cmp` pairs could replace 36 chained scalar instructions. Once a thread; unmeasured, small.

#### moe_router_block

Runs: prompt pieces of one row only (`prefill_record.cpp:65-67`: compact BF16 projections when `live == 1`: the router, PLE and index projections); fallback router in `moe.cpp`.

Read: 1-239 of 239 (232-239 `illegal` padding), README, results. `.ze_info` GRF 128, SIMD16.

Hot loop: BF16 rows `Lhigh`, lines 54-99: 128 columns of two rows: 4 `d32x64t` sends (2 x 256 B of x, 2 x 256 B of weights), 16 `shl`, 16 `mad(16)`, 9 scalar; 16 iterations a thread. Full FP32 rows: lines 101-157 (15 sends of 128 B).

Waits: the four sends 55-58, first use 66 (`$3`) and 83 (`$1`), about 10-25 instructions later; the next tile is requested only after the 16 `mad`s: nothing overlaps across iterations.

Registers: r80-r91 and r95-r127 are free in `Lhigh`, enough for a second x tile and weight tile.

Walk: x (1 KB a tile) is re-read by every thread from L1; the sums r92/r94 live in GRF between tiles; the epilogue is a 16-to-1 reduction and one scalar store per row.

Findings:
1. Load the next tile before this tile's `mad`s. `variants/loads-ahead` and `loads-ahead-l1uc` exist; on the only case (`bench/1g.yaml`, about 1 GB of rows) all variants are level (14.19-14.33 ms, bandwidth). Time them at the decode shape (256 rows, in cache), which has no bench case. Size unmeasured; bit-exact (results `same_as_shipped`). The README still says they never ran.

#### route_log

Runs: MTP check with `ZERO_ZE_ROUTES=1` only (`verify_record_experts.cpp:41`, `verify.cpp:81`).

Read: 1-64 of 64 (53-63 padding). `.ze_info` GRF 128, SIMD8.

Hot loop: none: one 8-lane gather and one 8-lane store per thread.

Waits: the gather is stored at once (one load, one store a thread).

Registers: almost all free; not relevant without a loop.

Walk: address setup, gather, store, end; nothing runs per iteration.

Findings: nothing worth doing (diagnostics). The `.cl`-shaped a64 gather and scatter of contiguous dwords could be block messages; `studio` measured 1.05x for a vec4 form.

#### moe_router_decode

Runs: f32 decode (`moe.cpp:84`), f32 MTP check (`verify_record_experts.cpp:29`, `{17, m, 1}`), and width-1 recordings without `picks`; `{17, 1, 1}` x 128: one SIMD8 thread per router row, row 256 is the shared gate.

Read: 1-169 of 169. `.ze_info` GRF 128, fused.

Hot loop: `Ltile`, lines 43-123, two 128-column tiles an iteration (8 iterations): per tile 3 `d32x64t` sends (2 x 256 B of x, 256 B of BF16 weights), 3 address `add`s, 16 `shl(8)`, 16 `mad(8)`.

Waits: ping-pong: tile k+1 is sent (43-45, 84-86) before tile k's `mad`s; each set is used one tile later. No load is waited at once.

Registers: r16-47 x (two tiles), r48-63 packed weights, r64-79 unpacked, r96/97 sums. r1-r3, r7, r12-15, r80-95, r98-111 are free in the loop.

Walk: the two sum chains are interleaved; the row-256 case is predicated only in setup. The unpack is 16 `shl(8)` on `r48.0`, `r48.8`, `r49.0` ... (lines 50-65, 90-105, 126-141): each pair is one GRF of 16 words to two consecutive GRFs, so one `shl(16)` does it, as `moe_router_block` does at lines 66-81.

Findings:
1. Eight `shl (16|M0)` instead of sixteen `shl (8|M0)` per tile (lines 50-65, 90-105, 126-141; `r64.0<1>:ud r48.0<1;1,0>:uw 16` writes r64 and r65): 8 of about 38 instructions per tile. The same transformation as commit 0c9a65bf. Bit-exact; size unmeasured (the loop may be load-bound); effort small.
2. The engine-level item: in f32 decode record `moe_route_decode` instead of this kernel plus `moe_top`.

#### moe_iq4xs

Runs: f32 decode (`Qwen4ZeMoe::record`, `src/layers/moe.cpp`), every layer, `{8 routes, 4, 1}` groups of 128 (16 threads), 8 rows and 2,048 channels a thread. This is the CLI default KV path; the nvfp4 path uses `moe_iq4xs_row`.

Read: 1-609 of 609 (1-310 and 311-609; both halves of the step). `.ze_info` SIMD8, 128 GRF, barrier, 2,048 B SLM. No README; studio `1g`: 0.373 ms (p10 0.288) for 17.8 MB of weights, 48-62 GB/s.

Hot loop: lines 176-543, one step of 64 channels (two halves), 8 steps a 512-channel K block: 3 loads of 256 B (x f32, gate, up), 64 SIMD8 SLM gathers (`d32x2`), 240 ALU (64 `shl`, 128 `mad`, scales), 36 syncs; about 360 instructions.

Waits: **all three loads are waited for at once** (sent at lines 182, 193, 194; used at lines 196, 197, 209). Nothing is loaded ahead, in the step or across steps. The 64 gathers reuse 16 SBIDs, so later ones wait for earlier ones (`sync.nop $n` before sends).

Registers: 26 unused in the step (r27-r29, r37, r73, r80-81, r89, r92-95, r98-101, r103, r111).

Walk: the table build (lines 27-53: SLM store, fence, barrier) runs once a group and is small. The end (lines 563-588) is once a thread. The step itself is one long straight chain of gathers and `mad`s in two accumulators.

Findings:
1. Load the next step's weights and x ahead (each register group as soon as it was read, as in `moe_q4k_row`); needs a register reshuffle since only 26 are free and scattered. The only kernel of this group with no load-ahead; the studio case is below the memory limit. Unmeasured; medium; bit-exact.
2. Gathers of 16 lanes (`r42` pairs): half the messages, no SBID reuse. Unmeasured (1.01x in `moe_iq4xs_joint/gather16`); medium; bit-exact.

Weight: f32 decode only.

#### moe_q4k_decode

Runs: f32 decode with the real model's sizes, every layer, `{64,1,1}` x 256 (`moe.cpp:113-117`).

Read: 1-785 of 785, studio README and results. `.ze_info` GRF 128, SIMD8, SLM 1 KB.

Hot loop: `Lpairs` lines 79-715, 4 rounds of 128 columns (about 600 instructions): 5 `d32x64t` sends (payload, activations), per round 32 `and`, 64 byte extractions as two `mov`s each, 128 `mul/mad`, 32 `add`.

Waits: every payload and x send is issued one round ahead (268, 403, 579, 714); nothing is waited at once inside the loop.

Registers: r36-r51 and r122-r126 free in the loop.

Walk: header decode once per thread with `{A@1}` on every instruction (lines 47-73). Per expert the 8 row results go both to `outputs` (global, line 720) and to SLM (line 726); the fold in the same kernel reads SLM only, and `moe.cpp:117` records nothing after it that reads `outputs`.

Findings:
1. The global store at line 720 writes 64 KB a layer that nothing in the engine reads (the studio and test compare it). Derived at most 1 us a layer of bandwidth; needs the reference and test to compare `y` only. `y` bit-identical; small.
2. Otherwise nothing: 71.9 us for 4.7 MB against 68 us at the bandwidth limit (README). `variants/pair-convert` is marked broken.

#### moe_q4k

Runs: not for the real model. `src/layers/moe.cpp:117-123` takes `moe_q4k_decode` for hidden 2048, width 512, 8 experts and buffers under 4 GB; this kernel (with `moe_sum`) is the other branch (and tests).

Read: 1-515 of 515. `.ze_info`: GRF 128, fused.

Hot loop: `L1376`..line 461, one pair of 256 B per thread of 8 rows (4 pairs, inside the block loop `L904`, lines 69-473): 2 sends (weights 112, x 118), about 330 instructions of nibble decode (byte regions, two movs per float) and mul/mad.

Waits: weights send 112, first use 143 (30 instructions of scale assembly between); x send 118, first use 181; nothing is loaded for the next pair.

Registers: r3-r118 are in use inside the loop; no room for a second pair without restructuring.

Walk: the same code shape as `moe_q4k_m8` with one token; scale assembly (`shr`/`and`/`bfn`, lines 120-139 and 286-305) is predicated per half.

Findings: none worth doing; the engine runs `moe_q4k_decode` instead.

#### moe_iq4xs_verify

Runs: MTP check with NVFP4, routed layers after the first when the eight routes are all live and the experts are resident (`prefill_record.cpp:551-554`), `{1, 16, live*8}` groups of 32, 8 output rows and an 8-entry tile a thread.

Read: 1-611 of 611 (1-320 and 321-611), README. `.ze_info` SIMD8, 128 GRF, barrier, 1,024 B SLM.

Hot loop: `Lpair` lines 148-500, two 32-channel blocks an iteration, 32 iterations: per block 2 activation loads (256 B), 32 `shl`, 32 SIMD8 SLM gathers, 4 `dpas.8x8`, 16 `mad`, scale decode once per pair of blocks; weights and header once per iteration (2 x 256 B, 2 x 64 B), loaded ahead (lines 341-352).

Waits: activations and weights are requested a block ahead (lines 311-312, 345-352); the four sets of eight gathers reuse SBIDs `$0-$7`, so each set waits for the set before it (lines 218-233 and the like): four SLM round trips in a row a block.

Registers: r110-r118 are gather results; nothing large is free in the loop.

Walk: README: 269 us for 2 tokens, 979 us for 8, about 125-135 us a token, which is the streaming limit for 8.9 MB. The end (lines 530-604) writes eight 32-byte stores to eight consecutive 32-byte addresses.

Findings:
1. Gathers of 16 lanes (as for `moe_iq4xs_row`): half the messages, two SBID-serial sets instead of four. Memory paced, so little expected; unmeasured; bit-exact; medium.
2. Lines 597-604: one block store of 256 B (`r96:8`) for the eight stores; once a thread, small; bit-exact.

Nothing else: at the memory limit, pairs and float scales tried (README).

#### moe_iq4xs_m8

Runs: f32 MTP check only (`verify_record_experts.cpp`), IQ4_XS gate and up for the drafted tokens, `{n/32, m*used}`, group 32 (four SIMD8 threads), SLM codebook.

Read: 1-1536 of 1536 (1528-1536 `illegal` padding), `.cl`. No README; `.ze_info` GRF 128, one barrier, 2 KB SLM.

Hot loop: `L6056`..`L14712` (lines 596-1297), one 32-column pair of one 256-column block (8 pairs x 2 blocks a thread of 8 rows): top (597-728) 32 SLM `d32x2` gathers with 32 `shl`s, decode, the next pair's two 128-byte weight panels and the first tokens' x; then per matched token 64 `mad(8)`, 3-4 address instructions and one `d32x32t` send (nine token copies, 729-1297, the last two without the send).

Waits: weight panels are loaded a pair ahead (718-719, waited 615-616); x of token t+1 is sent before token t's `mad`s (726, 801, ...), waited one token later; the owner's x at 609 is first used at 729, after the 32 gathers. No load is waited at once.

Registers: r1-r127 are all used; no room.

Walk: the decode is shared by all matched tokens; the math at 1327-1517 (`math.exp`, `+1`, `math.inv`, two `mul`s) runs once per token per thread and is nothing. The general route search (277-394) is dead for 8 experts.

Findings:
1. In every token block the two 32-term sums are interleaved only in the middle: lines 729-750 are 22 dependent `mad`s on `acc0` alone, 772-793 another 22 (751-771 alternate with `acc1`). Alternating gate and up from the first term keeps each sum's order (bit-exact); the same in the nine copies. Effort medium (hand edit of 9 x 64 instructions), size unmeasured; f32 MTP check only.
2. Nothing else: loads are ahead, weights are decoded once per thread.

#### moe_q4k_m8

Runs: f32 MTP check only (`verify_record_experts.cpp`, `{(hidden+127)/128, m*used}`, group 128). The first token that routes to an expert computes it for all that do.

Read: 1-800, 938-1175, 1409-1627 of 1627. Repeats, proven with `work/qwen4-moe/cmp.py` (opcodes, regions, waits and messages equal; only register numbers, token flags and the missing first/last send differ): per-token blocks 665-711, 712-758, 759-805, 806-851, 852-897, 898-938 equal 618-664; 1176-1222, 1223-1269, 1270-1316, 1317-1362, 1363-1408, 1409-1449 equal 1129-1175. `.ze_info`: GRF 128, fused. `.cl` read in part (kernel body).

Hot loop: `L4472`..`L19464` (lines 418-1458), one of four row-group pairs; inside an outer loop over the 2 blocks (`L3832`, 395-1469). Per pair, per thread (8 rows): first token 186 instructions at lines 418-617 (110 ALU, 66 movs, 3 sends) plus the second half 970-1128; each further token 46 (42 mad/add, 4 address/send). Bytes per pair: 256 B of weights, 256 B of x a token. Iterations: 4 x 2 a thread; 16 threads an expert.

Waits:
- block header: send 401, first use 412 (ten address instructions apart, once a block);
- weights of the pair: send 431, first use 477 (`$6.dst`), about 45 instructions of x address and scale work in between; only one pair is ever in flight;
- x of the owner: send 444, first use 514; x of the next token: sent at the top of the current token's block (476, 623, 670, ...), used one block later.

Registers: 118 of 128 are referenced in lines 395-1469; unused r0-1, r13, r16-17, r43-45, r115, r127. No free run of 8.

Walk: the byte unpack needs two movs for every 8 floats (`mov :ub<4>` then `mov :f <4;1,0>:ub`, lines 482-606), which the float pipe's same-offset rule forces; each weight takes `step*w - floor` once per pair and one `mad` per token; the summation order (dot of 4, then add) is the reference's and must stay. The 8-routes path (lines 22-94) is hand-written; the general path 95-132 divides once per thread. The stores (1475-1607) are one scattered `d32` of 8 consecutive rows per token, one message each already.

Findings:
1. Next pair's weights are not loaded ahead (send 431 comes after the previous pair's last use). It needs 8 free registers; there are none without restructuring the sums. Size unmeasured. Proof: studio case `moe_q4k_m8-1g` plus a small-shape case.
2. `studio/moe_q4k_m8` has GRF 256 (`cl-grf256`, 2x slower: 0.82 against 0.39 ms), so more registers by halving the threads is not the way.
3. Nothing else: arithmetic is one `mad` per weight and token after decode. Low value: f32 MTP only.

#### moe_router_m8

Runs: not for the real model. `verify_record_experts.cpp:28-34` records `moe_router_decode` when hidden is 2048 and the router rows are BF16 with 256 experts; this kernel is the other branch (and `tokens_test`).

Read: 1-954 of 954 (946-954 `illegal` padding). `.ze_info`: GRF 128, SIMD16.

Hot loop: lines 86-377, one iteration = 128 columns of two router rows (2 x 512 B of FP32, or 2 x 256 B BF16/high words at lines 91-113) against m tokens; per token 4 `d32x32t` sends of x and 16 `mad(16)`, plus 5-6 scalar address instructions and a `goto`. Tail for k%128: lines 417-605, 16 columns a round. Epilogue (608-934): per token and row, a 16-to-1 lane reduction and one scalar store.

Waits: row loads 126-133 (or 94-95) are waited at 155-172, after the four x loads of token 0; the x loads of token t+1 are sent after the `mad`s of token t and waited at the first `mad` (181/187, 209/215, 237/243, 264/270, 291/297, 318/324, 345/351): nothing lies between.

Registers: weights r48-79, x r4-19, sums r80-113.

Walk: two sum chains (acc0, acc2) are already interleaved; per-token predicates come from `r1.6` (m) and cost a flag restore per block; the unrolled epilogue repeats a 16-to-1 reduction per value, once per thread.

Findings: load the x tile of the next token before the current token's `mad`s (lines 175-186 above 155), size unmeasured; no value to the engine, which does not run this kernel. `studio` variant `rows1` was 1.085x on the 1 GB case (results/1g.jsonl: 83.50 against 76.98 ms), same remark.

#### moe_q5k

Runs: not run. It is recorded only when `Qwen4ZeMoe` weights have `q5k` set (`moe.cpp:74,96`); the field defaults to false (`moe.hpp:27`) and no line in `src/` assigns it (`grep '\.q5k\b|q5k=true'` finds reads only). Not read.

#### moe_iq4xs_f16

Runs: not run. No engine file names it (`grep iq4xs_f16 src/` without tests is empty); `group_experts_test.cpp`, `moe_joint_test.cpp` and the studio load it. Not read.

#### expert_lists

Runs: only with `--expert-cache-max-slots` (`expert_cache.cpp:169`), one group of 256 a layer and chunk; `zero bench` never records it.

Read: 1-171 of 171 (161-170 padding), studio README. `.ze_info` GRF 128, SIMD8.

Hot loop: `L1136` (lines 130-149), one round per tile entry of the longest list in the subgroup: 2 per-lane a64 dword loads/stores (copy of `order`), about 16 address instructions.

Waits: the load at 141 is waited by the store at 149: one round trip per entry, no overlap.

Findings: nothing worth doing (cache mode is paced by disk reads). A block copy of the list would need both sides contiguous per lane, which they are not.

#### expert_plan

Runs: only with the expert cache (`expert_cache.cpp:183-187`), one group of 256 per layer and forward call.

Read: 1-690 of 690 (682-689 padding). `.ze_info` GRF 128, SIMD8.

Hot loop: route count `L1304` (lines 159-244, four routes unrolled), rank/age search `RANK`, `OLD` (393-413, 455-475: one 32-byte SLM block and 8 compares a round).

Waits: each of the four route gathers in `L1304` is waited before the next is sent (171/172, 191/192, 211/212, 231/232); each search round waits its block (394/397).

Walk: conservative `{A@1}`; three barriers. Control latency, not bandwidth.

Findings:
1. Send the four route gathers of `L1304` first, then compare and count (r32-r35 are separate already). Cache mode only, README gives 6.5-12 us a layer for the whole kernel; unmeasured; bit-exact (atomics commute); small.

#### expert_fill

Runs: only with the expert cache (`expert_cache.cpp:193`), `{32 or 1, rows, 1}` x 128.

Read: 1-288 of 288 (278-287 padding), studio README. `.ze_info` GRF 128, SIMD8.

Hot loop: `L1576` (lines 144-266), per 16-byte piece of a row: two 128-byte gathers of staged gate/up (181/182), two scatters (189/190), in modes 1 and 2 a scratch copy (208/209) and the down plane (224/235 or 240-261). Each of the 8 lanes is a different expert.

Waits: every load is waited by the store that follows it: load, store, next piece, all serial within a thread.

Registers: r64 on are unused in the loop.

Findings:
1. Keep two pieces in flight (load the next before storing this one). Cache mode only; the copy sits behind SSD reads, so probably no time; unmeasured; medium.
2. GRF 256: 1.008x (`results/1g.jsonl`).

#### expert_pool_plan

Runs: only with the expert cache when layers share slots (`expert_cache.cpp:180-183`), one group of 256 per layer's pass.

Read: 1-915 of 915 (907-914 padding). `.ze_info` GRF 128, SIMD8, 26,624 B SLM.

Hot loop: `ROUND` (lines 571-725), one round per missed expert: apply blocked members, per-thread minimum over up to 20 register pairs, two SLM stores, barrier, two 128-byte loads, a 32-to-1 minimum; plus the count loop `L1304` as in `expert_plan`.

Waits: the four route gathers are serial as in `expert_plan` (171/172, 191/192, 211/212, 231/232); `STAGE` waits its 256-byte global and SLM loads (426) three times in series.

Walk: `{A@1}` on almost every instruction, so every chain runs serially even where independent (for example 538-556, the eight `or/and` mask steps).

Findings: nothing worth doing beyond the serial route gathers (same fix as `expert_plan`); README measures a step with misses at 11-19 us a layer, in a mode paced by the SSD.

#### vision_expert_rank

Runs: images with the expert cache only (`prefill_record.cpp:581-583`), one SIMD8 thread per expert.

Read: 1-31 of 31. `.ze_info` GRF 128, fusion off (the branch on the count, line 17).

Hot loop: none. Three serial one-dword messages (count, last route, order), one store.

Waits: each load at once, a dependency chain.

Registers: almost all free; not relevant without a loop.

Walk: the three loads depend on each other (count gives the address of the last route, that gives the address in order), so they cannot be sent together.

Findings: nothing found (256 threads, three scalar messages each; diagnostic size work in front of disk reads).

### qwen4-hc-ple

All 23 kernel folders of `shaders/qwen4/hc` and `shaders/qwen4/ple`. Read-only study: nothing was built, run or timed. Numbers are cited from studio
READMEs and results; everything else is marked "unmeasured". `{A@1}` counts are lines that are not sends.

#### Claims of the first read that did not hold

Round-one claims that did not survive reading every line:
- "`hc_up_q6k` weight loads are already issued early" was wrong: the early loads are `x`; weight rows are waited for at once.
- "Both q6k kernels use A64 addresses" was wrong for `_m8` (stateful A32).
- "`hc_up_mix_batch` is rarely reached" was wrong: it runs for every HC block of every layer in NVFP4 draft checks.
- Exact distances for `{A@1}` in `hc_up_mix_row` / `_gdn_decode` (ranked third) and in the `hc_down` kernels (tenth) are dropped: these are memory bound,
  and most of the counted waits are in setup code (hot loops of the four `hc_down` kernels hold 16, 17, 47 and 17).
- The tile-load miss in `hc_up_mix_batch16` / `_gdn` is shared by the 8 threads of a group, not 64.
- `ple_conv_decode` does not run on every decoded token, only with an FP32 KV cache.

#### Ranked findings

| rank | kernel | idea | why | expected size | effort | bit-exact |
|---:|---|---|---|---|---|---|
| 1 | ple_gate, ple_conv_batch | at one token (NVFP4 generation) dispatch 1 row, not 8 | 7 of 8 rows are computed from stale data and dropped | about 26 us a generated token (10.5 + 15.5, studio times of the two kernels) | small (engine only) | yes for row 0; check logits |
| 2 | hc_down_prefill, _long | re-measure `long_from=128`, likely 48-64 | the short kernel was replaced by a slower one after the constant was set; bits are equal | 30-60 us a dispatch at 64-120 tokens, 2.5-5 ms a short prompt piece, if two READMEs' tables from different sessions hold | small (one constant) | yes (README: identical logits) |
| 3 | hc_up_mix_gdn, hc_up_mix_batch16 | wait `.src`, not `.dst`, for the scale loads before the weight sends | scale and weight loads run one after the other | unmeasured, about 1 % | small | yes |
| 4 | hc_combine, hc_low, hc_up_q6k(_m8) | time the built studio variants at the engine's shape and ship | measured, never shipped | 1.055x, 1.11x, 1.02x on the 1 GB cases | small | yes by the studio's checks |
| 5 | hc_up_mix_short | uncached stores | cached stores; the only prompt up-mix from 9 to 48 tokens | 1.01-1.05x in `hc_up_mix_batch16`; unmeasured here | small | yes |
| 6 | hc_down_prefill | more than 8 tokens a group | each block of 8 re-reads 2.1 MB of weights | unmeasured; matters only below the threshold of rank 2 | large | yes (order unchanged) |
| 7 | ple_conv_decode | load weights and all history rows at once | about 13 memory round trips in series per thread | unmeasured (FP32-KV generation only) | medium | yes |
| 8 | hc_down_decode, _prefill, _verify | ask for the next step's `w` (decode: and `x`) when the registers die | waited for about 35 instructions after the send in decode | unmeasured, small (memory bound) | small | yes |
| 9 | hc_down_decode | overlap or move the norm pass | all threads pass a barrier before the first step | 3-4 us of about 40 a dispatch (cited) | medium-large | only if the sum order is kept |
| 10 | hc_up_mix_gdn, _batch16 | load the next octet's first tiles during quarter 3; split shared tile loads | about 40 instructions of cover against 300 elsewhere | unmeasured; all activation loads cost about 6 % (cited) | medium | yes |
| 11 | hc_up_q6k, _m8 | weight rows one turn ahead | waited for at once | unmeasured, small | medium | yes |
| 12 | ple_conv_batch + ple_accept, ple_conv_decode | wrapping history ring | 9 rows are rewritten where n are new | about 5-7 us a token (derived / README) | large | yes |

Loose end: the shipped `hc_down_decode` and `hc_down_prefill` were never timed as shipped (their READMEs).

#### hc_up_mix_row / hc_up_mix_gdn_decode

Runs: single-token steps (generation). `hc_up_mix_gdn_decode` for the attention-block connection of recurrent layers,
`hc_up_mix_row` for every other HC block (`src/runner/prefill_record.cpp:156-165`); grid `{1,128,1}`, group 64 (8 threads),
128 GRF, SLM 256 B.

Read: `hc_up_mix_row` 1-881 of 881. `hc_up_mix_gdn_decode` (907 lines): a comment- and space-stripped `diff` against `row`
shows it is the same instruction sequence plus three lines of extra argument load at the start and 17 lines at the end
(address carry, FP32 to FP16 hi/lo split, two 32 B stores); both added parts read in the diff output. `.ze_info` of both.

Hot loop: 63-694, two passes per thread (half the rank each). About 624 instructions a pass: no sends, 160 float
(144 `mad`, 16 `mul`), 275 `mov` (byte unpacking and the 42 copies at 649-692), 152 integer decode (`ror/and/shr/bfn/add/xor`),
10 sync. Mix phase 695-878: 2 of the 8 threads, about 180 instructions, 17 sends.

Waits: weight loads 36-43 and `x` loads 49-52 are all issued together; the first half's are waited at 56-62, immediately
before first use (58-93), with nothing else to do meanwhile; the second half's are waited at 649, after the whole first
pass, so they overlap it.

Registers: in the loop r0-r4, r6-r7, r68, r76-r79, r124-r127 are never referenced.

Walk: the decode is `((low | pair<<4) + 0x60) ^ 0x80` per byte (value - 32, exact, no carry between bytes); the two-`mov`
form at 129-136 (`:ub` to byte 0, then `:b` to `:f`) is what the float pipe's source-offset rule needs. The four quarter
chains are interleaved; the sums 72-75 are in GRF (three register reads).

Findings:
1. Nothing worth doing. A dispatch streams 8,192 rows x 212 B = 1.74 MB of weights, 25 us at 69.5 GB/s, while 1,024
   threads x about 1,400 instructions are a few microseconds of EU time (derived, not measured). Sums in `acc`, fewer
   decode instructions and dropping the 42 copies would not show.
2. `prefetch-mix` (mix-phase loads before the barrier) was tried: 0.99x at the engine's shape (README).

#### hc_up_mix_batch16

Runs: prompt pieces from 49 live tokens without the gdn fusion (`src/runner/prefill_record.cpp:176-186`), grid `{m/32,32,1}`, group 64, 256 GRF.

Read: all 3,083 lines, as `hc_up_mix_gdn` plus the differences. A comment- and space-stripped `diff` of the two files is 49 lines: the tile address
setup (lines 1-50 of the stripped file, read), the absence of the FP16 packing setup, and the tail, where one uncached 32 B `f32` store (`0x2202B704`)
replaces the FP16 split and two stores (read). Loop, waits and registers are therefore those of `hc_up_mix_gdn`.

Hot loop, Waits, Registers, Walk: see `hc_up_mix_gdn`; same line structure (loop from the `Loctet` label, 16 passes, 2,304 `mad`/`mul` a pass).

Findings:
1. The same early-wait at the scale loads (`sync.nop $0.dst`/`$1.dst` before the weight sends): make it `.src`, move `.dst` before the tile sends.
   Unmeasured, about 1 %.
2. The same short lead for the quarter-0 tiles of each octet. Unmeasured, small.
3. The same uncovered payload/destination overlap on `r46-r51`. Not a speed item.
4. Already done: uncached output store (1.014-1.051x), sums in `acc`, tiles, loads ahead in the mix phase, exact waits. Ruled out: wide moves
   (0.999-1.002x), cheaper gate rotate (0.996-1.003x), faster unpack (upper bound 1.01-1.07x with wrong results).

#### hc_up_mix_gdn

Runs: recurrent-attention prompts, fused with the gdn packing (`src/runner/prefill_record.cpp:170-175`), grid `{m/32,32,1}`, group 64 (8 threads of
8 channels, 32 tokens each), 256 GRF (4 threads a unit).

Read: 1-1540, 2156-2195, 2505-3121 of 3121. The rest is proven repeats: with register numbers, `acc` numbers and SBIDs masked, `diff` of quarter 1
(847-1502), quarter 2 (1503-2155) and quarter 3 (2156-2518) shows only the decode head (shift forms) and one address `add`; the differing lines are in
the diff output and were read. Also `.ze_info` and both studio READMEs.

Hot loop: `Loctet` 171-2827, 16 passes a thread (2 stream pairs x 2 rank halves x 4 octets). About 2,640 instructions a pass: 22 sends (16 activation
tiles of 256 B, 6 weight messages), 2,312 float (2,304 `mad`/`mul`, all into `acc` or from `acc`), 139 integer (decode), 125 `mov`, 42 sync. Mix
phase 2960-3116: once per token, 147 instructions, 7 sends.

Waits: tiles for quarters 1-3 are issued a quarter ahead (555-556, 629, 702 and their copies): not waited at once. Tiles of quarter 0: sends
187-190, first use 228/229, about 40 instructions later. Weights: sends 2528-2537 in the previous octet, waited at 192-197 (ahead). On entry from
`Lhalf`, sends 161-170 are waited at 192 (about 20 instructions). Scales: sends 143/145 waited at 150-151. Mix phase: the next token's rows are loaded
ahead (3007-3011).

Registers: never referenced in the loop: r22-r29, r78-r79, r88-r109 (30 plus), and r192-r255 hold the finished gates.

Walk: per quarter and stream the order is decode (about 30 instructions, `bfn` form), then 4 token tiles x (8 `mul`, 56 `mad`, 8 `mad` into the
per-token sums). Accumulators are in `acc0`-`acc7`, weights are scalar-free, tiles are block loads. Nothing to remove in the arithmetic (about
36,900 float instructions a thread, fixed by the bits, README). The 64 `mov`s of 2835-2898 cost nothing (README).

Findings:
1. 150-151: `sync.nop $0.dst`/`$1.dst` waits for the scale loads to arrive before the six weight loads are issued (157-170), although the only hazard
   there is overwriting `r78`/`r79`, the scale sends' payload (`$0.src`/`$1.src`, as 848-851 does it). Scales are first read at 199. Change to `.src`
   and put the `.dst` waits before 187 (which reuses `$0`/`$1`): scale and weight loads then run side by side, not one after the other. 4 times a
   thread. Same bits. Size unmeasured (one load latency of about 40,000 instructions, so about 1 %). Proof: variant plus timing.
2. 187-190: the quarter-0 tiles of every octet are issued only about 40 instructions before use, the other quarters' about 300. During quarter 3
   `r46-r61` are free except for the address registers at 2524-2534 (move those to `r88+`): issue the next octet's first two tiles there. Same
   bits. Unmeasured, small (bounded by the 6 % that all activation loads cost in the README).
3. 2528-2537 send `r46-r51` as payload; 187 writes `r46` again with no `$4.src`-`$9.src` wait on the path through 2827. About 290 instructions lie
   between, so it is practically safe, but it is not covered by the scoreboard (likewise `hc_up_mix_batch16`). Not a speed item; fix with finding 1.
4. 8 threads of a group request the same tiles at about the same time (rule "shared L1 misses"); unmeasured, at most the activation-load share.
5. 2962-2965: only the first indirect `mov` needs `{A@1}`; tiny, unmeasured.
6. Tried: mix loads ahead 0.99x, quarter pairs 0.99-1.02x, uncached `x16` stores 0.92-0.96x, `stores-streamed` 1.00x (README).

#### hc_up_mix_short

Runs: prompt pieces of 9 to 48 live tokens (`src/runner/prefill_record.cpp:180-183`), and recordings that serve any length; grid `{ceil(m/16),64,1}`,
group 128 (16 tokens x 32 channels x 4 streams), 128 GRF, SLM 8 KB. Compiled `.cl` build.

Read: 1-1766 of 1766 (plus `.ze_info`, `studio/hc_up_mix_short/hc_up_mix_short.cl`, the README table in `studio/hc_up_mix_batch16/README.md:119-130`).

Hot loop: 86-885, 8 times a thread (h at `L896`, o at `L1088`). About 800 instructions: 19 sends (3 weight loads, 16 block loads of 128 B of
activations), 580 float (576 `mad`, of them 129 into `acc` and 447 into GRF), 114 integer/address, 74 `mov`, 12 sync. Mix phase 901-1748: four
copies of about 190-260 instructions (exponential and divide as the compiler writes them), one per 4-token step.

Waits: weight loads 91-94, first use 135-143 (about 40 lines of address code between). Activation loads 106-127, first use 165 (40-60 lines;
shared by all threads, so mostly L1 hits). 368-385 used from 451, 589-594 from 658. No load is waited for at once.

Registers: in the loop only r0-r1 and r88-r89 are never referenced.

Walk: 1-70 setup (32 accumulators zeroed, 16 of them in GRF); 86-135 addresses and weight loads; 135-160 and scattered later the Q6_K decode; the
chains in three groups of 16 tokens' `mad`s (165-363, 396-585, 600-885), each chain starting with `0.0 + w * a`; 886-899 loop control; 901-957
gate stores (16 scattered SLM messages), barrier, `w` loads; 958-1748 the four token steps.

Findings:
1. 1158, 1356, 1554, 1748: the four stores are cached (`0x2200B704`). Uncached `0x2202B704` gave `hc_up_mix_batch16` 1.014-1.051x. One constant
   each, same bits. Gain at 16-48 tokens unmeasured; prove with a studio case and timing.
2. 447 of the loop's 576 `mad`s keep the sum in GRF and so read three registers; the skill measured 2.00 against 1.43 (no collision) and 6-9 %
   in `hc_up_mix_batch16` for sums in `acc`. The compiler build cannot be patched into that shape; it needs the hand-written kernel on batch16's
   pattern with 16-token groups (the README table shows batch16 itself loses below 49 tokens because it computes 32). Unmeasured, large.
3. 95-133, 364-372, 577-583: scalar address chains, about 100 an iteration; same remark as `hc_up_mix_batch` 2 (integer pipe, maybe no gain).
4. Nothing else found: loads overlap, no spill, no needless waits.

#### hc_up_mix_batch

Runs: the up-mix for a graph of projection width 8 that is not the fused recurrent one (`src/runner/prefill_record.cpp:150-153,188`): prompt pieces of
2 to 8 tokens in the non-recurrent blocks, and **every HC block of every layer in NVFP4 draft checks** (MTP, DFlash 2, n-gram), which borrow the
eight-row prefill graph (`src/speculation/verify.cpp:136`, `src/runner/ze.hpp:255-258`; with `pending` set nothing is fused). Grid `{1,64,1}`,
group 128: 1,024 threads, 8 tokens x 32 channels x 4 streams a group, whatever the live count. Compiled `.cl` build, 128 GRF.

Read: 1-1187 of 1187 (plus `.ze_info`, `studio/hc_up_mix_batch/hc_up_mix_batch.cl`, `bench/1g.yaml`, `results/1g.jsonl`).

Hot loop: 100-701, run 8 times a thread (h = 0,1 at `L1096`, o = 0..3 at `L1280`). Per iteration 601 instructions: 35 sends (3 weight loads of 8
bytes a lane, 32 block loads of 32 B of activations), 292 float (288 `mad`), 178 integer/address, 74 mov, 19 sync. About 104 of the integer ones are
scalar `add`/`shl` that build the 32 load addresses (109-161, 170-204, 549-583). Mix phase 713-1169: 455 instructions, once.

Waits: weight loads 106-108, first use 213-222 (covered). Activation loads 162-169 and 187-196, first use 261 onward (covered); 205-212 reuse tokens
`$8`-`$15` 40 lines after 162-169, so the send itself waits for the first eight loads. 584-591, first use 614 (25-30 lines: waited for nearly at
once; they are late because their destinations are still in use). Mix: the SLM gate load 780 is used at 797; residual and `w` loads are covered by
the exponential.

Registers: in the loop only r0-r1, r79, r83, r91, r116-r121, r123-r127 are never referenced; there is no room for a load ahead of the next iteration.

Walk: 2-84 setup (token row offsets r88-r100 once, `acc` zeroed). 100-108 weight loads. 109-212 address arithmetic and 24 activation loads. 213-260
and scattered among the `mad`s, the Q6_K decode (nibble/pair merge, `xor`, byte-to-float `mov`s); per lane and not reducible for this format.
261-548 the chains, sums already in `acc`; the first `mad` of each chain adds to a 0.0 register (a `mul` would give the same bits but costs the
same). 549-591 the last 8 addresses and loads. 592-697 chains. 698-712 loop control (SIMD8 `goto`/`join` around a uniform condition, three
instructions). 717-730 eight SLM stores, barrier 732-737. 752-815 `w`, gate and residual loads; 797-1168 the two token halves: `exp`, correctly
rounded-style divide (compiler sequence), one uncached store each (966, 1169).

Findings:
1. Never tuned by hand (the only variant, `grf256`, is 0.85x) and it is on the draft-check path, which the first round missed. From the 1g result
   (47.2 ms for 2,048 tokens x 24,576 channels) one 8 x 2,048 dispatch is about 15 us if the cost scales, about 1.2 ms over some 80 dispatches a
   check. Time one draft check by kernel before spending work. Effort large for a hand version.
2. 109-161, 170-204, 549-583: about 70 of the 104 address instructions can go (8 token offsets in one register, one SIMD8 add per quarter, then
   one `mov` into each payload register). They run on the integer pipe beside 288 float `mad`s, so the gain may be nil. Unmeasured, medium.
3. 752-815: the `w` and residual loads do not depend on the gates and could be sent before the barrier at 737. The first consumer is after 100 or more
   instructions of `exp`, so nothing is expected. Unmeasured, tiny.
4. Nothing else: the weight block is read in pieces that are all needed, the sums are in `acc`, stores are uncached, no `{A@1}` problem of note.

#### hc_up_q6k

Runs: f32-KV generation, per layer and block (`src/layers/hc.cpp:83`), grid `{256,1,1}`, 16 threads a group, 128 GRF. Compiled `.cl`
(`studio/hc_up_q6k/hc_up_q6k.cl`), stateless A64 addresses.

Read: 1-784 of 784 (and the `.cl`).

Hot loop: `L1312`, lines 109-526, two weight rows a turn, 4 turns a thread. 410 instructions: 10 sends (8 weight loads, 2 SLM stores), 9 syncs,
156 movs, 104 float, 124 integer/address. 424 bytes of weights a turn.

Waits: row A sends 120, 121, 128, 129; first use 130 (`$12.dst`), 131 (`$13.dst`), 191 (`$15.dst`): waited at once. Row B sends 330, 331, 338, 339;
first use 340 (`$1.dst`), 341 (`$2.dst`), 382 (`$3.dst`): waited at once. The 8 `x` loads (92-99) are issued once at the start.

Registers: in the loop `r4-r5, r36-r37, r41, r59, r71, r114-r115, r120-r127` are never referenced (about 14 free; `x` holds `r80-r107, r116-r119`).

Walk: per row about 14 instructions of 64-bit address work (110-129), 24 decode ALU ops (`shr/shl/and/bfn/add/xor`), about 60 `mov`s for byte to
float (`mov :ub` to byte 0, then `mov :f` from `:b`, because the source byte must sit at the channel's offset), 8 scale `mul`s, 32 `mad`s, a GRF fold
(301-307), one SLM store by lane 0 behind `goto`/`join`. Setup 22-108 is per thread. Epilogue 536-763 runs in 4 of 16 threads; the
`1/(1+exp(-g))` expansion is the IEEE division and fixes bits.

Findings:
1. Both rows' weights are waited for at once (120-130, 330-340). Request the next row (and the next turn) before the current row's arithmetic. 8 GRF
   are needed for a row (4 nibble, 2 high bits, 1 scales, 1 `d`); `r120-r127` are free. Size unmeasured; the kernel is at the memory limit on 1 GB
   (954 MiB in 14.8 ms), so the gain shows only if it is latency bound at the engine's 8,192 rows. Prove: studio variant at grid 256, bit check.
2. Stateless A64 math (27-91 once, 110-129 per row). The sibling `_m8` uses stateful addresses (`// ze-options:`). Try the same for this kernel; measure
   (AGENTS.md: not always faster). Unmeasured, small.
3. Studio variant `r4`: 14.52 vs 14.80 ms, 1.02x (`results/1g.jsonl`), not shipped; `r16` 0.98x. Time at the engine shape and ship if level or better.

#### hc_up_q6k_m8

Runs: MTP check, per layer and block (`src/speculation/verify_record.cpp:61`), grid `{256,1,1}`, 16 threads a group, up to 8 tokens, 128 GRF,
stateful A32 addresses.

Read: 1-827 of 827 (and the `.cl`).

Hot loop: `L568`, lines 44-580, one token pair a turn (4 turns at 8 tokens), two weight rows inside. 529 instructions a turn: 28 sends (16 `x` gathers,
8 weight loads, 4 SLM stores), 16 syncs, 147 movs, 192 float, 138 integer/address. Bytes a turn: 2 KB of `x` (L1), 424 B of weights.

Waits: `x` sends 71-86; first use spread from line 139 to 316 (not waited at once, but the weight sends 99-104 reuse their SBIDs and so wait for
four of them first). Row 0 weight sends 99, 101, 102, 104; first use 105-117: waited at once, every turn. Row 1 sends 210-213; first use 351: covered.

Registers: in the loop only `r36, r39, r44, r118-r119` are unreferenced (`x` holds `r45-r108`, 64 GRF).

Walk: 53-70 builds 16 gather addresses with `add3` from one base (invariant offsets, but each needs its own payload register; no immediate offset on
this hardware). Per row as in `_q6k`, plus a second token's `mad`s. Weights of the same two rows are loaded and decoded again for every token pair.

Findings:
1. Row 0 weights are waited for at once (99-117) in every turn; after the first turn they are cache hits. Move the four sends above the address block
   (52-70) or, better, keep row 0's eight weight GRFs across turns as row 1's stay in `r120-r127`. There is no room for the second without taking
   registers from `x`; the first gives about 35 instructions of cover. Unmeasured, small.
2. The decode ALU (106-124, 214-254: the packed `q` bytes) is redone for each pair although the result is the same; holding `q` (8 GRF a row) instead
   of the raw bytes (6 GRF) would skip about 20 instructions a row on turns 2-4. Needs 4 more GRFs; unmeasured, small.
3. Studio variant `r4`: 16.96 vs 17.28 ms, 1.02x, not shipped; `r1` 0.79x. Time at the engine shape.

#### hc_down_decode

Runs: every one-token `down` projection of a decoded token (`src/runner/prefill_record.cpp:156-165`, `src/layers/hc.cpp`), twice a layer: about 80
dispatches a token. Grid `{33 or 32, 1, 1}`, 8 threads a group, 256 GRF, SLM 1 KB. Hand kept, on the matrix unit since 2026-12-26.

Read: 1-530 of 530, README (`hc_down_decode_xmx`).

Hot loop: 201-450, 16 steps. 8 sends (2 weights of 256 B a lane, `x`/`w` 4 x 128 B, 2 scales); about 56 float instructions of conversion (213-268),
8 `mov(16)` weight copies, 104 of weight unpacking (305-408), 8 `dpas.8x1` (421-434), 2 `mad`, addresses. About 210 instructions a step. 1,040 bytes of
weights a step a thread, 2.1 MB a dispatch.

Waits: weights issued two steps ahead (286, 302), scales one (446) - good. `x`/`w` of the next step issued at 415-418 and waited at 209, about 35
instructions and 8 dependent `dpas` later.

Registers: 256 GRF; `r208-215` (after the norm loop), `r236-239`, `r248-253`, `r84-95` are free in the step loop.

Walk: norm pass (45-127) reads all of `x`, then 24 adds in series (98-121, order is part of the bits). `dpas` chains: two alternating, each waits for
itself. Unpack and conversion are as short as the FP16 split allows.

Findings:
1. 415-418: issue the next step's `x` and `w` right after line 268 - `r200-207` and `r176-183` are dead from there - instead of after the unpacking,
   about 110 instructions earlier. Same bits. Unmeasured; the kernel is mostly memory bound (README: 23.6 us with weights from cache, 45 from memory), so
   expect little. Proof: studio variant at the engine's shape.
2. The norm pass costs 3-4 us of about 40 (README "Where the time goes"; with 80 dispatches up to 0.3 ms a token). `hc_down_prefill*` take norms from
   the kernel before; here that means the producer of the residual computes them in the same order. Medium to large; same bits only if the order holds.
3. Loose end: the shipped variant (`weights-interleaved-scales-as-before`) was never timed (README). Time it first.
4. Tried (README): weights two steps ahead, prefetch, weights before norms - level or slower. More threads not tried.
5. `dpas` macros (`{Atomic}` on the pairs 421/422 and so on): untried here; no difference in `hc_down_prefill_long`. Low.

#### hc_down_prefill, hc_down_prefill_long

Runs: `down` of prompt pieces. `src/runner/hc_prefill.hpp:45-57`: below `long_from = 128` tokens `hc_down_prefill` (grid `{17, ceil(tokens/8)}`, 16
threads a group), from 128 `hc_down_prefill_long` (grid `{1, ceil(tokens/32)}`, group 256, SLM 64 KB). Both read the residual and add in one order
since 2026-12-26. Hand kept.

**Threshold finding (both kernels):** `long_from = 128` was set when the short kernel was another one (cheaper below 128). The short kernel shipped
2026-12-26 is slower than its predecessor at 32-120 tokens (`studio/hc_down_prefill_xmx/README.md`: 64 tokens 222-228 us, 120 tokens 263-300 us), and
`studio/hc_down_prefill_long/README.md` gives the long kernel alone 178-183 us at 40 and 253-258 us at 128 tokens. The bits are the same ("an engine
built to give every length to `hc_down_prefill_long` gave logits bit-identical"). So the crossover is probably near 40-64 tokens. The two tables come
from different sessions: measure both kernels side by side at 40, 48, 64, 88 and 120 tokens, then move the constant. One line; up to 30-60 us x 80
dispatches = 2.5-5 ms per short prompt piece if the tables hold. The count passed is `m`, a multiple of 8 (`src/runner/prefill_record.cpp:144`), which long needs for equal bits.

##### hc_down_prefill

Read: 1-594 of 594, READMEs.

Hot loop: token rounds 176-271 (per token of the thread: 2 `x` loads of 256 B, 64 float, 4 `mov(16)`, about 25 address), then per step 272-465
(8 `mov(16)`, 104 unpack, 8 `dpasw.8x8`, 16 `mad`, 6 sends). 16 steps.

Waits: `x` one round ahead (199-200 to 177-181), weights two steps (289-290 to 277), scales one step (461 to 437): good. `w` of the next step is issued
at 418-419 and waited at 168. Norms waited at once (59-60), once per thread.

Registers: nearly full; `r84-95`, `r112-119`, `r196-199`, `r252-253` free.

Walk: each block of 8 tokens reads all 2.1 MB of weights again (README "Not tried: more than eight tokens a group"); that is why long wins early.

Findings:
1. Threshold, above.
2. 418-419: `r176-183` are dead once the token loop ends (271); ask for the next `w` there, about 140 instructions earlier. Same bits, unmeasured, small.
3. `{Atomic}` pairs 422/423: no difference in long; low.

##### hc_down_prefill_long

Read: 1-1210 of 1210 (read in full, the four quarter copies and four tile copies included), README.

Hot loop: per chunk four passes of `Lpair` (219-893), each: convert a 64-channel quarter of the next chunk (about 60 instructions, 4 `send.slm` of
SIMD16), unpack two blocks of weights (519-622, 104 instructions), 2 weight loads, then up to 4 tiles of 12 `dpasw.8x8`, 16 `mad`, 2 SLM loads, 1 RAM
load. 32 chunks. Output loop `Lout` (1150-1207): one SiLU (about 40 instructions) and one store per token and thread.

Waits: designed as a pipeline - `x` one chunk ahead in turns (671-680 and siblings), weights one pass ahead (635-636 to 518), norm weights before the
unpacking (234 to 250), activations from SLM a tile ahead (660 to 704/765). One exception: every fourth chunk the four partial-sum loads are waited at
once (1009-1016).

Registers: 256 GRF, nearly all live; none free for a second load-ahead of the partial sums.

Walk: little left. The output loop is serial per token and could run two tokens' SiLU chains side by side, but it is a tail of about 1,300 of some
40,000 instructions a thread.

Findings: the threshold above. Otherwise nothing worth doing. The README's open points are the 4 % at 256 tokens with interleaved weights and the
partial-sum precision (changes bits, needs the user's yes).

#### hc_down_verify

Runs: draft checks, `m <= 8` tokens (`src/speculation/verify_record.cpp:58`, grid `{17,1,1}`) and their head (`verify_head.cpp:25`, `{16,1,1}`), 16
threads a group. Hand kept, on the matrix unit since 2026-12-26.

Read: 1-672 of 672, README (`hc_down_verify_xmx`).

Hot loop: 16 steps (249-559): `(m+1)/2` token rounds (271-365, per round 2 `x` loads of 256 B and about 64 float instructions), 8 `mov(16)`, 104 unpack,
8 `dpasw.8x8`, 16 `mad`, 6 sends. Before it a norm loop per token (57-113) and a serial add loop per token (123-169).

Waits: `x` one round ahead (293-294 to 272), weights two steps, scales one: good. `w` of the next step issued at 512-513, waited at 263. The norm loads
are waited at once (64-66).

Registers: as `hc_down_prefill`; nearly full.

Walk: same body as `hc_down_prefill`. All threads redo every token's norm sum (124-156); uniform but needed by each thread for its factor.

Findings:
1. 512-513: `r176-183` are dead after the token loop (365); ask for the next `w` there, about 140 instructions earlier. Same bits, unmeasured, small.
2. For `m <= 4` half of the `dpasw.8x8` rows are copies of other tokens. `8x4` would need another token-to-row layout; the gain of fewer rows was
   0-1 % in other kernels (tune-kernel skill). Not worth it.
3. README measures 46-72 us a dispatch for 1-8 tokens, faster than the kernel it replaced at every `m`. Nothing else found.

#### hc_combine

Runs: `live == 1` steps of the prompt recording and the decode path (`src/runner/hc_prefill.hpp:49-55`, `src/layers/hc.cpp:88-96`), draft checks
(`src/speculation/verify_record.cpp:68`); `{16, rows, 1}`, group 128. Compiled `.cl`.

Read: 1-147 of 147, `studio/hc_combine/hc_combine.cl`, case, results.

Hot loop: none; one value a lane, 8 values a thread. About 130 instructions: 3 argument block reads, integer division `row / streams` by the float
trick (32-56), a scalar sigmoid (102-130, uniform and already SIMD1), 3 loads (`residual` 85, gate 90, `block` 101), 1 store (133).

Waits: 85 and 101 waited at 131 (both issued ahead), 90 at 102. Registers: not a limit.

Walk: per thread, uniform work (division, sigmoid: about 60 instructions) is repeated by all 16 threads of a row and dwarfs the 3 instructions of
payload (`mad`, two addresses). That is the price of one value a lane.

Findings:
1. **Built, measured, not shipped**: `studio/hc_combine/variants/weight4` 1.056x (p10-p90 1.047-1.065) and `simd16` 1.031x against shipped, same
   bits (`results/1g.jsonl`, 2026-12-22; the shipped `.asm` has not changed in substance since). The rule "every studio gain without a regression
   ships" applies. The case is a 1 GB stream; the engine's dispatches are 64 groups, where `weight4` also cuts the threads by four. Proof: a case
   at `{16,4,1}` against `{4,4,1}`, then ship. Check width multiple of 512 (2,048 is).
2. 1-21: three argument block reads and local ids a thread (the start `ple_accept` dropped for 0.4 us a dispatch). Unmeasured.

#### hc_pack

Runs: prompt pieces, the add-and-norm before a `down` projection where `moe_hc_pack` does not serve (`src/runner/hc_prefill.hpp:87`), grid
`{tokens*streams,1,1}`, group 128 (16 threads, each 8 lanes x 16 channels), SLM 64 B.

Read: 1-153 of 153 (hand kept), `.ze_info`, README.

Hot loop: none; straight line per thread. 2 residual gathers of 8 floats a lane (20-21), scalar gate load (31), 2 block gathers (34-35), scalar
sigmoid (38-61), 16 `mad` (64-79), 2 stores (80-81), 16 squares in four `acc` chains (87-106), SLM sum by threads 0-1 (116-150).

Waits: gate waited at 36 after the block loads are issued (31-35): in order. Loads are waited once, at 63. Registers: not a limit.

Walk: nothing is redundant. 82 `sync.allrd` waits until the stores have read `r48-r63` although nothing below writes them (87-102 only read).
130-145 are 16 serial adds because the order is part of the result.

Findings:
1. Nothing worth doing for speed: the kernel runs at 69-71 GB/s (README), and the packed copy is gone since 2026-12-26.
2. 82: the `sync.allrd` can go (same bits); too small to show, unmeasured.

#### hc_mix

Runs: decode join (`src/layers/hc.cpp:58`), the head (`src/layers/head.cpp:45,50`), draft-check head (`src/speculation/verify_head.cpp:29`), MTP
(`src/speculation/mtp_cache.cpp:73`); `{m*hidden/128,1,1}`, group 128. Compiled `.cl`.

Read: 1-186 of 186, case and results.

Hot loop: 87-140, once a stream (4 in the engine): address arithmetic (88-103), 2 gathers (104-105), sigmoid with `math.exp` x2 and `math.inv`
per lane, the guarded division, one `add` into the sum (139).

Waits: `gate` load 105 waited at once (106); `normed` load 104 waited at 135. Each stream's loads are issued only after the stream before is done:
four load latencies in series per thread. Registers: about 60 of 128 used.

Walk: 72-86 and 88-102 form addresses with 64-bit `mach`/`mul` chains inside the loop although the step per stream is constant; the scalar part
144-163 (`streams` as a float and its guards) is per thread and uniform.

Findings:
1. 104-106: load all streams' `gate` and `normed` before the first sigmoid (unrolled for `streams == 4` or one stream ahead). Same bits. Matters
   only for the short dispatches it is used in (1 token: 256 threads, latency bound). Unmeasured, small; needs a hand-written loop.
2. Tried, no gain on the 1 GB case: `sg16` 0.996x, `vec4` 0.993x, `grf256` 0.91x (`studio/hc_mix/results/1g.jsonl`).

#### hc_low

Runs: MTP draft block only (`src/speculation/mtp_cache.cpp:71`), `{(m*rank+127)/128,1,1}`, group 128. Compiled `.cl`.

Read: 1-113 of 113, case and results.

Hot loop: none; one value a lane: load (42), multiply, scalar-free SiLU for values below `rank` (50-84), store (90).

Waits: the load is waited at once (43); nothing else could run meanwhile. Registers: not a limit.

Findings:
1. **Built, measured, not shipped**: `studio/hc_low/variants/v4` 1.109x (p10-p90 1.100-1.116) and `sg16` 1.101x against shipped, same bits
   (`results/1g.jsonl`). Ship one after a case at the engine's shape (`m*rank` values, a short dispatch). Small effect: MTP only.

#### ple_gate

Runs: PLE layer in NVFP4 generation and in prompt pieces under 32 tokens (`src/runner/prefill_record.cpp:95-103`) and in draft checks
(`src/speculation/verify_record.cpp:38`); grid `{4,rows,1}`, group 64 (8 threads a row, 256 floats a thread of each vector), 128 GRF, SLM 128.

Read: 1-1507 of 1507 (plus `.ze_info`, `studio/ple_gate/README.md`, `ple_gate.cl`, `bench/token.yaml`, result tails).

Hot loop: no loop for width 2048; straight line 9-1161, 1,153 instructions a thread (142 sends, 240 syncs, 246 mov, 429 float, 78 int/address).
Per thread: 96 block loads of 64 B (6 KB: key, residual, norm_key, norm_query, value, norm_conv, 1 KB each), 32 stores of 64 B (gated, normed),
3 SLM exchanges with fence + barrier (383-395, 840-852, 1025-1034). 1163-1485 is `LAny` (other widths), never taken by the engine (hidden 2048).

Waits: key/residual sends 108-214, first use 245 (covered by the address code 215-244). norm_key/norm_query sends 251-578 in a ring over r98-r125,
first use 427, each 40-110 lines after its send. value/norm_conv sends 694-800, first use 900 (value) after the gate math: covered.
No load is waited for at once.

Registers: 128 GRF are full in the loaded region (only r1-r2, r5, r20, r126-r127 are never referenced), so no load can be issued earlier than now.

Walk (setup, then in order):
- 9-73: per thread scalar address code (about 40 carry instructions) and, at 55-68, `sqrt(width)` and its reciprocal with the denormal guard
  (2 math). Uniform over lanes, threads and rows.
- 74-106, 215-244, 663-692, 801-830: per-lane 64-bit addresses; needed once each.
- 245-426: two independent 16-register norm chains, F distances already exact.
- 376-399 / 396-411: 16 serial adds in two chains that are not interleaved; `add x + 0.0` at 396 and 404 (needless, not harmful).
- 412-422: two `math.rsqt`; 417 `sync.nop {$6.dst}` holds the second chain until the first result arrives.
- 427-662: mul (scale), mul (weight), mad dot; nothing invariant.
- 831-899: the gate scalar (sqrt, 2 exp, inv) is computed by all 8 threads; uniform over the row but cheap.
- 900-1015 and 1047-1158: gate, norm sum, 16 stores; then normed, 16 stores. Nothing to remove.
- 1159-1161, 1487-1491: `sync.allrd`, `sync.allwr`, EOT.

Findings:
1. **One token computes eight rows.** `src/runner/prefill_record.cpp:96-103` dispatches `{streams,m,1}` with `m=projection_width(live)` = 8 at
   `live==1` (line 24); the kernel has no row count (lines 15-24 derive the row from the group id only). The decoder (line 89) uses `live`.
   32 groups of 8 threads run where 4 are needed. Rows 1..7 are built from whatever `key`/`residual`/`value` last held and `ple_accept` commits only
   `step` tokens. Fix: rows = `live` in recordings that do not follow rows. Size from `studio/ple_gate/README.md` (1 token 17.5-17.6 us,
   8 tokens 28.0-28.2 us): about 10.5 us a generated token. Bit-exact for row 0. Prove: `tokens_test` logit bits over many steps (NVFP4 and f32),
   draft-check tests, then graph timing. By reading, nothing consumes rows 1..7; not run.
2. 396-403 and 404-411: interleave the two 8-add chains (same addition order inside each chain, so bit-exact). A few tens of cycles a thread.
   Unmeasured, small.
3. 417: move the wait for the first `math.rsqt` down to its first use (423) so both square roots are in flight. One math latency a thread.
   Unmeasured, small.
4. 55-68 with 861-864: for width 2048 the reciprocal of `sqrt(width)` could be an immediate equal to what these instructions return (2 math and
   about 12 instructions a thread). Needs the value read back from the GPU to stay bit-exact; only worth doing while editing the file. Unmeasured, tiny.
5. 105 `{A@1}` in the file, and `sync.nop null {A@1}` + `math` pairs (57, 68, 415/416, 421/422, 869/870, 884/885, 888/889, 895/896, 1045/1046)
   where the distance could sit on the `math` with its token. Unmeasured; only the short cases can gain (long prompts: 143 MB at 67 GB/s, README).
6. Changes bits, needs the user's yes: the dot could be taken over `key*norm_key*residual*norm_query` in the same pass as the two norms and scaled
   afterwards, removing one SLM exchange and barrier a thread. Another rounding order. Unmeasured.
7. Recorded and not shipped: `t8-g256` 1.02x at one token (`results/token.jsonl`), 1-2 % by the README, halves the threads; `grf256` 1.01-1.02x on
   long prompts only; `t8-nowait` no difference and stale (predates the address-carry fix).

#### ple_gate_prefill

Runs: prompt pieces from 32 tokens (`src/runner/prefill_record.cpp:104-107`), grid `{4,n,1}`, group 32 (4 threads a row, 512 floats a thread of each
vector), 256 GRF, SLM 128.

Read: 1-1938 of 1938 (plus `.ze_info`, `ple_gate.cl`, README).

Hot loop: straight line 9-1536 for width 2048, 1,528 instructions a thread (142 sends, 238 syncs, 251 mov, 801 float, 78 int/address).
Per thread 96 block loads of 128 B (12 KB), 32 stores of 128 B, 3 SLM exchanges with barrier (first at 486-501). 1537-1916 is `LAny`, unused.

Waits: key/residual sends 109-215 (32, 16 tokens), first use 245; norm weight sends 256-418, issued during the norm sums; value/norm_conv loads
during the dot; stores 1151-1533 issued while the arithmetic goes on. No load is waited for at once.

Registers: 250 of 256 referenced between 108 and 1536 (never: r1-r2, r5, r24, r254-r255).

Walk: 8-71 setup (64-bit address chains 26-55, `sqrt(width)`/reciprocal 55-68, uniform); 75-107 and 216-245 per-lane addresses; 246-458 norms;
483-520 SLM exchange and two serial 8-add chains (505-512, 513-520); 521-531 two `math.rsqt`, the second chain waiting for the first at 526;
532-896 scale and dot; 897-1066 value addresses, loads, exchange; 1091-1140 gate scalar; 1141-1343 gated, norm sum, stores; 1344-1534 normed, stores.
The per-lane work is the data itself; nothing is invariant.

Findings:
1. Same as `ple_gate` 2 and 3: interleave 505-512 with 513-520; move the wait at 526 down to 532. A few tens of cycles in about 1,500
   instructions. Unmeasured, small.
2. 125 non-send `{A@1}` and `sync.nop` + `math` pairs (58, 69, 524/525, 530/531, 1111-1137). Unmeasured; long prompts are at the memory limit.
3. Changes bits, needs the user's yes: as `ple_gate` 6.
4. Otherwise nothing found: loads overlap, stores overlap, the kernel is bound by its 143 MB (README: `t4-g256` 1.04-1.06x over `ple_gate`, at the
   memory limit).

#### ple_conv_batch

Runs: prompt pieces (`src/runner/prefill_record.cpp:114,124`, grid `{32,tokens}`, group 128) and draft checks (`src/speculation/verify_record.cpp:45`,
`verify_joint_states.cpp:12`, 2-8 tokens). Hand kept (`c16-t1`).

Read: 1-381 of 381 (code ends there; the rest is padding), `.cl`, README.

Hot loop: no loop; 4 taps run lines 6-205 (about 190 instructions a thread, 16 channels x 1 token): 2 weight block loads (111, 120), 6 row block loads
(133-145), SiLU on 16 lanes, 1 store (204). `LAny` (206-375) is for other tap counts, which the model does not have.

Waits: all 8 loads are issued before the first use at 147. Waited correctly (`.src` for reused payloads, 139 and 142).

Registers: straight line, no pressure.

Walk: setup 6-105 builds two 16-lane address sets with one-lane `mov`s (58-78) and has leftovers: `add x, 0` (81, 85, 97, 103), `shl x, 0` (100),
a `uw` round trip (39-41). None of it matters for a prompt, which is at the memory limit (71 GB/s, README).

Findings:
1. **At one token the engine dispatches eight rows** (`src/runner/prefill_record.cpp:124`, grid `{32,m}` and `m` as the argument, `m = 8` at
   `live == 1`, line 24). This is the NVFP4 generation path (`src/runner/prompt.cpp:117-124`, a graph of width 1 per `forward(token)`). README: 1 token
   7.9-8.3 us, 8 tokens 23.4-24.0 us, so about 15 us a token. Rows 1..7 are not committed (`ple_accept` takes the live count) and nothing else reads
   them by my reading. Fix together with `ple_gate` 1. Bit-exact for row 0; prove with logits over many steps.
2. Nothing in the kernel itself. For 1-8 tokens the README already tried the shorter start (`-short`, `-block`: no difference).

#### ple_accept

Runs: after every prompt piece, draft check and accepted token batch (`src/runner/prefill_record.cpp:117-129`), `{64,1,1}`, group 128. Hand kept, tuned.

Read: 1-126 of 126, `.cl`, README.

Hot loop: 49-107, one history row an iteration: 1 gather (90), 1 store (106), address arithmetic, 8 lanes x 4 B each way.

Waits: load at 90 waited at 104, at once; rows move in order within the same buffer. Registers: not a limit.

Walk: start cost was already removed (no local ids, README: 0.4 us saved). The loop is at the memory limit for 590 KB (about 8 of 11 us, README).

Findings:
1. Only the history ring is left (see `ple_conv_decode` 2); README lists it as not tried, about 5 us of an 87 ms round. Several rows under way and 32
   channels a thread were built and gave nothing (README).

#### ple_conv_decode

Runs: generation with an FP32 KV cache only (`src/layers/ple.cpp`, last `add`, from `src/runner/record.cpp:29`, used by `Qwen4Ze::step`); with NVFP4
one-token steps go through the chunk graph and run `ple_conv_batch` + `ple_accept`. Grid `{64,1,1}`, group 128: 1,024 threads of 8 channels. Compiled
`.cl`.

Read: 1-200 of 213 (rest padding), `.cl`, case, results.

Hot loop: two loops. Taps (65-92, 3 iterations): 2 gathers (81, 85), `mad`, about 20 address and control instructions. History shift (152-181,
8 iterations): 1 load (166), 1 store (176), 2 waits, about 20 address instructions. Per thread 32 B per message.

Waits: tap loads are waited at once (85 to 86). The shift waits each load (175) before its store, one row after the other. Together with the first pair
(50-54) a thread does about 13 memory round trips in series.

Registers: 128 GRF, highest used about r83; rows can all be held.

Walk: 11 loads `r3`, which line 22 overwrites unread, and the second register of the send at 9 is overwritten at 18: one message and its wait are dead.
57-64 and 72-83, 153-165 form 64-bit addresses per lane in the loop although the stride per row is fixed. 113-141 is the long IEEE-guarded SiLU.

Findings:
1. Load all rows up front: weights as one `d32x4` load (four taps of a channel are adjacent), the 9 history rows together (the taps read rows 0, 3, 6 that
   the shift also reads), then the stores. About 3 round trips instead of 13. Same bits. This is latency in every decoded token; size unmeasured. Proof:
   studio case at `{64,1,1}` (the 1 GB case measures bandwidth, not this). Cleanest as a hand kernel shaped like `ple_conv_batch` c16.
   Only FP32-KV generation gains.
2. History traffic: the shift reads and writes 8 rows a token (2 x 262 KB, plus the new row) where a wrapping ring writes one row (33 KB). About 0.5 MB,
   roughly 7 us a token at 69.5 GB/s (derived; about 0.01 % of a token). Touches `ple_accept`, `ple_conv_batch` and state save/restore. Same bits.
3. 113-141: `ple_conv_batch` proved a shorter SiLU bit-identical for all 2^32 inputs (its README); the same sequence fits here (about 15 instructions of
   about 140 a thread). Small, unmeasured.
4. 9, 11, 21: drop the dead payload loads. Tiny, unmeasured.
5. Tried, no gain: `grf256` 0.96x, `simd16` 0.996x (`studio/ple_conv_decode/results`).

#### ple_decode, ple_decode_bf16

Runs: engram row decode, one dispatch per prompt piece or token (`src/layers/ple.cpp`, `src/runner/prefill.cpp:60`; BF16 or Q8_0 by the file,
`src/layers/ple.hpp:12-13`); `{hidden/128,tokens,1}`, group 128, 8 values a thread.

Read: `ple_decode` 1-87 of 87, `ple_decode_bf16` 1-75 of 75, `.cl`.

Hot loop: none. Q8_0: scale gather (55, eight lanes read one address), byte gather (59), convert, multiply, store (69). BF16: one `d16u32` gather (45),
shift, store (54). About 70 instructions a thread, most of them setup and 64-bit addresses (30-61).

Waits: each load is waited where it is needed; nothing else could run. Registers: not a limit.

Walk: per thread 3 argument block reads (1-23) for 32 bytes of output; the scale load is uniform but done per lane.

Findings:
1. Memory bound for prompts (derived: about 10 MB per 1,024 tokens, 150 us; about 262,000 threads of 70 instructions, roughly 70 us of EU time).
2. For one token (256 threads) a wider thread and ids from the thread number would shorten the start (`ple_accept` got 0.4 us this way). Tiny,
   unmeasured.

#### Not run

Every folder of the scope is loaded by the engine in some mode; none is dead.

### deltanet-drafting

Scope: 26 kernel folders (deltanet 12, speculation 6, dflash2 7, ngram 1). Static analysis only: nothing was built, assembled or run. All sizes are either derived from bytes and counts or quoted from studio READMEs; everything else is "unmeasured". "Verified" below means read in the `.asm`/host code; "guess" is marked as such. All proposals keep bits identical unless stated (none of them changes bits).

#### Claims of the first read that did not hold

Against the first-round text:
- `dflash2_topk_ze`: the first round missed its main cost, the insertion cascade of phase one, and guessed the whole kernel's room at 0.1 ms from the round loop alone.
- `dflash2_attn_ze`: the key loop sends 32 gathers per 8 keys, not 16.
- `dflash2_select_ze`: the first round did not see that the pair phase runs on one group of 16 threads.
- `screen_pair`: the first round called `unroll2` tried and the kernel done. `unroll2` is 1.057x faster, exact, and not shipped.
- `gdn_out_sigmoid`: vectorising the adds saves about 70 instructions a thread, not 120 (the gathers cost moves).
- `gdn_prefill`: the ranked item "split-line K/Q prefetch" is withdrawn. The README already shows that K, Q and values served from the cache make the kernel no faster at 1,024 tokens.

#### Best findings, ranked

All keep the bits. Sizes are derived or cited where said, else guesses.

| rank | kernel | idea | why | expected size | effort | bit-exact |
|---|---|---|---|---|---|---|
| 1 | gdn_decode | **Done 2026-12-27** (`studio/gdn_decode/README.md`). Write the recurrent state only every Nth token; keep a log of K, decay and deltas and apply pending updates in registers | decode is memory-bound on 2.1 MB read and 2.1 MB written per layer and token | derived: N=4 saves about 0.65 ms of memory time per plain-decode token; net of the extra work unmeasured | large | yes |
| 2 | dflash2_bf16 (context ingest) | Make the token tile the fast grid dimension (`.asm:11-12` and the host grid) | a 64-row call reads `fc` (42 MB) 8 times | derived: 336 MB to 42 MB per call for `fc`; after a long prompt about 0.1 s before the first draft, unmeasured | small | yes |
| 3 | dflash2_attn_ze | Keep 4-8 iterations of the value loop in flight (`:859-906`), then a row pointer and block loads | `context / 2` memory round trips in series per thread, loads waited at once, `r28-r97` free | up to most of 1.0 ms a step at 400 tokens, about 4x that at a full window (guess) | medium | yes |
| 4 | dflash2_topk_ze | Replace the 16 nested `goto` levels that copy the 32-register list (`:161-904`) by a `sel` chain | nearly every SIMD8 element has a lane that inserts: about 280-420 instructions against about 80 | a few tenths of 0.7 ms a step (guess) | medium | yes |
| 5 | conv + gdn_prefill | Run the value-head convolution inside gdn_prefill | V is depthwise, has no norm, and only gdn reads it | derived: 32 MB less per layer per 1,024 tokens, about 0.9 % of a prompt | large | yes |
| 6 | gdn_prefill + gdn_out_prefill | Fuse, so `delta` never goes to memory | 16 MB written and read per layer per 1,024 tokens | derived: about 0.45-0.9 % of a prompt at best | large | yes (same sum order) |
| 7 | dflash2_select_ze | Give the pair phase its own dispatch over many groups | it runs on the 16 threads of one group | guess 0.2 ms a step | medium | yes |
| 8 | dflash2_conv_ze | Ship the built `simd16` variant after a run at 8 rows | studio 1.28-1.33x, exact | the conv dispatches are under 0.9 ms a step | small | yes |
| 9 | screen_pair | Ship the built `unroll2` variant after a size check | studio 1.057x, exact | 1.057x of this kernel (joint drafting only) | small | yes |
| 10 | gdn_replay | Ask the next owed record ahead; later the deferred state write | owed loop waits at once (`:264-267` to `:283`), `r112-r127` free | under 1 % of a verify round (guess) | small / large | yes |
| 11 | mtp_gate, mtp_join_m | Send all row loads up front | 16 and 12 dependent round trips | microseconds to tens of microseconds a round (guess) | small | yes |
| 12 | dflash2_topk_ze round loop, dflash2_heads_ze, ngram_draft | Block loads in place of serial word reads; heads without 10 barriers | serial round trips | each 0.1 ms a step at most (guess); ngram unmeasured | medium | yes |
| 13 | conv, gdn_decode setup, gdn_out_q16, gdn_out_sigmoid | Earlier sends, byte moves, vector adds | see sections | tiny, not visible in the model | small | yes |

---

**DeltaNet**

#### conv

Runs: prefill (all 30 recurrent layers, up to 1,024 tokens, grid {64}), plain decode (1 token), MTP/draft verify (up to 8); `runner/prefill_record.cpp:283`, `layers/gdn.cpp`, `speculation/verify_record_mix.cpp`.

Read: `.asm` 1-157 of 157, `studio/conv/conv.cl`, `README.md`.

Hot loop: `.asm:77-136`, one token and 16 channels a thread (SIMD16): 1 load, 1 store, 4 `mad`, 3 register moves, `exp`, `inv`; for the normalized heads also 13 instructions of pair sums, SLM store, fence, barrier, SLM load, 8 dependent adds and `rsqrt`.

Waits: the next token's `x` is sent at `:93`, before the math, and used at `:78`; the store `:132` is only waited for its address. Before the loop: step, history and taps `:50-57`, then `sync.allwr` `:73`, then the first `x` `:76`.

Registers: 128 GRF; the loop (16 lanes) does not use `r38-r57` or `r80-r126`.

Findings: state of the kernel first. 1,024 tokens run at 67 GB/s (studio README), so arithmetic, message shape, barrier batching, compaction and cache hints are settled (all tried there). `grf256` 0.99, `token-ranges` 0.83-1.10.

1. Fusion of the value heads into `gdn_prefill` (rank 2). `gdn_prefill` reads V for exactly its 8 rows per token (`studio/gdn_prefill/gdn_prefill.cl`, `value = x4[t*8192 + 4096 + row + r]`), and V has no L2 norm, so each thread can convolve its own 8 channels: 8-lane mul + 3 mad, SiLU (mul, math.exp, add, math.inv, mul), about 10 instructions beside 512 per token. conv then runs heads 0-31 only. Per layer and 1,024 tokens this drops the 16 MB write of V's y and the 16 MB read of V's x by conv (gdn then reads raw x in place of y). Needs: taps (128 B a thread) and V history (96 B a thread) in gdn_prefill, the history stored at the end, the other paths (decode, verify replay, joint, paired) unchanged or forked. Proof: bit compare of delta/state/history against conv + gdn_prefill, then `zero bench` pp.
2. One token: the first x load is sent only after the step, tap and history loads have returned (`shaders/qwen4/deltanet/conv/.text.conv.asm:73` `sync.allwr ($4,$5)`, send at `:76`), although its address `r13` depends on neither. Sending it beside `:50-51` removes one load latency per dispatch. The 0-token exit must then still be legal (x has at least one row). Proof: studio timing of 1 token with `timing/layers.cpp`. Expected tiny.

#### conv_commit

Runs: MTP commit after each verify round, 30 layers, 0-8 accepted tokens (`src/speculation/verify.cpp`).

Read: `.asm` 1-108 of 108, `studio/conv_commit/conv_commit.cl`, `README.md`.

Hot loop: none. Straight line with up to 4 loads and 1 store of 16 lanes.

Waits: the loads are sent at `:42`, `:56`, `:68`, `:80`, waited at `:83`, `:88`, `:91` (branch by the number of accepted tokens), stored at `:92`.

Registers: one value set of 16 lanes per tap; not a limit.

Findings: nothing worth doing. 5.7 us a layer for 3-8 tokens (README), about 0.17 ms of a 70-90 ms round.

#### gdn

Runs: not for the supported model. `src/layers/gdn.cpp:50,69-76` takes `gdn_decode` for 16 key and 32 value heads and `gdn` only for other counts; `src/runner/prefill.cpp:88-89` loads `gdn_decode`/`gdn_prefill` for that shape, so the `add("gdn", ...)` fallback at `src/runner/prefill_record.cpp:291` is not reached. The other callers are tests (`gdn_replay_test.cpp`, `gdn_prefill_test.cpp`, `tokens_test.cpp`), where it is the oracle. `runner/prefill.cpp:94` still loads it at start-up.

Read: not needed (not dispatched).

#### gdn_decode

Runs: plain decode, once per recurrent layer and token (`src/layers/gdn.cpp:71`, grid {2,32}, group 128, 1,024 threads); also one-token prefill recordings. Speculative rounds use `gdn_replay`.

Read: `.asm` 1-482 and 483-716 of 716, `.text.Intel_Symbol_Table_Void_Program.asm` 1-22 (an empty program, not a kernel), `studio/gdn_decode/gdn_decode.cl`, `README.md`.

Hot loop: none; four state rows a thread, straight line. 16 state gathers and 16 stores of 128 B, 8 K/Q gathers, 5 scalar loads, 1 store of 4 results; 256 `mul`/`mad` of the two products, 128 of the state update; about 230 address instructions.

Waits, in the order of the chain: the step count `:15` -> `:22`; `dt` and `a` `:84/:90` -> `sync.allwr` `:91`; the 16 state gathers `:190-205` -> `sync.allwr` `:206`; K/Q/scalars `:254-265` -> `:266`, `:274`; Q again `:620` before the second product.

Registers: full (state 64, K 16, Q 16, addresses in the K/Q registers).

Findings:
1. Lazy state writes. Every token loads the 2 MB state of a layer and stores all of it (`:554-561`, `:612-619`). A kernel in the style of `gdn_replay` would read the state, apply up to N-1 logged updates in registers, compute the token, append K, decay and deltas to the log and store the state only every Nth token: the same FP32 operations in the same order, so the same bits. Saving per deferred token: the 2 MB write. With N = 4: 1.5 MB a layer on average, 45 MB a token, about 0.65 ms of memory time at 69.5 GB/s (derived; the run is memory-bound per README, ALU 1.6 %). Cost: a log of some tens of KB per layer and token, 128 ALU per thread and pending token, and every other reader of the state must `settle()` first (`src/speculation/gdn_pending.*` has the machinery). `gdn_replay` as it is does not do this: it stores whenever it applied anything. Layers can store on different tokens to keep the token time even. Plain decode only. Proof: studio prototype over 30 layers, state bit compare after settling, then `zero bench` tg.
2. Two scalar round trips come before the state is even requested: the step count is waited at `:22` and `dt`, `a` at `:91` (`allwr`, where only the address registers `r16`, `r17` need to be free, and neither value is used before `:268`). Move the two scalar loads to the group at `:254` and test the step count just before `:190`, after the 96 address instructions. Same bits. Probably little: the `log1p-wide` variant that had all data loads in flight at once gave 0.99-1.00, so the run waits for bandwidth. Unmeasured.
3. Fusion with `gdn_out_sigmoid` (one dispatch and one 16 KB round trip less a layer) needs one group a head and 8 rows a thread (256 GRF). Unmeasured, small beside item 1.
4. Tried and closed (README): pointers against surfaces, rows per thread, bank placement, wider messages, sum tree, `grf256`, cache hints (the uncached store ships).

#### gdn_out_prefill

Runs: prompt pieces of 40 tokens or more, 30 layers, grid {(vh+15)/16, (live+1)/2}, group 128 (`src/runner/prefill_record.cpp:297-307`).

Read: `.asm` 1-987 of 987, `studio/gdn_out_prefill/gdn_out_prefill.cl`, `.ze_info` (128 GRF).

Hot loop: none. A thread handles one head and two tokens, four unrolled blocks: setup and `x` loads `.asm:1-70`, norm `:71-190` (64 scalar adds in the required order), block 0 `:191-389`, block 1 `:392-579`, block 2 `:582-768`, block 3 `:771-953`; about 180 instructions a block, of which per token 8 `math.exp`, 8 `math.inv`, 16 `mul`, the peak `sel` chain and about 30 byte-packing moves. Per thread 1 KB of `x`, 1 KB of `z`, 512 B of norm weight in, 512 B of codes and 16 B of peaks out.

Waits: `x` loads `:40-59` -> first use `:71`; gate loads of block 0 `:64-65` -> `:191`; gate loads of blocks 1-3 `:407-408` -> `:409`, `:596-597` -> `:598`, `:785-786` -> `:787`: waited at once. Stores are not waited.

Registers: nearly full during the block math (`r57-r86` hold the `x` of the later blocks).

Findings:
1. The gate loads waited at once are a tried idea: `rows2-early` (all gates up front) is level at 1,024 tokens and lower at 8 (`studio/gdn_out_q16/README.md`, 2026-12-23). The kernel runs at the memory limit (72 GB/s), so no load schedule or instruction saving moves it at that size.
2. Below the limit only: `shr` by 8 then a byte move (`:314-315`, `:335-336`, `:344-345`, `:350-351` and the three copies) can be a `:b` region on byte 1 of the converted dword: 32 of about 980 instructions. Same bits. Not worth a variant by itself.
3. Fusion with `gdn_prefill`: `delta` (16 MB per layer per 1,024 tokens) exists only for this kernel. The RMS norm is per token over a value head, which is split over the 16 threads of a `gdn_prefill` group, so it needs an SLM exchange and a split barrier per token or batch of tokens, and whole-line output writes. Less traffic; unmeasured; large rewrite.

#### gdn_out_q16

Runs: prompt pieces below 40 tokens (and follow-rows recordings), grid {2, tokens} (`src/runner/prefill_record.cpp:297-307`). 17-18 us at 8 tokens (studio).

Read: `.asm` 1-465 and 466-562 of 562, `studio/gdn_out_q16/gdn_out_q16.cl`, `README.md`, `results/1g.jsonl`, `m1024.jsonl`.

Hot loop: none; one head of one token a thread, straight line. 12 vector loads of 128 B and the count, about 40 scalar `add` for the sum of squares, 16 `math.exp`, 16 `math.inv`, then per 32-channel block (4 of them): the peak reduction, one `math.inv` behind `goto`/`join`, 4 `rnde`, 4 `mov` to integer, 4 `shr`, 12 byte `mov`, 2 stores of 32 B and one of 4 B.

Waits: the value loads are all sent at `:32-50` and first used at `:51`; the count (`:14`) is waited before them (`:16`).

Registers: not the limit.

Findings (all per head, all same bits, all small):
1. The two bytes of a code can be raw byte moves from its dword (`mov r15.2<4>:b r12.0<4;1,0>:b`, and byte 1 as `r12.1<4;1,0>:b` for the high half): `.asm:262-276` and `:286-295` and their three copies use 4 `shr` and 12 `mov` where 8 `mov` serve; 32 instructions a head. The kernel already moves a byte to another offset (`:275`), and whether the source offset 1 is accepted needs an assembly probe.
2. `peak > 0 ? 32767 / peak : 0` is a `goto`/`join` block four times (`:309-318`, `:395-403`, `:480-488`, `:220-228`): `math.inv`, `mul` and a predicated `mov` of 0 are about 4 instructions less each.
3. The half-line stores are the known cost; the two-rows form ships as `gdn_out_prefill` from 40 tokens and is slower below (README). Closed.
No gain visible in the model is expected from 1 and 2: the kernel runs only on short pieces.

#### gdn_out_sigmoid

Runs: plain decode (grid {2,1}) and MTP/draft verify (grid {2,tokens}), 30 layers (`src/layers/gdn.cpp:78-79`, `src/speculation/verify_record_mix.cpp:48`).

Read: `.asm` 1-381 of 381, `studio/gdn_out_sigmoid/gdn_out_sigmoid.cl`.

Hot loop: none. One head of one token a thread: 12 block loads of 128 B (`:43-80`), 16 `mul`, 128 scalar `add` for the sum of squares (`:88-226`), 16 `math.exp`, 16 `math.inv`, 48 `mul`, 2 block stores of 256 B (`:358-360`).

Waits: one: loads `:43-80`, first use `:84`.

Registers: full around the sum of squares; not needed.

Findings:
1. The scalar adds can be vector adds of the even and odd lanes gathered by raw moves, the form `gdn_replay` already uses, with the last 8 adds kept in order: about 70 of about 300 instructions less. Same bits. One dispatch a layer on 1.5 KB a thread: no visible gain in the model expected (unmeasured). The studio variant `thread` was 0.67x.

#### gdn_prefill

Runs: prompt chunks and exact-prefix verify, grid {1,32}, group 128, 30 layers (`src/runner/prefill_record.cpp:277,287`).

Read: `.asm` 1-797 of 797, `.ze_info` (256 GRF, 4 threads), `studio/gdn_prefill/README.md`, `bench/m1024.yaml`, results.

Hot loop: `.asm:121-746`, one token and 8 rows a thread, `tokens` iterations: 8 K/Q gathers of 128 B (`:125-132`), 3 scalar loads (`:122-124`), 1 store of 32 B (`:744`); 512 `mul`/`mad` (two products 128 each, state update 256), about 25 gate instructions, 2 x 21 pair-sum instructions (`:306-326`, `:720-740`), 10 address adds (`:134-143`), one scale (`:742`), the loop counter. 1 KB of K/Q read and 32 B written a thread and token. State in `r32-159` for the whole chunk. Before the loop: 3 scalar loads, 32 state gathers (`:78-111`), 4 address registers; after it 32 uncached state stores (`:750-782`).

Waits: `sync.allrd` `:133` (sources only; the pointers advance behind it). Gate inputs `:122-124` -> `:147-148`; K `:125-128` -> `sync.allwr` `:157`, about 25 instructions later; Q `:129-132` -> about `:590`, 430 later.

Registers: `r249-255` and a few single ones are free. A whole token ahead does not fit.

Findings: none new that the README's measurements leave open.
- Loading ahead was built five ways (`early`, `early-tree`, `double`, `double-mov`, `late`), 0.91-1.00.
- With K, Q and the values always from the cache the kernel is no faster at 1,024 tokens (README, 0.95-0.97), so their misses do not set the pace from 256 tokens on; the 512 `mul`/`mad` do, and fewer of them changes the bits.
- Below that the 4 MB of state load and store dominate; the 32 state loads go out in two halves (`sync.allwr` of all 16 tokens at `:95`; the hardware has 16), with 2 MB in flight across the threads either way.
- Fusions: see `conv` item 1 and `gdn_out_prefill` item 1.

#### gdn_proj

Runs: plain decode only (fused residual add), grid {64}, group 128, 30 layers (`src/layers/gdn.cpp:80-84`).

Read: `.asm` 1-569 of 569, `studio/gdn_proj/gdn_proj.cl`, `README.md`, `bench/1g.yaml`, results.

Hot loop: `.asm:62-509`, 8 iterations of two 256-column tiles, two rows a thread. Per tile: 4 activation loads of 256 B, 4 weight loads of 128 B, 2 scale loads of 32 B, about 112 byte-to-float `mov` and 68 `mul`/`mad`, 10 address adds.

Waits: weights and scales of the next tile are asked before the current one is computed (`:75-80`, `:300-305`); activations are asked at the end of the tile before (`:285-288`) and waited at `:67`/`:291`.

Registers: two banks of weights, activations 32, sums 4; full.

Findings: nothing worth doing. It waits for 8 MB of weights a layer, about 70 GB/s in the model (README). The conversion moves are most of its instructions (bytes 1-3 take two moves each, byte 0 one) and are not seen there; the 32 scalar adds after the loop (`:536-565`) likewise. One open oddity, not a finding: the studio case (one dispatch, 8.6 MB) takes 0.21 ms, which is about 43 GB/s.

#### gdn_rates

Runs: prompt pieces of 2 tokens or more, 30 layers, grid {4, m/8}, group 64, behind `dense_q5k_row` (`src/runner/prefill_record.cpp:256-263`). About 3.3 ms of the 1,570 ms of 1,024 tokens (studio README).

Read: `.asm` 1-374 of 374, `studio/gdn_rates/gdn_rates.cl`, `README.md`.

Hot loop: `.asm:56-283`, 8 iterations a thread: 11 sends (2 x 256 B weights, 8 x 128 B `x` and its error, 2 scale loads), 8 `dpas.8x8`, 16 `mad`, about 160 byte-unpacking moves (`:86-165`, `:191-265`), 10 address and loop instructions. 1.5 KB an iteration.

Waits: weights `:63` -> `:86` (22 instructions) and `:178` -> `:191` (12), inside the iteration; the `x` blocks `:68-82` are first used at `:141`. Nothing of the next iteration is in flight.

Registers: about 24 are never named (`r80-r95`, `r114-r118`, `r122-r126`).

Findings:
1. Untried (README): `dpasw` or groups of 32 rows (grid {2, m/8}) to halve the activation reads from L3. Unmeasured; the kernel is 0.2 % of the prompt.
2. Guess, small: `prefetch-weights` was measured on the one-token case only (1.04-1.05), not at prompt sizes. At 1,024 tokens the kernel is at about 90 % of the memory limit (8.4 MB of activations in 132 us); at 64 tokens it is not.
3. Guess, doubtful: the unpack takes 4 SIMD8 moves per output register. An integer-pipe `mov (16) :w <- :b<4;2,1>` and `mov (16) :hf <- :w` halve the instruction count but not the ALU passes. Same bits.

#### gdn_rates_decode

Runs: prefill recordings at exactly one live token, 30 layers (`src/runner/prefill_record.cpp:260`).

Read: `.asm` 1-467 of 467. No studio folder of its own (`studio/gdn_rates/README.md`, decode sweep).

Hot loop: `.asm:58-285`, the same instructions as `gdn_rates`'s loop (read in both). The epilogue (`:288-451`) is the older one with 16 SLM gathers instead of 2 block loads, kept because it is faster at one token.

Waits and registers: as `gdn_rates`.

Findings: nothing worth doing. It runs in the tail of `dense_q5k_row` with no barrier between, so its time is not expected to reach the token time (README; `prefetch-weights` 1.04-1.05 and `inline-surfaces` 0.98 tried).

#### gdn_replay

Runs: every MTP and DFlash verify pass, 30 layers, 2-8 new tokens plus the accepted ones of the last round, grid {2, vh}; `settle()` before other state readers (`src/speculation/gdn_pending.cpp`).

Read: `.asm` 1-949 of 949, `studio/gdn_replay/gdn_replay.cl`, `README.md`.

Hot loops:
- State load `.asm:147-260` (16 addresses of 6 instructions, 16 gathers of 128 B each) and store `:414-528`, once per dispatch: memory-bound (2 MB each way per layer).
- Owed tokens `Lowed`, `:263-412`: 4 block loads, 64 `mul`, 64 `mad`, 14 address instructions a token.
- New tokens `Ltoken`, `:532-934`, about 400 instructions a token: 8 gathers (K, Q), 3 scalar loads, 64 `mad` for each of the two products (4 chains), 128 instructions for the state update, about 45 of address arithmetic, 30 scalar gate instructions.

Waits: owed loop sends `:264-267`, `sync.allwr` `:283`: waited at once, the next record is not asked for. First record only after all 16 state loads are back (`:260`). Token loop: K loads `:583-586` -> `:615` (30 instructions of gates and addresses in between); Q loads `:588-591` -> `:852`.

Registers: token loop full (64 of state, 16 K, 16 Q). The owed loop does not touch Q's `r112-r127`: room for one record ahead.

Findings:
1. The deferred state write of `gdn_decode`'s finding applies here too: a log over N rounds, the state written every Nth round. Upper bound about 0.7 ms of a 70 ms round at N=4 (scaled from the store's share, not measured), less the replay of up to 8N owed tokens (about 128 float instructions per owed token and thread). Do it only after the decode case.
2. Ask for the first owed record beside the state loads, and for record t+1 while applying record t (`r112-r127` are free in that loop; `.asm:263-283`). Saves up to one round trip per owed token; unmeasured, probably well under 0.5 % of a round. Same bits.

Looked at and left: the dot chains are fixed by the bit order and already run 4 rows side by side; the K/Q gathers cannot become block loads without changing the register order the chains rely on; no registers to load the next token's K/Q ahead.

---

**Speculation (MTP)**

#### mtp_gate

Runs: after each draft of an MTP chain, grid {(vocab+1023)/1024} = 243 groups of 16 threads, then one deciding group (`src/speculation/draft_gate.cpp`).

Read: `.asm` 1-541 of 541, `studio/mtp_gate/mtp_gate.cl`, `bench/*.yaml`, `results/1g.jsonl`, `src/speculation/draft_gate.cpp`.

Hot loop (mode 0): `.asm:133-163`, 8 rows a thread, 8 iterations: gather of `exact` (`:141`), branch, mostly a second gather of `screen` (`:150`, every row not rescored), `add`, `mul`, `math.exp`, `add`; about 25 instructions of which 12 are addresses.

Waits: both loads are waited where they are sent (`:141`->`:142`, `:150`->`:155`): 16 dependent round trips a thread, after two more for `best[0]` (`:95`) and `exact[pick]` (`:111`).

Registers: r10-r36 are free in the loop.

Findings:
1. Send the 8 + 8 gathers (16 GRF) before the loop and before `best[0]` is waited, keep the per-lane add order. `screen` then is read also for rescored rows. Same bits. A lane's 8 rows of one iteration are contiguous, so 32 B block loads also serve. Size: 2 MB a draft, about 16 us a draft at the speed the studio case reaches, so a few tens of us a round at most (unmeasured). The studio case fills `exact` with finite noise and never takes the `screen` load: a proof needs `-inf` rows.
2. Mode 1 is one thread reading single dwords from the host-visible state, each waited: `state[1]` (`:238`), per draft `probability[i]` and `rate[bin]` (`:285`, `:350`), `best[0]`, `threshold`, `state[1]` again (`:396`). One 64 B block load gives the whole state (`p` is already in a register). About 10 round trips a gate; unmeasured, microseconds.

#### mtp_join

Runs: not by the engine. The only `load` is a test (`src/speculation/mtp_tile_test.cpp:12`, the scalar oracle of `mtp_join_m`); `src/speculation/draft.cpp:17` loads `mtp_join_m`.

Read: not needed (not dispatched).

#### mtp_join_m

Runs: once per MTP draft (grid {4 streams}, `src/speculation/draft_record.cpp:27`) and for the MTP cache warm-up (grid {4, tokens}, `src/speculation/mtp_cache.cpp:57`).

Read: `.asm` 1-463 of 463, `studio/mtp_join_m/mtp_join_m.cl`, `bench/1g.yaml`, `results/1g.jsonl`.

Hot loop: two straight passes over width 2,048, four chunks of 16 floats a lane each. Pass one `.asm:53-135`: per chunk 2 loads of 128 B (`e`, `h[s]`), 8 `mad`. Pass two `.asm:270-441`: per chunk 4 loads (`e`, `enorm`, `h[s]`, `hnorm[s]`), 8 `mul`, 2 stores of 128 B. Between them the SLM reduction, 30 scalar adds in fixed order and an emulated divide (`:193-268`).

Waits: pass one waits each chunk before the next is sent (`:58/:62` -> `:64/:68`, then `:79/:83` -> `:84`, and so on): 4 dependent round trips. Pass two has 8: `e`+`enorm` (`:276/:281` -> `:291/:295`), then `h`+`hnorm` (`:300/:302` -> `:303`), per chunk.

Registers: pass one reuses `r10-r17` for all four chunks, which is what forces the waits; `r93-r126` are never named.

Findings:
1. Give the 8 loads of pass one their own 32 registers, send them at entry and keep them over the barrier; send the 8 `enorm`/`hnorm` loads at the barrier and multiply in place. 12 round trips become about 2 and `e`, `h` are read once. Same arithmetic. Size: a draft has 64 threads, so tens of round trips of L2 latency, some microseconds a draft (derived, unmeasured). The warm-up is at the memory limit already (studio 1g: 1 GB in 14.7 ms), no gain there.

#### screen

Runs: once per draft of a single MTP chain over 248,320 rows (`src/layers/screen.cpp:96`, grid {(tiles+7)/8}, group 128 = 16 subgroups, two per tile of 16 rows).

Read: `.asm` 1-189 of 189, `studio/screen/screen.cl` (the compiled baseline; the `.asm` is hand-written with `dpas`), `.ze_info`.

Hot loop: `.asm:85-147`, two 32-element blocks an iteration, 32 iterations a thread at width 2048: 6 block loads (2 x 64 B codes, steps, 64 B activations, scales; `:96-102`), about 20 cursor and loop instructions, per block 2 `mov`, 2 `not`, 2 `dpas.8x1`, 6 float instructions.
Waits: loads sent at `:96-102`, first use `:117-124` of the same iteration: one round trip an iteration, nothing carried ahead.
Registers: 128 GRF; `r68-r81` and `r90-r126` are never named, enough for one iteration ahead.

Findings: nothing worth doing. It reads 640 B a row = 159 MB a draft; two serial screens take 4.59 ms (`docs/joint-decoding.md:168`), about 69 GB/s, the memory limit. A load-ahead would not move it. A smaller screen format is a numerics matter and not proposed.

#### screen_pack

Runs: before each screen, one 2,048-value vector: grid {1}, 128 items of which 64 (8 threads) have a block (`src/layers/screen.cpp:80-86`). No README; variants `load-d32x8`, `simd16` with results (1g case).

Read: `.asm` 1-297 of 297, `.cl`, `.ze_info`.

Hot loop: none. Straight line per thread: 8 `d32x4` gathers (`:31-45`, 128 B per lane), about 31 `sel` for the peak (`:48-79`), scale store (`:82`), `math.inv`, 32 `mul`, 64 clamp `sel`, 32 `rnde`, 64 byte-packing moves, 2 stores (`:229`, `:278`).
Waits: all 8 loads are issued before the first is used (`:48`): nothing waited early.
Registers: 128 GRF, nearly all named; irrelevant.

Findings: nothing worth doing: about 250 instructions on 8 threads once per draft. (Side note: the recorded 1g results say `correct:false` for `shipped` too, so that case's oracle flag cannot be used as is.)

#### screen_pair

Runs: joint drafting of two sequences, grid {(rows+127)/128} (`src/speculation/propose_joint.cpp:77`).

Read: `.asm` 1-227 of 227, `studio/screen_pair/screen_pair.cl`, `results/1g.jsonl`.

Hot loop: `.asm:90-159`, one 32-element block a row, 8 rows a thread, `k / 32` = 64 iterations: 6 loads (codes, step, 2 x 32 B of activations, 2 block scales), 2 `dpas.8x2`, 2 `not`, 2 `mad`, about 8 other vector instructions and 25 of addresses.

Waits: sends `:95-115`, first uses `:132-144` of the same iteration: one round trip an iteration.

Registers: about 60 of 128 are never named.

Findings:
1. Studio holds `unroll2` at 1.057x (1.055-1.064, exact, correct) on the 1 GB case; it is not shipped. Check it at the engine's size and at small sizes, then ship. Same bits.
2. Below that nothing: it shares the code reads between the two sequences already, and `simd16` is 0.99.

---

**DFlash 2 (only with `--spec-type draft-dflash2`)**

Context: a draft pass is 5 layers; dense BF16 weights of roughly 96 MB per layer (derived from shapes), so the block pass itself is bound by weight streaming.

#### dflash2_attn_ze

Runs: once per layer per draft (5 layers), grid {16 heads, 8 rows}, group 128 (16 threads), window up to 2,048 keys (`src/dflash2/ze_pass.cpp:51`). Profile 1.0-1.1 ms of a ~105 ms step on a 366-token prompt (`docs/rfc-dflash2-qwen4.md`, attention review); more at longer context, not measured. No studio bench (only the `.cl`); add one first.

Read: `.asm` 1-1053 of 1053, `studio/dflash2_attn_ze/dflash2_attn_ze.cl`, `.ze_info` (128 GRF, SLM 8800, one barrier).

Hot loops:
- Keys, `.asm:285-652`, one key per lane per iteration (8 keys a thread), at most 17 iterations a thread: 32 A64 `d32x4` gathers (4 KB), 128 `mad`, about 130 integer instructions of address arithmetic (`addc`, `mov`, `add`, `mov` per load), 8 adds, 1 SLM store.
- `exp` and sum, `.asm:727-748`, per 8 keys: 1 SLM load, 1 SLM store, 10 float instructions.
- Ring values, `.asm:859-906`, two keys per iteration, `context / 2` iterations a thread (up to 1,024): 2 A64 gathers of 32 B, 1 SLM `d32x2t`, 2 `mad`, and about 40 instructions of row offset, wrap and address.
- Own-block values, `.asm:958-998`: the same shape, 4 iterations.

Waits: values: sends `:888`, `:889`, `:892`, first use `:900-901` in the same iteration: waited at once, one memory round trip per 2 keys. Keys: the loads of one iteration are pipelined among themselves (`:330` -> `:396`, `:486` -> `:538`); nothing of the next iteration is in flight.

Registers: the value loop names about 30; `r28-r97` are free. The key loop uses nearly all of `r2-r125` for its 128 registers of load data.

Findings:
1. Value loop latency chain (`:859-906`). Each thread makes `context / 2` round trips in series, 64 B of values each. Keep 4-8 iterations in flight (the free registers allow it); `acc0` still takes the even keys and `acc1` the odd ones in order, so same bits. Load the scores 16 at a time from SLM. Size: up to most of the 1.0 ms a step at 400 tokens of context, about 4 times more at a full window (guess, scaled with the iteration count). Proof: studio bench at context 400 and 2,048, then `zero bench` with `-md`.
2. With finding 1, the loop body is next: of its about 47 instructions two are `mad`. A 64-bit row pointer advanced by 1 KB with a compare for the wrap, and a scalar `d32x8t` block load (the thread's 32 B are contiguous) instead of the 8-lane gather, leave about 12. Same bits. Unmeasured.
3. Keys (`:330-611`): 32 gathers per 8 keys, each lane reading its own key in 16 B pieces. Two transposed `d32x64t` block loads per key (16 messages) put dims `d..d+7` in one register; an 8-lane `mad` chain over them forms exactly the `a` (lanes 0-3) and `b` (lanes 4-7) sums in the same order, and the horizontal sum must stay sequential (x, y, z, w) to keep the bits. Addresses become 16 scalar adds instead of about 130 instructions. The loop is a small part of the thread beside finding 1 (guess: under 15 %).
4. Guess, large rewrite: every group (head, row) re-reads the whole KV ring, although 8 query heads share a KV head and 8 rows share the context: at a full window 128 MB of keys and 128 MB of values pass from L2 per layer, 2 MB of each distinct.

Looked at and fine: 4 barriers; `% ring` divisions are per thread, outside the loops; `math.exp` twice per score is the accurate `exp` expansion.

#### dflash2_bf16

Runs: nine projections per drafter layer at 8 rows (grid {n/16, 1}), the selector gates, and context ingest at up to 64 rows (grid {n/16, 8}) (`src/dflash2/ze_pass.cpp:13`, `ze_draft.cpp:73`).

Read: `.asm` 1-391 of 391, `studio/dflash2_bf16/dflash2_bf16.cl` (no studio case).

Hot loop: `.asm:57-235`, `k / 64` iterations, two output rows and 8 tokens a thread: 2 weight loads of 128 B, 8 activation loads of 256 B, 16 `shl` (BF16 to FP32), 128 `mad` SIMD8, 10 address adds. Per iteration 256 B of weights and 2 KB of activations.

Waits: all 10 loads are sent at the top (`:59-68`) and the first is used at `:73`, the activations from `:80`: one round trip an iteration, nothing of the next one asked ahead.

Registers: full (activations 64, sums 32, weights 8, converted 4, addresses 10). A load ahead needs 256 GRF.

Findings:
1. Ingest grid order. Group x picks the 16 output rows (`:12`, from `r0.1`), y the 8-token tile (`:11`, from `r0.6`). x runs fastest, so the groups that share weights are dispatched far apart and `fc` (10,240 x 2,048, 42 MB) does not stay in the 8 MB L2: a 64-row call reads it 8 times; each layer's `k` and `v` (1 MB each) fit. Swap the two sources in `:11-12` and the grid in the host. Same bits. Size, derived: 336 MB to 42 MB of weight reads for `fc` per 64-row call, a few ms each; up to 32 calls after a long prompt, about 0.1 s before the first draft. Steps with 8 rows or fewer do not change. Proof: studio case with `rows = 64`, then time to first draft.
2. Block pass: nothing large. 790 MB of weights in 12.4 ms (`docs/rfc-dflash2-qwen4.md`, measured with the earlier kernel) is about 64 GB/s of 69.5.
3. Guess: the narrow projections (`k`, `v`: 16 groups, 128 threads; `dyn`: 256) have too few threads to hide one round trip an iteration; they are about 1% of the weights of a layer. Not worth 256 GRF without a measurement.
4. A mixed-mode `mad` with a `:bf` source would drop the 16 `shl` of 150 instructions; the kernel is held by memory, so no gain expected. Whether the hardware takes that form in `mad` is untested.

#### dflash2_conv_ze

Runs: four per drafter layer (20 per draft), grid {16, 8 rows} (`src/dflash2/ze_pass.cpp`).

Read: `.asm` 1-201 of 201, `studio/dflash2_conv_ze/dflash2_conv_ze.cl`, `.ze_info` header, `results/1g.jsonl`.

Hot loop: `.asm:128-171`, at most two taps: 3 gathers of 8 floats, `add`, `mad`, about 30 instructions of addresses. Before it, per thread, two software divisions written inline (`:33-60`, `:89-116`: `hidden / group` and, per lane, `c / group`).

Waits: the three gathers `:149`, `:159`, `:163` are used at `:165-167`; the second tap is not sent before the first is computed.

Registers: under 64 of 128 named.

Findings:
1. Studio holds `simd16` at 1.28-1.33x (correct, exact, two runs) and `simd16-grf256` at 1.04-1.08x on the 1 GB case; `shipped` is still the SIMD8 compile. Run it at the real shape (8 rows) and ship if no slower. The whole conv group of dispatches is below 0.9 ms a step (profile), so the step gains little.
2. The second tap could be asked for beside the first. One round trip a thread; unmeasured, tiny.
3. `c / group` per lane is a software division although the host accepts only `conv_group` 16 (`src/dflash2/ze.cpp:51`): a shift saves about 20 of about 180 instructions. Same bits; tiny.

#### dflash2_heads_ze

Runs: q and k per layer and k at ingest, grid {heads, rows}, group 128 (16 threads) (`src/dflash2/ze_pass.cpp:25`). Profile: 0.1 ms a step over all layers (`docs/rfc-dflash2-qwen4.md`).

Read: `.asm` 1-238 of 238, `.cl`, `.ze_info`.

Hot loop: none. Straight line: gather and square (`:44-46`), 8 rounds of fence, barrier signal, wait and one pairwise add (7 strides, `:47-148`), `rsqrt`, scale, 2 more barriers for the SLM rotate, `log`, `exp`, `sin`, `cos`, store: 10 barriers for 128 floats.
Waits: every load waited at once by construction of the tree.
Registers: 128 GRF, irrelevant.

Findings:
1. One thread can block-load the 512 B head (16 registers), form the same pairwise tree with vector adds (stride 64 = register 8 apart, ..., down to lanes) and rotate all 128 elements: 1 thread per head and row, no barrier, no SLM, same pair order so same bits. Upper bound 0.1 ms a step.
2. Not speed: the angle `(position + t) * freq` goes into `math.sin`/`math.cos` (`:219-220`); with freq 1 for pair 0 this is wrong beyond position 65,536 (the known limit). Affects draft quality only; verification keeps the output exact.

#### dflash2_select_ze

Runs: once per draft, one group of 128 (16 threads), grid {1,1,1} (`src/dflash2/ze_draft.cpp:75`).

Read: `.asm` 1-1162 of 1162, `.cl`, `.ze_info`.

Hot loop: the pair score, `.asm:94-178` (`L1144`), 4 ranks an iteration: 9 loads (8 `d16u32` gathers of 2 B a lane for `pred[prev][r]` and `succ[id][r]`, 1 `d32x4` gather for `gate[r..r+3]`), about 45 address instructions (`addc`, `add3`, `mov`, `shl`), 12 moves and shifts that widen BF16, 4 `mul` + 4 `mad`, 4 for the loop. 64 iterations a pair, 14 pairs a lane: about 900 iterations a thread, and 1,552 pairs in all on 16 threads.
After it: the pick (`:219-682`, one item a lane: 16 values by serial SLM gathers, argmax by `goto` chain, the sampled form with `math.exp`), the walk (`:712-726`, thread 0), the softmax and two stores (`:737-1142`). Each runs once: a few microseconds.

Waits: the 9 loads are all sent (`:111-148`) before the first use (`:149`), so one round trip per iteration.
Registers: 128 GRF; in the pair loop only `r2-r72` are live, `r73-r127` belong to later phases.

Findings:
1. The pair phase runs on 16 threads because the kernel is one group. Give it its own dispatch (grid {rows} or {rows x 16}, `total` in device scratch) and let a second one-group dispatch do pick, walk and softmax. Same operations per pair, same bits. Expected: most of the pair phase's time (guess 0.2 ms a step; no profile of this kernel alone is recorded). Proof: `dflash2_select_ze` test plus `--profile`.
2. Within a subgroup `p` and `s` are the same for all 8 lanes (8 consecutive items of one block of 16 candidates), so `pred[prev][r]` and `gate[r]` are uniform: today 4 of the 8 gathers and the gate gather fetch the same bytes in all lanes. Load them as blocks, take `succ` rows 16 B at a time (`d32x4`, 8 ranks), and the address arithmetic shrinks with them. Keep `mul(a, gate)` then `mad` in rank order: same bits. Estimated 84 to under 30 instructions per 4 ranks (guess).

#### dflash2_topk_ze

Runs: once per draft, grid {32, 7 rows}, group 128 (16 threads), 7,760 logits per group (`src/dflash2/ze_draft.cpp:69`). Profile: top-16 0.7 ms plus merge 0.0 ms per speculative step of about 100 ms GPU (`docs/rfc-dflash2-qwen4.md`, "Top-16 split over groups").

Read: `.asm` 1-1159, 1370-1479, 1719-1766, 2469-2518 (1,300 of 2,518). The rest (1160-1369, 1480-1718, 1767-2468) is unrolled round code: `work/deltanet-drafting/rep.py` and `diff.py` show the same instruction sequence as blocks read, differing only in register numbers, SLM offsets `0x40xx`, two swapped `add3` sources (`:2122,2124`) and one extra `or` for the round number (`:2132`). `.ze_info`, `.cl` read.

Proof for the unread lines, rerun: `work/deltanet-drafting/prove.py` finds every one identical (registers, immediates, SBIDs and labels blanked) to read lines in a run of 8 or more, except `:2131` (read: the round number ORed into the result); `diff.py` over the repeated rounds shows only register numbers, two swapped `add3` sources and SLM offsets `0x4010-0x40fc`.

Hot loop A (insert, `.asm:161-904`, `L2008`): per element 10 address instructions, one gather of 8 dwords (`:172`), one `cmp`. If any lane passes: 34 moves copy best[]/where[] to temporaries (`:187-220`), 15 levels of `cmp, mov, mov, goto`, at every level where a lane stops 34 moves (`:224-255` and so on), then about 40 instructions of indirect writes (`:859-898`). 32 B per thread and iteration, 61 iterations per thread and group.
Hot loop B (rounds, `.asm:1034-2499`, 4 rounds per iteration, 4 iterations): per round 2 SLM gathers of the own list entry (`:1049-1050`), about 12 `sel`/`cmp` for the subgroup reduce, 2 dword SLM stores, fence, barrier signal and wait (`:1075-1082`), then the 16 partial scores and ids in 2 `d32x2t` + 28 `d32x1t` loads with about 100 compare/move/goto instructions, and lane 0's two A64 stores.

Waits: A: send `:172`, first use `:174`, at once. B: `:1049-1050` then `sync.allrd` `:1057`, at once; `:1085-1086` then `:1087`; every further pair (`:1108/1110` then `:1112`, and so on) at once, 15 serial round trips a round.

Registers: 128 GRF. In loop A, `r37-r68` hold the lists, `r5-r36` the temporaries; `r90-r114` are written only after the loop (`:908-936`) and `r115-r126` not at all: more than 30 free for loads ahead.

Findings:
1. **Loop A's insertion is the main cost and was missed in round one.** `.cl`'s `while` shift became 16 nested `goto` levels that copy the whole 32-register list. A straight-line chain for k = 15 down to 1 (`gt = v > best[k-1]`; `best[k] = gt ? best[k-1] : (v > best[k] ? v : best[k])`, same for `where`) is about 5 instructions a step, about 80 in all, with no `goto`, no temporaries and no indirect addressing. Same strict `>` rule, so the same list, ties included. Size (derived): a lane accepts about 37 of its 61 elements for unordered values (16 + 16 ln(61/16)), so nearly every SIMD8 element has a lane that inserts; today that costs about 280-420 instructions an element against about 80. A few tenths of the 0.7 ms per step (guess). Proof: `dflash2_ze_topk` (bit compare over 3 vocabularies, ties included).
2. Loop B: replace the 30 loads a round by two block loads (the 64 B score half and id half of `partial_*`) and reduce in vector registers (max over 16 floats, then min id over the lanes equal to it). The result is a strict order (score, then id; `-inf` entries all carry `0xffffffff`; a NaN never enters a list), so order of evaluation does not matter: same bits. 28 sends and about 80 instructions less per round and thread. Unmeasured.
3. Loop A's gather is waited at once: keep 3-4 elements in flight (registers free, see above). Lanes of a subgroup read 8 consecutive ids (`i = begin + lane + 128 k`, `.cl`), so the gather could also be one transposed `d32x8t` message. Unmeasured.

#### dflash2_topk_merge_ze

Runs: once per draft, grid {7 rows} (`src/dflash2/ze_draft.cpp:71`); 512 candidates a group, so 4 per lane.

Read: `.asm` 1-410, 876-1165, 1426-1525, 1774-1819, 2528-2580 and the level headers at 445-831; the rest is the same move blocks and round code (`rep.py` against itself and against `topk_ze`: register numbers and SLM offsets only). `.cl`, `.ze_info` read.

Proof for the unread lines: as for `topk_ze` (`prove.py`; the one line it leaves, `:2189`, is read: the same round number), and `diff.py` against `topk_ze`'s rounds shows only register and subregister numbers.

Hot loop: same two loops as `topk_ze`; the insert loop loads score and id (`:133`, `:137`) and compares (score, id); 4 iterations. Rounds `:1085-2559`.
Waits: all at once, as in `topk_ze`.
Registers: 128 GRF, up to `r127` used.

Findings: nothing worth doing by itself: 7 groups, "0.0 ms" in the profile. Items 1 and 2 of `topk_ze` apply to the same source; take them along only if the `.asm` is rewritten anyway.

---

**n-gram**

#### ngram_draft

Runs: once per speculative step with `--spec-ngram-size-n`, its own one-dispatch batch, grid {1}, group 128, 16 threads (`src/speculation/ngram.cpp:25`). `history` and `out` are shared (host) buffers.

Read: `.asm` 1-233 of 233, `.cl`, `.ze_info`, `ngram.cpp`.

Hot loop: the scan, `.asm:49-112`: outer step = 8 positions a thread (stride 128), inner step per compared token `j`: 14 address instructions, one scalar load of the tail token `history[length-1-j]` (`:76`), one 8-lane gather (`:77`), 1 compare, loop control. 32 B per thread and step; `length/128` outer steps.
Waits: both loads sent at `:76-77`, used at `:79`: one round trip per 8 positions and compared token.
Registers: 128 GRF, almost all free.

Findings:
1. Positions can be dealt to threads in contiguous pieces, since the only result is the highest matching `p` (atomic max): block-load 256 B to 1 KB of history (`d32x64t`), compare against the last token 8 wide and follow up only on hits. Today at 32 k tokens a thread does about 256 serial round trips to shared memory. Same output. Size unmeasured; the submit and wait of this separate batch may well be larger than the scan (guess).
2. The tail token of `j = 0` is re-loaded in every outer step (`:76`, address from `r3.6`); load `history[length-n .. length-1]` once (`n` is small). Falls out of item 1.
3. Thread 0 alone then counts `matched` (up to 64) with two waited scalar loads per token (`:141-172`) and copies the draft with a waited load and a store per token (`:182-203`). After a long repeat, which is the case n-gram drafting is for, that is 64 round trips: load both 256 B tails as blocks and count with a vector compare. Same output.
4. Host: `ngram.cpp:42` copies the whole sequence into `history` on every step; only the new tokens need copying.

### common

Read-only study; nothing was run, built or changed. "Derived" means computed from a kept studio result (`studio/<k>/results/*.jsonl`), mostly the 1 GiB cases of 2026-12-22 on noise data, not from the model. ASM paths are `shaders/common/<k>/.text.<k>.asm`. No kernel in this group has `require_disable_eufusion` or spills.

#### Claims of the first read that did not hold

Coverage: every line of every engine-run kernel of this area was read or is the same instruction sequence as a read block (`work/common/cover.py`, run against the Read calls); `sampling_filter` is test-only.

- `sampler_compact`: round one named load-ahead in phases 0 and 1; a thread makes under 4 turns there, so the barriers and thread count matter, not the gathers.
- `dense_q6k_m8` runs 16 threads a group (128 work-items), not 8 as round one said.
- `grammar_stack`: round one said hand tuning is large work for little; the full read found two invariant-divisor divisions and six invariant loads in every token's turn, which are cheap to hoist in the source.
- typical_probe (round 1): "phases with one group are serial SLM work" was wrong. Phase 1 is one group scanning the vocabulary with 8 loads ahead, phase 8 is one group making several full scans, and phases 3/5/7 sum 128 histograms before a short serial walk.
- `advanced_filter`: round one treated it as the kernel behind the five advanced slots. It is not run by the engine; `advanced.cpp:144,149` use the name as a dispatch label and pass `sampler_chain`.
- `sampling_bias` in advanced mode only adds `logit_bias` (the host sends top_k 0 and no cutoff to slot 5); its threshold and top-k code is reached by the test only.

#### Ranked findings

Order: default paths first, then measured wins, then opt-in features. "yes" means the same output bits.

| rank | kernel | idea | why | expected size | effort | bit-exact |
|---|---|---|---|---|---|---|
| 1 | sample (mode 1) | own kernel with 32 KB SLM, load-ahead, histogram in GRF | server and chat default (top_p 0.9, temperature 0.7) runs 6 full-vocabulary histogram passes a token; 50,048 B SLM allocated, every load and SLM add waited | derived cost ~126 us a pass, ~0.75 ms a token; gain unmeasured | medium | yes |
| 2 | sample_mass, sample_pick_pairs | use them in the MTP-verify, penalty and grammar paths (today the slow `sample` modes 3/5) | same OpenCL loop, 0.39 ns vs 0.088 ns a logit | derived ~75 us a sampled row, up to ~0.6 ms an 8-row sampled MTP round (mode 3 only) | small-medium | yes |
| 3 | penalties | adjust only the history-window tokens; drop the clear pass and the full raw copy | at most `repeat_last_n` (64) logits change, yet 248,320 are cleared, copied, read | derived ~65 us a row (clear 15, adjust 50) plus one dispatch | medium | yes |
| 4 | dense_q6k_m8 | **to be reviewed** (note in the table at the top): ship `rows2` (rebased on the atomics) | built and measured in the studio | 1.023x measured; head ~5.8 ms, so ~0.13 ms a call | small-medium | yes (re-prove with `best`) |
| 5 | grammar_mask | cache the allowed-token bitmask per DFA state | each constrained token walks all 248,320 tokens byte by byte | unmeasured, large share of the constrained-token GPU time (guess) | medium | yes |
| 6 | grammar_stack | hoist six invariant loads and the range test; carry row/token instead of two emulated divisions | every loop load is waited; 869 static instructions a token turn | unmeasured | small (source) | yes |
| 7 | grammar_stack | `stack_workers` 2048 -> 8192 (16 -> 64 groups) | 256 threads where about 1,024 fit | unmeasured, at most ~4x if compute-bound (guess); +192 MB scratch | small | yes |
| 8 | sampler_chain | issue 4-8 gathers ahead in the pointwise loops (min_p, top-k, typical, XTC) | 32 threads a row, 970 turns each, every gather waited; 106+ GRF unused | unmeasured; only advanced samplers outside the compact path | medium (hand asm) | yes |
| 9 | sampler_shortlist | load ahead, block reads, more groups | one group a row, every gather waited, on every filtered token | unmeasured; only with top_k/min_p/bias | medium | yes (order-free max and candidates) |
| 10 | sampling_report | keep the top 20 per lane in one pass | `max(1, top_logprobs)` + 1 full passes a row | unmeasured; 21 passes -> 2 at 20 top_logprobs; opt-in | medium | yes |
| 11 | sampler_chain (typical) | one tree for `sum` + `inside`/`outside`; gathers ahead in the unrolled histogram pass | about 26 barriers a histogram pass | unmeasured; typical-p only | medium-large | yes |
| 12 | sampler_compact | one tree in the bisection; no SLM reduce in phase 1; fewer, longer groups | phases 0/1 start 8,192 threads a row for ~30 logits each and every group reduces the same partials | unmeasured; top_k + min_p | medium | yes (maxima and candidates order-free) |
| 13 | typical_probe | load ahead in the drop loop; hoist the histogram divisor and `math.inv` | 970 waited loads a thread; invariant recomputed per item | unmeasured; typical-p alone | small-medium | yes |
| 14 | swiglu | compute local ids from the thread number; later fold into the shared gate/up projections | 40+ dispatches a decoded token | ~0.4 us x 40 = ~16 us a token (ple_accept figure); fold unmeasured | small / large | yes |
| 15 | add, tap_copy | ship the measured winners (`block8`/`load256`, `vec4`) | built, correct, not shipped | 1.05x and 1.037x at 1 GiB; small cases untimed | small | yes |
| 16 | sampler_chain, sampler_compact, typical_probe, sampling_report | last 3 tree levels by subgroup shuffle, no barrier | 10 barriers a `reduce()`, 3 of them inside one subgroup | unmeasured | small-medium | yes |
| 17 | sampler_chain, advanced_dry, grammar_prefix (host) | do not record dispatches that return at once: bias slot without bias, disabled slots, DRY off, prefix at rows 1 | each costs a launch and a barrier | about 4 us each (launch floor) | small | yes |
| 18 | advanced_dry | update `breaks[]` incrementally; issue the match loads together; hoist `settings[12]` | whole window recomputed and copied every token | unmeasured; DRY only, grows with context | medium | yes |
| 19 | sample (mode 2) | fold the narrow passes into the next histogram pass; hoist the `state[5]` reload | 6 one-group dispatches and barriers a token | ~6 x 4 us = ~24 us (guess) | medium | yes |
| 20 | greedy | one dispatch with an atomic max (head_choice scheme) | second dispatch only merges 243 pairs | merge 3.9 us; README estimates up to ~5 us at one row | medium | yes |
| 21 | embed_q5k | compute local ids | one payload read less | ~0.4 us a token (ple_accept figure) | small | yes |
| 22 | penalties, grammar_mask, sample (mode 4), sampler_chain (DRY, XTC, bin walk), hc_norm | load ordering, invariant reloads, serial walks, one dependent add | see the sections | small or negligible, unmeasured | small | yes |

#### sample

Runs: `src/runner/sampling.cpp` for every sampled token: nucleus = modes 0, 6 x (1 over 61 groups, 2), 3, 4, 5; categorical = modes 0, 3, 4, 5. Decode uses it for modes 0, 1, 2, 4 (3 and 5 are replaced by sample_mass/pick). `verify_head.cpp` (MTP, rows side by side), `verify_run.cpp:86`, `verify_joint.cpp:64` and `grammar.cpp:174-175` use it for all modes.

Read: 1-480 and 1725-2845 of 2,845 (all of modes 0-4 and the first and last copies of the mode-5 walk); 481-1724 are the unrolled mode-5 walk, same opcodes, regions, waits and messages as 399-1017 (`work/common/dup.py`). Source read: `studio/sample/sample.cl`. `.ze_info`: SIMD8, 128 GRF, `slm_size` 50048, one barrier.

Hot loops, with registers never used in them: mode 1 chunk loop `L25128` (2337-2488, 32 turns a thread, gather waited at 2345/2346, SLM load 2479 and store 2482; 103 unused); mode 1 row sum `L27048` (2504-2514, 128 waited SLM loads); mode 2 chunk sum `L27496` (2549-2569, one waited gather per chunk, 61 in a row; 117 unused); mode 2 bin walk `L29448` (2720-2757, up to 64 turns; 119 unused); mode 4 three walks over the 61 groups (1819-1832, 1882-1900, 1911-1960, each load waited; 117+ unused); mode 5 walk `L3600` (351-1784, 4,096 entries, each a waited SLM load 354/355 and a scalar `math.exp` 373/374). Mode 0 and the mode 1/2 ends run once.

New from the full read:
- Line 2734: the bin walk of mode 2 reloads `state[5]` (the target mass, `global uint* state` not const in the source) on every one of up to 64 turns and waits for it (`{$5.dst}`, 2740). It is invariant: load it once before the loop. Same bits. Up to 64 round trips x 6 passes per token; size unmeasured (the values come from a cache), at most some us a token. Also in `sample_pick_pairs`-style rewrites of mode 2.
- Lines 1819-1832, 1882-1900, 1911-1960 (mode 4): three serial walks over the same 61 pairs of `partial`, 183 waited loads by one lane. Read all pairs with two block loads first. Same bits; unmeasured, small.
- Lines 372-373: mode 5 recomputes `exp` per entry in the serial walk and waits for it; `sample_pick_pairs` stores bits and mass and avoids this, one more reason to use it (finding 8).

1. SLM allocation (`.ze_info:19`, `slm_size: 50048`) is shared by all six modes: 33,280 B bins (mode 1 only), 16,384 B distances (mode 5 only). Mode 3 needs about 128 B. Evidence: `studio/sample/results/1g.jsonl` mode 3 is 105.05 ms for 2^28 logits; `sample_mass`, the same OpenCL code with `slm_size: 128`, is 23.51 ms. The compiled loops look alike (`sample` asm around line 2050, `sample_mass` `L920`). Likely cause, not proven: fewer groups resident per Xe core (the skill says `slm_size` limits threads). Proof: a `sample_mass` studio variant with `slm_size: 50048` should slow down 4x; a `sample` mode-3 variant with 128 should speed up.
2. Mode 1 as its own kernel: 128 x 64 floats = 32,768 B exactly, so drop the 65th column and lay out `[bin][row]` to keep eight lanes on eight banks. The row sum must stay rows 0..127 in order (bits).
3. Mode 1 loop (`L25128`, lines 2336-2485): logit gather waited at once (line 2345, `{$5.dst}` on the next `cmp`), then per logit an SLM load waited (2479), add, SLM store (2482). Change: several gathers ahead; histogram in GRF with indirect addressing (64 bins x 8 lanes = 64 registers, tight with 128 GRF) or at least SLM loads that do not block. Each lane owns its row, so order is unchanged.
4. Mode 1 math: frexp/ldexp emulated with divergent goto/join blocks per logit. Branch-free form first; then an early reject: distance is monotone in the score, so two conservative score thresholds for `[lo, lo + 64<<shift)` avoid computing bits for almost every logit after pass 1 (compute exact bits inside the band, so results cannot change). Proof: studio compare on edge inputs.
5. Row-sum loop `L27048` (line 2508): 128 SLM loads one after another per lane. Block loads or load-ahead. Zeroing at `L24728` (line 2309) can go if the histogram lives in GRF.
6. Mode 2 (`L27496`, line 2566): one gather per chunk, waited, 61 in a row, six times a token. Issue 4-8 ahead. Cold derived figure 438 ns a chunk; in the model `partial` is 16 KB and cached, so less (unmeasured).
7. Mode 2 could be computed by every group of the next mode 1 from the previous partials (needs two partial buffers in turn): removes 6 dispatches and barriers. Pass 6 (shift 0) resolves one bit for a whole scan; computing it inside pass 5 would need 96 KB SLM, so not proposed.
8. Mode 5 (where the engine still uses it, rows > 1): 4,096 waited SLM loads by one lane. See finding 1 of sample_mass/pick: use `sample_pick_pairs`.

#### sample_mass, sample_pick_pairs

Runs: `src/runner/record.cpp:266,270`, modes 3 and 5 of single-row decode, 61 groups and 1 group, once per sampled token.

Read (sample_pick_pairs): 1-390, 420-479, 1570-1685 of 1,685; 391-1575 are the unrolled walk, identical except registers and immediates (`work/common/dup.py`). `.ze_info`: SIMD8, 128 GRF, `slm_size` 32768, one barrier, per-thread local ids.

Read (sample_mass): 1-336 of 336. `.ze_info`: SIMD8, 128 GRF, `slm_size` 128, one barrier.

Hot loop (sample_mass `L920`, 73-230): 32 turns a thread (8 lanes, step 128, 61 groups); one `load.ugm.d32` gather (80) waited at once (81), about 40-100 instructions of divergent goto/join classification per logit (81-206), one `math.exp` (223, waited at 224), one add and one count. 102 of 128 registers unused. Setup 1-72 and the end (scalar lane sums 234-315, SLM partials 256-258, barrier 262-267, four `d32x8t` leader reads 274-281) run once a thread and are fine.

Hot loops (sample_pick_pairs):
- Fill loop `L704` (51-210): 32 turns a thread; per turn one gather (68, first use 69: waited at once), about 12 divergent goto/join blocks for the distance bits (69-194), one `math.exp` (202), one SLM `d32x2` store (206). 105 registers unused.
- Walk, lane 0 only (281-1650): 32 entries unrolled; each entry is one `load.slm.d32x2t` waited at once (283-284, 325, 367, ...) and about 20 dependent scalar instructions with 3-5 goto/join. 120 registers unused. 4,096 serial SLM round trips on one thread while 31 threads and the rest of the GPU wait.
- Setup: state and parameter loads (23, 34, 35) are waited; fence and barrier 214-219.

Findings:
1. `sample_pick_pairs` 281-1650, the walk: load the entries in blocks (`d32x64t` = 32 pairs a message, 2 messages ahead) and test 16 lanes of `bits < boundary` together, entering the serial code only for blocks that hold an entry inside the nucleus. The serial subtraction keeps its order, so the pick is the same bits. Expected: the walk drops from 4,096 round trips to 128 block reads plus the in-nucleus entries; by instruction latencies this is of the order of 0.1 ms a sampled token today (estimate, not measured). Proof: studio compare over boundary and tie cases.
2. `sample_pick_pairs` 68-69: several gathers ahead in the fill loop. Small (32 turns a thread).
3. Extend both kernels to rows > 1 (row offset from `get_group_id(1)` as in `sample`) and lift the refusal at `src/runner/sampling.cpp:8`; pass them at `verify_head.cpp` (its own `pass` lambda), `verify_run.cpp:86-88`, `verify_joint.cpp:64`, `grammar.cpp:162-175`. Derived: 97 vs 22 us a row for mode 3. `sample_pick_pairs` against mode 5 is unmeasured (mode 5: 0.46 ms for 8 rows).

#### penalties

Runs: `src/runner/penalties.cpp:54-57`, three dispatches (clear {1940,rows}, count {16,rows}, adjust {1940,rows}) plus two greedy passes, every penalised token and MTP round. `docs/decode-performance.md` benchmarks use `--repeat-penalty 1.1`.

Read: all 417 lines. `.ze_info` not needed beyond the payload (no SLM, no barrier).
Paths: mode 0 clear (309-320, one store a thread), mode 1 count (324-397; loop 362-397 per history item: id load 371 waited at 372, `atomic_iinc` 385), mode 2 adjust (41-305; one vocabulary token a lane, one pass, no loop). Mode 2 waits: logit gather 57, first use 64 (the store of the copy); counts gather 67, waited at 68. Lines 71-295 are the divide and multiply with denormal handling, entered only for a token that was seen.
New from the full read: the counts gather's address is complete at line 61, but it is issued at 67, after the store at 64 has waited for the logit gather. Move line 67 above line 64 so the two gathers are in flight together (same bits, `original` is another buffer). Mode 1 likewise waits for the load at 326 before issuing the independent one at 341. Size unmeasured, small.

1. Sparse adjust: keep count; let adjust walk the history window instead of the vocabulary, take `atomic_xchg(counts[token], 0)`, and adjust `logits[token]` when the value is non-zero (first taker wins, same FP operations; tokens with count 0 are not written today either). `counts` stays zero, so the clear pass goes (zero it once at creation). Pick the dense form when the window exceeds the vocabulary (`repeat_last_n -1`).
2. The raw copy `original[at] = x` (1 MB a row) is not test-only: `Qwen4Ze::logits()` reads it (`record.cpp:303-306`). Its callers are check and bench programs. Keep the contract by saving (token, raw value) for touched tokens and patching them on read.
3. If the dense form stays: line 57 logit gather, store of the copy, counts gather (line 67) `{$4.dst}` are all waited in order; block messages and load-ahead. Derived now: 0.06 ns (clear) and 0.20 ns (adjust) a logit.
4. The greedy rescan after it (1 MB, ~14 us at 69.5 GB/s) could be avoided only by having the head's argmax re-checked against the few changed tokens; if the old best is penalised a rescan is needed. Not proposed.

#### greedy

Runs: penalties (`penalties.cpp:62`), filters and grammar (`grammar.cpp`), heads of other shapes (`head.cpp`). Plain decode now uses head_choice. 243 groups of one thread, then one merge group.

Read: all 285 lines. Scan: `LStep` 77-97 (64 logits a step from registers, indirect), four `d64x64t` loads a turn issued 67-70 and all waited 72-75; merge `LMergeLoop` 158-195 same shape; `LPairs` and `LTail` are short gathers. No finding beyond the two below.

1. Fuse both passes: each tile raises a 64-bit `key << 32 | ~row` with `atomic_umax` and a choice step follows, or the last tile finishes. Note head_choice expects `vocab_partials` zeroed and greedy writes pairs there; use separate slots. `studio/greedy/README.md` "Not tried": up to about 5 us at one row.
2. `LScan` (lines 67-75): four 512 B blocks are issued then all waited each turn; no load is in flight while the next turn's addresses are built. Issuing the next four before stepping through these costs 32 more registers. Derived scan 18 us against a 14 us memory limit at one row, so at most ~4 us.

#### head_choice

Runs: around every head (`head.cpp`, `verify_head.cpp`, `screen.cpp`), twice a head.

Read: all 39 lines. One message in and one out in mode 1, one store in mode 0.

Nothing worth doing. 39 lines, one message each way. Folding the mode-0 clear into mode 1 would break when `greedy` has written the same buffer, and the clear already runs beside the mixer. Measured 3.9-4.3 us from the head's end to the token, which is the launch floor.

#### dense_q6k_m8

Runs: MTP verify head (`verify_head.cpp:30`) and DFlash 2 head (`dflash2/ze_draft.cpp:67`), `{15520}` groups of 16 SIMD8 threads (one output row a thread, the 8 lanes are the tokens), 1-8 tokens, once a round. At the memory limit by bytes (Q6_K output weights).

Read: 1-260, 550-649, 980-1230 of 1,230; the rest are unrolled token/half copies with the same opcodes, regions, waits and messages (`dup.py`). Read `studio/dense_q6k_m8/dense_q6k_m8.cl`. `.ze_info`: SIMD8, 128 GRF, no SLM, no barrier.

Hot loop: 101-998 (one Q6_K block a turn, 8 turns at k = 2048), 898 instructions: 70 sends (4 header, 64 activation gathers, the rest weight data), 256 `mad`, 221 `mov` (byte to float unpacking, `best` excluded), 34 control, 316 address and other. Registers: 32 unused, r101-r127 free and contiguous.

Waits: header loads 112/116/119/122, first use 128/130/145/125, issued back to back then waited; activation gathers 197/202/207/209, first use 210 (`$5.dst`), per token waited at once.

Walk: everything per block is needed. The activations are the same for all 248,320 row threads (each re-reads up to 64 KB of `x` from cache) and that is inherent in the one-row-a-thread design. The tail (1000-1187) does eight scalar horizontal sums and eight 4-byte stores; about 15 instructions a token, once per thread, small beside 8 x 898.

1. `studio/dense_q6k_m8/variants/rows2`: 14.90 vs 15.22 ms (1.023x); `block4` 0.986x. Measured 2026-12-22, before the atomic `best` update was added (0dc4c3bd), and neither variant has it. Rebase, prove `best`, retime at 1 and 8 rows.
2. Activation loads (lines 197-209, 243-255, ...): four d32x4 gathers issued and waited for each token, 8 tokens x 2 halves x blocks. x is at most 64 KB and hits L1; issuing token t+1's before token t's `mad` chain hides the hit latency. Registers allow one token ahead. Unmeasured.
3. Tail: per thread m separate 4-byte stores and m 64-bit atomics on one 64-byte line (8 x 248,320 atomics a head). head_choice still measured a net gain of 78-113 us at 8 tokens. A variant that reads `best` once and skips atomics that cannot raise it is cheap to try (guess: small).

#### embed_q5k

Runs: once a token in `layers/head.cpp` (`{hidden/32}` groups of 32), also `prefill.cpp:235`, `verify.cpp:130`, `mtp_cache.cpp:54`, `dflash2/ze_draft.cpp:62`.

Read: all 139 lines. Waits: token id 33, first use 60; three weight loads 77-79 issued together, waited 80/100/101. Stream loop 113-122: one `d32x8t` store a turn. The chain id then weights is inherent.

1. Lines 4-13 load per-thread local ids from memory; compute them from `r0.2` and drop `per_thread_payload_arguments` (skill: 0.4 us a dispatch on ple_accept). Not listed as tried in the README.
2. Otherwise nothing: README records many variants (`lean8-g32` ships), about 0.6 ms of a 1,700 ms prompt chunk and 4-12 us elsewhere.

#### hc_norm

Runs: head in verify (`verify_head.cpp`), `mtp_cache.cpp`, `layers/hc.cpp` (Q8 up without fused mix, incl. the decode head mixer beside `hc_down_decode`), PLE, every DFlash 2 norm, prefill around engram. 4 threads a row.

Read: all 630 lines. `.ze_info`: SIMD8, 128 GRF, SLM 32 bytes, one barrier. Source and README read (`studio/hc_norm`, ten variants; `t4-keep` ships).

Path for 2,048 values (the only width Qwen4 and DFlash 2 use), 45-491, straight line: 16 `d32x32t` loads of x (issued 81-123, first used 124: a burst, then load-ahead), 8 of w (130-186) while the squares are summed, the other 8 of w (292-396) issued between the 16 stores. No wait is left on a single load except the first. Registers r30-r125 are the data; nothing is free where more ahead would help. The `LAny` path for other widths (494-608) reads one block a turn and is not reached by the model.

Walk: everything is needed; setup takes `group % streams` with one float reciprocal (13-25), eight dependent scalar adds keep the summation order (251-258, 543-550).

1. Hand-written and, per README, at the memory limit in prompts (68 GB/s); short runs 8.6-9.9 us.
2. Lines 251 and 543: `add (1|M0) r5.1 r12.0 0.0:f` starts the serial sum with an add of zero; a sum of squares is never -0, so a `mov` or using r12.0 directly is the same bits. Saves one dependent instruction: negligible.
3. The 16 x-loads of 128 B could be 8 of 256 B (guess: negligible).
4. In the decode head mixer the norm factor is written by this dispatch only for `hc_mix` to read. Folding the norm into `hc_mix` would remove a dispatch, but the summation order of the factor must be the same, or bits change. `hc_mix` is outside this scope; unmeasured. The README's untried "engram chain in cache-sized slices" is worth at most ~2 ms a prompt piece (0.1 %).

#### swiglu

Runs: `layers/moe.cpp:94` shared gated expert every decode layer (1 group, 512 floats, 2 KB a buffer), `moe.cpp:103` routed experts in Q5_K layers (8 groups), `verify_record_experts.cpp`, `dflash2/ze_pass.cpp:62`. About 40 or more dispatches a token.

Read: all 144 lines. Loop 66-121, one float4 a lane: gate gather 79 waited at 93, up gather 84 first used at 114 (hidden behind the math), store 119. `step.tokens` load 45, waited at 47 before anything else.

1. Per-thread local ids loaded at start: compute them (0.4 us x 40 = ~16 us a token, extrapolated from ple_accept).
2. Lines 45-84: step.tokens is loaded and waited before the loop, gate and up gathers are waited per turn (`{$5.dst}`, `{$6.dst}`). With one turn a thread, issue gate, up and step together at the top. Small.
3. Studio `block8`, `block8x4-grf256` 0.97-0.99x at 1 GiB: not worth it for large runs; the decode shape (1 group) was not timed.
4. Fold SiLU(gate) x up into a paired shared gate/up projection epilogue: three dispatches become one, one data round trip (4 KB) goes. Kernel of another group; the barrier before `route`'s consumers stays. Unmeasured.

#### add

Runs: DFlash 2 only (`dflash2/ze_pass.cpp:29`, 2 a layer, rows x 2048 floats), plus benches.

Read: all 82 lines. Straight line: two gathers (54, 59) in flight together, one `add` (64), one store (66).

1. `block8` 1.046-1.053x, `load256` 1.044-1.048x over five runs; ship one after timing the small DFlash shapes. The tune-kernel skill reports 4-5 us more per short dispatch for surfaces than for 64-bit pointers; the shipped kernel uses bindless surfaces (`load.ugm.d32.a32.bss`, lines 54-66), so a stateless form also helps short runs (unmeasured here).
2. Fusing the add into the consumer (`hc_norm`, conv) removes the dispatch; DFlash 2 is not the priority path.

#### tap_copy

Runs: `speculation/taps.cpp` (16 groups a row, per tapped layer per token), `dflash2/ze_pass.cpp:84` (ring K/V stores, 5 a DFlash layer).

Read: all 119 lines. Straight line, one float a lane: `position` load 30 waited at 31, ring-slot modulo in scalar code with two `math.inv` (35-60), gather 81, store 102.

1. `vec4` 1.037x, `sg16` 1.032x at 1 GiB (two runs each), not shipped. Ship `vec4` after small-shape timing and a wrap-around test.
2. Startup: position load waited, then about 30 scalar instructions of modulo emulation with `math.inv` (lines 30-40). A 4 us launch dominates a 16-group copy, so fusing the copy into the producer of the tapped state is the larger gain (unmeasured).

#### grammar_prefix, grammar_commit, grammar_counted_prefix, grammar_counted_commit

Runs: `grammar.cpp:148` (prefix) and the commit after the greedy/sample choice; one group of 8 of which lane 0 works, once per constrained token.

Read: `grammar_counted_commit` all 312 lines; `grammar_commit` 30-276 (1-29 are copies of the former); `grammar_counted_prefix` 30-261 and `grammar_prefix` 80-208 (the lines before are copies, `dup.py`). `.ze_info`: SIMD8, 128 GRF, no SLM.
Loops: commit walks the rows of accepted draft tokens (`L680` in `grammar_commit`, one load of the id and one `advance` a row); inside, a scalar walk of the token's bytes (`grammar_commit` `L1648`: `d8u32` 136 waited 137, table 145 waited 146; `grammar_counted_commit` `L2344`/`L2464` the same) after a small search over state ranges (`L696`). Every load depends on the one before except the two state-independent pointer loads; one lane, serial, a handful of bytes per token.

1. For rows == 1 the prefix kernel only copies `*control[3]` to `rows[0]`: bind the state buffer as `rows` for the mask and commit and do not record it (one dispatch and barrier less). Commit reads `rows[row]` before writing the state, one work item, so aliasing is safe. For the counted variant check its state is more than one uint before doing the same.
2. The serial byte walks are tiny (one token each); nothing else worth doing. The commit is one launch of one thread (about 4 us) for a chain of some tens of round trips; folding it into another dispatch would need the sampled token and the gate there, not proposed.

#### grammar_mask, grammar_counted_mask

Runs: `grammar.cpp:150`, `{(vocab+127)/128 = 1940, rows}`, every constrained token.

Read (`grammar_mask`): all 183 lines; the counted form is read separately below. Per thread 8 tokens: control `d64x3t` 32 (waited 43), state 42 (waited 55), kind gather 54 (waited 74, hidden), row count 70 (waited 71 at once), offsets `d32x2` 88 (waited 89); loop 99-121 per byte: `d8u32` 108 waited at 109, table `d32` 118 waited at 119; accept lookup 136 waited 137; store of -inf 162.
Read (`grammar_counted_mask`): all 206 lines (1-19 copies). Same shape as the plain mask with a budget: state loads 36 (waited 37), 42 (waited 47), 54 (waited 67), then per byte `d8u32` 100 waited 101 and table `d32` 110 waited 111.

New from the full read: the row-count load at 70 needs only `r3.4` (from the load at 32, known at line 48) and is waited alone; issue it beside the state and kind loads. One round trip a thread, 31,040 threads: unmeasured, small.

1. DFA mask depends only on (state, vocabulary): keep a bitmask (31 KB) per state on the device, built on first use; the pass then reads bits and writes -inf. Better, let greedy test the bits. For the counted form the budget is part of the state, so key on it or skip when the budget exceeds the longest token.
2. Lazy check for greedy without filters or logprobs: take the unrestricted argmax, run one `advance()` on it, and only if rejected run the full mask and greedy again (gated indirect dispatch). Same token; the logits buffer differs, so only where nothing reads it. Do not use it for sampling (draws would differ).
3. Kernel itself (lines 32-136): control, state, kind, size/offset gathers in a chain, then per byte `d8u32` (line 108) and table `d32` (line 118), each waited. Overlapping two tokens per lane or fetching 4 text bytes at once would cut latency (unmeasured).

#### grammar_stack

Runs: `grammar.cpp:141`, modes 0 {1}, 1 {stack_workers/128 = 16 groups of 128}, 2 {1} per constrained token with a stack grammar.

Read: 1-947, 985-1294, 1370-2229, 2250-2506 of 2,506; 950-984, 1295-1369 and 2230-2249 are copies (`dup.py`). `.ze_info`: SIMD8, 128 GRF, no SLM, no barrier, global atomics, 100 indirect stateless pointers. The source is compiled and not hand-edited.

Layout: line 38 sends mode 1 to line 1561; lines 39-1560 are modes 0 and 2, lane 0 only. Mode 1 loop `L18120`, lines 1617-2485, one vocabulary token a lane a turn: 869 static instructions, 29 sends (not all on every path), 196 `mov`, 121 control, 27 sync. 51 registers unused.

Waits: every load in the loop is used on the next lines: `src[0]` 1882/1883, control `d64x4` 1893/1896, `p[3]` 1929/1930, set count 1937/1938, id ranges 1951 and 1962 per range, `src[1]` 2005/2006, config pair 2029/2032, then per NFA step gathers at 2058, 2076, 2095 (one byte, `d8u32`, waited 2096), 2105 (table, waited 2106), 2124 and on. Result: store of -inf 2465, `atomic_or` 2473.

Findings:
1. Lines 1628-1746 and 1768-1870 compute `id / vocab` and `id % vocab` for every token by emulated integer division (a `math.inv` of the invariant `vocab` at 1631 or 1771 plus correction steps, two separate times). Each lane's `id` rises by the global size (2,048) a turn, so row and token can be carried: `token += 2048; if (token >= vocab) { token -= vocab; ++row; }`. Same values; a source change in `studio/grammar_stack/grammar_stack.cl` (`rows+ROW*(i/vocab)`, `i%vocab` with a `size_t i`) and a recompile. Size: tens of instructions per token of a few hundred executed (static 250 lines for both paths of both); unmeasured. Proof: `tests/grammar*`, time `--grammar`.
2. The pointers and settings at 1882, 1893, 1929, 1937, 2005, 2029 do not change between tokens, and the special-id ranges (1928-1973) are tested per token with two loads a range. Load them once before the loop (and test the range once per token from registers). 51 free registers are enough for the scalars and a few ranges. Six dependent round trips a token go; unmeasured, likely the larger of the two since each is waited. In `grammar_stack.cl` this is a plain hoist (the pointers are not `const`/`restrict`, so the compiler reloads them after the atomics and stores).
3. Mode 1 runs 2,048 work-items (256 threads); Arc 140T holds about 1,024 with 128 GRF. `stack_workers` (`grammar.cpp:74`) to 4096 or 8192; each needs 32 KB scratch (64 MB now, 256 MB at 8192). Results identical, items are independent. Proof: time `--grammar` runs.
4. Only tokens that can still win need the walk under greedy: the lazy check above also applies (mode 2 already re-advances the pick).
5. Mode 0 copy loop `L9200` (lines 815-833) moves one `uint` a round trip (load 826, wait 831, store 832) for `2 + 2 * live[0]` words; block copies would do. Runs once a token on one lane; small.

#### sampler_shortlist

Runs: filters on (top_k/min_p/bias): `grammar.cpp:161` and `advanced.cpp:141,152`; one group of 256 per row.

Read: 17-434 and 4007-4352 of 4,373; 435-4006 is the unrolled tie scan and radix copies (`dup.py`). Source `studio/sampler_shortlist/sampler_shortlist.cl`. `.ze_info`: SIMD8, 128 GRF, SLM 4,128, barriers.
Loops: max pass `L920` (75-110, one `d32` gather a turn issued 85, waited 100; with bias a second load 92, waited 94, and a store 95); group ranking `L1616` (141-204, 32 turns of `d32x8t` from SLM); cutoff pass `L2712` (230-251, 239/240); collection `L3112` (270-318, 280/281, `atomic_iadd` 299); radix pass `L4504` (379-415, 390/391) and tie passes `L48696`, `L49344`, `L50264` (4074/4075, 4134/4135, 4208/4209). 970 turns a thread in each vocabulary pass, eight logits (32 B) a turn.

1. Lines 85-95 and 239-245, 280, 390: each of the two or three vocabulary passes waits for every gather, 970 turns a thread. Load ahead; read blocks (the lane mapping is free because max and candidate set do not depend on order, and ties are ranked by id).
2. 32 threads do the whole row. Split max and candidate collection into many groups (per-group maxima, then one small group for threshold, rank and restore).
3. The k <= 256 path writes -inf to all 248,320 and restores up to k: the full write stays needed by later samplers.
4. With none of k, cutoff, bias the kernel returns at once but is still recorded: skip it on the host.

#### sampling_report

Runs: `grammar.cpp:177` whenever filters are on; one group of 256 per row. Returns at once unless logprobs are asked (`settings[3]`, `filters.cpp:48`), after the commit count.

Read: 18-332 and 432-858 of 858; 333-431 are copies of the tree levels (`dup.py`). Source `studio/sampling_report/sampling_report.cl`. `.ze_info`: SIMD8, 128 GRF, SLM 2,048, barriers.

Hot loops: per rank `L2624` (213-267): one vocabulary gather a turn (8 logits, 32 B; 970 turns a thread), about 30 arithmetic/compare instructions, 3 gotos, 1 send. Then an 8-level SLM tree, each level `fence` + `signal barrier` + `sync.bar` and 2-3 SLM loads (283-700). Rank 0 also runs a mass loop `L6568` (544-572, one gather, two `math.exp`, 29 instructions) and a second 8-level tree. Lines 782-819 store the pair.

Waits: 223 gather, 224 first use; 555/556 the same; every tree load is waited at once. Registers: 112 of 128 unused in both loops (free r57-r127, r27-r46).

Walk: the gather address does not depend on any result, so it can run ahead; the rank-exclusion test (value below the prior value, or equal with a larger id) is what forces one pass per rank. The commit count (48-85) is a scalar loop of two loads a row, at most 8 turns: fine.

1. `sampling_report.cl` rank loop, asm 199-840: `max(1, top_logprobs)` full vocabulary passes plus one mass pass per row, and 8 (rank 0: 16) barriers per pass. Keep the best 20 per lane in one pass (40 GRF, free) and merge in SLM; ties are decided by id, so the result is the same. With 20 top_logprobs, 21 passes become 2. Bytes derived (about 1 MB a pass a row); time unmeasured; opt-in. Proof: output buffer equal for tied logits and all rows.
2. Lines 223 and 555: waited gathers on 32 threads. Load ahead, or more groups. Unmeasured.
3. Lines 386-700: tree steps 4, 2, 1 only involve subgroup 0: shuffles without barriers keep the pairing. Unmeasured.

#### sampler_chain

Runs: all five advanced slots, under the dispatch label "advanced_filter" (`advanced.cpp:141-150`; slots 3 and 4 alone after the compact path), and as "sampling_bias" slot 5 (`grammar.cpp:157`), each `{rows, 32, 1}` groups of 256. Slots 1-4 and slot 5's threshold code run on block 0 only: 32 threads a row; the other 31 groups return. DRY and the bias add split over all 32 blocks.

Read: 22-623, 4147-4895, 5012-5962, 6321-7279, 7407-8660 of 8,660, `.ze_info`, `.text.Intel_Symbol_Table_Void_Program.asm` (all 22 lines, a thread-exit stub), `studio/sampler_chain/sampler_chain.cl`. The other lines are copies or unrolled iterations by `work/common/dup.py` (lines 624-4146 are the unrolled 255-step bin walk). No studio README, variants or timings. `.ze_info`: SIMD8, 128 GRF, SLM 34,848, one barrier object, no spills.

Hot loops (248,320 logits; 970 turns a thread when block 0 works alone, 31 turns when split):

| loop | lines | per turn (8 items) | waits |
|---|---|---|---|
| bias add (slot 5) | 95-114 | 2 gathers, 1 add, 1 store | both gathers in flight together; 31 turns |
| min_p max | 4427-4446 (L52896) | gather, `sel` | waited at once (4440/4442) |
| min_p threshold | 8006-8027 (L94912) | gather, compare, store of -inf | 8016/8017 |
| top-k radix count, x4 passes | 538-575 (L6384) | gather, key, mask compare, per-lane `atomic_iinc` | 551/552 |
| top-k bin walk, lane 0 | 597-4165 | per bin one SLM load and store | serial, up to 255 bins, x4 passes |
| top-k keep / tie count / tie drop | 4225-4254, 4276-4299, 4347-4393 | gather, compare, store | each gather waited |
| typical / XTC mass | 4664-4715 (L55768) | gather, 2 `math.exp`, compact store | 4675/4676 |
| typical refinement, histogram passes | 5602-5803 (L66984, unrolled x4) | gather, 2 `math.exp`, SLM bin load and store | each copy waits for its gather (5614/5615) and its bin load (5638/5645) before the next copy issues anything |
| typical ties / equal / drop | 6983-7010, 7273-7406, 7442-7499 | gather, compare, exp on equality | waited |
| XTC low / final | 7528-7569, 7956-7982 | gather, 2 `math.exp` per element (low) | waited |
| DRY | 8094-8640 (L95976) | load `settings[7]`, length gather; on a match score gather, `settings[5..6]`, `pow`, reload, store | 8097/8112, 8110/8112, 8123/8124: all serial |

Registers never used by the loop's instructions: 106-119 in all pointwise loops, 75 in DRY. In the refinement region (5276-6970) only 10: about 64 GRF hold precomputed SLM addresses for the 32-bin clear and partial sum, live across the whole refinement loop (5283-5461), so load-ahead there needs those recomputed at their use.

Walk: every reduction is the full tree of 8 levels, each with `fence.slm` and a barrier (about 10 barriers a `reduce()`); steps 4, 2, 1 involve subgroup 0 only. One histogram pass of typical has about 26 barriers: clear, partial sum (32 gathers, well pipelined, 5816-5881), 3 upper tree levels, the lane-0 walk, then `sum` and after it `inside` or `outside` through two separate full trees. DRY's `pow` computes the logarithm of the base `settings[6]` again for every matching subgroup (scalar code 8145-8441, a dependent chain of about 8 constant-table loads), although the base is one value for the whole dispatch.

Findings:
1. Pointwise loops of block 0 (table above): one global round trip per turn, 970 turns, 32 threads. Issue 4-8 gathers ahead (registers free). Order of the FP additions unchanged, so same bits. Unmeasured; this is the first thing to try in the studio.
2. Lines 5602-5803: send the four copies' score gathers before the first SLM load (`vocab/256` is exactly 970, so the bounds are known); needs register room (recompute the clear addresses). Unmeasured.
3. Typical refinement: carry `sum` with `inside`/`outside` through one tree (same pairing, same bits): about 10 barriers less per pass, pass count data dependent. Unmeasured.
4. Tree steps 4, 2, 1 as subgroup shuffles (same pairing, no barrier): 3 of about 10 barriers in every reduce. Unmeasured.
5. Lines 597-4165: the top-k bin walk is up to 255 serial SLM load/store pairs on one lane while the group waits, per pass. Read bins eight at a time (block load) and walk in GRF. Same result; unmeasured, probably small next to finding 1.
6. Threshold passes (min_p, top-k keep, XTC final) are pointwise and order free: a second dimension of blocks would give them 1,024 threads, but they follow a reduction inside one dispatch, so it needs a dispatch of its own. Weigh against finding 1 in the studio.
7. `filters.cpp` sends `top_k = 0` and cutoff -inf to slot 5 in advanced mode, so "sampling_bias" only adds `logit_bias`, and without one the dispatch loads three words and exits (32 x rows groups). Skip it on the host then: one launch and barrier a token (about 4 us, `head_choice` launch figure). Proof needed: the recorded list is keyed on bias presence.
8. `advanced.cpp:141-150` records all five slots and both shortlists even when a filter is off (the kernel returns early): record only the active ones, keyed into the recording variant; up to about 4 us each.
9. DRY: hoist `settings[5]`, `[6]`, `[7]` (8097, 8128) and the base's logarithm out of the loop, and drop the score reload at 8629 (`r10` still holds it from 8123). Same bits if the same instructions are moved. Small: 31 turns a thread and `pow` only on matches.
10. XTC low pass (`sampler_chain.cl`, 7528-7569): `exp(s - maxval)` is computed for every element; testing `isfinite && s <= low` first skips it. Same result, small (the loop is load bound).
11. Line 159: the settings word is reloaded inside the slot-5 max loop. That path needs `top_k` or a finite cutoff in slot 5, which the engine never sends (finding 7), so it only matters to the test.

#### advanced_filter

Not run by the engine: `advanced.cpp:144,149` use "advanced_filter" as a dispatch label but pass the `sampler_chain` kernel; the only loader is `src/runner/sampler_chain_test.cpp:17` (oracle). No findings. Its asm was read in the required ranges before this was seen; what is worth doing is listed under `sampler_chain`.

#### sampler_compact

Runs: default order with top_k and min_p both set (`advanced.cpp:136-139`), 3 dispatches: 256, 256 and 1 group of 256, x rows.

Read: 18-95, 208-886, 1040-1055, 1215-1504, 1625-1844, 1941-2059, 2177-2919, 3011-3290, 3410-3775, 3859-3968 of 3,968. The rest is instruction-identical to read ranges or to `typical_probe` / `sampler_chain` blocks (`dup.py`, `dup.txt`; the chain blocks were read with that kernel). Source `studio/sampler_compact/sampler_compact.cl`. `.ze_info`: SIMD8, 128 GRF, SLM 7,168, barriers, global atomics.

Hot loops: phase 0 `L37848` (3199-3735): one history-free item a turn, score gather 3208 waited 3221, length gather 3224, the inlined `pow` (3231-3718) under DRY. Phase 1 `L3112` (248-296): gather 256 waited 257, one atomic add per subgroup (the compiler already scans inside the subgroup, 263-271). Each thread makes 3.8 turns (65,536 lanes a row). Phase 2: rank loop `L5856` (486-564, four entries a turn from SLM), mass loop `L10368` (839-880), bisection `L17272` (1428-2021) with its member loop `L17664` (1465-1495), XTC loop `L31720` (2670-2698); all but the first average under one turn a lane.

Waits: every load waited at once. Registers: not the limit (loops use under 40 GRF of 128 by inspection of the loop bodies).

Walk: phase 0 reloads `settings[5]`, `[6]`, `[7]` for every item (3202, 3213, 3230), all uniform. Phases 0 and 1 start 8,192 threads each for about 30 logits a thread, and every one of the 256 groups then runs a `reduce()` of 8 tree levels with a barrier each; in phase 1 all 256 groups reduce the same 256 partial maxima. Phase 2 pays a full `reduce()` for each of max, mass, mean, spread, and two per bisection step.

1. `sampler_compact.cl` bisection (asm 1428-2021): `sum` and `inside`/`outside` are reduced one after the other in every step. One tree carrying both values keeps the pairing order, so the same bits, and halves the barriers (about 10 a step, up to about 30 steps a row). Only with typical_p < 1. Unmeasured.
2. `reduce()`: tree steps 4, 2, 1 involve only subgroup 0 and need shuffles, not barriers: 3 of 8 levels of every reduce in phases 0, 1, 2. Same pairing. Unmeasured.
3. Phase 1 (`reduce(part[lane])`): each thread can read the 256 partial maxima itself and take the subgroup maximum, with no SLM and no barrier. The maximum of a set does not depend on order and only feeds a `<` comparison. Unmeasured.
4. 256 groups a row for 248,320 logits: fewer, longer groups (for example 64) cut thread starts, per-group reductions and barriers. Maxima and the candidate set are order free (ties ranked by id). Unmeasured, studio question.
5. Lines 3202, 3213, 3230: hoist the three settings loads. The inlined `pow` (3231-3718) is the same code as in `sampler_chain`, where the logarithm of the uniform base is recomputed for every matching item; hoist it here too. Small (30 logits a thread, matches only).

#### typical_probe

Runs: only when typical-p is on and top_k, min_p and DRY are off (`dense_typical_`, `advanced.cpp:86,125-129`): 9 dispatches per sampled token, groups `{256,1,128,1,128,1,128,1,1}` x 256 items per row. Opt-in, so low priority. `.ze_info`: SIMD8, 128 GRF, `slm_size` 9216, one barrier object. No README or variants in the studio.

Read: all 4,552 lines, as 22-939, 955-1344, 1430-1949, 2075-2474, 2515-3084, 3145-3624, 3850-4532 plus the header lines seen with them; the gaps are unrolled copies proven by `work/common/dup.py` (same opcodes, regions, waits and messages; only register numbers and immediates differ): 940-954 = 264-278, 1345-1429 = 1341-1356/488-503, 1950-2074 = 1342-1466, 2475-2514 = 2454-2491, 3085-3144 = 2595-2752, 3625-3849 = 3604-3650.

Phase map: phase 1 = lines 49-837; phase 8 = 861-2415; phases 3/5/7 = 2416-3602; phases 2/4/6 = 3603-4294; phase 0 = 4295-4532 (and the common join).

Hot loops:
- Phase 1 mass loop `LMassBlocks` (246-437): 8 block loads of 32 B (1 KB stride), then per 8 lanes about 19 ALU with two `math.exp`; 121 turns a thread plus tail. Loads are issued ahead (lines 255-283, first use 285): good.
- Phase 8 probe loop `LCutoffBlocks` (922-1129): same load schedule, about 21 ALU per block; one run per search pass, pass count data dependent.
- Phase 8 drop loop `L17400` (1892-1923): one `load.ugm.d32` per turn, waited at once (send 1903, first use 1904), 970 turns a thread.
- Phase 0 max loop `L45288` (4310-4325): one waited load per turn (4322, used at 4324), but only 3.8 turns a thread with 256 groups.
- Histogram loop `L40992` (3941-4030, phases 2/4/6): per item a waited load (3956, used 3966), one scalar `math.inv` and the range scaling (3945-3971), two `math.exp`, then an SLM `atomic_iadd` + `cmpxchg` loop (3996-4007); 7.6 turns a thread.
- Phases 3/5/7: 128 scattered `d32` loads issued ahead (2445-3224, good), then lane 0 walks the 256 sums with one waited SLM load each (3239-3602, unrolled 51 x 5).

Registers never used in the loop (of 128): mass loop 99, probe loop 95, drop loop 115, max loop 117, histogram loop 106. There is room for 8 block loads ahead everywhere.

Walk and setup: each `reduce()` is 1 store + 8 tree levels + 1 read, each with `fence.slm` + `signal barrier` (lines 58-219), so 10 barriers; phase 1 does three of them, every probe pass two. The setup block of each phase repeats the same 64-bit address arithmetic; it runs once a thread and is not worth touching.

Findings:
1. Drop loop, lines 1892-1923: issue 8 block loads ahead as the other two loops of this kernel already do, and keep the predicated store. Bit exact (same compare, per element). Size unmeasured: 970 load round trips a thread today, once per token.
2. Histogram loop, lines 3945-3971: the divisor is `span`, the same for every item (loaded at 2423 into `r49`), yet its exponent test, scale factor and `math.inv` are recomputed per item. Hoist them to the loop header; the per-item multiply and fix-up stay, so bits are the same. About 10 of roughly 35-50 instructions an item; size unmeasured, small (7.6 items a thread).
3. Phase 0 launches 8,192 threads that each load 32 floats and then pass 10 barriers. Fewer groups need phase 1 to read fewer maxima (`work[0..255]`), so both change together; the max is order free. Unmeasured.
4. `reduce()` tree: steps 4, 2, 1 involve subgroup 0 only and can be subgroup shuffles with the same pairing (no barrier). Three of 10 barriers per reduce. Unmeasured.
5. Tie paths (2132-2250, 2364-2415) use one waited load per element, and only run when more than one token sits exactly on the cutoff. Leave them.
6. The `jmpi` guards at 249 and 925 test lane 0 only (`r48.0` or `r52.0` plus 2055 against the vocabulary), uniform within a thread, so they are sound.

#### advanced_dry

Runs: `advanced.cpp:132-134`, two dispatches of 64 (x rows) groups of 128 when advanced samplers other than typical alone are on (`advanced.cpp:86`).

Read: 18-497 of 515 (the rest is the trailer). Source `studio/advanced_dry/advanced_dry.cl`. `.ze_info`: SIMD8, 128 GRF, global atomics, no SLM.

Hot loops: phase 0 clear `L2576` (218-238, 19 instructions, one 32 B zero store, 31,040 x rows sends in all), then breakers `L2960` (251-494, per history entry, nested per breaker, per offset and per byte, each load waited). Phase 1 `L976` (77-192, one history entry per lane a turn) with match loop `L1320` (106-161: per step two byte loads for `breaks`, waited one after the other at 113/114 and 127/128, then two history loads 150/151 waited at 153).

Registers: 101-115 of 128 unused (free r35-r127).

Walk: `settings[12]` is uniform for the dispatch but reloaded for every history entry (98, waited 101); `patterns[0]` likewise (282, 284) and the pattern length per breaker (298, 307). At match step k all active lanes compare against the same suffix token `history[end-1-k]`.

1. Lines 113, 127, 150-151: three serial round trips a match step; all four addresses are inside the window (left >= start, right >= start), so issue them together. Unmeasured, DRY only.
2. `advanced_dry.cl` phase 0 recomputes `breaks[]` for the whole window (the full context with the default `dry_penalty_last_n`) every token, and `advanced.cpp:114` copies the window every token. A flag depends only on the tokens before it: compute new entries only while the window start does not move. Same bits. Unmeasured, grows with context.
3. Lines 98, 282, 298: hoist the invariant loads out of the loops.
4. Lines 218-238: the clear of `rows x vocab` lengths (1 MB a row) goes out 32 B a message and every token. A wider store per lane (`d32x8` with a matching stride) or clearing only ids written last token gives the same buffer for the later kernels. Unmeasured.
5. Recorded also when DRY is off; the kernel returns at line 31. Skip on the host (two dispatches and barriers).

#### sampling_filter

Not run by the engine (built at `CMakeLists.txt:372`, used only by `src/runner/sampler_chain_test.cpp:18`).

#### synthetic_accept

Not a per-token kernel: runs once at load for `--spec-synth` benchmarks (`speculation/synthetic.cpp:63`). Studio `pair` is 1.26x, not worth shipping for speed.

Read: all 107 lines. Straight line, one load of the parameters, a hash, one store.

#### read_bw

Bench only (`src/ze/bandwidth.cpp`; `CMakeLists.txt:528` builds it `NON_RUNTIME`), measures memory bandwidth; leave it.

Read: all 98 lines. One waited `d32x4` load a turn and four adds (52-58); the engine never runs it.

### qwen-vl

Read-only review of the 42 folders in `shaders/qwen-vl` (assembly, `.ze_info` heads, studio `.cl` baselines and READMEs, callers in `src/qwen-vl` and
`src/qwen-image/vision_gpu.cpp`). Nothing was built or run. Asm line numbers are lines of `shaders/qwen-vl/<kernel>/.text.<kernel>.asm`.

Stage sizes from the studio READMEs (ms per encode at 1,024 patches, profiled): attention 81, mlp_down 50, mlp_up_fused 30, qkv 24, rope 17.5,
attn_projection 14, norm_pack 6, merger matrices 3.5, patch_conv_post 0.6. Unprofiled encode: 38 / 221 / 1,144 ms at 256 / 1,024 / 4,096 patches.

#### Claims of the first read that did not hold

Against the first round:

- `vl_resize`, `vl_resize_patch`, `vl_patch_input`, `vl_merger_bias_finite`, `vl_merger_bias`, `vl_merger_pack`: "unmeasured" or "nothing to do" was
  wrong. Built, same-bytes, unshipped studio variants exist: 1.69x, 1.33x, 1.23x, 1.17x, 1.15x, 1.07x.
- `vl_merger_matmul_slm`: missed that the four activation loads of a step run one after another (all use `r3`).
- `vl_layer_norm_simd8`: "its mean subtraction differs from `vl_norm_pack256`" was wrong; both compile to `fma(-sum, 1/1152, x)`; only the add tree
  differs.
- `vl_mlp_down`: missed the measured `rows-pass16-dpasw-ahead` gain at large sizes.
- `vl_attn_projection_packed`: "0-13 % on siblings" for loading ahead was too loose; `vl_mlp_down` shows about 7 %.
- `vl_attention_packed_out`: the value-pass item "swap the loops" is replaced by gathering the score rows once per pass.

#### Ranked findings

| Rank | Kernel | Idea | Why | Expected size | Effort | Bit-exact |
|---|---|---|---|---|---|---|
| 1 | `vl_attention_packed_out` | Keep raw scores, and the value pass's score rows, in the 88 unnamed registers | 32 SLM stores and 32 one-by-one gathers of its own scores, then the same score rows gathered once per channel group | unmeasured; largest kernel (81 ms) | medium-large | yes |
| 2 | `vl_mlp_down` | Ship `rows-pass16-dpasw-ahead` for large grids, `dpasw-ahead` for small ones | Built and measured, rejected only for its 32-patch loss | 1.23x at 1,024 and 1.26x at 4,096 patches in the studio; encoder effect unmeasured | small-medium | yes |
| 3 | `vl_qkv_packed64_slm` + `vl_rope_interleave` | The qkv epilogue writes packed V; the f32 V and rope's V part go | A qkv thread already holds 8 aligned V channels for 64 rows | V part is 0.24 of 0.83 ms of rope at 1,200 patches, 0.75 of 2.71 at 4,096 (studio); 9.4 MB less written a layer at 1,024 | medium | yes |
| 4 | `vl_attn_projection_packed` | Load the next step's weight block and 16 rows ahead | Nothing for step k+1 is in flight; 48 contiguous registers are free | about 7 % of the kernel by the sibling's `dpasw` to `dpasw-ahead` step; unmeasured here | medium | yes |
| 5 | `vl_attn_projection_packed`, `vl_mlp_down`, `vl_mlp_up_fused`, `vl_patch_conv_post` | Epilogue: bias once; residual or position rows ahead | 32 to 64 bias gathers of the same words per thread, each row's loads waited before the next | unmeasured | small-medium | yes |
| 6 | `vl_mlp_down`, `vl_mlp_up_fused`, `vl_qkv_packed64_slm` | Two sets of SLM tiles, one barrier per K step | 144 to 538 barriers a thread | unmeasured | medium | yes |
| 7 | `vl_mlp_up_fused` | Interleave the GELU of several rows | 64 serial dependent `math` chains; epilogue about half the thread's instructions | unmeasured | large | yes |
| 8 | `vl_merger_matmul_slm` | Send the four activation loads together; rows first in passes | Four global round trips in series per step; 441 MB read a call at 1,024 tokens | unmeasured; kernel is 1.6 % of the encode, more in Qwen-Image | small, then medium | yes |
| 9 | `vl_resize`, `vl_resize_patch`, `vl_patch_input`, `vl_merger_bias_finite`, `vl_merger_bias`, `vl_merger_pack` | Time the built, unshipped variants at engine size and ship | Same bytes in the studio | 1.69x, 1.33x, 1.23x, 1.17x, 1.15x, 1.07x (1 GB-class cases); preprocessing and merger only | small | yes |
| 10 | `vl_attention_packed_out` | Send the setup query gathers together; next key block before the score stores; one barrier less | 10 serial round trips a thread at setup, 4 a 128-key pass | unmeasured | small | yes |
| 11 | `vl_norm_pack256`, `vl_layer_norm_simd8` | Send each phase's loads together; norm row in one to four threads | About 13 serial round trips a thread; 1,024 lanes to add 1,152 numbers | unmeasured; norm_pack about 2.5 % of the encode | medium | yes (add tree copied) |
| 12 | `vl_attention_packed_out` | Skip key and value blocks wholly past `rows` | 32 patches: 128 keys computed for 32 | unmeasured; small grids only | small | yes (padded values finite) |

#### vl_attention_packed_out

Runs: tower, every layer (27), per image segment; grid {ceil(rows/32), 16 heads}, 256 GRF, SLM 23,808 B; also Qwen-Image vision. 81 ms of the 221 ms
encode at 1,024 patches.

Read: 1-1685 of 1685, `.cl`, README, `.ze_info` fields.
Hot loop: base loop lines 347-1172 (128 keys a pass). Parts per thread and pass:
- score, 376-472, four key blocks: 10 global `d32x32t` loads, 5 `dpasw`, 8 SLM stores of raw scores each;
- row maxima and factor, 476-628: 8 `sel` trees, then one thread in four computes `exp2`; 2 barriers;
- exp, 630-772, four key blocks: 8 SLM score gathers and the maxima, 8 `math.exp`, 8 SLM stores; barrier;
- row sums, 780-902: about 10 SLM block loads, 18 stores; barrier;
- value, 903-1163, two or three channel groups of 8 blocks: 2 global block loads, 4 or 8 SLM score gathers, 1 `dpasw`/`dpas`; barrier.
Waits: key and value blocks are asked one block ahead inside their loops; the first block of each key block (378-387) and value group is waited at
once. Exp-pass gathers are waited one by one (678-681, 692-693, 705-706, 714-724, 731-755), value-pass score gathers at once (964, 1044, 1147),
factors at once.
Registers: `r168-r255` (88) are not named in lines 347-1172, plus `r47-r53`.
Walk: the queries are resident (`r128-r163`), the two products chains are dependent `dpasw`. Raw scores go to SLM and the same thread reads the same
lanes back in the exp pass. The maxima (`r59`, `r106`) are loaded again in each of the four key blocks. The value pass gathers the same score rows
once per channel group. Setup (lines 79-118 of the file, the `qcache` loop): ten query gathers of `qkv` per thread, each waited before the next is
sent, then converted and stored to SLM.

1. Keep the raw scores in registers (rank 1 for this kernel): 8 rows x 4 key blocks = 32 registers. Removes the 32 SLM stores and 32 gathers of a
   pass per thread and lets the 32 `math.exp` run back to back. The row-sum pass still needs SLM; same operations and order, bit-exact. Unmeasured.
2. Value pass: gather the pass's score rows once (4 rows x 8 blocks = 32 registers) and use them for both `dpasw` groups and, for thread 0 of 4, the
   third. Removes 32 to 64 SLM gathers per thread and pass, all waited at once today. With item 1 this needs 64 of the 88 free registers. Unmeasured.
3. Setup: send the ten query gathers together. Ten memory round trips one after another in every thread, once per head and query tile; the queries
   come from the f32 `qkv` buffer (14 MB a layer at 1,024 patches, larger than the L2). Small change. Unmeasured, share unknown.
4. Score pass: ask for the next key block's first block before the score stores (today at the head of the next iteration, one full round trip
   each, four a pass). Needs different scratch registers for the stores. Unmeasured.
5. The factor step run by `sub == 0` can be done by every thread for its own 8 rows from `reduction[]` (same operations, same bits); one barrier of
   five a pass goes. Unmeasured.
6. No early exit past `rows`: all 4 key blocks and 8 value blocks of the last pass run. A uniform jump on `rows - base` keeps the bits (scores there
   are -inf, so 0), provided the skipped values are finite. Matters for small grids.
7. Channel imbalance: threads with `sg%4 == 0` run three channel groups, the others two, then all meet at the barrier. Splitting channels 64-71 by
   query rows (2 rows to each of 4 threads, `dpas.8x2`) keeps each sum's order; each of the four would then keep its own part of `accum`. Unmeasured;
   medium.
8. Minor: the maxima are reloaded four times a pass, and the epilogue reads each row's factor with 8 equal addresses and waits, up to three times a
   row (lines 1226, 1391, ...).

#### vl_mlp_down

Runs: tower, every layer; grid {9 channel chunks, ceil(rows/64)}, 16 threads a group (`mlp.cpp:36`). 50 ms at 1,024 patches.

Read: 1-479 and 1388-1490 of 1490; 481-1387 are row epilogues 13-58, shown identical by `work/qwen-vl/cmp_blocks.py` (non-`sync` instructions equal
after register numbers and row immediates are removed: 61 of 61 blocks of rows 1-61; 63 sends each through `r118` and `r2`). `.cl`, README, `.ze_info`.
Hot loop: lines 146-221, 269 steps. Per step and thread: 4 global `d32` gathers (ahead), 4 SLM stores, 1 `d32x8` weight load (ahead), 8 SLM
`d32x32t` loads, 8 `dpasw`, 2 fences, 2 gateway signals and barriers. Bytes: 128 activation, 256 weight, 1,024 from SLM.
Waits: activation loads are a full step ahead (sent 157-160, waited 150). The weight load is sent at 208, after all `dpasw` have completed (206-207),
and waited at 178 of the next step. SLM tiles rotate `r14`/`r22`/`r30`.
Registers: 11 free of 128 in the loop (`r0`, `r4-r5`, `r38-r40`, `r107`, `r114`, `r118-r120`); no room for a second weight block.
Walk: the `cmp` at line 217 repeats the one at line 149. Line 206-207 waits for `dpasw` results, although only `r6` (source) must be free for the
next weight load. Setup: 64 register clears, two SLM address chains. Epilogue: per row residual and bias gathers issued together, waited, two
`add`, one store; 64 rows one after another.

1. Epilogue (rank 5): the bias is loaded in every row from the same address (64 loads), and only one row's loads are ever in flight. Load the bias
   once and ask for many residual rows at once (the accumulators `r41-r104` free up as rows are stored, `r6-r37` are free after the loop).
   The residual buffer (18.9 MB at 4,096 rows) does not fit the 8 MB L2, so these are likely memory round trips in series (not proven). Same add
   order, bit-exact. Unmeasured.
2. K loop: one barrier a step instead of two (lines 165-170 and 210-215), with two sets of SLM tiles used in turn: 538 barriers a thread become 269.
   SLM 2 KB to 4 KB. README has no such variant. Bit-exact. Unmeasured; medium.
3. Unshipped measured order (rank 3): `rows-pass16-dpasw-ahead` is 1.23x at 1,024 patches and 1.26x at 4,096 (studio, same bytes), 1.06x at 256 and
   0.75x at 32. It was rejected for the 32-patch loss; a second kernel chosen by row count at record time would keep both. Encoder effect unmeasured:
   the README notes that this kernel's time also depends on the order `vl_mlp_up_fused` writes its rows.
4. Small: the weight load could go out after `sync.allrd` of the last `dpasw` sources instead of after their results. Unmeasured.

#### vl_mlp_up_fused

Runs: tower, every layer; grid {32, 34, ceil(blocks/32)}, 16 threads a group. 30 ms at 1,024 patches.

Read: 1-1009 and 9778-9946 of 9946; 1010-9777 are row epilogues 6-62. `work/qwen-vl/cmp_multi.py`: the 63 blocks of rows 1-63 hold the same
instructions once register numbers, immediates, flag names and tokens are removed (only the last one differs, by the tail). They differ in the order
of some flag instructions (four patterns in turn, all four read, lines 398-1009). `.cl`, README, `.ze_info`, studio counter lines.
Hot loop: lines 154-229, 72 steps, the same shape as `vl_mlp_down`: 4 activation gathers (ahead), 4 SLM stores, 1 weight load (ahead), 8 SLM
`d32x32t` loads, 8 `dpasw`, 2 fence and barrier pairs.
Waits: as `vl_mlp_down` (weight sent at 216 after all `dpasw`, waited at 186 of the next step).
Registers: 11 free of 128 in the loop (`r0`, `r4`, `r38-r40`, `r106-r107`, `r114`, `r116-r118`).
Walk: the `cmp` at 225 repeats 157. Epilogue (lines 232-9927), 64 rows: bias gather from the same address (`r118`) in every row and waited at once,
`add`, the emulated `tanh` with per-lane branches (up to two paths run for mixed rows: 1 `math.exp` + 1 `math.inv`, or 2 `math.exp` + 3 `math.inv`,
each a dependent chain), one 16-byte `d16u32` store. 64 `bias` gathers, 192 `math.exp`, 256 `math.inv` in the file. About 8,900 instructions a
thread in all (studio `instructions`), of which the loop is about 5,000 by line count: the epilogue is the larger half or close to it.

1. Load the bias once (rank 4). 63 gathers less per thread, each a stop in the chain. `r118` and one free register hold it. Bit-exact. Unmeasured.
2. Run two to four rows' GELU interleaved: rows are independent, the accumulators of finished rows free up, and the long `math` chains would fill
   each other's latency. Same instructions per value, so bit-exact. Unmeasured; hand-written epilogue (or one loop with indirect register access,
   which also shrinks the 124 KB of code). First time a copy with a trivial epilogue to see what the epilogue costs.
3. K loop: one barrier a step instead of two, as `vl_mlp_down` item 2 (144 barriers to 72). Unmeasured.
4. Small: 34 chunks of 128 are 4,352 lanes for 4,304 channels; 6 threads of the last chunk multiply for nothing (under 1 % of the matrix work).
5. Small: stores are 16-byte pieces, four threads to a line. A change needs an SLM exchange; unmeasured, no proposal.

#### vl_qkv_packed64_slm

Runs: tower, every layer; grid {32, 27, ceil(blocks/32)}, group 128, SLM 2,048 B. 29 ms of 255 at 1,024 patches in the trace, 24.0 ms profiled
median (README); 1.14 ms at 1,200 and 3.64 ms at 4,096 patches per call in the studio before the current order shipped.

Read: 1-1156 of 1156, `.ze_info` fields, README.
Hot loop: lines 157-233, 72 steps (K = 1,152 words). Per step and thread: 4 global `d32` loads (one step ahead, 168-171), 4 SLM stores (162-165),
one `d32x8` weight load (219, ahead), 8 SLM `d32x32t` loads (186-209), 8 `dpasw`, 2 fences and 2 barriers (176-181, 221-226). Bytes: 128 activation
and 256 weight from global, 1,024 from SLM.
Waits: nothing is waited at once: activation and weight loads are a step ahead; SLM tiles rotate through `r14`, `r22`, `r30`.
Registers: 11 free of 128 in the loop (`r38-r40`, `r116-r118`).
Walk: the second barrier only protects the single SLM tile from the next step's stores. Epilogue (236-1137): bias loaded once (line 44), 64 row
blocks of `cmp`, address `mad`, `add`, store; no loads. Setup clears 64 registers 8 lanes at a time.

1. One barrier a step with two SLM tiles (rank 5): 144 barriers a thread become 72. Bit-exact. The README's `slm32k` variants change only the
   declared size, not this. Unmeasured; medium.
2. Write packed V from the epilogue (rank 2). Chunks 18-26 are exactly the V channels 2,304-3,455 and a thread's 8 lanes are an 8-aligned channel
   group of one head, so in the layout of `vl_rope_interleave.cl` (`j = lane + pair*8 + channel*64 + group*576 + head*576*(padded/16)`, a word holding
   rows `r`, `r+1` of channel `channel*8 + lane`) each row pair is one contiguous 32-byte store: 32 stores a thread where there are 64, no register
   transpose. Then drop rope's V part. Attention reads Q from the f32 buffer and V only from the packed one. Care: zero words for padding rows up to a
   multiple of 128; with several images the packed layout is per segment (the tower reuses one workspace per segment). Same `rte` conversion, so
   bit-exact. Proof: packed words equal to today's, plus `packed_attention_test`; accept on unprofiled encode time.
3. Known open item (README): the new row order slowed rope from 11.7 to 17.5 ms and attention from 76 to 81 ms at 1,024 patches, cause unknown.
   That is about 11 ms of 221 and larger than anything listed for this kernel. The README's next step (a trace with events that signal at no scope)
   has not been run.

#### vl_rope_interleave

Runs: tower, every layer, per image segment; 10.6 ms of 255 in the trace, 17.5 ms profiled at 1,024 patches behind the current qkv order.

Read: 1-1080 of 1080, `.cl`, README.
Hot loop: none across steps; straight line per thread. K part (lines 118-1005): 4 Q/K gathers, the emulated `pow` (about 450 instructions, lines
230-697), Cody-Waite `sin`/`cos` with its large-argument path, rotation, 2 `d32` Q stores (lines 1029-1030), 2 `d16u32` packed stores (1057, 1059).
V part (lines 159-181): 2 gathers, `rte` half conversion, one store.
Waits: each path waits its loads where it needs them; README: `loads-first` gains nothing.
Registers: the K path uses most of 128.
Walk: `theta_scale^pair` is one of 18 constants and `coord` a small integer, yet every thread computes `pow`, `cos` and `sin` again (same pair for
five rows of a tile block, all 16 heads). Lanes 4-7 of a thread with `pair >= 32` store zeros.

1. Remove the V part (see qkv item 2). It is 0.24 of 0.83 ms at 1,200 patches and 0.75 of 2.71 at 4,096 (README), 92,160 threads of 8 words at 1,200.
2. A (cos, sin) table per (coordinate, pair), written once per image by the same GPU instructions and read here, removes about 600 instructions a K
   thread. Bit-exact if the table is produced by the same code. The README's copy without the maths runs at the same time, so no wall time is
   expected; only execution-unit work and power. Low priority.
3. The K stores are 2-byte pieces (8 lanes into 4 words, twice a thread) and the Q stores 32 bytes; the README found stores are what costs. Pairing
   `pair` 2k and 2k+1 in one lane would make whole words. `rows-in-lanes` went further and lost in the encode, so measure in the model. Unmeasured.
4. Possible follow-up to the qkv change: rotate Q and K inside the qkv epilogue. A pair is channels `i` and `i+36` of a head, which sit in different
   lanes, so it needs an exchange through SLM. Large, unproven.

#### vl_attn_projection_packed

Runs: tower, every layer; grid {9, ceil(rows/32)}, group 128 (16 threads), mode 2 (bias + residual, `tower.cpp:93-94`). 14 ms at 1,024 patches.

Read: 1-1325 of 1325, `.ze_info` fields (128 GRF, SIMD8), `.cl`, README.
Hot loop: lines 138-193, 72 steps (K = 1,152 in steps of 16). Per step and thread: 17 global sends (one `d32x8` weight, 16 `d32` activation gathers),
4 `dpasw`, 18 `mad` + `shl` + `cmp`, 2 `mov a0`, about 8 `sync`. Bytes: 256 weight, 512 activation.
Waits: every load is asked for and consumed in the same step. Weight (145) and rows 0-3 (155-158) wait at 165; 159-162 at 176; 172-175 and
183-186, sent after the first and second `dpasw`, at 187. Nothing for step k+1 is in flight when step k ends.
Registers: 60 of 128 free in the loop (`r14-r17`, `r72-r77`, `r80-r127`: 48 contiguous).
Walk: the 16 gathers each take 32 contiguous bytes of one row (lanes are consecutive words), so each needs a `mad` for 8 addresses where a block
load would take one scalar. Setup: 31 `add`, 31 `sel`, 32 register clears. Epilogue (198-1306): 32 row copies, each `bias` load (`send r4 r80`), wait,
`add`, residual load, wait, `add`, store.

1. Load the next step's weight block and 16 activation rows ahead (rank 2). 24 registers, fits in `r80-r127`. The pattern is shipped in qkv,
   `vl_mlp_down` and `vl_mlp_up_fused` (about 7 % on `vl_mlp_down`, 1.07 to 1.14x); README here tried `fused-dpasw`, `grf256`, `slm*`, `dpas-macro`, never an ahead form. Bit-exact.
   Medium.
2. Epilogue (rank 5): 32 bias loads of the same 8 channels (lines 209, 231, 265, ...) and 32 residual loads, 64 round trips one after another in
   each thread. One bias load, then all residual rows issued at once into registers the loop no longer needs (the 32 `mov` of accumulators into
   `r81-r113` are not needed either). Same add order, so bit-exact. Unmeasured; 1,152 threads at 1,024 patches run it.
3. Store pieces are 32 bytes (8 channels of one row), two threads share a line. No change proposed: the accumulator layout fixes it.

#### vl_patch_conv_post

Runs: once per image (patch stage); grid {9, ceil(rows/32)}, group 128. 0.4-0.6 ms at 1,024 patches (studio).

Read: 1-822 of 822, `.ze_info` (head), `studio/vl_patch_conv_post/results`.
Hot loop: lines 170-230, 48 iterations: 2 `d32x8` weight block loads (179, 181), 16 `d32` activation gathers (195-206, 214-217), 8 `dpasw.8x8`,
17 vector `mad`s for addresses, about 10 scalar/control, 6 token syncs. 1,024 bytes loaded per thread and iteration.
Waits: all 18 loads are issued before the first wait (lines 207, 218, 221, 224), so they are in flight together; the next iteration's loads are sent
only after `sync.allrd` on the `dpas` sources (178). No load-ahead.
Registers: 11 free of 128 in the loop (r21, r106, r113-r116, r125-r127): a second set of 32 load registers does not fit, so no load-ahead at 128 GRF
(the `grf256` variants are not faster).
Walk: the 16 row addresses are rebuilt every step from row numbers (same count of adds as keeping them). Each gather is 32 contiguous bytes, so a
one-address `d32x8` block load with scalar address arithmetic would do; no traffic change, unmeasured. Epilogue (232-804): 32 row blocks in series.
Setup: 64 `mov`s of 8 lanes zero the accumulators (lines 51-114); 32 `mov (16|M0)` would do. Trivial.

1. Epilogue: the bias is read again for every row (`send r5 r110` at `r3.0`, lines 241, 257, 275, ...: 32 loads of the same 8 words), and each row's
   bias and position loads are waited for before the next row's are sent (32 round trips in series). Load the bias once, send position rows ahead
   (r8-r41 are free there). Bit-exact. Size: small; the whole kernel is under 1 ms. Medium effort (hand edit of 32 copies).

#### vl_norm_pack256

Runs: tower, twice per layer; grid {rows}, group 256 (32 threads a row), SLM 512 B. 6.3 ms of 255 at 1,024 patches (`zero --trace vision`); 0.128 ms
a call at 1,200 rows, 0.415 ms at 4,096 (studio).

Read: 1-364 of 364, `studio/vl_norm_pack256` README and tree.
Hot loop: none; straight line per thread (lines 18-348). 2 `x` gathers (36, 39) plus 2 for the tail (56-57), 2 more for the second half (107, 109),
2 SLM stores, fence and barrier, 8 `d32x2` SLM loads (156-169), then five output blocks (210-343), each 3 loads (`x` again, gamma, beta), one
`d16u32` store.
Waits: first pair in flight together. The second-half pair (107/109) is sent only after the first half is reduced. In each output block `x` and gamma
are sent, gamma is waited for (238), only then beta (239), and it is waited for at once (242); the next block's loads follow that. About 13 round
trips in series per thread.
Registers: 63 of 128 never named (r79-r126).
Walk: `x - mean` is `fma(-sum, 1/1152, x)`, `var` is `fma(-mean, mean, sumsq/1152)`, scale and bias are not fused. The output blocks re-read `x`
(5 gathers a thread) and re-read gamma and beta for every row.

1. Send all loads of a phase together: the four sum gathers at the start, and the 15 output-phase gathers before the first output block (there is
   room for them). Or keep `x` from the sum phase. Bit-exact. The kernel is about 2.5 % of the encode; gain unmeasured; the README only tried
   `slm_size` and `grf256`. Medium (hand edit).

#### vl_merger_matmul_slm

Runs: after the tower, once per encode for the 4,608 matrix (all images together) and once per image for the 2,048 one; rows are tokens (cells,
up to 1,024). Qwen-Image runs the merger once per tap. 3.5 ms at 1,024 patches; 3.30 ms at 1,200 patches and 10.66 ms at 4,096 (studio).

Read: 1-1326 of 1326, `.ze_info` (head), `studio/vl_merger_matmul_slm` (README, bench, results, all variants' load lines).
Hot loop: lines 121-354, 288 steps (K = 4,608). Per step and thread: 4 global `d32` loads (138, 152, 166, 181), 4 SLM stores, 2 fences and 2
barriers, 1 `d32x8` weight load (199), 64 SLM `d32` gathers (207-340), 8 `dpas.8x8`, about 70 address `add`s, 4 `goto`/`join` pairs that never
diverge. Bytes: 128 activation + 256 weight from global per thread; 2,048 from SLM.
Waits: the four activation loads all use `r3`: each is sent, waited for (the SLM store carries the same token, lines 138/139, 152/153, 166/167,
181/182) and only then is the next one sent. Four global round trips in series per step, 1,152 per thread. The weight load (199, `$1`) and the SLM
gathers are in flight together (waits at 235-341).
Registers: 11 free of 128 in the loop (r4, r120-r127).
Walk: the 4 guards compare local ids 0-127 with 128, 256, 384: always true. The SLM gathers are 32 contiguous bytes each (one `d32x8t` or wider block
would do). Epilogue: 64 row stores, no loads; its 64-bit row address is uniform and cheap. Setup zeroes 64 registers 8 lanes at a time.

1. New. Send the four activation loads before the first SLM store (lines 138-182): registers r3 and r120-r122 are free for it. Four serial round trips
   a step become one. No variant ever tried this: all seven in `studio/vl_merger_matmul_slm/variants` keep the single `r3` chain. Same data, same
   order of arithmetic, bit-exact. Small effort (hand edit of 8 lines and their tokens). Size unmeasured, but the chain is the longest dependency of
   the step, so possibly the largest gain in this kernel. Proof: the three studio tests and two benches.
2. Grid order. The engine's grid is {width/128, ceil(rows/64)} (`merger_matmul_packed.cpp`): the column chunk runs fastest, so the whole matrix (42 MB,
   19 MB for 2,048) is streamed again for every row block. Counter at 1,024 tokens: 441 MB read. Row blocks first, in passes whose activations fit
   the L2 (up to about 8 row blocks, 4.7 MB; up to 512 tokens no passes are needed, only the swap of group x and y at lines 24 and 26 and in the
   recording). K order per output unchanged. No gain up to 64 tokens. Bit-exact. Never tried. Size unmeasured (traffic at 1,024 tokens about
   95 MB, derived).
3. 64 gathers and about 64 address adds a step: block loads of several rows per send (as `vl_mlp_up_fused` does with `d32x32t`), `dpasw`
   (measured 1.07 alone, spread includes 1.0), weights and next activations loaded before the barrier. Medium.
4. Fusion: `vl_merger_pack` as this kernel's epilogue (4,608 matrix) and `vl_merger_bias_finite` as the epilogue of the 2,048 one remove two passes
   over tokens x 18 KB. Bit-exact if the operation order is copied. Small gain, medium effort.

#### vl_merger_pack

Runs: once per encode (per tap in Qwen-Image); grid {tokens x 9}, group 256; 256 tokens = 2,304 groups.

Read: 1-344 of 344, `.ze_info`, `studio/vl_merger_pack/vl_merger_pack.cl`, `bench/1g.yaml`, `results/1g.jsonl`.
Hot loop: none. Straight line, lines 27-323, per lane two words: 2 loads (`d32x2`, lines 36 and 42), 1 store (323), and the `tanh` form of GELU twice in
series (component 0 in lines 62-188, component 1 in 189-312), each about 100 instructions on its long path with 2 `math.exp` and 2 `math.inv`.
Waits: loads 36 and 42 are both issued before the first use (54), so both are in flight.
Registers: 89 of 128 free in lines 27-323 (r49-r127 contiguous and more).
Walk: the index chain (lines 28-39) computes `i % 2304` per lane for the bias, needed. Lines 40-52 load 12 constants by `mov` every thread; needed
once. Lines 92/216 add `+0.0` before `math.exp` (compiled form of a sign fix; keep). The two GELU copies are independent and could run interleaved.

1. `studio/vl_merger_pack/variants/pair4` (four words a lane) and `simd16` are built, give the shipped bytes and are not shipped: 1.072x and 1.059x
   (`results/1g.jsonl`, 663 MB synthetic case). Time them at the engine's size (0.6 M words at 256 tokens) before shipping. Small effort.
2. The same results file says the shipped kernel and both variants are not equal to `reference/reference.cpp` (error 0.00098). Not a speed matter;
   worth a look by whoever owns the reference.
3. Fusion into the 4,608 matrix (merger item 3) removes this kernel.

#### vl_layer_norm_simd8, vl_merger_input_pack_init

Runs: the merger's input norm and the pack after it, once per encode. Norm: grid {patches}, group 1,024 (128 threads a row, a whole Xe core), SLM
8,704 B. Pack: grid {ceil(patches x 1,152 / 256)}, group 256. No studio timing of the norm (only its `.cl`); it is not in the VL trace figures
quoted above.

Read: norm 1-245 of 245, pack 1-64 of 64, both `.cl`, pack studio results.
Hot loop (norm, straight line per thread, lines 36-227): 2 global `d32` loads of `x` (45, 53), 3 barriers with their fences (70-75, 114-119,
138-143), 7 SLM sends, 2 reloads of `x` (177, 214), gamma and beta loads, 2 stores; about 60 register shuffles for the reductions.
Waits: each load of `x` and each SLM load is waited for at once; the reload of `x` (177) is waited for before gamma/beta are asked for.
Registers: not short (ids up to r101 of 128).
Walk: 1,024 lanes are used to add 1,152 numbers. Lanes `>= 128` carry one value each. The test `lid < 1152` (28) is always true. The `sr0.0` private
base computation (22-34, 186-198) is never used by a send.

1. Rewrite as one (or four) threads a row: the reduction is a fixed tree (16 consecutive ids paired `^8, ^4, ^2, ^1`, 64 such sums, then
   `0+p[l]+p[l+16]+p[l+32]+p[l+48]`, then 16 again), and addition is commutative, so a thread that does the same additions in the same order gets the
   same bits: no SLM, no barrier, one thread where there are 128. `x - mean` is compiled as `fma(-sum, 1/1152, x)` and `scale` then `bias` are not
   fused (the `.cl`'s `volatile`); both must be copied. Size unmeasured; `vl_norm_pack256` does 4,096 rows in 0.4 ms with 32 threads a row and one
   barrier. Medium (hand-written kernel plus a studio case). Bit-exact if the tree is copied.
2. The norm could store the FP16 pair itself (same round-to-nearest-even, same `cr0`), dropping `vl_merger_input_pack_init` and 4.7 MB of traffic
   at 1,024 patches; the flag it sets needs another writer (a host fill or the norm's row 0). Small.
3. Pack kernel alone: one load, two conversions, one store. `sg16` and `x2` are slower (0.97, 0.93). Nothing else.

#### vl_merger_bias_finite

Runs: end of the merger, once per image; grid {ceil(tokens x 2,048 / 256)}, group 256.

Read: 1-62 of 62, `.cl`, `bench/1g.yaml`, `results/1g.jsonl`.
Hot loop: none. Straight line: 2 loads (value line 32, bias line 33, both in flight), add, store, the non-finite test, an atomic only on failure.
Walk: the bias index is `id & 2047`; nothing else.

1. `variants/vec4` (four words a lane) 1.15-1.17x and `sg16` 1.10-1.12x are built, give the shipped bytes and are not shipped (1 GB case). The engine
   size is 0.5 M words per image, so the gain in an encode is microseconds; ship by the usual rule. Small.
2. As the epilogue of the 2,048 matrix it disappears (merger item 4).

#### vl_merger_bias

Runs: Qwen-Image only (both merger matrices, once per DeepStack tap).

Read: 1-97 of 97, `bench/1g.yaml`, `results/1g.jsonl`.
Hot loop: none. Per lane: value load (line 31, sent before the index arithmetic, good), `id % width` by float reciprocal (lines 34-63), bias load (73),
add, store.
Walk: the bias load waits for the modulo; the width is the same for all lanes, so a group could compute one base and add the lane number.

1. `variants/block8` is built, gives the shipped bytes and is 1.11-1.15x (1 GB case); not shipped. Time it at Qwen-Image's size and ship. Small.

#### vl_resize

Runs: the horizontal pass of image preprocessing (`resize_record.cpp`), once per image, only if the width differs; grid {elements / 128}, one output
byte a lane, `elements = target width x source height x 3`. Also the only resize kernel of Qwen-Image vision (both passes).

Read: 1-224 of 224, `.ze_info` (head), `bench/1g.yaml`, `results/1g.jsonl`, the calls of the `simd16` variant.
Hot loop: lines 151-191, one tap per iteration: 2 sends (`d8u32` source byte, line 181; `d32` coefficient, line 185), about 15 instructions of 64-bit
address arithmetic (169-183), 4 of offset arithmetic (154-157 or 162-165), `mul`, `add`, counter, compare, 2 divergent `goto`s. 8 lanes, 8 source
bytes a tap. Taps: `ceil(2 x scale) x 2 + 1` (bicubic, `resize.cpp:21-28`), 5 without downscaling, 15 at 3.5:1.
Waits: line 181 used at 187, line 185 used at 189: both waited for at once; the next tap starts only after them.
Registers: 100 of 128 free in the loop (r9-r49, r86-r127 contiguous).
Walk: the pass direction is tested inside the loop (line 152, uniform and invariant: unswitch). The addresses are rebuilt from `j` each tap
(multiply, three `addc`, `or`), although the source address grows by 3 (or by the stride) and the coefficient address by 4: keep two pointers, or use
32-bit addressing (`has_4gb_buffers` is set). Setup (lines 22-109) does the integer divisions by float `math.inv` once per thread.

1. `variants/simd16` is built, gives the shipped bytes and is 1.69x (1.64-1.73) on the 1 GB case; not shipped. Time it at photo sizes (e.g. 4000x3000 to
   1152x864) and ship it if it holds. Small. Bit-exact. This also says the loop is latency-bound.
2. Two to four taps per iteration (all loads of the group issued before the first `mul`); 100 registers are free. Integer sum, so bit-exact.
   Unmeasured; stacks with item 1.
3. Pointer increments instead of the address rebuild: about 30 instructions a tap down to about 12 (counted in the asm; time unmeasured).
4. A rough size for a 12 MP photo at 3.5:1, from the synthetic case's rate (327 M outputs x 4 taps in 57 ms): 10 M outputs x 15 taps is about 6 ms a
   pass. Derived, not measured.

#### vl_resize_patch

Runs: the vertical pass (and pack to half patches) of Qwen-VL preprocessing, once per image; not used by Qwen-Image.

Read: 1-203 of 203, `bench/1g.yaml`, `results/1g.jsonl`.
Hot loop: lines 124-164, same shape as `vl_resize`: 2 sends (154, 158), the same address rebuild (142-156), the pass-direction test inside the loop (125).
Waits: 154 used at 160, 158 at 162: at once.
Registers: 100 of 128 free in the loop (r17-r44, r75-r127 contiguous).
Walk: in the vertical pass `y` is the same for all 8 lanes of a tap (16 consecutive items share `y`), so the bounds (line 94) and every coefficient
(line 158) are uniform: one scalar load instead of an 8-lane gather. The source bytes of the 8 lanes are 3 apart, so they lie in 24 contiguous bytes:
one 32-byte block load and a `<...;1,3>:ub` region would replace the byte gather. After the loop, `/255`, `-0.5`, `*2`, half conversion and a `d16u32`
store: needed.

1. `variants/sg16`: built, shipped bytes, 1.33x (1.31-1.34), not shipped (1 GB case). Bit-exact. Small.
2. Uniform coefficient and block source load for the vertical pass, plus several taps in flight. Bit-exact; unmeasured; medium.

#### vl_patch_input

Runs: once per image when the image is not already packed: every Qwen-Image picture; in Qwen-VL only without a resize. Grid {2, 4 x width, height},
at most 8,192 groups.

Read: 1-117 of 117, `.ze_info`, `bench/1g.yaml`, `results/1g.jsonl`, the calls and vector lines of the `sg16` variant.
Hot loop: none. Straight line, lines 18-103: 2 loads (`d16u32` + `d8u32` for the RGB triple, lines 55 and 59), 3 half stores (100-102).
Waits: both loads issued before the first use (79, 83).
Registers: 74 of 128 free (r53-r126).
Walk: the 64-bit address arithmetic (lines 43-78, about 30 instructions) is most of the body; 32-bit addressing would remove it. Coordinates that are
uniform are already scalar.

1. `variants/sg16` (the source compiled at 16 lanes with 32-bit stateful addressing): built, shipped bytes, 1.23x (1.233-1.236), not shipped. Once per
   image; time at engine size and ship. Small. Bit-exact.

#### vl_patch_position_ir

Runs: once per image; grid {ceil(rows x 1152 / 128)}, at most 36,864 groups.

Read: 1-176 of 176, `.ze_info`. No studio results.
Hot loop: none. Straight line, lines 30-157: 4 `d32` gathers (136-144), one store (157), about 15 `mad`/`mul`, the index arithmetic.
Waits: the four loads are all issued before the first use (151), in flight together.
Registers: 75 of 128 free (r70-r127 contiguous).
Walk: a group is 128 consecutive channels of one row (1,152 = 9 x 128), so row, `x`, `y`, `fx`, `fy` and the four row offsets are the same for all
lanes of all 16 threads; the kernel computes them 8 wide (lines 98-135). Scalar forms would save about 25 vector instructions. Lines 81-117 divide by
`sx`, `sy` once per thread. The four gathers are 32 contiguous bytes each: 128-byte block loads would need a layout where a thread owns 32 channels.

1. Nothing worth doing: once per image. Listed for completeness, unmeasured: scalar index arithmetic, and keeping the result between images of the
   same grid (18.9 MB, an engine change).

#### vl_vision_rope_joint, vl_attention_small_slm, vl_attn_projection_pack

Loaded or built, but unreachable in practice: the first two need fewer than 8 cells and `image_grid` never gives that (`kMinRows` 8); the pack kernel
runs only when the attention output is not packed, and the tower passes packed output. No work.

#### vl_attn_projection_epilogue, vl_layer_norm_pack, vl_merger_finite, vl_merger_gelu_mad, vl_merger_input_pack, vl_mlp_gelu_pack, vl_patch_bias, vl_qkv_pack

Runs: built into `build/ze`, not run by the engine: none is in the kernel lists of `pipeline.cpp:16-20` or `vision_gpu.cpp:21-24`; their recording
code is reached only from tests, benches and the unused paths `merger.cpp`, `merger_packed.cpp`, `merger_prepacked.cpp` (the engine records
`record_merger_group`, `merger_fused.cpp`) and the unfused branch of `mlp.cpp`. Not read.

#### vl_merger_matmul_packed

Runs: test only.

#### vl_attention, vl_attention_interleave_nr, vl_attention_interleaved_nr128, vl_attention_interleaved_qslm, vl_attn_projection, vl_merger_matmul, vl_merger_matmul_slm96, vl_mlp_up, vl_patch_conv_xmx32_128, vl_qkv, vl_qkv_packed, vl_vision_rope

Runs: not built (no `build/ze/<name>.bin`). Not examined.

### qwen-image-asr

Second round: every kernel read line by line (repeats proven by `work/qwen-image-asr/rep.py`, which compares instructions after blanking register numbers, immediates and SBID numbers; send descriptors, regions, A@/F@/I@ distances must match). Line numbers refer to `shaders/<group>/<kernel>/.text.<kernel>.asm`. Nothing was run, built or timed.

#### Claims of the first read that did not hold
Against the first round:

1. **`dit_swiglu` / DiT GEMM macros were overstated.** "1.05x, about 1.9 ms per block, 0.5 s per picture" assumed the loop is matrix-bound. It is not: per step 32 `dpasw` against 512 to 864 SIMD8 ALU passes. The `{Atomic}` gain there is expected small.
2. **`vae_attn_values` / `vae_attn_scores`**: the main issue is not fusion but the dispatch order, which reads the same data again and again (new, rank 1 and 2).
3. **`asr_decoder_linear`**: the README block times used as evidence are for the whole first decoder block (norms, four linears, attention, SiLU), not for the linears alone. "137 ms of an 11 s transcription" does not follow from them. The weight-traffic derivation and the grid swap stand.
4. **`asr_decoder_attention`**: the one-key value loop is the first thing to fix, not the query reload; it also runs in decode steps, not prefill only.
5. **`asr_decoder_head`**: the first round's "loop lines 57-120, 63 instructions" is a remainder loop that never runs. The real body is four unrolled blocks.
6. **`dit_norm_pack`** "nothing else found": wrong, three loops have no load ahead.
7. **`text_qkv`** "structure check only, nothing worth doing": cos/sin are recomputed for every head.
8. **`dit_rows`**: the first round missed the `tanh` recomputed for every element in mode 4.
9. **`dit_dense`**: "32 ms of a profiled step" is not established as a per-step total; treat the share as small.
10. **`asr_decoder_norm`** "probably well under 1 %": the `cos`/`sin` part is about a third of the q/k path (time still unmeasured).
11. Kernels the first round judged from structure only (`vae_attn_pack`, `vae_softmax`, `vae_border`, `text_pack`, `text_embed`, `asr_mel_*`, `asr_encoder_norm`) now have findings from a full reading.

#### Ranked findings
Sizes marked "guess" or "derived" are not measurements.

| Rank | Kernel | Idea | Why | Expected size | Effort | Bit-exact |
|---:|---|---|---|---|---|---|
| 1 | `vae_attn_values` | **Shipped 2026-12-27**: tile blocks, `dpasw`, two tiles a thread | `p` was re-read for every channel group: 2.4 GB for 43 MB of data | 34.4 to 3.37 ms measured | done | yes |
| 2 | `vae_attn_scores` | The same for the query tiles | 2.06 GB read for 19 MB | Measured 31.5 ms now; guess about 10 | small | yes |
| 3 | `asr_decoder_linear` (prefill) | Row tiles as the fastest grid axis | All weights (30 MB a layer) re-read every 16 rows | Guess 4.9 to 2.5 ms a layer at 158 positions | small | yes |
| 4 | `asr_decoder_attention` value loop | 8 or 16 keys a time, block loads sent ahead | One key and two serial round trips an iteration | Unmeasured; grows with prompt length | small | yes |
| 5 | `asr_decoder_attention` key loop | Query once, `d32x8` gathers, `mad :bf` | 1043 instructions per 8 keys, about 170 needed | Unmeasured | medium | yes (`:bf` needs proof) |
| 6 | `dit_rows` mode 4 | Read `tanh(gate)` from `factors` row 7 | `tanh` computed again for every element | Derived at least 1.6 ms a step and pass | small | yes |
| 7 | `vae_dup` + `vae_conv` (and nearest in `vae_prep`) | Fuse into the resample convolution | 2.2 GB written and read back | Derived up to about 60 ms of 1.0 s, about 25 more for nearest | large | yes |
| 8 | `vae_softmax` | Block loads of the row, sent ahead | About 1,500 serial gathers a thread | Guess several ms | medium | yes |
| 9 | `asr_decoder_linear`, `_pair`, `asr_encoder_project`, `_mlp`, `asr_stem_project8`, `asr_stem_conv_tile` | `mad` takes `:bf`; (conv_tile: SIMD8 split needs no probe) | 25 to 50 % of the hot-loop instructions only unpack BF16 | Unmeasured | medium | yes after denormal proof |
| 10 | `asr_decoder_head` (single request) | `d32x4` gathers as in `head_pair` | 128 messages a row, 32 needed | Unmeasured; 311 MB of weights is the floor | medium | yes |
| 11 | `asr_stem_project8` | Swap the two grid axes | 13.8 MB of weights re-read every 8 rows | Derived up to about 3 ms of 29 | small | yes |
| 12 | `asr_decoder_linear` step and `_pair`, `asr_decoder_head_pair` | Load ahead | Every load waited in its iteration | Unmeasured | medium | yes |
| 13 | `dit_norm_pack` | Load ahead in three loops, then re-sweep `slm_size` | Few threads by design and each waits | Unmeasured; 5.1 ms a block | medium | yes |
| 14 | `asr_encoder_attention`, `asr_encoder_mlp`/`project` | Query hoist, block scores and values, `d32x8` gathers, grid order (`mlp`) | Serial one-value loads | Unmeasured; about 1.2 to 1.5 ms attention a layer | medium | yes |
| 15 | `vae_conv`, `_down`, `_conv_prep`, `text_gemm`, `dit_swiglu*`, `dit_proj_*`, `dit_heads_*`, `dit_attn_pack` values | `{Atomic}` `dpasw` macros | Untried | Small where ALU-bound (the DiT); at most about 1.05x elsewhere | small-medium | yes |
| 16 | `vae_conv` (encoder identity) | Add instead of multiplying by an identity matrix | `channels^2` matrix work for nothing | Unmeasured, picture editing only | small-medium | compare bytes |
| 17 | `asr_decoder_norm`, `text_qkv` | `cos`/`sin` once per position | Recomputed per head | `text_qkv` derived up to about 10 ms of 0.19 s at 1,000 tokens | medium | yes |
| 18 | `asr_stem_input`, `asr_encoder_norm`, `vae_dup` alone, `dit_dense`, `dit_attn`, `vae_prep`, `vae_conv` y loads | Fewer serial loads, block loads, more work a thread | See sections | Unmeasured, small each | small-medium | yes |
| 19 | `asr_decoder_silu`, `asr_mel_*`, `asr_pcm16_to_f32`, `asr_stft_power`, `asr_mel_log_sparse`, `vae_attn_pack`, `vae_border`, `vae_prep_down`, `text_pack` | Minor message and instruction savings | See sections | Under 1 ms or none | small | yes |

Not suggested: any `dpas` rewrite of the ASR FP32 kernels, an FFT in `asr_stft_power`, or INT8 weight storage for the Q5_K heads (other bits, or more bytes).

---

#### dit_norm_pack
Runs: `dit_gpu_blocks.cpp` `add_and_norm`, twice per DiT block, grid `{tokens}`, one thread a token, 256 GRF, `slm_size` 8192 (unused, to limit live threads). 5.1 ms per block at 4,096 tokens.

Read: 1-417 of 417. No `.cl`.

Hot loops (32 iterations per thread at k = 4,096, 128 channels each):
- Pass 1, lines 43-87: 3 block loads of 512 B (stream, x, gate), 1 block store of 512 B, 16 `mad`, 16 dependent `add` into `acc0`, 4 address `add`, `cmp` + `jmpi`.
- Pass 2, lines 109-148: 1 load of 512 B, 16 `add`, 16 dependent `mad`.
- Pass 3, lines 176-403: 2 loads of 512 B, 8 byte stores of 32 B, 1 scattered store of the scales, about 190 ALU (48 `add`/`mul`, `sel` tree, `math.inv`, 16 `rnde`, 16 `mov` f to d, 24 `mov` to pack bytes).

Waits: all loads are waited at once. Pass 1: sends 44-46, `sync.allwr` at 51 after only address adds, use at 52. Pass 2: send 110, `$0.dst` at 113, use 114. Pass 3: sends 177-178, `sync.allwr` at 182.

Registers: passes use r16-63 (pass 3 also r10-13, acc0-7). r64-r239 are never touched: room for a second set of all buffers.

Walk: per-lane work is all needed. The sum orders (lines 69-84, 131-146) are fixed by the reference; `(x - mean) * factor * scale` cannot be regrouped without changing bits. `rnde` + `mov` f to d is needed (the conversion truncates). Setup (lines 11-34, `math.inv` of k at line 92) is once per token and small.

Findings:
1. **No load ahead in any of the three loops** (lines 44-52, 110-114, 177-183), in a kernel that deliberately runs few threads: with few threads alive each wait removes memory requests from flight. Load iteration i+1 before the arithmetic of i (48, 16 and 32 more GRF, free). Then `slm_size` should be re-swept (2048 to 16384). Bit-exact. Unmeasured; medium.
2. The stream row (16 KB) is read three times and written once (lines 44/68, 110, 177). r64-r255 could keep about a third of it (6 KB) for passes 2 and 3; this only saves L2 traffic if the rows already hit L2 as the README intends. Unmeasured, probably small.
3. Pass 2 loop: line 130 `sync.nop {F@1}` makes the first `mad` wait for the last `add` of lines 114-129; with the subtract folded per register the chain would start earlier (order `add r16; mad acc0 r16; add r17; ...`, same values, same order of the sum). Tiny.

#### vae_conv_prep
Runs: VAE decoder, fused convolution + next norm+SiLU where 112-288 output channels (most blocks of stages 3 and 4). Grid `{ceil(ceil(width/64)*height/blocks)}`, 64 threads a group in fused pairs, 256 GRF, `slm_size` 32768. No `.cl`.

Read: 1-235, 287-423, 465-686 of 686. Lines 236-286 repeat 185-235 and 424-464 repeat 361-401 (`rep.py`: registers and immediates only; the second unrolled step and the second turn).

Hot loop `LStep`, lines 184-289, two steps a round: per step 16 `dpasw.8x8` (FP16), 3 block loads of 512 B (2 pixel, 1 weight), 2 line-ahead scatter loads, about 25 address ALU, one group barrier a round. Rounds per thread: `groups*size*size/2` (81 for 288 channels 3x3).

Waits: the next step's loads are issued at lines 193-195 while this step's `dpasw` run; `$8,$10` waited at 187, `$9` only at 226 before its first use. One step ahead plus the L1 line loads of lines 208-209. Nothing is waited at once.

Registers: r128-255 sums, r16-111 two buffer sets, r112-127 free in the loop.

Findings:
1. **`{Atomic}` macros.** Lines 188-191, 222-225 and 227-234 (and the copies) are independent `dpasw` with their own accumulators; none carries `{Atomic}`. The `sync.nop {$9.dst}` at line 226 splits a run of 12 and can move above line 222 (costs nothing if `$9` is back by then). Bit-exact, unmeasured (`dit_attn_pack`: 1.05x).
2. **Ordered turns for the sums of squares** (lines 317-472): one turn per tile (7 to 18), each ending in a group barrier in which 63 of 64 threads have no work; in a turn the owner reads 8 KB from SLM, does 32 `mad` (16 lanes) and writes 4 KB back, then fences. The order of the addition is fixed by `vae_prep`, so the turns must stay, but their cost is unknown: time a copy without the turns (wrong bytes, timing only) before looking for another hand-over than a group barrier. Unmeasured.
3. `LZero` (lines 164-172) clears 128 registers through `a0.15`; the first step's `dpasw` could take `null` as src0 instead. Once per thread, tiny. Bit-exact.
4. The bias pass (lines 296-308) must stay a separate add: using the bias as start value of the sum changes bits.


#### dit_rope

Runs: twice for a condition (text rope, image rope), in `record_prefix` (`src/qwen-image/dit_gpu_blocks.cpp:107-108`), grid {tokens,1,1}, group 8x1x1, 128 GRF, eu_thread_count 8. Not part of a denoising step.

Read: 1-816, 898-1179, 1303-1321, 1620-1966, 2042-2259, 2339-2344, 2450-2857, 2942-3160, 3666-3906, 3966-4229 (all of 4229 except repeats). Repeats proven by `work/qwen-image-asr/rep.py` (register, accumulator, token and immediate blind, regions/waits/distances kept): 817-897=307-387, 1180-1302=670-792, 1322-1619 = 811-897 + 388-598, 1967-2041=946-1020, 2085-2113=554-582, 2153-2194=622-663, 2260-2338=729-807, 2345-2449=1325-1429, 2477-2529=436-488, 2595-2618=554-577, 2858-2941=814-897, 3161-3665=1627-2131, 3907-3965=2885-2943, 4020-4064=444-488, 4071-4109=2536-2574, 4130-4157=554-581 (full list in `work/qwen-image-asr/plan.txt`).

Hot loop: none. There is no backward branch (`L984` is a fall-through label); each thread runs straight through once: setup 7-33, then 8 unrolled frequency pairs (lines 36-4157, divergent goto/join regions for the pow special cases and the large-argument sin/cos path), then output 4159-4213. Per pair: one `d32x2.a32` gather (e.g. 1725, 2236, 2747, 3770), two `math.inv` (e.g. 1636, 1825), the rest scalar-emulated pow, exp, sin, cos arithmetic. One thread = one token, 8 lanes x 8 pairs.

Waits: the position load (line 28) is waited at once (29-31), once per thread. The `rd`-latency of the per-pair table gather is covered by 3-4 independent ALU instructions, then `{$n.dst}` (1725→1735, 2236→2246, 2747→2757, 3770→3780).

Registers: 128 GRF; results are kept live in r84-r108 until the end and copied to r9-r40 for the four stores (4161-4192). Not analyzed further, no loop to feed.

Walk: the emulated pow/reciprocal and Payne-Hanek code is compiled-OpenCL form and is there for bit identity with the old angle code (line 1-2 comment). Constants are re-materialized per pair; the 32 output movs could be avoided by computing into the payload. None of this matters: about 4,096 threads per call for a 1024x1024 picture, each a few thousand SIMD8 instructions, once per picture size.

Findings: none worth doing. Derived upper size: 4,500 threads x <=4,200 instructions over 64 EUs is below 0.5 ms of a 28 s DiT run.

#### text_qkv

Runs: once per text-encoder layer (`text_gpu_record.cpp:41`), grid {tokens, heads}, group 8x1x1, 128 GRF, eu_thread_count 8. `.cl`: `studio/text_qkv/text_qkv.cl` (the asm is its compiled form).

Read: 1-1091, 1222-1286, 1367-1806, 1884-2014, 3028, 3761, 4811, 5130-5137, 5308-5441, 5549-5678, 5772-6414. The rest are the unrolled copies of the 8 pair iterations and the q/k copies, proven by `rep.py` (register, token and immediate blind): e.g. 1092-1221=333-462, 2098-2554=634-1090, 2686-3027=1222-1563, 3269-3760=1803-2294, 3762-4810=2296-3344 (full list in `work/qwen-image-asr/plan.txt`).

Hot loop: none (no backward branch); one pass per thread. Lines 12-114 the uniform log2 of `base` (scalar), then 8 unrolled iterations over i (exp part of pow, position block load, `math.inv`, sin and cos with a divergent path above 10000), then 5956-6397: 4-6 `d32x8` block loads, RMS sum, `math.rsqt`, rotation mads, packing movs, and the stores (8 `d32` scatters for q, 8 for k, `d32x4` loads and 16 `d16u32` scatters for v).

Waits: every load is waited within a few instructions of its `send` (5969-5976 at 5980-5986; 6314 at 6315; 6335 at 6337). One pass per thread, so this only adds latency per thread.

Registers: 128 GRF; no loop.

Walk: the sin/cos part (about lines 12-5955) depends only on (token, pair): `positions[token][i]` and a constant exponent. It does not depend on the head, yet every one of the `heads` threads of a token recomputes it (the `.cl` lines with `cosine[i]`/`sine[i]` are inside the group, grid y = head). By far most of the executed instructions of a thread are this part. The q and k scatter stores are forced by the dit_attn layout, except that k's 32 bytes per lane (row*16 halves, contiguous) are written as 8 separate `d32` messages (6265-6289) where one `d32x8` store would do.

Findings:
1. `text_qkv` cos/sin recomputed per head (asm 12-5955; `.cl` angle loop). Change: compute the [token][64] cos/sin once in a small preceding kernel (same instruction sequence, so the same bits, as dit_rope did for the DiT) and load two `d32x16` per thread. Size: derived, under 1 ms for a 40-token prompt, roughly 10 ms of the 0.19 s text encoder for a picture-editing prompt of about 1,000 tokens (instruction count only, unmeasured). Effort medium. Proof: studio bit comparison of q and k, then time with `zero bench`.
2. asm 6265-6289 and 6119-6126 area: k's eight `d32` stores into one `d32x8` store. Only heads < kv_heads; size negligible, unmeasured. Effort small, bit-exact.

#### vae_conv

Runs: most VAE decoder and encoder convolutions (`vae_gpu_blocks.cpp:61`), group 512x1x1, 256 GRF, 4 threads an EU, one barrier. Hand-written asm, no `.cl`; `studio/vae_conv` has the variants.

Read: 1-226, 278-406. 227-277 is the second step of the loop, the same instructions as 176-226 (`rep.py`).

Hot loop: `LStep` 175-280, two steps an iteration. Per step: 16 `dpasw.8x8`, 3 wide loads (pixels 2, weights 1; lines 184-186), 2 L1 line-touch loads (199-200), about 26 SIMD1 address/control instructions, 2-4 syncs; one `sync.bar` and barrier signal per two steps. A step is 16 inputs of one tap for 64 pixels x 16 outputs. Steps per thread = groups x size x size (162 for 288 channels 3x3, 324 for 576).

Waits: the loads are a step ahead (issued 144-146 / 184-186, waited at 178 / 217 one step later). Not waited at once.

Registers: all 256 in use (r16-r111 operands, r128-r255 sums). Free after the loop: r48-r127.

Walk: the loop is address bumps, loads ahead and matrix steps; nothing in it is uniform work that could leave the loop except the wrap tests (188-195, 204-210), which are needed. The epilogue (LRun, 294-337) runs 8 times: with `add`, each run sends its y load (300) and waits for it after 16 adds (318) before it stores (328), so a thread makes 8 serial round trips to L2/RAM.

Findings:
1. asm 179-182, 213-225, 230-233 and on: independent `dpasw` into separate accumulators without `{Atomic}`. The macro form shipped 1.05x in `dit_attn_pack`. Memory-bound shapes will not move; the 1152-channel shapes (3.8 to 55 ms each, README) may. Unmeasured, bit-exact. Effort small.
2. asm 294-337, `add` shapes only: send the eight y loads ahead (r48-r127 are free: 5 runs of 16 registers) instead of one per run. It removes up to 7 round trips at the end of every thread; matters most where steps per thread are few (144 and 288 channels). Unmeasured, bit-exact, effort small.
3. **Encoder identity convolution**: `vae_encoder_gpu.cpp:44-48,108` adds a shortcut by multiplying it with an identity matrix through this kernel. An elementwise add would do the same I/O without the `channels^2` matrix work. Bits must be compared (dpas rounding of y + x). Edits only; effort small; unmeasured.

#### vae_conv_down

Runs: VAE encoder halving blocks (picture editing only), group 512x1x1, 256 GRF. Hand-written asm, derived from `vae_conv`.

Read: 1-234, 285-414. 235-284 = 185-234 (second step of the loop, `rep.py`).

Hot loop: `LStep` 184-287, the same as `vae_conv` (16 `dpasw` + 3 loads + 2 line touches a step, barrier every two steps); tap wrap is a three-way rotation (201-204). Steps per thread = groups x 9.

Waits: loads one step ahead (153-155, 193-195, waited at 187 and 225). Epilogue y loads: one send a run (308), waited after 16 adds (326); `y +=` is always on here, so every thread pays 8 serial round trips.

Registers: all 256 used in the loop; r48-r127 free in the epilogue.

Findings:
1. asm 188-191, 221-233: `{Atomic}` macros untried. Unmeasured, bit-exact, small.
2. asm 301-345: send the y loads of all eight runs ahead into r48-r127 (5 fit). Same as `vae_conv` finding 2. Unmeasured, bit-exact, small.

#### vae_prep

Runs: before VAE convolutions that are not fused (norm, SiLU, copy, nearest), group 8x1x1, 256 GRF, `slm_size` 8192 (only to limit threads), 4 threads an EU. Hand-written asm; `studio/vae_prep`.

Read: 1-277 of 277.

Hot loop: pass 1 `LSum` 74-88 (per group: 1 load of 8 pixels x 16 channels FP32, 8 `mad(16)`, 4 control). Pass 2 `LStep` 127-264 (per group: 2 loads, 16 `mul(16)` norm, for SiLU 8 `mul`, 8 `math.exp`, 8 `add`, 8 `math.inv`, 8 `mul`; 8 converts, 8 `and` for border and packing, up to 5 stores). Iterations per thread = channels/16 (up to 72) in each pass. Plus `LPixel` 94-107, 8 rounds once.

Waits: pass 1 sends the next group's load after the mads (87) and waits for it at 78 of the next round, 4 instructions later, so it is in effect waited at once. Pass 2 sends at 163/164 before the SiLU math and waits at 132/146 of the next round: good. Copy modes send at 142 with little work before the next wait.

Registers: in pass 1 only r16-r31 and r64-r79 are live: r80-r255 are free.

Walk: the setup computes `math.inv` of `16*groups` per thread (108-112, once). Pass 2 is needed arithmetic. In nearest mode a thread loads 8 input pixels and uses 5; the neighbours' overlap comes from L2, and the README times are at the traffic of the real tensors.

Findings:
1. asm 74-88: double-buffer the pass-1 load (two 16-register buffers, mads alternate) so that a group is one load ahead. Size: probably small, the shapes already move 58-66 GB/s (README table); unmeasured. Bit-exact (same addition order). Effort small. Proof: studio timing on the small shapes (1152 at 64^2, 128^2).

#### vae_border

Runs: after each `vae_conv_prep`, grid (ceil(max(width+2, height)/8), groups). `.cl`: `studio/vae_border/vae_border.cl`.

Read: 1-130 of 130. Hot loop: none; one pass per thread, four conditional blocks, each 8 lanes x 32 bytes of zeros written as 8 `d32` scatter messages (lines 47-62 and 97-112: 16 sends per block).

Waits: none (stores only). Registers: 128 GRF, irrelevant.

Findings:
1. asm 47-62, 97-112: eight `store.ugm.d32` per lane and 32-byte pixel could be one `store.ugm.d32x8`. Size negligible (the kernel touches the border only), unmeasured. Bit-exact. Effort small.

#### vae_down

Runs: VAE encoder only (shortcut mean, and `y += x` at odd positions).

Read: 1-160 of 160. Hot loop: none; one pass: step 0 issues 4 loads of 16 registers, 24 `add(16)`, 8 `mul(16)` by 0.25, one store (two for temporal 2 via lines 104-129); step 1: 3 loads, 8 `add(16)`, one store.

Waits: all loads are sent before the first wait. Nothing serial.

Walk: the arithmetic is the definition; `mul 0.25` could not be folded into the adds without changing rounding order. Nothing found. README: at the memory limit.

#### vae_prep_down

Runs: VAE encoder, FP32 to the FP16 input of `vae_conv_down`.

Read: 1-130 of 130. Hot loop: none; 2 loads of 16 registers, 32 `mov(8) :hf <- :f` (54-86), 8 `cmp` and 16 predicated zero movs (89-112), 2 stores.

Findings:
1. asm 54-86 and 89-112: each pair of `mov(8)` writes two halves of one register and can be one `mov(16)`, as commit 0c9a65bf did elsewhere. Saves about 24 instructions of about 90 per thread; the kernel is at the memory limit (66-69 GB/s, README), so no time gain is expected. Bit-exact, small.

#### vae_attn_values

**Shipped 2026-12-27** (`studio/vae_attn_values/README.md`): tile blocks, `dpasw` and two query tiles a thread, 34.4 to
3.37 ms at 1024x1024. Findings 1 to 3 are done (only the values are loaded ahead, up to 224 key groups, or 384 with blocks of 12 tiles or more; where the rows in use do not fit the 8 MB L2, loading ahead reads more). The text
below is about the kernel before.

Runs: VAE decoder middle attention, grid (512 query tiles, 72 channel groups) at 1024x1024.

Read: 1-270, 296-348 of 348; 271-295 is the seventh copy of the store block 185-200 pattern (`rep.py`).

Hot loop: 50-81, one iteration per key tile (256 at 1024x1024): 6 `d32x32t` loads (p 256 B, v 512 B), 2 `dpas.8x8`, about 14 scalar address and control instructions.

Waits: loads sent 63-74, all waited at 78 right after: a full round trip per iteration.

Registers: r64-r127 free (`r60`/`r62` hold flags): one iteration's 24 registers can be loaded ahead.

Walk: the v address is recomputed with `mul`/`mach` each round (51, 54) where an add would do; the epilogue 131-332 computes eight store addresses with `mul`/`mach` behind `goto`s (once per thread).

Findings:
1. **New, large.** Dispatch order (`src/qwen-image/vae_gpu_blocks.cpp:154`, asm 31/49): grid `{tiles, groups}` walks all 512 tiles for one channel group, so each channel group streams all of `p` (512 tiles x 256 key tiles x 256 B = 33.5 MB, four times the L2) from RAM again: 72 x 33.5 MB = 2.4 GB, which is the studio's measured 2.35 GB (and 1.23 GB for `dpasw-pairs`, which halves the groups). Unique data is 43 MB (p 33.5, v 9.4). Walk blocks of T tiles instead: grid `{T, groups, ceil(tiles/T)}`, tile = x + z*T (one `mad` at setup, early exit past the last tile). Then p is read once and v once per block: T = 64 gives about 110 MB instead of 2.35 GB. Both variants are "at the memory limit" now (README), so 34.4 ms (17.8 dpasw) should fall to what the matrix unit and L2 need: unmeasured; my guess about 10 ms. Bit-exact (same work per thread). Effort small. Proof: studio bench with the new grid, `tests/` bytes.
2. asm 63-80: load one key tile ahead (double buffer). Matters once finding 1 removes the RAM limit. Unmeasured, bit-exact, small.
3. `studio/vae_attn_values/variants/dpasw-pairs` built, 1.93x, not shipped: combines with finding 1.

#### vae_attn_scores

Runs: same place, grid (512 query tiles, 512 key tiles), group 8x1x1.

Read: 1-137 of 137.

Hot loop: 36-57, one iteration per channel group (72): 4 `d32x32t` loads (q 256 B, k 256 B), 1 `dpas.8x8`, about 12 scalar address and control instructions.

Waits: loads sent 45-52, waited at 55 right after.

Registers: far from full (r58-r127 free).

Walk: addresses are recomputed each round instead of incremented; after the loop about 40 `mul`/`mach`/`add` instructions form the eight row addresses (61-114).

Findings:
1. **New, large.** Same order problem as `vae_attn_values` (`vae_gpu_blocks.cpp:148`): x = query tile is fastest, so each key-tile row sweeps all of q (9.4 MB, more than the L2). The README measures 2.06 GB read per call for 19 MB of unique q and k, and 31.5 ms "at the memory limit". Block the query tiles (grid `{64, keyTiles, tiles/64}`, q tile = x + z*64): q once, k once per block, about 85 MB. Time then set by the matrix unit and L2: unmeasured, my guess about 10 ms. Bit-exact. Effort small.
2. asm 45-57: load ahead by one group. Unmeasured, bit-exact, small.

#### vae_attn_pack

Runs: same place, grid (tiles, groups), once.

Read: 1-272 of 272.

Hot loop: none; one pass of 2 + 2 `d32x8` loads, 8 `d32x2` loads, converts, 8 + 1 + 16 stores.

Waits: each batch of loads is waited right after it is sent; the k loads (176-177) go out after the q stores, one extra round trip per thread.

Walk: asm 147-154 stores q with eight `d32` scatter messages although r52-r59 are exactly the SoA payload of one `store.ugm.d32x8` (lane address r51), which also removes the address adds 77-89.

Findings:
1. asm 147-154 to one `d32x8` store; asm 176-177 sent together with 82-83. Size small, the kernel runs once per picture and streams 3 x 1152 channels once; unmeasured. Bit-exact, small.

#### vae_softmax

Runs: same place, grid (tokens = 4096), group 8x1x1.

Read: 1-302 of 302.

Hot loop: three passes over one query's row (4096 floats): max 23-82, sum of exponentials 104-176, normalize and store 201-282. Each iteration: one `d32` gather of 8 keys (32 B), pass 2 about 12 arithmetic with 2 `math.exp`, pass 3 also one `d16u32` store (16 B). 512 iterations per pass, about 1,536 per thread. The column mask (modulo sequence) is jumped over when the width is a multiple of 8.

Waits: line 72 send / 73 use, 152 / 153, 252 / 253: every load is waited at once.

Registers: more than half of the file is never live at once; r100-r127 and more are free.

Findings:
1. asm 72, 152, 252: the row is contiguous and lane = key mod 8, so a `d32x32t` block load returns exactly the four registers the next four iterations want. Block-load four to eight blocks ahead in all three passes: the same lane order, so the same bits. Removes about 3 of 4 messages and the serial wait; size unmeasured (no bench in `studio/vae_softmax`), probably several ms at 1024x1024 by the count of serial round trips. Bit-exact, effort medium.

#### text_gemm

Runs: every projection of the image text encoder (Q8_0 weights, INT16 activations; the kernel's existing format), two threads a group, 256 GRF.

Read: 1-375, 445-450, 672-879; 376-672 are tiles 3 to 0 of the unrolled step, the same sequence as tiles 7 to 4 (`rep.py`, registers and immediates aside), checked at the tile 0 epilogue which is read in full.

Hot loop: `LStep` 134-758, one step = 32 columns over up to 8 tiles of 8 tokens: per tile 4 `dpasw.8x8`, 64 ALU (16 `mad:d` joining high and low byte, 16 `mov` to float, 32 `mul`/`mad` for the two scales), one activation reload. Loads are a step ahead, plus a prefetch eight steps ahead (752-757).

Waits: weights sent at 677 for the next step and first read by its tile 7 (143); activations re-requested per tile after their last product (188, 263, 338). Nothing is waited at once.

Registers: 256, all in use.

Walk: the two scale multiplies per value are part of the reference's order (`(s_w * sum) * s_x`), so they cannot be merged without changing bits. The setup is once per thread.

Findings:
1. asm 143-146, 183-184, 221-222, ...: `{Atomic}` macros on the runs of four `dpasw` (as shipped in `dit_attn_pack`). Unmeasured, bit-exact, small.

#### dit_attn_pack

Runs: every DiT attention block, grid (query tiles / 64, heads), 64 threads a group, two threads share keys and values.

Read: 1-380, 418-467, 496-739 of 739; the gaps are the value `dpasw` + rescale pattern of 337-376 for the other sum groups (`rep.py`).

Hot loop: `LGroup` 110-503, one round per 16 keys: a 2-lane line touch four groups ahead, 2 piece loads (512 B each, one ahead), 16 score `dpasw` (already `{Atomic}` pairs), softmax (about 90 ALU, 18 `math.exp`), 128 `mul` rescaling the sums, 32 value `dpasw`. About 259 rounds per thread for 4,096 image tokens.

Waits: score pieces sent at 123/133/143/153, used a piece later; nothing waited at once. `LMask` 190-196 runs only for causal prompts or a partial last group.

Registers: all 256 live.

Walk: the four repacking steps of the weights (299-323) go through `:uw` moves because F to HF cannot write an odd half; the 128 rescaling multiplies run even when a lane's maximum did not move, but a jump on that would have to agree across the thread pair.

Findings:
1. asm 337-497: the value `dpasw` are not macros although all 32 share src1 (r8); only the score pairs were tried (studio README, 1.05x). Needs the `mul`s of two sums ahead of each pair. Unmeasured, small gain expected at most as large as the score one; bit-exact, medium effort (reordering 32 blocks by hand).

#### asr_mel_log_sparse

Runs: ASR front end, grid (frames / 8, 128 mel channels). `.cl` in `studio/asr_mel_log_sparse`.

Read: 1-343 of 343.

Hot loop: sparse path 94-118, one iteration per filter tap (up to 9): one `a64 d32` gather of the power bins (8 frames), one `a64 d32` gather of the tap, which is the same address in all lanes, 1 `mul`, 1 `add`, about 20 instructions of 64-bit address arithmetic. The dense path 141-184 (only when a frame fails validation) is not the normal case. Then `log10` as a polynomial, 188-303.

Waits: both loads waited at once (111-112 send, 116 use).

Registers: far from full.

Findings:
1. asm 94-112: load the taps of the channel once before the loop (uniform `d32x16t`) and each lane's bins with one `d32x8` + `d32` message; the loop then has no memory access. Size: well under a millisecond per clip (about 140,000 outputs), unmeasured. Bit-exact (same order). Effort small.


#### dit_attn

Runs: attention of the image text encoder only (the DiT uses `dit_attn_pack`), grid (query tiles, heads), group 8x1x1, 256 GRF.

Read: 1-523, 586-933, 1183-1431 of 1431; 524-585 and 934-1182 repeat the score and value `dpas` + load blocks (`rep.py`).

Hot loop: 227-1224, one round per 16 keys: about 120 instructions of key mask building (404-468, 627-691), 8 score `dpas.8x8`, softmax with 18 `math.exp`, 16 value `dpas.8x8` with their scaling `mul`s; two `d32x32t` `a64` loads per `dpas`.

Waits: scores: loads are one `dpas` ahead, the first of a round waited at once (304). Values: `send` 856/861 and `sync.allwr` 864 are 8 instructions apart, the same for every value `dpas` (878-886, 900-908, 922-930, 1187-1194): each is in effect a full round trip.

Registers: nearly all 256 hold sums, queries and masks.

Walk: the mask block is scalar flag shuffling that only the causal or last partial group needs; it runs for every group. 128 `mov(8)` zero the sums (94-224) where 64 `mov(16)` would do (once per thread).

Findings:
1. asm 856-930: send the value loads of the next chunk before the current `dpas` (what `dit_attn_pack` does); about 16 serial round trips per 16 keys today. Size unmeasured; the whole text encoder is 0.19 s of about 47 s. Bit-exact, medium effort. Porting `dit_attn_pack` to unequal head counts would be the larger version.
2. `studio/dit_attn` `dpasw-pairs` 1.025x built, not shipped.

#### asr_encoder_norm
Runs: encoder.cpp:51, :64, :76 (two norms per encoder layer plus the post norm); grid {rows,1,1}, local 64, so 8 threads per row (encoder_norm.cpp:29).
Read: 1-1927 of 1927. `studio/asr_encoder_norm/asr_encoder_norm.cl` read.
Hot loop: two parts. (a) Statistics, lines 53-1376, no back edge, thread 0 only: 112 SIMD8 `load.ugm.d16u32.a64` gathers (one row, 1,792 contiguous bytes, 16 bytes a message), about 230 address instructions for them (addc/mov/add3, lines 43-197, 413-578, 798-956, 1164-1245), then per value mov + shl + add + mad + add + mad and the merges; one SLM store. The other 7 threads wait at the barrier (line 1387). (b) Output loop, lines 1861-1908, 14 iterations in all 8 threads: 3 a64 gathers, 1 a64 store, about 40 ALU.
Waits: (a) loads are sent in batches ahead of use (send 53, first use 198; the next batches start at 452, 831, 1183): latency is hidden. (b) sends 1877/1882/1883, first use 1888/1891/1892: waited at once, 14 serial round trips per thread.
Registers: (a) all of r2-r101 in use; (b) r25-r98 and r111-r126 free.
Walk: the stats phase is uniform over threads but split over lanes (16 Welford streams in 8 lanes); nothing in it is loop invariant; the BF16 expansion `mov`+`shl 16` per value could be one `mov :f <- :bf` (NaN quieting is the only bit difference to check). The output loop's `mul inv*mean` is already hoisted (line 1860); the weight and bias gathers repeat the same 1,792 bytes in every row.
Findings:
1. asr_encoder_norm.asm:53-197, 452-578, 831-956, 1183-1245: one thread issues 112 gathers for 1,792 contiguous bytes. Seven `load.ugm.d32x64t.a64` blocks hold the same bytes with stream 0 in `.0<8;8,1>:uw` and stream 1 in `.8<8;8,1>:uw` of each GRF, so no unpack is added. Removes about 105 sends and 200 address instructions on the row's critical path. Size: unmeasured; the whole kernel is small next to attention and MLP. Proof: studio bytes.
2. asr_encoder_norm.asm:1861-1908: the 3x14 gathers are each waited at once. Either send all 42 ahead (registers are free) or give thread t the 112 contiguous elements 112t..112t+111 and use d32x32 + d32x16 + d32x8 blocks (9 loads, 3 stores instead of 42 and 14). Elements are independent, so the bits cannot change. Size: unmeasured, small.

#### asr_stem_project8
Runs: stem.cpp:121, grid {112,1,ceil(rows/8)}, local {8,8,1} (8 threads), once per stem chunk.
Read: 1-498 of 498. `studio/asr_stem_project8/asr_stem_project8.cl` read; no README there.
Hot loop: lines 72-395, 8 k-steps of 8 uints each per trip, 64 trips per thread (32 for the eighth). Per trip: 8 SIMD1 address `mad`, 8 `load.ugm.d32x8t` (activations), 8 SIMD8 d32 gathers (weights), 128 SIMD8 `mad`, 128 SIMD1 `shl`/`and` that expand the 64 activation dwords, 16 `shl`/`and` for the weights, 8 `mov`, about 30 address/flow. 1,024 MACs per trip.
Waits: activation blocks sent at 84-91, first used at 114-121 (`$3.dst`-`$10.dst`, about 30 instructions); weight gathers sent at 97-112, first used 130 (`$11.dst`), 156, 187, 217, 251, 286, 319, 353. Nothing is sent for the next trip.
Registers: highest used is r106; r107-r126 (20) are free, enough for the next trip's 16 load results.
Walk: all activation unpacking is uniform over lanes and done as scalars; the weight addresses are the only per-lane work. Lines 114-121 copy each block result into another register before using it. The reduction after the loop (398-480) is needed.
Findings:
1. asr_stem_project8.asm:122-207 and the matching lines of every time step: `mad` takes `:bf` as first or second source (studio/_opcodes/README.md:269, `types` probe). With the activation as a scalar `:bf` source of the `mad`, the 128 scalar `shl`/`and` and the 8 `mov` per trip disappear (about 300 to 170 instructions a trip). Bit-exact only if `mad` treats denormal and NaN BF16 operands as the `shl 16` does; `dpas` flushes denormals (same README, line 236), so probe `mad` first. Size: unmeasured.
2. stem.cpp:121 and asr_stem_project8.asm:21, :27: x is the channel tile (112) and z the time tile, and ids walk x fastest, so every 8 rows stream all 13.8 MB of weights again (138 rows: about 248 MB instead of 13.8 MB). Swap the two group axes (r51.1 and r51.7) and dispatch {ceil(rows/8),1,112}. Bit-exact, small. Size: up to about 3 ms of the 29 ms stem at 69.5 GB/s if the reads are not L2 hits (derived, unmeasured).
3. asr_stem_project8.asm:84-112: loads of the next trip can be sent one trip ahead (r107-r126 free). Bit-exact, medium. Size: unmeasured.
4. Not proposed: the eighth thread does half a block (3840 = 7.5 x 512). Evening it out moves the partial-sum boundaries, so it changes bits.

#### asr_stem_project1
Runs: stem.cpp:119 only when a chunk has one live row (`rows==1 && !skip_rows`); grid {112,1,1}.
Read: 1-231 of 231. `studio/asr_stem_project1/asr_stem_project1.cl` read.
Hot loop: lines 52-95, 120 trips per thread: 1 `load.ugm.d32x4t`, 4 SIMD8 d32 gathers, 8 `mad`, 16 `shl`/`and`, about 10 address.
Waits: block sent line 57, used 67; gathers sent 62-65, used 76-82: all waited, one round of loads per trip.
Registers: r36-r126 free in the loop.
Walk: nothing else to hoist; the three barriers after the loop follow the reference's reduction tree.
Findings:
1. asr_stem_project1.asm:52-95: load ahead is free of register limits. Bit-exact, small. The kernel runs at most once per clip, so the gain is microseconds; nothing else worth doing.

#### vae_dup
Runs: vae_gpu.cpp:63, once per upsampling stage (4), grid {width, height, groups} of the doubled picture, local 8. A thread makes one pixel of one channel group: 64 bytes.
Read: 1-171 of 171. `studio/vae_dup/vae_dup.cl` read.
Hot loop: none; the whole body (lines 2-158, about 110 instructions a thread) is the unit of work: two emulated 32-bit divisions by `repeats` (lines 39-66 and 85-112, about 25 each), addresses, 2 SIMD8 d32 gathers, 1 `store.ugm.d64x8t`.
Waits: gathers sent at 140, 141, first used at 154, 155: waited.
Registers: ample.
Walk: the division is by `grid/start.channels` (vae_gpu.cpp:58-65), which for the channel table of docs/image-kernels.md is 1, 2, 4 or 8; `column`, `row` and the gathers' base are uniform. Every thread repeats the same division setup.
Findings:
1. About 2.2 GB of output at 1024x1024 in 64-byte pieces is about 34 million threads and about 3.8 billion instructions (derived from the 110 above), or about 30 ms of issue on 64 XVEs at 2 GHz against about 32 ms to write the bytes at 69.5 GB/s. Give a thread more pixels (8 in x, or a loop over groups) so the setup is shared. vae_gpu.cpp:63 and the asm. Bit-exact, medium. Size: unmeasured; bounded by the fusion finding below if that is done.
2. asm lines 39-66, 85-112: pass log2(repeats) and shift. Bit-exact, small; unmeasured. Check first that `repeats` is a power of two for every stage of the shipped model.
3. Fuse the duplication into the resample convolution (first-round finding, unchanged): vae_gpu.cpp:63 writes 2.2 GB that the convolution at :78 reads straight back. Large effort; the stage input must survive the residual blocks.

#### vae_latent
Runs: once per decode, grid (width/8, height, channels).
Read: 1-68 of 68. `.cl` and `README.md` read.
Hot loop: none; about 45 instructions, one d32 gather of 8 contiguous floats, two scalar loads, one store per thread.
Findings: nothing worth doing (about 1.6 MB of traffic per image; the README says the same).

#### vae_rgba
Runs: once per picture or strip, grid (width/8, height).
Read: 1-71 of 71. `.cl` read.
Hot loop: none; 8 pixels per thread: one `load.ugm.d32x4` (128 B), 4 add, 4 mul.sat, 4 mad, 8 mov, one 32-byte store.
Findings: nothing worth doing (a few MB, one pass).

#### dit_rows
Runs: the DiT's row operations, grid {m}, one thread per row (dit_gpu_blocks.cpp:5-10). Per step: the final LayerNorm and scale over image x hidden (:120), one gated add over image x hidden at the end of the block loop (:69, mode 4), the Euler steps and to_planar over image x channels, and a few one-row operations.
Read: 1-1317 of 1317. `studio/dit_rows/dit_rows.cl` read.
Hot loop: one outer loop, lines 227-1299, 8 elements per trip, w/8 trips. Every trip restores saved flags and walks a `goto` chain to the mode (227-324). Mode paths: rows 242-254, mode 9 259-275, to_planar 285-300, to_rows 304-319, gated add 330-489, Euler 493-509, time embedding 528-1056, SiLU 1060-1103, GELU 1108-1271, LayerNorm output 1275-1293. Two earlier reductions: mean 68-80, variance 121-133 (1 gather, 1 add or mad per trip).
Waits: every gather is used within one or two instructions (74/76, 127/128, 249/253, 334/335, 500/508, 1113/1114, 1283/1288): all serial. Mode 4 makes two round trips per trip (param at 334, then x and y at 483, 485).
Registers: r61-r126 are never used in the loop.
Walk: mode and offsets are uniform over the thread and invariant; the dispatch chain belongs outside the loop. Mode 5 reloads the scalar `p[0]` every trip (line 500). Mode 4 recomputes `tanh(param[i])` (lines 335-473, about 130 instructions with 3 `math.exp` and 3 `math.inv`) from a value that does not depend on the row.
Findings:
1. asr lines 330-489 and dit_gpu_blocks.cpp:69: the last gated add evaluates `tanh(mod row 3)` again for every one of the image x hidden elements, 8 at a time. `factors` row 7 already holds exactly that value (`time_rows`, :41, built by the same code path). Add a mode `y += p[i] * x` and pass `factors` at offset 7*hidden. Removes about 130 x hidden/8 instructions per image row: at 4096 rows and hidden 3072 about 200 million SIMD8 instructions, at least 1.6 ms per step and pass of a 64-XVE, 2 GHz part (derived, unmeasured). Bit-exact, small; prove with the dit_rows test and one full image.
2. asm lines 68-80, 121-133, 1275-1293: the final LayerNorm reads each row three times in 32-byte gathers, each waited. `load.ugm.d32x64t` blocks, sent ahead, give lane j the same columns j, j+8, ... in the same order, so the sums keep their bits. 8x fewer round trips; size unmeasured (the pass is 150 MB of traffic per step at 4096 rows, about 2 ms at 69.5 GB/s, so little can be gained beyond that floor's surroundings). Medium.
3. asm lines 227-324: one loop per mode instead of the flag-restore chain on every trip. Bit-exact, medium, small gain; comes with finding 2.
4. asm line 500: hoist the `p[0]` load of the Euler step. Trivial, tiny (channels/8 trips per row).

#### asr_decoder_norm (also dispatched as asr_decoder_qk_rope)
Runs: decoder.cpp:93-99, grid {rows, heads}, local 64 (8 threads per row and head); twice per layer (heads 1 over 1024 channels, or the q/k heads over 128).
Read: 1-1187 of 1187. `studio/asr_decoder_norm/asr_decoder_norm.cl` read.
Hot loop: RMS sum 69-83 (1 a64 d16u32 gather per trip, 4 trips at width 128, 16 at 1024); thread 0 merges 64 SLM floats (104-232) and runs the IEEE sqrt and divide as scalar code (233-654); then either q/k with RoPE (671-1123: one round of 5 gathers, about 250 instructions of which `cos`/`sin` 736-1039, 2 stores) or the scale loop 1131-1166 (16 trips, 2 gathers, 1 store).
Waits: every gather is waited (78/79; 687-701 then 702-723; 1138/1143 then 1147/1149). Three work-group barriers per group (lines 94, 667, and before them the fences).
Registers: ample (r62-r126 free in the loops).
Walk: `angle = freq[lane] * pos` does not depend on the head, so all heads of a row evaluate the same 64 cosines and sines. Width-128 groups leave half of the 64 partial sums at zero.
Findings:
1. asm:736-1039 and decoder.cpp:97: `cos`/`sin` of one position are computed once per head (24 heads). Computing them once per position into a table and loading them gives the same bits if the same instructions build the table. About a third of the q/k path (derived from line counts); time unmeasured, small. Medium.
2. asm:69-83 and 1131-1166: waited gathers in short loops; send ahead. Trivial register-wise, small.
3. One thread per (row, head) instead of 8 with two or three barriers: the 128 channels are one `d32x64t` block and the partial-sum order can be kept in 32 lanes of accumulators. Bit-exact if the tree is kept; medium effort, size unmeasured.

#### asr_decoder_silu
Runs: decoder.cpp:120-121, grid {rows*6, 1, 1}, local 128.
Read: 1-269 of 269 (four unrolled iterations of one body, plus prologue); `.cl` seen in the previous pass of this round.
Hot loop: none (4 unrolled elements per lane): per element 2 a32 d16u32 gathers, about 45 instructions with 2 `math.exp` and 1 `math.inv` plus the midpoint fix, 1 store.
Waits: the first two gathers are issued together, then the next pairs are issued after the previous store: each gather pair waits (42/43 use 57-58 directly; 105/106 use 107-108).
Registers: plenty free above r110.
Walk: `math.exp` is called as exp(r18)*exp(r15) (two-part split for accuracy, `.cl` numerics). The gathers read 8 consecutive u16 per message and could be one `d32x4t` of 32 contiguous u16 for all four j at once (off + 8j.. layout: lane l, step j reads i+j with i = 4*global id, so a lane owns 4 consecutive elements: 32 elements are 64 contiguous bytes, one `d32x16t` block per input).
Findings:
1. asm:42-43,105-106,155-156,205-206: replace 8 waited d16u32 gathers by 2 block loads (gate and up, 64 bytes each) and the 4 stores by 1. Same bits. rows*6 threads is small; size unmeasured, small.

#### asr_stem_conv_tile
Runs: stem.cpp (first stem convolution, tile form), local 48 (6 threads), groups {5 channel groups, f, t}.
Read: 1-1109 of 1109. `studio/asr_stem_conv_tile/asr_stem_conv_tile.cl` read.
Hot loop: asm:85-357, 60 trips per tap, 9 taps per thread. Per trip: 8 d32x4t block loads (8 input rows), 8 d32 gathers (4 input channels x 2 weight halves), 128 `mad`, 8 `mov(4)` to pair up rows, 64 SIMD1 `shl`/`and` that split the input words, 16 SIMD8 `shl`/`and` that split the weights, about 11 address instructions, 4 `sel`, 1 branch: about 260 instructions.
Waits: all 16 loads of a trip are issued together (98-126) and waited by the first arithmetic (129, 150); nothing is sent for the next trip.
Registers: the loop uses r2-r70 and r76; r71-r75 and r77-r127 are free, room for a whole next trip's 16 responses.
Walk: the two rows merged into one register by `mov(4)` (129-139) are then split one dword at a time; addresses (86-97) are recomputed from the loop counter; the y<0 `sel` is invariant per tap.
Epilogue (369-1093): 16 elements, each with a divergent GELU-table branch and a waited lookup; under 1 percent of the thread's instructions.
Findings:
1. asm:140-265: split the merged input registers with SIMD8 `shl`/`and` (the `mad` already takes a `<0>` scalar from them): 64 instructions become 8, about a fifth of the loop. Same bits, no probe needed. Small effort.
2. asm:98-126: send the next trip's loads at the top of the body. Free registers exist. Same bits; size unmeasured.
3. asm:150-160,181-353: `mad` accepts `:bf` sources (types probe, studio/_opcodes/README.md); if the word regions `<2;1,0>:bf` / `.1<2;1,0>:bf` on the weights and a scalar `:bf` activation are accepted and denormals behave like the `shl` form, all 80 split instructions go. Needs the probe first.
4. asm:86-97: add a constant to the eight row addresses instead of eight `mad`s. Small.
A `dpas` form would change the addition order: changes bits, needs the user's yes.

#### asr_decoder_argmax
Runs: decoder_select.cpp:54-57, one group of 256 (32 threads), once per generated token.
Read: 1-458 of 458. `.cl` read.
Hot loop: one gather per trip, waited (d32x2 in tiled mode, d16u32 otherwise). The engine uses `DecoderMode::tiled` (transcriber.cpp:103): 9,496 pairs, 37 trips per thread; 151,936-entry trips only in the `logits` mode of the benchmark.
Waits: every gather waited. Then 8 barriers with SLM fences for the reduction.
Walk: nothing per trip to remove; microseconds per token against about 24 ms per step.
Findings: nothing worth doing.

#### text_pack
Runs: text_gpu_record.cpp:25, grid {m rounded to 16, k/32}, local 8 (one thread per token and 32 channels).
Read: 1-202 of 202.
Hot loop: none. Per thread: 1 `d32x4` gather (2 with swiglu) whose lanes are contiguous, the SiLU product, a 32-value maximum, one scalar reciprocal, 4 SIMD8 rounds, 8 byte-packing movs, 4 stores.
Waits: the first gather is waited (30/31); the gate gather is overlapped by the exp chain (44, used 63).
Findings: 1. asm:30,44: `d32x32t` block loads instead of per-lane gathers. Trivial; time unmeasured and small, the text encoder runs 0.19 s in all.

#### dit_heads_q8
Runs: the DiT's q, k, v projections with norm and RoPE in one kernel; grid {min(8, m/64), n/1024, m/512}, 64 threads a group.
Read: 1-1255 of 1255 (all of it, including the eight unrolled row tiles).
Hot loop: `LStep`, asm:115-609, k/32 steps (96 at width 3,072). Per step: 6 weight and scale loads (all sent a step ahead), 1 activation and 1 scale load, 16 `dpasw.8x8`, then 512 SIMD8 passes of ALU: per row tile 8 `mad(16)` (high*256+low), 8 `mov(16)` d to f, 16 `mul`, 16 `mad`.
Waits: none: every load is issued one step before its use and line prefetches four steps before (asm:69-84, 120).
Registers: r128-255 hold the 64 x 16 sums; r4-111 the products and operands. Little is free.
Walk: the ALU is the bound, and each of its instructions is forced by the format (per-row scale applied per 32 columns, then the token scale, in that rounding order). No invariant or uniform work is left in the loop.
After the loop (once per thread): squares, a barrier for the other half head, `rsqt`, 8 rounds of norm and RoPE: about 3 percent of the loop's instruction count.
Findings:
1. asm:124-127,156-186: the `dpasw` pairs are separated by `sync.nop {F@1}` and are not `{Atomic}` macros. The share of `dpas` in the loop is small, so the expected gain is small; unmeasured. Proof: studio bit comparison and timing.
2. Nothing else found that keeps the bits: folding the two scales into one, or adding the integer products across steps, changes bits, needs the user's yes.

#### dit_heads_q5k
Runs: as dit_heads_q8 for Q5_K weights (the DiT's q, k, v).
Read: 1-1476 of 1476.
Hot loop: `LStep`, asm:114-830, k/32 steps. Per step: 8 loads sent one step ahead, 16 `dpasw.8x8`, about 14 SIMD16 bit operations per row tile to unpack the 5-bit weights (125-158 and copies), per row tile and token tile 4 `mad(16)` + 4 `mov(16)` + 8 `mul` + 16 `mad`; about 860 SIMD8 ALU passes against 16 `dpasw`.
Waits: none; loads are a step ahead, line prefetches four steps ahead (asm:121).
Registers: full (r4-255 in use).
Walk: every ALU instruction is forced by the format (unpack of the fifth bit, step and minimum per row, token scale) and by the rounding order. The unpacked weights are reused by both token tiles.
After the loop: as in dit_heads_q8, once per thread.
Findings:
1. asm:141-144,195-231: `dpasw` without `{Atomic}`; expected gain small, unmeasured.
2. Nothing else found that keeps the bits and the memory traffic. (Storing the weights as INT8 would drop the unpack but moves 1.6 times the bytes; not proposed.)

#### dit_heads_q4k
Runs: as dit_heads_q8 for Q4_K weights.
Read: 1-1346 of 1346.
Hot loop: `LStep`, asm:105-704. Per step: 8 loads a step ahead, 16 `dpasw.8x8` with `u4` weights (no unpack), per row tile and token tile 4 `mad(16)` + 4 `mov(16)` + 8 `mul` + 16 `mad`; about 640 SIMD8 ALU passes against 16 `dpasw`.
Waits: none. Line prefetches four steps ahead (asm:114). Weight loads for the next step are re-issued at 234, 379, 525, 667 as their tiles free up.
Registers: r44-59 are noted free by the header; the rest is in use.
Walk: the `mad(16)`/`mov(16)`/`mul`/`mad` chain is the format's arithmetic in its rounding order; nothing invariant or uniform is left.
Findings:
1. asm:118-121,158-194: `dpasw` without `{Atomic}`; expected gain small, unmeasured.
2. Nothing else found that keeps the bits.

#### dit_swiglu_q8
Runs: once per DiT block on the normal Qwen-Image 2.1 weights (Q8_0).
Read: 1-786 of 786.
Hot loop: `LStep`, asm:107-601. Per step (32 columns): 1 prefetch message (2 lines), 4 weight loads of 512 B, 2 row-scale loads, 1 token-scale load, 1 activation load (512 B), all issued the step before; 32 `dpasw.8x8`; per row tile and token tile 4 `mad(16)` + 4 `mov(16)` + 8 `mul` + 8 `mad` (512 SIMD8 passes a step in all). About 96 steps at 3,072 columns. 64 threads a group.
Waits: weights and scales are loaded a whole step ahead. The activation load is sent at line 569 and waited at line 115 of the next step, about 45 instructions later: the shortest distance in the loop.
Registers: full (256 GRF).
Walk: the arithmetic is the format's (high and low byte products, one conversion, the two scales in their rounding order). The one-time tail (`LSilu` asm:618-679, `LQuantize` asm:717-766, sends 770-772) runs once per thread.
Findings:
1. asm:569 and 115: the activations of tokens t=0 (r112-119) are free after the `dpasw` of tile 7 reads them (asm:509-511), about 64 ALU passes before the send at 569. Loading them as two 256-byte messages, each as soon as free, lengthens the latency window of the first `dpasw`s. Size unmeasured, probably small. Proof: a studio variant.
2. The order of `dpasw` and the float wait inside a pair was already measured (`studio/dit_proj_q8/README.md`: `scales-apart-early` level with `bytes`); not proposed again.
3. Nothing else found that keeps the bits.

#### asr_mel_validate
Runs: once per audio input or stream step, after `asr_stft_power` (`features.cpp:34`, `stream_features.cpp:72`).
Read: 1-105 of 105.
Hot loop: asm:42-74, 67 iterations for 201 bins. One lane per frame: a per-lane `d32x3` gather (96 bytes a thread and iteration, frames 804 bytes apart), about 30 instructions of exponent, sign and limit tests.
Waits: the gather (line 50) is waited at line 51.
Registers: nearly all free.
Walk: the address is rebuilt from the frame offset every iteration (43-49); NaN, negative and over-limit are tested separately per value.
Findings:
1. The kernel reads 804 bytes a frame, under 1 MB for 11 s of audio; block loads or folding the test into `asr_stft_power` (which has the values in registers) would save a dispatch and the waited gathers. Size unmeasured, well under 1 ms. Low priority.

#### asr_decoder_head
Runs: once per decoder step of a lone request (`decoder_select.cpp:51`), 151,936/16 groups of 16 threads, one vocabulary row (1,024 BF16, 311 MB in all) per thread. The hidden vector (2 KB) is the same for every row.
Read: 1-1387 of 1387.
Hot loop: none that repeats; the 1,024 elements are unrolled into four blocks of 256 (asm:125-365, 368-603, 606-841, 844-1078), each about 240 instructions: 32 per-lane `d32` gathers (16 of the row, 16 of the hidden vector, 32 bytes a message), 32 address adds, 64 `mov uw`, 64 `shl`, 32 `mad`. The loop at asm:57-120 is a remainder loop that never runs (asm:31-34, `r104` is always 0). 128 messages a row.
Waits: a block's 32 gathers are all sent first, then waited at their first `mov` (asm:80, 194, 434, 672, 910).
Registers: 128 GRF, heavily used inside a block.
Walk: each message asks 8 lanes for dwords 16 bytes apart, so four messages return the same two cache lines. Each BF16 half costs two instructions (`mov` of the word, then `shl`). The end: reduction over the lanes (asm:1082-1175), one SLM store per thread, a barrier, and in thread 0 a chain of 16 SLM loads of 4 bytes where each address depends on the previous comparison (asm:1209-1348).
Findings:
1. asm:64-76, 136-193 (and the three copies): `asr_decoder_head_pair` already loads four dwords per lane (`d32x4`) and converts with one `shl`/`and` per half (`asr_decoder_head_pair.asm:56-85`); the single head, which is the path of a lone request, does not. The same change here: 128 messages a row to 32, and the conversion 128 instructions per 256 elements to 64. Same accumulators, same order, same bits. Size unmeasured (the step also has the 311 MB weight read as a floor, about 4.5 ms at 69.5 GB/s, derived). Effort medium. Proof: the existing output-head comparison test and a studio or `asr_generation_bench` timing.
2. asm:1214-1347: 16 one-score SLM loads in a dependent chain, once per group (9,496 groups). One block load of the 16 scores and the same compare chain in registers. Size unmeasured, small. Effort small.
3. Probe first: `mad` with the BF16 halves as `:bf` sources would remove the conversion instructions altogether; the region and denormal behaviour are not probed (`studio/_opcodes/README.md:15`). Changes nothing in the bits if the probe shows exact conversion.

#### asr_decoder_head_pair
Runs: once per shared decoder step of two requests (`decoder_select.cpp:48`), same grid.
Read: 1-652 of 652.
Hot loop: asm:49-105, 16 iterations: 3 `d32x4` gathers (hidden A, hidden B, weights; 384 bytes), 24 `shl`/`and`, 16 `mad`, 4 address adds.
Waits: the three gathers (asm:56-60) are waited at 62, 70, 78 of the same iteration.
Registers: 128 GRF; r33-r96 are spread with one source every 8 registers.
Walk: the hidden vectors (2 KB each) are gathered again in every row's iteration, from L1. The tail chain after the barrier (asm:337-598) loads 32 scores one by one, several in flight.
Findings:
1. asm:51-60: the next iteration's gathers are not sent before this one's arithmetic; 16 round trips in series per thread. Loading one iteration ahead needs 12 more GRF of destinations. Size unmeasured (the thread count may already hide the latency).
2. The BF16 `:bf` probe of `asr_decoder_head` finding 3 applies to asm:62-85.

#### asr_stft_power
Runs: once per audio input or stream step, one group of 32 threads per frame (100 frames a second of audio).
Read: 1-301 of 301.
Hot loop: `L1320`, asm:101-263, 25 iterations (16 samples each). Per iteration: 16 A64 per-lane `d32x2` gathers of the twiddles (64 contiguous bytes each, about 6 address instructions each), 2 SLM `d32x8t` loads of the windowed samples, 32 `mul`, 32 `add`.
Waits: all 16 gathers are sent (asm:115-189), the first is waited at asm:195 of the same iteration.
Registers: about half free (r104-111 and r117-126 are not in the loop).
Walk: lanes are consecutive bins, so every gather is a contiguous 64 bytes; the `shl`/`shr`/`addc`/`add3` address chains (asm:105-186) are the larger half of the loop. The twiddle table (643 KB) is read in full for every frame, from L2; its entries are computed from `bin*i` without a modulo (`features.cpp:12`), so folding the table by period would change bits.
Findings:
1. asm:115-186: transposed block loads (one scalar address each, `<16;8,2>` region for cos and sin) in place of the gathers and their address math. Bit-exact. Size unmeasured, under 1 ms per 11 s clip (derived from the instruction count).
2. The same loop could send the next iteration's loads before the arithmetic (registers are there). Same size class.

#### asr_mel_validate, asr_stft_power
Both are confirmed low priority: the front end is a few milliseconds of about 1 s.

#### asr_pcm16_to_f32
Runs: once per audio input or stream step (`pcm.cpp:31`), groups of 64, one sample per lane.
Read: 1-87 of 87.
Hot loop: none; each thread converts 8 samples: one `d16u32` gather (two for stereo) waited at once, one convert and `mul`, one `d32` scatter.
Waits: the gather (asm:38 -> 39; stereo 51 -> 52). Registers: nearly all free.
Findings:
1. 8 samples a thread, about 22,000 threads for 11 s of audio; block loads and more samples a thread would cut the launches. The studio already measured SIMD16 at 1.044x (`studio/asr_pcm16_to_f32/results/1g.jsonl`), not shipped. Size: far below 1 ms.

#### asr_mel_scale
Runs: once per input, one `d32` value per lane (`features.cpp:40`).
Read: 1-69 of 69.
Hot loop: none. Per thread 8 values: one gather, a scalar load of the maximum, clamp and scale, one scatter.
Findings:
1. More values per thread with block loads; far below 1 ms. Low priority.

#### asr_mel_max_vec4
Runs: once per input, a single group of 32 threads over `frames*128` values.
Read: 1-148 of 148.
Hot loop: `L456`, asm:36-58: one `d32x4` gather (128 bytes a thread), 4 `sel`, address math; about 140 iterations for 11 s of audio.
Waits: the gather (asm:47) is waited at asm:50 in every iteration, so the reduction runs at load latency.
Registers: nearly all free.
Findings:
1. asm:36-58: several block loads in flight. Size unmeasured, well under 1 ms.

#### asr_stem_input
Runs: first convolution of the stem, `stem_conv1.cpp:20`: grid `{5,64,width}`, 12 threads a group, 8 output channels per thread; about 190,000 threads per second of audio (derived from the grid).
Read: 1-325 of 325.
Hot loop: none; per thread 9 taps (asm:38-252, one copy each), then bias and the GELU table (asm:255-308). Each tap: a scalar `d32x1t` load of the mel value, a `d16u32` gather of 8 weights, about 12 ALU instructions.
Waits: every tap waits for its two loads before the next tap's are sent (asm:42-48, 71-78, 97-104, 124-131, 150-157, 174-181, 199-206, 220-227, 241-248), then the bias (259-261) and the table (282-283): 11 round trips in series per thread.
Registers: nearly all free.
Walk: the mel value is one scalar for the 8 lanes, and the 3 x 3 patch is re-loaded by each of the 60 threads that share the position. The weights of 8 channels are 144 contiguous bytes (`c*9+tap`, `studio/asr_stem_input/asr_stem_input.cl`).
Findings:
1. asm:38-252: send the loads of all 9 taps first, or load the weights as one block per thread (tap-major order chosen at upload, `stem.cpp:76-79`, keeps the bits) and the patch as three rows. Size unmeasured; a latency estimate puts the whole kernel near 2 ms of the 29 ms stem. Effort medium.
2. More output channels per thread would share the patch and cut the launches; same size class.

#### text_embed
Runs: once per prompt in the image text encoder.
Read: 1-68 of 68.
Hot loop: none; per thread one `d32` gather of packed weight bytes, scale loads, convert, one `d32x4` store (32 values).
Waits: as issued. Registers: nearly all free.
Findings: nothing worth doing (a few hundred tokens once per image).

#### asr_decoder_embed
Runs: once per generated token and prompt position.
Read: 1-97 of 97.
Hot loop: none; one `d32x4` A64 gather and one `d32x4` store per thread (the 2 KB embedding row, 16 threads).
Findings: nothing.

#### dit_dense
Runs: the small dense layers of the DiT around the blocks (`dit_gpu_blocks.cpp:12`, grid `{(rows+3)/4, columns_out/8}`).
Read: 1-158 of 158.
Hot loop: `L568`, asm:45-74, one iteration per 8 input columns: one `d32x8t` weight load, 4 scalar `d32x1t` activation loads (4 rows), 4 `mad(8)`.
Waits: all five are sent (asm:54, 63-66) and used at 70-73 of the same iteration; `sync.allwr` at 69.
Registers: nearly all free.
Walk: the address for each of the five sends is rebuilt per iteration; each thread with the same 4 rows reloads the same activations.
Findings:
1. asm:45-74: take 8 steps at once: 4 `d32x8t` loads for the 4 rows' activations and 8 weight blocks, sent one block ahead, in place of 40 loads. Same accumulation order, same bits. Size unmeasured; small share of a DiT step. Effort small.

#### asr_encoder_attention
Runs: every encoder layer, one group of 8 threads per (head, row); 14 heads of 64.
Read: 1-402 of 402.
Hot loops: (a) scores, `L480` asm:37-89, 16 iterations per 8 keys (4 dimensions each): 2 scalar `d32x1t` query loads (uniform over lanes), 4 `d16u32` key gathers, 4 `mad`; (b) thread 0: maximum, `L1520` asm:124-133, and sum, `L2984` asm:250-268, one SLM load of 4 bytes per row; (c) values, `L4032` asm:351-368, one iteration per row: a `d16u32` gather of 8 dimensions, a scalar probability load, one `mad`.
Waits: every load in all loops is waited in its own iteration (e.g. asm:54 -> 71, 359 -> 364, 361 -> 367). The exponential and normalise loops (asm:161-224, 309-327) also wait for each SLM load.
Registers: mostly free.
Walk: the query is loaded again for every group of 8 keys (asm:46, 54). The two serial loops of thread 0 hold the other seven threads at barriers.
Findings:
1. asm:46, 54: load the head's query once (32 dwords, 4 GRF) outside the key loop. Bit-exact; size unmeasured; small.
2. asm:50, 56, 60, 61: a key's 4 dimensions come from 4 gathers of 2 bytes; one `d32x2` per lane (or wider) returns them. Bit-exact; unmeasured; small-medium.
3. asm:124-133, 250-268: load the scores as blocks and run the maximum and the eight-bucket sum on registers (buckets `row & 7`, so an `add(8)` per 8 rows keeps the order). Bit-exact. Size unmeasured; with about 100 rows these are about 200 dependent SLM round trips a group.
4. asm:351-368: hold all probabilities in registers and load values as blocks several rows ahead. Bit-exact; unmeasured.
The README has about 1.2 to 1.5 ms per layer at 104 to 143 rows. Effort medium for 2 to 4 together.

#### dit_proj_q8
Runs: q/k/v-independent output and down projections of every DiT block on Q8_0 weights.
Read: 1-697 of 697.
Hot loop: `LStep`, asm:110-604, the same loop as `dit_swiglu_q8` (studio README: one loop copied into all three); 32 `dpasw.8x8` against 512 SIMD8 ALU passes a step.
Waits: weights and scales a step ahead; activations sent at asm:572 and waited at asm:118 of the next step.
Registers: full.
Walk: nothing beyond the format's arithmetic. The store tail (asm:621-682) runs once per thread (16 stores of 256 bytes).
Findings:
1. asm:572/118: as `dit_swiglu_q8` finding 1 (activations of t=0 are free about 64 passes earlier). Size unmeasured, probably small; the studio measured the loop without activation loads 6 % faster (6.19 against 6.61 ms, `studio/dit_gemm/README.md`), which bounds what any activation change can give.

#### dit_proj_q5k
Runs: DiT output and down projections on Q5_K weights (the file sizes the README measures: proj 8.0 ms, q/k/v-type passes on q5k 23.5 ms a block).
Read: 1-919 of 919.
Hot loop: `LStep`, asm:111-827. Per step (32 columns): per row tile 14 decode instructions (asm:122-135 and its copies) and 2 token tiles of 4 `mad(16)` + 4 `mov(16)` + 8 `mul` + 8 `mad` + 8 `mad`, plus 4 `dpasw.8x8`: 864 SIMD8 ALU passes against 32 `dpasw`.
Waits: weights sent at asm:329 and 679, scales 492/825/826, fifth bits 333/682, all a step or half a step before their use; activations sent at asm:790 and waited at asm:136 (about 40 instructions later), with their L1 lines loaded four steps ahead (asm:118).
Registers: full (r12-r255 in use through the whole loop).
Walk: the decode is already compact (one `shl`/`shr` computes the fifth bit of two column groups at once through `<1;8,0>`); no instruction of the combine can be merged without another addition order. Store tail (asm:844-905) once per thread.
Findings:
1. asm:790 against asm:717-718: the t=0 activations r112-r119 are free after the two `dpasw` at asm:717-718, about 40 instructions before the combined 16-register load is sent. Two 256-byte loads would send the first half earlier. Size unmeasured, probably nil while the line is in L1 (asm:118). Proof: studio.
2. asm:138-141, 192-193, 227-228: no `{Atomic}` on neighbouring `dpasw` (same open item as the other DiT GEMMs). Size unmeasured.

#### dit_swiglu
Runs: gate and up projection, SiLU product and INT16 packing, every DiT block (the README's largest kernel, 37.4 ms a block).
Read: 1-883 of 883.
Hot loop: `LStep`, asm:100-699. Per step (32 columns): 8 row tiles x 2 token tiles of 40 SIMD8 ALU passes, 32 `dpasw.8x8` on u4 weights: 640 passes against 32 `dpasw`.
Waits: weights sent in 256-byte quarters (asm:229, 374, 520, 662), scales asm:408/697/698, all far ahead; activations sent at asm:663, waited at asm:112 of the next step; activation lines loaded four steps ahead (asm:109).
Registers: full.
Walk: nothing to remove from the combine without another addition order. Outside the loop, once per thread: `LSilu` (asm:715-776, 16 tokens; `math.exp`, `math.inv` per value, all needed), the scale math and `LQuantize` (asm:814-863, about 9 scalar instructions for the token permutation and a serial integer sum per token; negligible against the k/32 steps).
Findings:
1. asm:663 against asm:589-590: the t=0 activations r112-r119 are last read by the `dpasw` at asm:589-590, about 70 instructions before the combined load is sent. Two 256-byte loads would send the first half there (`{$6.src}`, `{$7.src}`). Size unmeasured, probably nil while the lines are in L1. Proof: studio.
2. asm:113-116, 153-154, 225-226 and the other pairs: no `{Atomic}` on neighbouring `dpasw` (the open item of all DiT GEMMs). Size unmeasured.

#### dit_proj_q4k
Runs: DiT output, down and q/k/v-type projections on Q4_K weights (q,k,v 19.1 ms a block, proj 6.5 ms).
Read: 1-788 of 788; asm:100-699 also compared by `diff` with `dit_swiglu` asm:100-699: identical text.
Hot loop, waits, registers and walk: as `dit_swiglu` (same loop). Tail (asm:701-774) is the store loop of `dit_proj_q5k`, once per thread.
Findings: as `dit_swiglu` 1 and 2 (split activation load; `{Atomic}` untried). Both sizes unmeasured.

#### asr_decoder_linear_pair
Runs: all four projections of every decoder layer when two requests generate at once (`decoder.cpp:100-104`).
Read: 1-486 of 486. Studio `.cl` read.
Hot loop: `L1024`, asm:93-149. Per iteration: 2 scalar block loads (x, y), 4 SIMD8 dword gathers (weights, one 32-byte piece each), 16 SIMD1 `shl`/`and` (activation split), 8 SIMD8 `shl`/`and` (weight split), 16 `mad`, 3 `or` for gather addresses, cmp/add/goto. 16 to 48 iterations a thread.
Waits: weights sent asm:100-103, first use asm:123-129, about 20 instructions later; x/y sent asm:94-95, used asm:105/110. Every load is waited in the iteration that sends it.
Registers: r58-r72 and r93-r126 unused in the loop; r22-r57 hold one dword each.
Findings:
1. asm:100-103: no load ahead. The next iteration's four weight pieces (address `r12+r10`) could be sent before the `mad`s; registers are free. Size unmeasured. Bound: the two streams read about 812 MB of weights a step pair (29 MB a layer), 11.7 ms at 69.5 GB/s, and the kernel may already be near that. Proof: studio.
2. asm:100-103: each gather is 8 consecutive dwords (lane = channel), so a `d32x8t` block load gives the same registers in the same lane order without the address vectors (asm:97-99). Bit-exact, small.
3. asm:105-146: the 24 `shl`/`and` disappear if `mad` takes the BF16 halves directly (`:bf` as source 1). `mad :bf` is in the opcode probes, its denormal and region behaviour is not; needs a bit comparison. Up to about half of the loop's instructions; size unmeasured.
4. `decoder.cpp:102`, `.cl:35`: one group covers 8 channels, so 8 groups read the same 256-byte weight row and 2 share each cache line; concurrent threads then miss together (the "shared L1 misses" pattern). A wider group is a layout question for the studio, unmeasured.

#### asr_encoder_project
Runs: QKV and output projection of every encoder layer and the two post-tower projections (`encoder_linear.cpp`, grid `{14 or more, projections, ceil(rows/8)}`); the largest encoder kernel by MACs together with `asr_encoder_mlp`.
Read: 1-1658 of 1658. Studio `.cl` read.
Hot loop (rows > 1): `L952`, asm:69-763, 28 iterations a thread (16 input pairs each, 8 rows, 8 channels). Counted by opcode per iteration, 692 instructions: 256 `mad(8)`, 257 SIMD1 `shl`/`and` (activation split), 32 SIMD8 `shl`/`and` (weight split), about 87 address instructions (16 `mul` + 16 `mach` + 16 `add3` + 16 `shl` + 15 `or` + 8 `mad`), 8 `d32x16t` loads (inputs), 16 dword gathers (weights), 18 `mov`, 15 `sync.nop`.
Waits: all 24 loads are sent at the top of the iteration (asm:81-263) and consumed in send order; nothing is loaded for the next iteration.
Registers: nearly all of r3-r100 in use; the unpack temporaries (r4, r5, r12, r13, r25, r32 and the `r4x`-`r8x` blocks) would be free with `:bf` sources.
Walk: the tail (asm:764-1371) loads the residual and the GELU table entries row by row, each gather waited before the next row; the `rows==1` path (asm:1402-1632) runs only for a one-row window.
Findings:
1. asm:166-759: 289 of 692 instructions only cut BF16 halves out of dwords (`shl 16`, `and 0xFFFF0000`). `mad` takes `:bf` directly as a source (opcode probes: `mad` with `:bf`), so the splits go away. Size: about 40 % of the loop's instructions; speed unmeasured. Proof: the probes did not test denormal BF16 sources of a vector `mad` (`cr0` is set to 0x4C0 at asm:21), needs a bit comparison with denormal inputs.
2. asm:70-211, 391-398, 572-581: each weight address is computed as a 64-bit emulated `(k+t)*channels+c` (`mul`, `mach`, `add3`, `shl` per load). One running pointer per load (or one plus fixed offsets) needs 16 adds an iteration instead of about 87 instructions. Bit-exact, small. Together with finding 1 the loop goes from 692 to about 320 instructions (derived by count).
3. asm:86-263: 16 gathers of 8 consecutive dwords (lane = channel) can be 16 `d32x8t` block loads with scalar addresses; lane order unchanged. Bit-exact, small.
4. asm:780-846 and its seven copies (asm:853-1370): per output row one residual gather (mode 1) or GELU table gather (mode 2), each sent and waited before the next row starts. Send all rows' loads first. Once per thread, 8 round trips against 28 loop iterations; unmeasured, small. Bit-exact.
5. asm:81-263: no load ahead across iterations; registers only become available with finding 1. Unmeasured.
6. Changes bits unless shown otherwise, needs the user's yes: the projections are dense GEMMs on the vector unit; `dpas` with `bf` operands exists (probes) but adds two products a depth step, a different addition order.

#### asr_encoder_mlp
Runs: both halves of every encoder layer's MLP (`encoder.cpp:66-72`; up grid `{4*groups,1,ceil(n/8)}`, down `{groups,1,ceil(n/8)}`, groups = 14, or 112 for a one-row window). By MAC count the largest ASR encoder kernel (2 x 896 x 3584 = 6.4 M a row, against 3.2 M for QKV plus output projection).
Read: 1-1671 of 1671 (asm:1661-1671 is padding). `.ze_info`: SIMD8, 128 GRF, one barrier, 2048 B SLM (both used only by the one-row path). Studio `.cl` read.
Hot loop (rows > 1): asm:91-794, 16 input pairs an iteration for 8 rows and 8 channels; 28 iterations up, 112 down. Counted: 703 instructions, of them 256 `mad(8)`, 256 SIMD1 `shl`/`and` (activation split), 32 SIMD8 `shl`/`and` (weight split), 24 loads (8 `d32x16t` rows, 16 dword gathers), about 100 address instructions, 16 register copies (asm:199-209, 485-492), 19 `sync.nop`.
Waits: all 24 loads are sent at asm:112-364 in the same iteration that consumes them (first gather sent asm:126, used asm:210); nothing ahead for the next iteration.
Registers: nearly full; 8 accumulator registers r88-r95 and sums r78-r87 live across the loop.
Walk: the tail asm:798-810 adds the 512-channel partial sum. The epilogue asm:824-1391 does row by row: residual gather (down) or GELU table gather (up), each waited at the next instruction (asm:837-838, 865-866 and seven copies). The one-row path asm:1399-1650 (per-thread partials, three barriers, asm:1485-1548) runs only for a one-row window.
Findings:
1. asm:210-776: 288 of 703 instructions split BF16 pairs, and asm:199-209, 485-492 copy load responses only to feed that split. `mad` with `:bf` sources (see asr_encoder_project finding 1) removes both: about 300 instructions an iteration (derived by count), speed unmeasured. Proof: bit comparison including denormal inputs.
2. asm:92-364: addresses are built with `mul`/`mach`/`or`/`add`/`shl` per load; 24 running pointers need 24 adds. About 75 instructions an iteration. Bit-exact, small.
3. asm:126-364: the 16 weight gathers are 8 consecutive dwords each (lane = channel), so `d32x8t` block loads with scalar addresses fit, lane order unchanged. Bit-exact, small.
4. asm:837-865 and copies: issue the 8 residual loads (down), or all 8 GELU gathers (up), before waiting on the first. 8 round trips a thread; unmeasured, small. Bit-exact.
5. `encoder.cpp:67-72`: the grid runs all channel blocks of one 8-row tile before the next tile, so the whole weight matrix (6.4 MB) is read again for every 8 rows and is the reuse distance against an 8 MB L2; with inputs it is about 7.2 MB at 104 rows. Making the row tile the fastest axis cuts the reuse distance to one channel block (459 KB down, 115 KB up). Whether L2 misses today is unmeasured (L3 miss counter or a studio run with the grid swapped, `get_group_id` roles swapped in the kernel). Bit-exact, small.

#### asr_decoder_linear
Runs: every single-sequence linear layer of the ASR decoder (`decoder.cpp:105-112`), prefill (`{width/64,1,ceil(rows/16)}`) and single-token steps (`{width/8,1,1}`).
Read: 1-2815 of 2815 (asm:2808-2815 is padding). `.ze_info`: SIMD8, 256 GRF, one barrier and 2048 B SLM (used by the step path only). Studio `.cl` read.

Prefill
Hot loop: asm:416-1608, 16 input pairs an iteration for 16 rows and 8 channels; 32 to 96 iterations a thread. Counted: 1192 instructions, of them 512 `mad(8)`, about 560 `shl`/`and` that only split BF16 pairs (16 rows x 16 pairs x 2 scalar plus 32 SIMD8 weight splits), 32 register copies of load responses (asm:505-521, 1013-1049), 16 `d32x16t` row loads, 16 weight gathers, 14 `sync.nop`, about 20 address instructions (already strength reduced).
Waits: row loads sent asm:454-472 and consumed from asm:505; 12 weight gathers sent asm:481-503, the last four at asm:641, 709, 778, 847 between the `mad`s. Nothing is loaded for the next iteration.
Registers: r191-r254 are not used inside the loop (the epilogue takes r188-r233 afterwards).
Epilogue: asm:1636-2797, one block per row; `mode 3` (down projection) loads the residual and waits at the next instruction for each row (asm:1676-1677 and copies).

Step
Hot loop: asm:71-118, one `d32x4t` input load and four weight gathers for 8 `mad`s; every load is waited at once (sent asm:78, 88-91, used asm:92, 101). 16 to 48 round trips in series a thread, 4096 threads for the QKV matrix.

Findings:
1. `decoder.cpp:105` with asm:284, 287 (and 41, 1653, 1657, 1692): the grid's slowest axis is the row tile, so the whole weight matrix (4, 6, 8 or 12 MB; 30 MB for the four matrices of a layer) is read again for every 16 rows, against an 8 MB L2. Make row tiles the x axis (`{ceil(rows/16),1,width/64}`) and swap `r117.1`/`r117.7` in the kernel: the reuse distance becomes one 64-channel weight tile column (128 to 384 KB) and each matrix is read once. At 158 positions (chunks of 128 and 30, ten row tiles) that is about 300 MB of weight reads a layer now and 60 MB after. `README.md:1005-1009` in `src/qwen-asr` gives 1.12, 3.38 and 4.89 ms at 28, 119 and 158 positions for the whole first block, of the same order as these reads at 69.5 GB/s (it does not isolate the linears). Guess (not measured): 4.9 to about 2.5 ms a layer at 158. Bit-exact, small. Proof: L3 miss counter and `zero bench` of an ASR clip before and after.
2. asm:522-1600: `mad` with `:bf` sources instead of splitting (probed, see asr_encoder_project finding 1) removes about 590 of 1192 instructions an iteration. Proof: bit comparison with denormals. Speed unmeasured.
3. asm:78-118 (step): send the next one or two iterations' loads before the `mad`s; more than 200 registers are free there. The serial chain is what limits the step (first-round estimate: 24 ms a token against a byte floor of 16.5 ms). Bit-exact, medium (second copy of the loop or a primed loop).
4. asm:88-91, 481-503, 641-847: each gather is 8 consecutive dwords (lane = channel); `d32x8t` block loads fit. Bit-exact, small.
5. asm:454-503: with finding 2 there is room (r191-r254) to load the next iteration ahead. Unmeasured.
6. asm:1676-1677 and copies (down projection only): issue all 16 residual loads before the first add. 16 round trips a thread against 96 loop iterations; small. Bit-exact.

#### asr_decoder_attention
Runs: decoder self-attention, one group per (query row, head), 16 SIMD8 threads; every decoder layer of prefill and of each generated token (`decoder.cpp:29`, grid `{rows,16,1}`, local 128).
Read: 1-1725 of 1725. Studio `.cl` and `.ze_info` read (SIMD8, 128 GRF, SLM 2176 B, one barrier, no spill entry).

Key loop (query dot key)
Hot loop: asm:113-1162, 8 keys (one per lane) an iteration, `ceil(end/128)` iterations. Counted: 1043 instructions: 128 `mad`, 259 `shl`, 388 `mov`, 66 `add3`, 54 `sync.nop`, 64 one-dword query loads (SIMD1), 64 one-dword key gathers.
Waits: loads are sent some 10 to 20 ahead of their use inside the iteration; nothing crosses the iteration.
Registers: 77 of 128 are not named in the loop (r58-r127 among them).

Value loop
Hot loop: asm:1661-1692, one key an iteration, `end` iterations in each of the 16 threads. 26 instructions, two loads.
Waits: the score load is used at the next instruction (asm:1668/1669, 1677/1678), the value gather two instructions later (asm:1687/1689). Two round trips in series for every key; 116 registers free.

Other phases: max (asm:1165-1217), exp (asm:1243-1337, 8 keys an iteration, score load asm:1258 used at 1262), the stripe sum of thread 0 (asm:1362-1386, 8 keys an iteration, load asm:1375 waited at 1381, the other 15 threads stand at the barrier), normalise (asm:1595-1634, load waited at once), one correctly rounded reciprocal per group.

Findings:
1. asm:1661-1692: the largest one. Take 8 or 16 keys a time: one block load of their scores (they are consecutive dwords), one 16-byte block load of this thread's 8 value elements per key (`d32x4t`, lane = element as a packed `:bf` region), all sent before the first `mad`, with the next batch sent during this one. The `mad`s stay in key order, so the bits stay. The loop issues about `end` x (26 instructions + 2 serial round trips) a thread, against `end/8` x 1043 instructions in the key loop: on a long prompt (README: about 15,550 positions, 515.9 s to the first token) this loop is expected to be a large part of the kernel. Size unmeasured. Effort small. Bit-exact. Proof: kernel test against the reference at end = 13, 500, 600; profiled time at several `end`.
2. asm:119-1098: the query is the same for every key: 64 SIMD1 loads of the same 256 bytes are repeated every 8 keys. Load it once per thread as one block and keep it (8 GRF). Bit-exact, small.
3. asm:122-1094: 64 key gathers of one dword a lane: the dwords of a lane are consecutive, so 8 `d32x8` gathers (SoA, lane stays the key; used by the qwen-vl kernels) or 16 `d32x4`. Also removes most of the 66 `add3` and the 72 address offsets built at asm:41-112. Bit-exact, small.
4. asm:171-1098: `mad` with `:bf` sources (probed) removes the 259 `shl` and most of the 388 `mov`. With 2 and 3 the loop falls from 1043 to roughly 170 instructions (count estimate, speed unmeasured). Proof: bit comparison with denormal inputs.
5. After 4 the 128-long dependent `mad` chain of one register is what limits a thread: run two key blocks (16 keys) interleaved, each with its own accumulator; per-key order is unchanged. Bit-exact, small, unmeasured.
6. asm:1362-1386 (and the normalise and exp loops): thread 0 adds the stripes 8 keys a round trip. A `d32x64t` block holds keys 0-63 as 8 registers whose lane is `k mod 8`, which is exactly the stripe layout, so the addition order stays: 8 times fewer round trips, next block sent ahead. Bit-exact, small; matters for long prompts only.
7. asm:1272-1310: `ldexp` is emulated for any exponent with three scaling multiplies and special cases (about 27 of the 39 instructions). Here the exponent is in [-150, 0]: two multiplies by `2^(e>>1)` and `2^(e-(e>>1))` round once, at the second, like `ldexp`. About 18 instructions per 8 keys. Bit-exact; proof: every float in [-104, 0].
8. asm:1198-1216: 15 dependent `sel` on 16 maxima in thread 0; SIMD8 `sel` of the two loaded registers first. Once per group, negligible.
9. asm:1224, 1344, 1643: `fence.ugm` also runs when the scores live in SLM and nothing global was written. With `end <= 512` the group writes nothing global before these points, so all three can be skipped (asm:31 already has the flag in `f0.1`). Small, unmeasured. Bit-exact.

#### asr_resample_frame_radf4, asr_resample_radf4_three
Not run by the engine and not built: `cmake/` and `CMakeLists.txt` name no `resample` source or kernel, `build/ze` holds no `asr_resample*` binary, and `record_resample_features` is called only by `src/qwen-asr/resample_features_harness.cpp`. They belong to the standalone `scripts/bench_asr_resample_*.sh` experiment. Not read.

#### Intel_Symbol_Table_Void_Program (in asr_decoder_norm, asr_mel_log_sparse, text_qkv)
Read: 1-22 of 22, each. An `ocloc` stub that only ends the thread; never recorded. Nothing.

#### `.ze_info`, all kernels of the area
SIMD8 everywhere; 256 GRF with 4 threads an EU for asr_decoder_linear, the DiT dpas kernels, text_gemm, vae_conv, vae_conv_down, vae_conv_prep and vae_prep, else 128 GRF. No spill or scratch entry in any.
