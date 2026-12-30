# moe_router_batch

The prompt router: `logits[t][e]`, the dot of expert row `e` (256 rows of 2048) with token `t`. Compiled from `moe_router_batch.cl`
(SIMD16, 128 GRF, two rows by eight tokens a thread). Not hand-tuned.

## dense_bf16_prefill from 16 tokens (2026-12-26): shipped

Qwen4's router rows are stored as BF16 (all low halves zero). On such rows `dense_bf16_prefill`, the tuned prompt projection, adds the
terms in the same order and gives the same bits. `prefill_record.cpp` now records it for the router from 16 tokens; below that, and for
router rows that need FP32, `moe_router_batch` stays. The one-row shared gate also stays: it writes one value in 16 floats a token.

`check.cpp`: random BF16 rows of wide magnitudes and FP32 activations, 3 layers, m = 8, 16, 40, 64, 128, 256, 512, 520, 1024: no word
differs in the logits or behind them. A sum in plain channel order differs in 2,957 words of 6,144, so the data tells the orders apart.
`qwen4_group_experts_test` and `qwen4_tokens_test` check each side against `moe_router_block`.

Time a layer, 16 layers a batch, alternating, studio run with an idle program holding the device (us; 8-48 tokens 60 rounds, the rest 40):

| tokens | moe_router_batch | dense_bf16_prefill |
|---:|---:|---:|
| 8 | 32.9-33.4 | 34.7-34.8 |
| 16 | 59.4 | 36.1 |
| 24 | 86-93 | 37-42 |
| 32 | 78 | 44 |
| 40 | 93-103 | 41-46 |
| 48 | 112-113 | 50-51 |
| 64 | 138-141 | 54-56 |
| 128 | 182-207 | 69 |
| 256 | 277-298 | 128 |
| 512 | 449-465 | 227-236 |
| 1,024 | 795-798 | 449-467 |

Over 40 layers that is about 14 ms of a 1,024-token piece. Not measured in the model yet.

## Below 16 rows the engine takes moe_router_decode (2026-12-27): shipped

With compact router rows, `prefill_record.cpp` now records `moe_router_decode` (grid `{17, rows}`) for 2-15 rows, the MTP check
included, in place of this kernel's router and shared-gate dispatches. Both add in the same order
(`moe_router_decode_test`, 1-16 rows). This kernel stays for the shared gate from 16 rows and for router rows that need FP32.

Studio, 8 rows, cold rows (`bench/engine-router-8`, `engine-shared-8`, `../moe_router_decode/bench/engine-<rows>`):
router 38 us and one-row gate 36 us here, against 33 us for `moe_router_decode` with both (20 us at 3 rows). The one-row gate
is slow because one thread does all of it and waits for every load.

In the model (NVFP4, 5 runs each): MTP decode 46.20 to 46.56 t/s (code) and 26.04 to 26.29 (prose), the same tokens;
pp1024 949.8 to 956.0 and tg128 23.25 to 23.31. Prompt logits keep their hashes in 80 rounds at 57 and 1,144 tokens.

Open: the one-row gate from 16 rows on (a group a block of eight rows, so long prompts lose little: derived, not measured).

## The one-row gate beside the dense router (2026-12-30): not shipped

The gate takes 0.5 % of a 1,024-token prompt, about what reading its 8 MB of activations from memory would cost, and the
dense router reads the same activations in slices of 512 tokens just before. `prefill_record.cpp` recorded the gate a
slice at a time, after each router slice. Same answer and same logits (`qwen4_ze_check --text`), but no gain: the profile
kept 0.5 % for the gate, and `zero bench` pp1024 (NVFP4, 4 runs of 3 each, in turns) gave 1,037.2-1,039.5 before and
1,034.6-1,038.3 after. So reads from memory do not set the gate's time; what does was not measured.

## `banks` (2026-12-30): `variants/weights-on-odd-registers` shipped

The `mad`s read three registers of one parity (39) or two on one bank. The converted weights now start on odd registers
(`r113`, `r117`, `r121`, `r125` in the compact loop, `r117` and `r123` for FP32 rows), and tokens 1 and 2, 4 and 5, and 6
and 7 trade response registers. 51 clocks a pass in loops went to 2; `asm-check --renamed`: every message gets the values
it got. Exact against the reference in the three test cases and four bench cases.

No gain, level: the one-row gate over 1,024 tokens takes about 5 us with its input cached and about 100 us without, so
memory sets its time in the engine (`bench/engine-shared-1024`; its `read_bw` stage alone is 0.51 ms of the list).
`probes/loads-at-first-pass` showed it: every pass at the first pass's addresses.

Left: 4 collisions of a tile with a weight row (every even bank holds some tile), 4 once a thread, `shared` (both threads
of a pair load the same rows) and `latency` (FP32 rows only).
