# gdn_conv_decode

One dispatch for a layer's delta net at one token: `conv` (the causal convolution and the Q/K normalization) and
`gdn_decode` (gates, state update, output deltas). Outputs are those of the pair: `mixed`, `history`, `delta`, `state`,
bit for bit (`check.cpp`, which also times 30 layers of each).

`variants/fused`: hand-written from the `gdn_decode` dump, with the conv stage in front. `variants/prefetch`: `fused`
plus a prefetch of the four state rows of a thread into the L3 before the conv. `variants/debug`: `fused` with
a store of the 32 half sums, the totals and the roots behind `mixed`, for tracing a bit difference.

## Layout

Grid (16, 1, 1) = key head kh, 512 work-items = 64 SIMD8 threads, 4 KB SLM, one barrier.

- Conv, thread t: block b = t / 16 (Q of head kh, K of head 16 + kh, V of heads 32 + kh and 48 + kh), channels
  8 (t % 16) to 8 (t % 16) + 7. It writes the unnormalized mixed values to SLM, and for Q and K the pairwise sum of its
  8 squares (half of the shipped subgroup's sum of 16). After the barrier every thread adds the two halves of each
  sum of 16 and then the eight sums onto epsilon, in the shipped order.
- GDN, thread t: value head kh + 16 (t / 32), rows 4 (t % 32) to 4 (t % 32) + 3: the shipped `gdn_decode` thread, with
  q, k and the four values read from SLM; q and k are multiplied by their head's inverse root there, the one rounded
  product `conv` stores.

So a layer's `mixed` is not read back from memory, and q and k are each loaded by one thread group instead of through
the L3.

## Host change (not made: `src/` is not this package's)

`src/runner/prefill_record.cpp`, the delta net when `!pending`, not half, `width == 1`, `heads == 64`,
`2 * key_heads == 32` and `vh == 32`: instead of `add("conv", ...)` and `add("gdn_decode", ...)`,

```
ZERO_CHECK(add("gdn_conv_decode",{16,1,1},512,{*input,*dt,*a,buffer("delta"),*memory,*alpha,buffer("beta"),chunk,
    *conv,*mixed,*history}));
```

The step buffer must hold tokens 0 or 1 at word 1 (as `gdn_decode` needs already) and epsilon at word 2.

## Results (2026-12-25): bits match, no speed gain; not worth shipping

`check.cpp`, noise, zeros, NaN and infinities, large values and no token, four tokens each: `mixed`, `history`,
`delta` and `state` bit identical in `fused` and `prefetch`.

30 layers in one batch, ms, all runs alone. Wall is the median of 60 alternated unprofiled runs, GPU the median of 30
profiled runs. Two runs each:

| variant | old pair wall | fused wall | old pair GPU | fused GPU |
|---|---|---|---|---|
| fused | 2.064, 1.992 | 2.066, 1.998 | 2.136, 2.078 | 2.072, 2.037 |
| prefetch (state rows prefetched into L3 while conv runs) | 2.032, 1.999 | 2.020, 1.993 | 2.150, 2.086 | 2.105, 2.030 |

About 2 % less profiled GPU time and nothing unprofiled. A layer moves some 4.5 MB (the 2 MB state read and written)
in about 67 us, close to the streaming limit, so the launch and barrier this removes do not show. No `zero bench`.

What the first build got wrong: it added pairs with `add (8) r84.0<2;1,0>:f r84.1<2;1,0>:f` and split them with
`mov :f` over `<2;1,0>`. The float pipe cannot move a value to another lane's place; it assembles without a warning and
gives wrong sums (Q and K norms 1.07 and 1.46). The moves are `:ud`, as the compiler's are.
