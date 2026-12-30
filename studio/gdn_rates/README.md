# gdn_rates

The beta and alpha rows of a delta-net layer (64 x 2,048, Q8_0) for prompts, eight tokens a group.

Since 2026-12-24 it reads tiles of eight rows (`studio/q8_xmx_a16/README.md`), with the same bits: 0.97x at 8 tokens, 1.005x at 512, 1.009x at 1,024.
The variant `grf256` reads rows in order and is in `studio/_archive/gdn_rates/`.

## Partial sums by token (2026-12-24): `scattered-sums` replaced

Eight threads split a row's 2,048 channels, and thread `p` then adds up the eight partial sums of token `p`. They lay 512 bytes apart in SLM, so each thread
sent 16 loads. Now each thread writes its rows to `2048 * c + 256 * token + 32 * part`: a token's parts lie side by side, two block loads read them,
one 64-byte store writes the result, and the branch between beta and alpha is a `sel`. Written by hand, same bits and arguments.

| Tokens | 8 | 32 | 64 | 512 | 1,024 |
|---|---:|---:|---:|---:|---:|
| Speed, two runs | 1.006-1.007x | 1.007x | 1.003-1.007x | 1.017x | 1.014x |

The kernel runs in 30 layers, about 3.3 ms of the 1,570 ms that 1,024 tokens take, so this saves about 0.05 ms. Not measured in the model.

## Threads in pairs (2026-12-24): shipped

The kernel had `require_disable_eufusion: true` in `.ze_info`. Without it the same assembly gives the same bits. GPU time a call in us, layers with
their own weights, measured with `studio/moe_iq4xs_joint/timing/threads_in_pairs.cpp` (`ROUNDS KERNEL OLD_DIR NEW_DIR`):

| Tokens | old (`unpaired-threads`) | shipped | speed |
|---|---:|---:|---:|
| 8 | 16.2 | 17.3 | 0.94 |
| 64 | 18.4 | 17.7 | 1.04-1.05 |
| 256 | 43.0 | 38.2 | 1.12 |
| 512 | 75.8 | 69.8 | 1.09 |
| 1,024 | 139.8 | 131.7 | 1.06 |

Pairs are safe: the only jump is the loop. A new jump on something that differs between the two threads of a pair would need the setting back.
Eight tokens lose 1 us a layer, 0.03 ms a pass.

## Decode sweep (2026-12-25): `scattered-sums` ships as `gdn_rates_decode`

The engine picks it at one live token; prompts keep `gdn_rates`, where `scattered-sums` is 0.946x.

Case `bench/decode.yaml` (8 rows of activations, 16 us a call). Same bits. Speed against shipped, two runs of 25 rounds, alone on the GPU. The case calls the
kernel with the same weights every time, so they are cached; the engine reads new ones in every layer.

| Variant | what it changes | speed |
|---|---|---|
| `prefetch-weights` | the 8 steps' weights and scales asked for before the loop | 1.04-1.05 |
| `inline-surfaces` | surface handles in the inline data, no `send.dc0` (`.ze_info` changed) | 0.975-0.98 |
| `scattered-sums` (old kernel, EU fusion off) | | 1.11 |
| `unpaired-threads` | EU fusion off | 1.07-1.09 |

- At one live token the engine records this kernel right behind `dense_q5k_row` with no barrier between them (`prefill_record.cpp`), so it runs in that
  kernel's tail: these differences are not expected to reach the token time. Not checked with `zero bench`.
- `dpasw`: not built. A group's threads read different channels, and one thread already uses each activation tile for both of its row tiles, so a pair that
  shares tiles moves the same bytes. Saving loads needs groups of 32 rows (grid `{2, m/8}`): each thread then does twice the steps, and decode has half the
  threads. For prompts it would halve the activation reads from L3; not tried.
- Not built: a one-token kernel with `dpas.8x1` (at decode the engine packs one row and this kernel computes eight): it would not reach the token time either.

## `banks` (2026-12-30): shipped, `banks` findings of `asm-check --report`

The eight running sums of one tile moved from `r106`-`r113` to `r80`-`r87`: 8 of the 10 collisions were their `mad`s with the matrix
results `r43`-`r50`. `asm-check --renamed`: 0 differ. Same bits (`tests`, `m512`, `1g`), 1 GB 1.002x (0.996-1.004). Left: the two adds of
a load's neighbouring registers after the loop (`r48`/`r49`, `r56`/`r57`); another order of the adds would change bits.
