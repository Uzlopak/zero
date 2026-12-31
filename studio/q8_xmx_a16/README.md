# q8_xmx_a16

Q8_0 weights times INT16 activations for prompts: `ssm_out` and `attn_output` (4,096 inputs, 2,048 outputs; one of them in each of the 40
layers), `attn_q` (2,048 x 8,192, 10 layers) and the small `attn_k`, `attn_v`, `ssm_beta_alpha` and shared-expert weights. Shared cases are in `studio/q8_xmx/`.

## Another weight order (2026-12-24): in the engine

Rows are stored in tiles of eight, in 128-byte pieces a row, the FP16 scales in 16-byte pieces (`pack_q8_tiles` in `src/format/q8_codec.hpp`):
row `r`'s piece `j` is at `(r / 8) * 8k + j * 1024 + (r % 8) * 128`, its scales at `(r / 8) * k / 2 + j / 2 * 128 + (r % 8) * 16`.
All eight kernels that read these weights changed with it, all with the same bits. Only `hc_down_*` keep reading rows in order.

Speed of the new kernels against the old ones. Weights in one large allocation, as in the engine, a loop with fresh weights:

| Kernel | Shape or tokens | Speed |
|---|---|---:|
| `q8_xmx_a16` | 4,096 x 2,048, 1,024 tokens | 1.074-1.079x |
| | 512 / 128 / 64 tokens | 1.02-1.03x / 1.015-1.023x / 1.14x |
| | `attn_q` 2,048 x 8,192, 1,024 tokens | 1.036-1.040x |
| `q8_xmx_verify` | 4,096 x 2,048 / 2,048 x 8,192 | 1.19x / 1.10x |
| | 2,048 x 512 / 512 x 2,048 | 0.99x / 0.98x |
| `q8_xmx_row` | the same four | 1.02x, 1.02x, 1.00x, 0.975x |
| `gdn_rates` | 8 / 512 / 1,024 tokens | 0.97x / 1.005x / 1.009x |
| `gdn_proj` | one token | 0.996x, at the memory limit |
| `dense_q5k_gdn` | one token | 1.003x |
| `dense_proj_q8`, `dense_proj_q8_m8` | see their READMEs | 0.95-1.05x |

Other piece sizes, first round, measured with separate buffers (small ones then run too slowly, so read only the large shapes):

| Tokens, 4,096 x 2,048 | P = 4 | 32 + s | 64 + s | 128 + s | 256 | 512 |
|---:|---:|---:|---:|---:|---:|---:|
| 1,024 | 1.04x | 1.11-1.13x | 1.10-1.13x | 1.07-1.09x | 0.98x | 0.99x |
| 512 | - | 0.97-1.08x | 0.99-1.08x | 0.98-1.05x | 0.97-0.98x | 0.99x |
| 256 | - | 0.91-0.94x | 0.96-1.02x | 1.00-1.03x | - | - |
| 128 | - | 0.84-0.88x | 0.64-0.65x | 0.97-0.99x | 0.88x | 0.98-0.99x |

"+ s" also regroups the scales. 128 bytes was the only size that lost nowhere, and the decode kernels already read 128 bytes of a row per message.
By these times it saves about 7 ms of the 1,570 ms that 1,024 tokens take, 0.4 %.

In the model, together with the tiled activations of `hc_up_mix_batch16` (`zero bench`, `nvfp4`, all experts resident, old and new alternating):

| | Pairs | Median | Range |
|---|---:|---:|---:|
| MTP, code / prose | 3 | +2.8 % / +3.1 % | +2.8 to +3.0 % / +2.9 to +3.2 % |
| Generation, 64 tokens | 6 | +0.4 % | +0.2 to +1.4 % |
| Prompt, 2,048 tokens | 6 | +0.2 %, within the noise | -0.3 to +0.7 % |

The text was identical in 8 modes (`nvfp4` and f32: plain, sampled, MTP, DFlash 2, n-gram). Speed with f32 was not measured.

