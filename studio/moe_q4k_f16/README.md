# moe_q4k_f16

Expert down projection of a prompt (512 to 2,048 channels, 256 experts, 8 per token), once per layer. Two adjacent 1,024-token pieces share one call,
so it also runs with 2,048 tokens.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the assembly is unchanged and the bits are the same. GPU time a layer in us,
6 layers in a row with their own weights and the expert lists of a real 528-token prompt, scaled (`timing/layers.cpp`, `timing/routes.txt`); an
unchanged copy gave 0.986-1.013:

| tokens | old (`unpaired-threads`) | shipped | speed | shipped, GB/s |
|---:|---:|---:|---:|---:|
| 8 | 437 | 429 | 1.02 | 66 |
| 32 | 912 | 909 | 1.00 | 68 |
| 128 | 1,393 | 1,384 | 1.01 | 69 |
| 256 | 1,707 | 1,660 | 1.03 | 69 |
| 512 | 2,235 | 2,082 | 1.07 | 67 |
| 1,024 | 3,283 | 2,829 | 1.16-1.17 | 63 |
| 2,048 | 5,517 | 4,467 | 1.23-1.26 | 57 |

Why: with the setting on, the arithmetic ran at about half speed. A copy without any memory work took 4.8 ms at 2,048 tokens, and 2.5 ms with pairs.
Up to 256 tokens the weights set the pace, so little changes there.

Pairs are safe here: every jump depends on the expert, its list length, the X group or the step, which are the same for all eight threads of a group.
A new jump on something that differs between threads would need the setting back.

## Tried, not shipped

| variant | result |
|---|---|
| `write-back-stores` (cache setting 7 on the output) | 1.7-2 % faster at 2,048 tokens, 0.3 % at 1,024, nothing below; about 0.1 % of a prompt |
| `compacted` (31 to 26 KB of code) | 0.6-1.5 % faster with the old setting, nothing with pairs |
| `prefetch-next-panel` (the next step pair's weights) | 0.985-1.006 with the old setting, 0.995-1.000 with pairs |
| `dpasw` (a pair shares each token tile, each thread loads half; 2026-12-25) | 0.993-1.010 at 8 to 2,048 tokens, same bits |
| other cache settings of loads and stores | 0.98-1.01; stores 1 up to 19 % slower, weight loads 5 2.6 times slower |

With pairs, memory sets the pace: copies without the FP32 updates, the ones product or the weight unpacking are only 0-2 % faster. The room left is
about 10 % at 1,024 tokens and 17 % at 2,048 (limit 69.5 GB/s).

The `1g` case (two entries an expert, 3,584 channels) matches no engine shape. Use `timing/layers.cpp`.

2026-12-25: `q8_xmx_a16` got 1.05x from `dpasw` once its activation loads were halved too (`pair-tiles-dpasw-128`). The `dpasw` variant here already halves
all of them (eight messages of 128 bytes, no 256-byte activation load left), so that result does not carry over. Not timed again.

## The FP16 bias subtraction at 16 lanes (2026-12-26): shipped

`add (8|M0)` on `:hf` fills half a register, so each weight register took two of them. One `(W) add (16|M0)` does both (the PRM
gives an EU twice as many FP16 lanes a clock as FP32 lanes): 256 adds became 128. The kernel stays SIMD8. The one before is
`variants/shipped-8-lane-add`.

Same bits in the test cases. Against the old kernel: the small case, weights in the cache, 1.098-1.108x (0.042-0.043 to 0.038-0.039 ms); the 1 GB case, at the memory limit, 0.999-1.004x (15.4-16.3 ms, five runs). Not soaked in the model.
