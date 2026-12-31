# attn_qsa_prefill_nvfp4

Sparse attention of a prompt slice, from query to gated Q16 tiles. It replaces `attn_qsa_nvfp4` + `attn_merge_q16_compact`, which pass
32 runs of 1,032 bytes a token and head through memory. `key-early` is in `shaders/`: `chunk-threads-tight` that asks for the next key row a little earlier; the prompt path takes it with NVFP4
keys and values for chunks of 8 tokens or more. Not measured with `zero bench` yet.

Written by hand, SIMD8, 256 registers, one token and one key head a group:

1. Keys: a thread takes whole chunks of 64 selected keys for four heads, applies the softmax and stores only the weights. No barrier inside.
2. The highest peak is known now, so every chunk's factor and the total mass are too.
3. Values: a thread adds up sixteen of the 256 channels of all eight heads, in `acc0`-`acc7`, reading its bytes of each row directly.
4. Gate, scale and Q16 tiles.

Over 2,048 keys a run of the old pair holds two chunks and rescales between them; the decay is stored and applied in the same place, so the bits
are the same.

Limits: at most 2,051 keys a token (512 blocks and the tail). `weights` needs 67,584 bytes a token and key head: 34.6 MB for 256 tokens. The
engine's `partials` holds 135 MB. One token alone took 0.55 ms against 0.20 ms: decoding keeps the old kernel.

## Measured (2026-12-24, `check.cpp`, GPU ms, median)

| Tokens at position | Old pair | chunk-threads | chunk-threads-tight |
|---|---:|---:|---:|
| 256 at 2,048 | 8.20 | 4.72 | 4.58 |
| 256 at 3,840 | 7.96 | 4.69 | 4.55 |
| 256 at 7,936 | 8.37 | 4.72 | |
| 128 at 3,840 | 4.38 | 2.48 | |
| 64 at 3,840 | 2.27 | 1.29 | |
| 32 at 3,840 | 1.18 | 0.70 | 0.69 |
| 16 at 3,840 | 0.67 | 0.37 | |
| 8 at 3,840 | 0.39 | 0.28 | |

- Which blocks the tokens pick hardly matters (0, 20 or 100 % picked at random): 4.7 ms each. Real selections were not sampled.
- `-tight` is `tighten_waits.py`: 3 % at 256 tokens. Timed before three waits on moving pointers were put back (see `attn_full_prefill_nvfp4`). No wrong
  result was seen without them. With them, prompts over 2,048 tokens were not repeated many times in the model.
- Bits: all output words equal in 20 cases, and both variants in 48 further runs in fresh processes.

## Pitfall

A `d8u32` load leaves only the low byte of a lane defined. Reading the low 16 bits gave some rows a negative scale; single keys were still right.

## Not tried

Both halves of the heads unpack every key row (two threads a chunk); sharing that needs a barrier a chunk or another split.

## After a review (2026-12-24)

- Not limited by memory: a slice of 256 tokens at position 7,936 touches at most 4.7 MB of cache rows in all, and the time is the same whether its
  tokens pick the same blocks or random ones.
- Loading more than one key row ahead: a copy that loads no further key rows at all takes 4.42-4.44 ms instead of 4.52-4.59, so 2-3 % is the most
  it could give. Measured, median of three processes, ms:

  | 256 tokens at | chunk-threads-tight (one ahead) | key-early | key-two-ahead |
  |---|---:|---:|---:|
  | 2,048 | 4.57 | 4.56 | 4.58 |
  | 7,936 | 4.51 | 4.44 | 4.52 |
  | 3,840 (32 tokens) | 0.68 | 0.68 | 0.68 |

  `key-early` asks for the next row before unpacking the current one, `key-two-ahead` also holds a second row. Same bits. Two rows gain
  nothing: the next row has already arrived when it is needed. Four rows do not fit beside the query.
- No `sync.allwr` before the end message: stores return nothing to wait for; `sync.allrd` covers their registers.
- A group is 16 threads, so four groups fill a core, not eight.
- `key-early` against `chunk-threads-tight`, twelve processes each in alternating order, mean ms: 4.528 / 4.540 (2,048), 4.540 / 4.543 (3,840),
  4.475 / 4.493 (7,936), 1.241 / 1.249 (64 tokens at 3,840). 0.1-0.6 % for no extra work, so it ships.

## Before tokens select (2026-12-24, `early.cpp`)

`qsa_select` lists every position for a token that sees at most 512 blocks, and never reads the scores there. With such a list the kernel gives the
bits of dense attention. ms with `qsa_select` against today's path (`attn_full_prefill_nvfp4` from 32 tokens on, else `attn_g8_nvfp4` + merge):