## What limits it

Throwaway copies, 1,024 tokens, 4,096 x 2,048: weights always read from the same place 1.24x, activations 1.13x, both 1.27x, no float work 0.99x.
So the loads cost most, and even free ones would give no more than 27 %.

## Scales loaded ahead (2026-12-24): `scales-waited` replaced

Once every 128 channels the kernel loaded the next weight scales and waited for them at once, only because the next loads needed the same wait ids. Now they
arrive while the last block is computed. The two ids for that come from loading each activation tile with one message of 512 bytes instead of two of 256,
in this block and before the loop. Same bits; three runs of 30 rounds with the order changed, an unchanged copy within 0.5 %:

| Tokens | 64 | 128 | 512 | 1,024 | 1,024, `attn_q` |
|---|---:|---:|---:|---:|---:|
| **shipped** | 1.050-1.056x | 1.032-1.039x | 1.013-1.015x | 1.005-1.007x | 1.008-1.014x |
| `wide-activation-loads`: 512 bytes everywhere | 1.028-1.034x | 1.011-1.025x | 1.015-1.021x | 0.992-0.998x | 1.006-1.019x |
| 512 bytes everywhere, but still waiting (not kept) | 0.984-0.986x | 0.994-0.998x | 1.002-1.005x | 1.002-1.004x | 0.996-1.007x |
| `waits-per-panel` (one run) | 1.00x | 0.99x | 1.00x | 0.98x | 1.00x |

`waits-per-panel`: every product waits only for its own weights. The shipped kernel also returns at once for `k` = 0. Not measured in the model.

## Other things that lost

- 24 tokens a thread instead of 16, to load the weights less often: 0.92x at 1,024 tokens, 1.02-1.04x at 512, 0.96x at 128. No registers are left to load
  a block ahead. Going through it one group of eight rows at a time, so that weights reload during the others: 0.90x. With a prefetch: 0.89x.
- Slices of 512 tokens in one dispatch (group id z): 1.02-1.03x at 4,096 x 2,048, but 0.95-0.98x for `attn_q`. Slices of 256: 0.99-1.01x.
- Cache setting 5 on the weight loads: four times slower. Setting 6 on the stores: no difference.

When timing small shapes, a version that runs after one with other buffers looks up to 1.6x slower, also with the cache cleared in between.
Compare only versions in the same position.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true`, because a thread jumped when its own rows were past the end. Now both threads of a pair take the same way:

- The pair leaves only if its first row is past the end. A second thread without rows repeats its partner's rows and stores the same values.
- Both threads store whole tiles, or both go to the tail. There a vector past the last row stores nothing instead of jumping, and the tail has a
  fourth vector for a full tile next to a partial one. Without that vector 8 of a tile's 32 rows stayed unwritten and `qwen4_ze_q8_a16_test` failed.

Same bits, also for 8, 40, 136, 520 and 1,032 rows. Speed over the old version (`unpaired-threads`), layers with their own weights, measured with
`studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | 4,096 x 2,048 | 2,048 x 8,192 | 2,048 x 512 | 512 x 2,048 |
|---:|---:|---:|---:|---:|
| 64 | 0.92 | 1.05 | 0.88 | 0.99 |
| 256 | 1.14 | 1.18-1.22 | 0.92-0.95 | 1.14-1.15 |
| 512 | 1.19-1.25 | 1.27-1.31 | 1.25-1.30 | 1.18 |
| 1,024 | 1.14 | 1.20 | 1.26-1.28 | 1.15-1.16 |

At 64 tokens it loses 16 us on the 4,096 x 2,048 weights and gains 14 us on 2,048 x 8,192. Why few threads lose is not known.

## Other times and cache settings for the activation loads (2026-12-24): not shipped

`q8_xmx_verify` gained from alternating its loads. Here the activations already load half a block before the weights, so that swap does not exist. Tried against the
shipped version, same bits, four shapes at 64, 256, 512 and 1,024 tokens:

- Second activation pair moved between the weight loads, behind the first, second or fourth of them: 0.86-1.01x, 0.84-1.01x and 0.81-1.00x. The later, the slower.
- Cache settings of the activation loads: 2 gave 0.69-0.98x, 3 (past L1) 0.64-1.04x, 7 0.89-0.99x, 4 no difference.

## dpasw, 128-byte activation loads, weights a panel earlier (2026-12-25)

A pair of threads covers the same tokens, so `dpasw.8x8` lets it share each activation tile: the even thread gives rows
0..3 (tokens 0..3), the odd thread rows 4..7. The odd thread's activation address is moved 128 bytes on (subgroup id
bit 0), and each thread then needs only 128 of a tile plane's 256 bytes. Weights, float work and `.ze_info` are unchanged.
EU fusion must stay on and the group must have an even number of threads.

New/old GPU time ratio as speed (above 1 is faster than the shipped kernel), `threads_in_pairs` 20 rounds, geometric mean
of 16 shapes (K x N 4096x2048, 2048x8192, 2048x512, 512x2048, each at 64, 256, 512, 1024 tokens). All variants are exact on
`q8_xmx_a16.yaml` and `-live.yaml`, and have no wrong word at the 16 shapes.

| variant | what differs from shipped | speed |
| --- | --- | --- |
| `pair-tiles-dpasw` | `dpasw`, activation loads still 256 bytes | 0.994 |
| `pair-tiles-dpasw-128` | and the mid-block activation loads 128 bytes | **1.048, 1.049** (1.047 with the GPU shared) |
| `pair-tiles-dpasw-128-all` | and the first and loop-end loads 128 bytes; block 0 asks for its own token scales | 1.041 (1.040 shared) |
| `pair-tiles-dpasw-128-wl1` | `-128` and weights L1-uncached | 0.933 |
| `weights-l1-uncached` | weights L1-uncached only | 0.902 |
| `two-panel-weights` | `-128-all` and the next panel's weights requested a panel earlier into a second set | 0.985 |

`pair-tiles-dpasw-128` by shape, mean of its two runs with the GPU to itself:

| K x N | 64 | 256 | 512 | 1024 tokens |
| --- | --- | --- | --- | --- |
| 4096x2048 | 1.000 | 1.078 | 1.084 | 1.102 |
| 2048x8192 | 1.012 | 1.042 | 1.021 | 1.045 |
| 2048x512 | 1.038 | 1.094 | 1.072 | 1.099 |
| 512x2048 | 1.003 | 1.040 | 1.029 | 1.027 |

It is also exact with its buffers across a 4 GiB boundary. Not checked in `zero bench`.

- `two-panel-weights` shows the weight loads are not what the kernel waits for: a panel's time hides them already.
- This GPU has 16 send tokens: IGA rejects `$16`. The two weight sets share `$4..$7` (one set is in flight at a time),
  and the four extra loads fit only after the token scales moved to the top of block 0.

## Shipped (2026-12-25)

`pair-tiles-dpasw-128` is now the kernel in `shaders/`; the one it replaced is `variants/shipped-dpas`. The model gives the old
logits bit for bit at prompts of 1,048 and 2,040 tokens, NVFP4 and f32. It needs EU fusion on and an even number of threads a group.

## At 1,024 tokens the activations are read several times (2026-12-26): not changed

A prompt piece of 1,024 tokens has 8.9 MB of packed activations at 4,096 channels, more than the 8 MB L2, and every block of 512 rows
reads them again. Cases `studio/q8_xmx/bench/a16-k*-n*-m{256,512,1024}.yaml`, shipped kernel, each size timed on its own:

