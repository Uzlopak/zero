# pack_decode

One dispatch for the two packs of a decode token's expert input: `q16_pack` (flags 5) into the INT16 tiles and
`f16_pack` (flags 0) into the FP16 tiles, which read the same 2048 floats. New kernel, hand-written; `check.cpp`
compares both outputs with the shipped pair and times 30 layers of each.

## Variants

| variant | what |
|---|---|
| row0 | the one to ship: tiles laid out for `m` rows as the engine packs them (8 at one token), row 0 and its scale written |
| v1 | first try, wrong for the engine: tiles laid out for m = 1; takes no `m`, so the current check cannot run it |

`q16_pack` at `m = 8` also packs row 1, a stale row that `q8_xmx_row` (the tiles' only reader at one token) never
reads; `row0` leaves those words as they were. The check holds it to that.

## Layout

Grid x = blocks / 16 (4 at 2048), 128 work-items = 16 threads; a thread takes one block of 32 values: one gather of
128 bytes, the block's scale, four stores (16 dwords of FP16, the scale, 8 of high bytes and 8 of low). The arguments
fill the 32 bytes of inline data, so there is no cross-thread load and there are no local IDs. 64-bit pointers.

The scale is the maximum of the 32 magnitudes reduced in `q16_pack`'s order (per lane, then lanes 4, 2 and 1 apart),
which also fixes which NaN survives a block of NaNs.

## Host change (not made: `src/` is not this package's)

`src/runner/prefill_record.cpp`, the `direct` branch of the MoE (`live == 1`, layers above 0, 512 experts):

```
ZERO_CHECK(pack(buffer("mixed"),buffer("mixed"),hidden,5,false));
ZERO_CHECK(add("f16_pack",{hidden/256,1,1},128,
    {buffer("mixed"),buffer("mixed"),buffer("x16_tiles"),buffer("x16lo"),u(0)}));
```

becomes, when `kernels_.contains("pack_decode")`:

```
ZERO_CHECK(add("pack_decode",{hidden/512,1,1},128,{buffer("mixed"),tiles,buffer("x16_tiles"),u(hidden/32),u(m)}));
```

`tiles` is the `wide16` buffer `pack` writes. It needs `hidden % 512 == 0` and `m` below 65536. `x16lo` is written by
neither (flags 0). Plus the kernel's entry wherever the engine lists the kernels it loads.

## Results (2026-12-25)

`row0`: row 0 of the tiles, its scale and all FP16 words bit identical to the shipped pair in 9 cases (noise;
magnitudes over 2^60 with zero blocks, signed zeros, denormals, huge values, infinities, NaNs with payloads; zeros);
every other word of the tiles untouched.

30 layers in one batch, ms, all runs alone. Wall is the median of 200 alternated unprofiled runs, GPU of 30 profiled:

| variant | run | old pair wall | pack_decode wall | old pair GPU | pack_decode GPU |
|---|---|---|---|---|---|
| row0 | 1 | 0.094 | 0.047 | 0.186 | 0.083 |
| row0 | 2 | 0.091 | 0.047 | 0.201 | 0.091 |
| row0 | 3 | 0.091 | 0.047 | 0.205 | 0.092 |
| v1 (m = 1) | 1 | 0.091 | 0.048 | 0.196 | 0.084 |
| v1 (m = 1) | 2 | 0.082 | 0.040 | 0.167 | 0.071 |
| v1 (m = 1) | 3 | 0.091 | 0.048 | 0.196 | 0.084 |

`row0` saves 0.044 to 0.047 ms of wall a token, about 0.1 % of a decode token. Not measured with `zero bench`.

Found on the way: a `:d` source narrows into byte 0 or 1 of a dword, not byte 2 or 3; `mov (8) r.2<4>:b r:d`
assembles and writes elsewhere.

## Shipped (2026-12-25)

`variants/row0` is `shaders/qwen4/dense/pack_decode`, used in the one-token expert path for both projections. `ctest` covers it:
`src/layers/pack_decode_test.cpp`. The model gives the old logits bit for bit (`build/decode-tune/ab/soak.cpp`).

## `bank-free` (2026-12-31): shipped, level

The five bank collisions of the reduction are gone, same bits: the first `sel` pairs `r10` with `r12` and `r11` with `r13` (the last value taken stays
`r13`'s), and three temporaries take registers of other banks. `check` gives the same 9 cases and 0.047 ms for 30 layers, old and new.

Left: `lanes` (the gather of the block's values, once a thread).