| Tokens | at 0 | at 256 | at 576 | at 1,024 | at 1,296 | at 1,968 |
|---:|---:|---:|---:|---:|---:|---:|
| 8 | 0.049 / 0.042 | 0.125 / 0.115 | 0.247 / 0.138 | 0.293 / 0.150 | 0.356 / 0.223 | 0.513 / 0.267 |
| 16 | 0.068 / 0.049 | 0.193 / 0.134 | 0.358 / 0.164 | 0.567 / 0.214 | 0.706 / 0.309 | 1.052 / 0.382 |
| 32 | 0.052 / 0.073 | 0.238 / 0.269 | 0.449 / 0.345 | 0.743 / 0.439 | 0.921 / 0.649 | 1.361 / 0.765 |
| 48 | 0.072 / 0.117 | 0.243 / 0.362 | 0.488 / 0.486 | 0.792 / 0.655 | 0.976 / 0.907 | 1.428 / 1.103 |
| 64 | 0.089 / 0.168 | 0.274 / 0.468 | 0.527 / 0.632 | 0.848 / 0.868 | 1.040 / 1.221 | 1.341 / 1.330 |
| 80 | 0.117 / 0.229 | 0.359 / 0.578 | 0.591 / 0.730 | 0.956 / 1.076 | 1.162 / 1.411 | 1.559 / 1.625 |

So the engine takes the list up to 16 tokens anywhere, and up to 48 from position 12 x tokens on (`qwen4_attn_qsa_early`). A first rule, tokens^2 / 4 up
to 72 tokens, came from single runs without `qsa_select` and lost up to 15 % at 64 tokens. Known loss: 8 tokens at 144, 0.015 ms.

Why, before tokens select (both kernels then do the same sums over the same keys):

- Threads. The full kernel starts 4 threads a token, the sparse one 32; the GPU holds 512. At position 1,700 the full kernel takes 1.09 ms for 8 tokens
  and 1.21 for 64, the sparse one 0.24 for 8, 0.33 for 16 and 1.16 for 64.
- Rows. With the GPU full, eight tokens sharing each row win: 3.39 against 4.33 ms for 256 tokens.
- Position. A sparse group scores 1,024 keys in one round of its threads and needs a second one beyond: 64 tokens take 0.73 ms at 1,008 and 1.02 at 1,152.

Once tokens select there is no choice: only the sparse kernel computes that result. Its time stays level (64 tokens: 1.23-1.26 ms from 2,048 to 7,936).

## `banks` (2026-12-29): shipped, `banks` and `bfn` findings of `asm-check --report`

The softmax's last max step runs as three 8-lane `sel`s, the value-peak reduction loads its two halves into separate registers, the mass, the
peak and the output scales moved to registers that share no bank with what they meet, and two `and`s are one `bfn`. Speed findings 16 to 5.
Same words as the old pair in eight shapes (`check.cpp`, 48 runs), times overlap the shipped kernel's (they vary by 15 % between runs here).

Left: `r228`/`r229` in the total's chain (a copy would cost more than it saves), `r236` with `r172`/`r173` in the first value loop, both
shared loads and both latency findings. **`--map` and `--renamed` do not see registers read through `a0`:** moving the chunk factors to
`r96`/`r97`, shown as free, overwrote value rows read through `a0.8` and every output word was wrong.

2026-12-30: the factors now load into `r192`/`r193`, which no `a0` range reaches, so `r172`/`r173` are clear too (shipped; `factors-bank-0/`).
Every output word equals the old pair's in eight shapes (`check.cpp`), and three timed shapes are level with the kernel before it.
Only `r228`/`r229` is left.

## `one-scale-multiply` (2026-12-31): shipped

The key loop multiplied every unpacked register twice in FP16: by 2^14, then by its scale. The 2^14 now goes into the scale when it
is prepared (at most 448 * 2^6, so no overflow), which leaves one multiply a code, 16 instructions a key row fewer. The key values come
out 2^8 too small, and each thread multiplies its query by 2^8 once: every FP32 product, and so every sum, is the same.

Same words as the old pair (`check.cpp`: 2,048-2,303, 3,840-3,903, 7,936-7,943, 2,048-2,064, 600-631; its cache rows draw every code
and every scale byte 0-126). ms against the kernel before, 30 rounds, three times in turns: 4.48 to 4.39 at 256 tokens (2,048 and 7,936,
1.02x), 256 tokens at 600 2.16-2.39 to 2.04-2.05. 64 tokens 1.23 to 1.21 (runs spread to 1.48); 8 tokens level (ten runs each, beside an
unchanged copy). ctest 599/599. Not run: `zero bench`.

`one-scale-multiply-values` does the same in the value pass (weights times 2^8, 32 multiplies a chunk, for 8 fewer a turn of eight rows).
Same words, level with `one-scale-multiply` in time (4.39 ms at 256 tokens; at 8 and 16 tokens within an unchanged copy's spread).
Shipped for the arithmetic it saves, 32 instructions for every 64 keys a thread adds up, which counts when the GPU is throttled.

Of the other NVFP4 attention kernels only `attn_full_prefill_nvfp4` unpacks this way (shipped there, level in time). `attn_g8*` and `attn_qsa*`
multiply by 2^126 and then by the scale, in FP32. Merged since in the four text kernels and the two
`vision_attn_*_rows8_nvfp4` (shipped, each in its own `studio/` folder).
