# dense_q5k_row

Q, K, V and gate projection of a DeltaNet layer for one token on the matrix units: 12,288 rows of 2,048, one row a lane. The activations come as an FP16 value and
its rounding error. The engine takes it where a pass has one live token and packs the activations first (`src/runner/prefill_record.cpp`).

## One row a product (2026-12-24): `eight-row-products` replaced

There is one token, but every `dpas.8x8` computed eight activation rows and only the first was used. The shipped version uses `dpas.8x1`. Same bits.
Medians of two runs of 25 rounds:

| Rows | GB/s before | **shipped** | `group-of-eight-threads` |
|---:|---:|---:|---:|
| 4,096 | 56-57 | 1.01x | 1.00x |
| 8,192 | 63 | 1.01x | 1.00x |
| 12,288 | 65 | 1.00-1.01x | 1.00x |
| 49,152 | 69 | 1.00x | 1.00x |

Memory sets the pace: 49,152 rows reach the limit of about 69.5 GB/s, and the smaller calls lose only their start. So a projection gains at most 1 %.

`group-of-eight-threads`: 64 rows a group instead of 32, so that eight threads could share the activations in the cache. No difference, also not with
one-row products. It would need row counts that are multiples of 64.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 1 | 260 | 250 | 1.04 |

Pairs are safe: the only jump is the loop. A new jump on something that differs between the two threads of a pair would need the setting back.

## Decode sweep (2026-12-25): nothing beats the shipped kernel

All variants give the same bits. Speed against shipped (above 1 is faster), two runs of 25 rounds each, alone on the GPU. `n32` holds 64 rows despite its name.

| Variant | what it changes | 12,288 rows | 64 rows |
|---|---|---|---|
| shipped | | 0.255-0.256 ms, 68.1 GB/s | 34-35 us |
| `weight-loads-stream-l1-l3` | weight loads cache 6 | 0.999-1.000 | 1.00 |
| `weight-loads-default-cache` | cache 0 | 0.987-0.992 | 1.00 |
| `weight-loads-cached` | cache 4 | 0.983-0.990 | 1.00 |
| `activation-loads-cached` | cache 6 for activations | 0.994-0.998 | 1.00 |
| `store-streaming` | store cache 6 | 0.996-0.998 | 1.00 |
| `compacted` | `{Compacted}` sync.nop and mad (binary 23,480 to 22,472 B) | 0.995-0.998 | 0.92-0.93 |
| `inline-surfaces` | surface handles as the only arguments, in the inline data: no `send.dc0` at the start (`.ze_info` changed) | 0.975-0.976 | 0.80 |

- 68.1 GB/s is 98 % of the streaming limit of 69.5 GB/s. What is left is about 6 us a call, 0.2 ms of a token.
- `inline-surfaces` is slower, most at the small shape. The reason is not known. The same change on `gdn_rates` gives 0.98x.
- `dpasw` cannot apply: there is one activation row, so a thread pair has nothing to split. Taking the FP16 value and its error as the two rows would
  change the order of the float additions, and so the bits.
- `dpas.8x1` and threads in pairs were shipped before; a group of eight threads gives nothing.
- Not built: 64-bit pointers (`inline-surfaces` suggests the start is not where the time goes), and reading the FP32 rows directly so that
  `f16_pack_tiled` can be left out (see `studio/f16_pack_tiled/README.md`).

## `dpas-macro`, `dpas-alternated`, `dpas-alternated-macro` (2026-12-26): no difference

`{Atomic}` between the two independent `dpas` of each tile (`dpas-macro`), the two chains taking turns (`dpas-alternated`), and both, so that every
`dpas` is in a macro. Same bits. 20 rounds, 32 to 49,152 rows: 1.00-1.02x, within the noise; from 8,192 rows the kernel is at the memory limit
(67-70 GB/s). Not shipped. `bench/1g.yaml` now lists `group-of-eight-threads`, without which the case stopped at its group size.

## The FP16 bias subtraction at 16 lanes (2026-12-26): shipped

`add (8|M0)` on `:hf` fills half a register, so each weight register took two of them. One `(W) add (16|M0)` does both (the PRM
gives an EU twice as many FP16 lanes a clock as FP32 lanes): 256 adds became 128. The kernel stays SIMD8. The one before is
`variants/shipped-8-lane-add`.

Same bits in the test cases. Against the old kernel: 32 rows 1.025-1.029x, 4,096 to 49,152 rows 1.000-1.010x (three rounds of 30 runs). Not soaked in the model.

## Converting the bytes instead of `mul 257`, `bfn`, `add -1024`: not possible (2026-12-26)

The three make `(FP16) byte` (bytes are at most 31). A `mov` to `:hf` does not do that: it reads the element at the start of each
lane's dword (`studio/_opcodes`, "Integer to FP16"). `variants/byte-to-hf*` and `probe-*-mov-8` are wrong and marked `BROKEN`.

## `bfe` for the scale and minimum fields (2026-12-27): no difference, not shipped

`variants/bfe-fields` takes each 6-bit and 4-bit field with one `bfe` where the kernel does `shr` and `and`, and drops the shifts by
0; a setup block of four instructions puts the offsets in `r88`, as `bfe` takes its offset from a register. Net 14 instructions and 6 `sync.nop` fewer.
`bfe`'s scalar offset is written `r88.2<0;0>:ud`; `<0>` does not assemble. Same bits in the test case. Three rounds of 30 runs, 32 to
49,152 rows: 0.995-1.005x.

## `bank-free` (2026-12-31): shipped, 1.007-1.01x below 8,192 rows, level above

For the `asm-check` findings, same bits:

- The 24 float bank collisions go: the raw scale sits in `r19`, the raw minimum in `r18` and `r17`, so no `mul` or `mad` reads two registers of one
  bank. The integer ones go too: the decode constants are in `r88` (`r3` is in `r98`'s bank), the block that reads `r34` has its own copy of the
  nibble mask in `r72`, and the last block keeps its masked bits two registers up.
- `bfn` in place of `and` + `or` for the fields of groups 4-7 (`bfn` report).
- The activation rows of each turn's first block are asked for at the end of the turn before (one copy before the loop), not four lines before
  they are read (`latency` report).

Against the shipped kernel, two runs: 1.001-1.013x at 64 rows, 1.007-1.008x at 4,096, 0.999-1.001x from 8,192 rows on (memory limit).

Left: `cache` (cache settings tried above), `chain` (`dpas-alternated`, no difference), `stall` (45 clocks once a thread, 22 a turn; not tried),
`matrix` (256 registers, not tried), `lines` (a row a lane, so two threads share a line), `shared` (threads in pairs read the same activations).

## `chains-in-turns` (2026-12-31): shipped

The two independent sums of each tile take turns (`dpas-alternated` again, on the current kernel; no sum is split). Every test and bench case
exact. 32 rows 1.024-1.025x, 4,096 to 49,152 rows 0.999-1.003x, two rounds. The first try (2026-12-26) timed it at 1.00-1.02x.

## A load beside its address (2026-12-31)

`variants/load-beside-address` builds the address of two loads in `r92`, not in the registers they answer in: Intel's compiler never lets a `send` answer over its payload on this
chip (`asm-check`, `forms`). Same bytes on every `bench/` and `tests/` case. `asm-check --renamed`: 0 differ. Shipped; not timed.