| channels x rows | tokens | time | read from memory | the 1,024 tokens in such slices |
|---|---:|---:|---:|---:|
| 4096 x 2048 (ssm_out, attn_output) | 1,024 | 1.333 ms | 44.9 MB | |
| | 512 | 0.627 ms | 16.7 MB | 1.25 ms, 33 MB |
| | 256 | 0.373 ms | 11.7 MB | 1.49 ms, 47 MB |
| 2048 x 8192 (attn_q) | 1,024 | 2.369 ms | 40.4 MB | |
| | 512 | 1.175 ms | 23.6 MB | 2.35 ms, 47 MB |
| | 256 | 0.677 ms | 19.6 MB | 2.71 ms, 78 MB |

So two slices would help only the 4,096-channel shape: about 6 % of its time and a quarter of its reads, 0.3 % of a prompt. The kernel
takes its token count and packed layout from one `m`, so it needs a token offset (or slices on the grid's third axis) first. The 1,024-token
times are from a different run than the others. Not built.

## `scale-banks` (2026-12-29): shipped, `banks` findings of `asm-check --report`

A thread scales its integer sums by eight row scales in `r101`-`r108`, and 48 of the `mad`s that add them read two registers of one bank.
Rows 0, 2, 4 and 6 now use `r105`, `r107`, `r101` and `r103`, which no sum or converted product of any of the four token tiles shares a
bank with. Collisions 48 to 16, clocks lost 35 to 8 a loop pass; `--renamed`: 0 differ. Same bits (`studio/q8_xmx/tests`), level on the
plain list at the seven `studio/q8_xmx/bench/a16-*` shapes (0.997-1.003). The 16 left pair a sum with a product.

## Tokens in passes of 512 (2026-12-30): `variants/token-passes` shipped

The `passes` finding, and the two slices of the section above, built: a group adds 512 times its index on the grid's third
axis to its first token, so a prompt piece of 1,024 tokens is recorded as 32 x rows x 2 groups
(`prefill_record.cpp`). With one pass the kernel does what it did. The flexible recording still scales the first axis only,
up to 32 groups; a second pass with no live tokens returns at once.

Plain list, same bits: 4,096 x 2,048 at 1,024 tokens 1.327 to 1.271 ms (1.04x), 2,048 x 8,192 2.315 to 2.266 ms
(1.03x). Running the two sizes apart had promised 1.16x for the first. In the model (`zero bench`, NVFP4, old and new in
turns, 3 runs of 3 each, together with the two bank changes of the same day): pp1024 1,029.3 to 1,035.4 t/s (+0.6 %),
pp2048 1,039.7 to 1,043.5 t/s, inside the spread.

Left: `banks` (16, each a sum paired with a product), `shared` (both threads of a pair read their token scales), and two
`pairs` warnings on jumps that take both threads of a pair.

All of the day's changes against `HEAD` (this kernel with its recording, and the bank renames of
`attn_full_prefill_nvfp4`, `gdn_conv_prefill`, `gdn_out_prefill` and `moe_router_batch`), four rounds in turns: pp1024
1,031.2 to 1,035.9 t/s (+0.5 %), pp2048 1,041.1 to 1,042.3 (level). Single runs spread more than that difference.

## `value-registers` and `cached` (2026-12-31): both shipped, `asm-check` findings

Both exact on `studio/q8_xmx/tests/q8_xmx_a16*` and level on the plain list at the `a16-*` shapes, control copy alike.

- `value-registers` (0.996-1.002x): the last of the four values of `r68`-`r75` and of `r92`-`r99` is converted into `r220` and `r221`.
  In `r68` and `r99` it collided with its sum: the 16 `banks` findings of `scale-banks`, to 0. `--renamed`: 0 differ.
- `cached` (0.996-1.003x): `.ca.ca` on the global loads and `.wt.wb` on the stores (`cache`, 1 to 0), and the loop's bound compared from
  `r222`, out of `r2.1`'s bank (`banks` report, 1 to 0).

Left: `shared` 8, two `pairs` warnings (the jumps take both threads of a pair), and two `stall` reports (93 clocks once a thread, 76 a loop
turn: moving next-tile conversions between the `mad`s, not tried).
