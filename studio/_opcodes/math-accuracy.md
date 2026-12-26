# Accuracy of the FP32 math instructions on the Arc 140T

Measured 2026-12-26 on `arl-h` with `ze_opcodes_sweep` (kernel `math_sweep`): every one of the 2^32 FP32 bit patterns as
`x`, against the value computed in double precision on the CPU. The second operand `y` of the two-operand forms is random
bits. Kernels run SIMD8, rounding to nearest even, denormals kept (`cr0` bits `0x4C0`, as the shipped kernels set them).
The run takes about three minutes.

**Correctly rounded** means the same 32 bits as the exact value rounded to FP32. **ulp** is the FP32 spacing at the exact
value.

## Ordinary inputs

`x` (and `y`) with magnitude from 2^-64 to 2^64, result not denormal.

| Form | Correctly rounded | Largest error | Note |
|---|---:|---:|---|
| `math.exp` (2^x) | 91.14 % | 2.12 ulp | |
| `math.log` (log2) | 99.48 % | 55.7 ulp | worst next to 1 (x = 1.00271), where the value is near 0 |
| `math.sqt` | 91.83 % | 0.89 ulp | |
| `math.rsqt` | 90.37 % | 0.98 ulp | |
| `math.inv` | 89.05 % | 0.99 ulp | |
| Xe2 division (`invm` + 7 `madm`) | all of 1,073,599,226 | 0 | random pairs, not every pair |
| Xe2 square root (`rsqtm` + 7 `madm`) | all of 1,073,741,824 | 0 | every positive value of the range |

`math.sqt`, `rsqt` and `inv` stay under 1 ulp but are not correctly rounded in about one case in ten.

## `math.sin` and `math.cos`

Near their zeros an error in ulp says little, so the difference itself counts.

| Argument | Largest `\|got - exact\|` |
|---|---|
| `\|x\|` up to 2^16 (65536) | 3.44e-05, about 15 bits |
| above 2^16 | up to 2: the result is unrelated to the argument |

`sin` of a tiny argument returns 0 (seen at x = 2^-25), an error of 3e-08.

**Reduce a larger argument before the instruction.** The RoPE kernels (`attn_prep` and its variants, and
`dflash2_heads_ze`) pass position times frequency straight in. With a first frequency of 1, positions above 65536 should
get wrong rotations. This is read from the assembly and has not been reproduced in the engine.

## Xe2's division and square root, forced onto this GPU

The sequences Intel's compiler emits for Xe2 with `-cl-fp32-correctly-rounded-divide-sqrt`, transcribed to SIMD8
(`xe2_divide/`). For `arl-h` the same compiler uses `math.inv` and integer work instead, and the vISA tables list `invm`
and `rsqtm` for Gen9 only.

- `invm a b` approximates **1/a** here. Xe2's compiler treats the second operand as the divisor, so the operands have to
  be swapped. Transcribed as written, the division is wrong.
- On Xe2 a flag from `invm` / `rsqtm` marks the lanes with a special result. **Here it was never set** (4.3e9 lanes), so
  those lanes are refined like the others and come out wrong.

| Inputs | Division, correctly rounded | Square root, correctly rounded |
|---|---:|---:|
| ordinary | all | all |
| a denormal input or result | 96.68 % | 90.32 % |
| zero, infinity, NaN | 99.99998 % (random `y`; 31.3 % on the grid of special pairs) | all but `x = 0` (4 cases) |
| negative | | none: a number where NaN is due |
| beyond 2^±64 | 79.39 % | 99.83 % |

So this is correct rounding for ordinary values only, not an IEEE division or square root. Speed has not been measured.

## The same with documented instructions only

Controls over all 2^32 patterns (`math_sweep` variants):

- `plain-mad`: `invm` / `rsqtm` as before, but the ordinary `mad` in place of `madm`. Every class gives the same share as
  with `madm`. The extra bits of the `mme` accumulators are not what rounds these results correctly: `mad` is fused, and
  that is enough.
- `inv-mad`: `math.inv` / `math.rsqt` for the first approximation, then seven `mad`. No undocumented instruction is left.

| Inputs, `inv-mad` | Division, correctly rounded | Square root, correctly rounded |
|---|---:|---:|
| ordinary | all | all |
| a denormal input or result | 97.76 %, at most 2.2 ulp | 90.32 % |
| zero, infinity, NaN | 99.99998 % (random `y`) | all but `x = 0` (3 cases) |
| negative | | all (NaN) |
| beyond 2^±64 | 80.02 %, at most 1.24 ulp where a number comes out | 99.83 % |

`inv-mad` is nowhere worse than Xe2's sequence, and better for negative roots and in the size of the errors of the
quotient. Zero, infinity and overflow still need their own handling. Speed has not been measured.

## `invm` and `rsqtm` alone

- `invm` gives 1/a to within 1 ulp on ordinary inputs; denormal results come out as 0.
- `rsqtm` gives the values of `rsqt`, but a number instead of NaN for a negative input.

## `pow()` as the compiler builds it

This chip has no `pow` instruction (the math function ends with Gen11). `tool/pow.cl` through `ocloc compile`, 2^24 pairs
a row with a positive base and a normal result, against `std::pow` in double: the largest error, in ulp and in percent of
the value. Run: `build/ze_opcodes_pow`.

| Inputs | `pow`, default flags | `native_powr`, `exp2(y*log2(x))`, or any form with `-cl-fast-relaxed-math` |
|---|---|---|
| x in 2^-16..2^16, y in -4..4 | 3.6 ulp, 0.00003 % | 43 ulp, 0.0003 % |
| any x, any result | 4.8 ulp, 0.00004 % | 4,900 ulp, 0.034 % |
| x in 1 +- 2^-8, any result | 5 ulp, 0.00004 % | 5,000 ulp, 0.030 % |
| y = 10 | 4.2 ulp, 0.00004 % | 101 ulp, 0.0006 % |

- By default the compiler does **not** use `math.log` and `math.exp` for `pow` and `powr`: it computes them with `mad` and
  `mul` sequences. `powr` stays within 2.8 ulp.
- With fast math (and for the native forms) it is `math.log`, `mul`, `math.exp`.
- Negative bases, zeros, infinities, NaN and results outside the normal range were not tested.

## Reproduce

```sh
STUDIO_KERNEL=_opcodes scripts/studio_build.sh
cmake -S . -B build -DZERO_STUDIO=ON && cmake --build build --parallel 4 --target ze_opcodes_sweep ze_opcodes_pow
build/ze_opcodes_sweep                    # [--step N] takes every N-th pattern; nothing else on the GPU
```

## The sin/cos limit

From a later run over every 17th pattern (`--step 17`), with the ranges split at 2^16, 2^17 and 2^20. Columns: function,
inputs, count, share correctly rounded, count over 1 ulp, largest ulp with its input and result, largest difference.

```
sin  |x|<=2^16   141125994   4.545005  131250474  1.678e+07 x=33000000 got=00000000; off by 3.44e-05 at x=472ee142
sin  |x|<=2^17      986895   0.012869     986610   3.08e+11 x=c7f58446 got=bf0f6e2d; off by 2 at x=47d849c9
sin  |x|<=2^20     2960685   0.000101    2960682  1.276e+13 x=c94d246f got=beb9afa4; off by 2 at x=c86622ae
cos  |x|<=2^16   141125994  85.902433   15525149  1.349e+07 x=45b6f2dd got=80000000; off by 3.44e-05 at x=bc07edf8
cos  |x|<=2^17      986895   0.013173     986602  1.099e+12 x=47e8638e got=bf7fdd8d; off by 2 at x=47e1ff92
cos  |x|<=2^20     2960685   0.000101    2960681  1.099e+12 x=4900d877 got=bf7ffb2d; off by 2 at x=c8a341c9
```

## The full report

The run over all 2^32 patterns. `x=`, `y=` and `got=` are FP32 bit patterns of the worst input and its result. "wrong
kind" counts NaN or infinity where a number is due, or the reverse, with one example. This run still split `sin` and `cos`
at pi, 100 and 65536.

```
Every x (y random)
function    inputs                count   rounded %     > 1 ulp    max ulp worst input; wrong kind (count, example)
exp         moderate         2121637889   91.143512    32261117      2.124 x=be300747 got=3f633e6d
exp         denormal           42622973   99.955651           0     0.8003 x=c2fcd3e0 got=006014c6
exp         zero/inf/nan       16777218  100.000000           0          0
exp         extreme          2113929216  100.000000           0          0
log         moderate         1073741824   99.480163      822293       55.7 x=3f8058d7 got=3b7ffdd9
log         denormal            8388607   99.959397           0     0.5052 x=00407fe8 got=c2fdfa42
log         zero/inf/nan       16777218  100.000000           0          0
log         negative         2139095039  100.000000           0          0
log         extreme          1056964608   99.955356           0     0.5057 x=0080fb19 got=c2fbfa5d
sqt         moderate         1073741824   91.825277           0     0.8919 x=1fd2ff8f got=2fa45726
sqt         denormal            8388607   91.786026           0     0.8885 x=000d2fd9 got=1f24565f
sqt         zero/inf/nan       16777218  100.000000           0          0
sqt         negative         2139095039  100.000000           0          0
sqt         extreme          1056964608   91.825277           0     0.8919 x=00d2ff8f got=20245726
rsqt        moderate         1073741824   90.374076           0     0.9768 x=1f96f8a7 got=4f6bb880
rsqt        denormal            8388607   90.323542           0     0.9762 x=0025bf5a got=5f6bb4ca
rsqt        zero/inf/nan       16777218  100.000000           0          0
rsqt        negative         2139095039  100.000000           0          0
rsqt        extreme          1056964608   90.374076           0     0.9768 x=0096f8a7 got=5eebb880
inv         moderate         2147483648   89.045358           0     0.9946 x=1ffeff80 got=5f0080c2
inv         denormal           50331644   94.512959           0     0.9946 x=003fbfe0 got=7f0080c2
inv         zero/inf/nan       16777218  100.000000           0          0
inv         extreme          2080374786   89.045358           0     0.9946 x=00feff80 got=7e0080c2
sin         |x|<=pi          2157060024    1.591840  2105138274  1.678e+07 x=33000000 got=00000000; off by 3.44e-05 at x=3fc80000
sin         |x|<=100           83746890   44.500509    27331586  1.343e+07 x=4116cbe4 got=80000000; off by 3.44e-05 at x=418a4be4
sin         |x|<=65536        158334976   23.630895    98770096  1.653e+07 x=47027c8e got=00000000; off by 3.44e-05 at x=4774d456
sin         larger           1879048190    0.000167  1879042164  4.095e+15 x=6ff9be45 got=3f68c7b7; off by 2 at x=7c83a708
sin         inf/nan            16777216  100.000000           0          0
cos         |x|<=pi          2157060024   91.822505   142838206   1.23e+07 x=3fc90fdb got=80000000; off by 3.44e-05 at x=3c07edff
cos         |x|<=100           83746890   50.998830    22482200  1.343e+07 x=4096cbe4 got=00000000; off by 3.44e-05 at x=414931d6
cos         |x|<=65536        158334976   23.725558    98615400  1.653e+07 x=46827c8e got=00000000; off by 3.44e-05 at x=46e35921
cos         larger           1879048190    0.000157  1879042344  7.669e+15 x=6f79be45 got=bf59f74f; off by 2 at x=543146a6
cos         inf/nan            16777216  100.000000           0          0
rsqtm       moderate         1073741824   90.374076           0     0.9768 x=1f96f8a7 got=4f6bb880
rsqtm       denormal            8388607   90.323542           0     0.9762 x=0025bf5a got=5f6bb4ca
rsqtm       zero/inf/nan       16777218   99.999982           1  3.869e+25 x=7f800000 got=1f800000; 2, x=80000000
rsqtm       negative         2139095039    0.000000           0          0; 2139095039, x=80000001
rsqtm       extreme          1056964608   90.374076           0     0.9768 x=0096f8a7 got=5eebb880
invm        moderate         1073730261   89.045158           0     0.9946 x=207eff80 y=bdb64153 got=5e8080c2
invm        denormal           66649267   45.075884    33423872  4.194e+06 x=7f000000 y=946e1fec got=00000000
invm        zero/inf/nan       33488702   94.189888      130558  4.194e+06 x=feffff62 y=7fc81cae got=8000004f; 2, x=00000000 y=d85d1d83
invm        extreme          3121099066   89.045399           0     0.9946 x=00feff80 y=09cd3147 got=7e0080c2
x/y         moderate         1073599226  100.000000           0          0
x/y         denormal          570224605   96.683113     2718244  8.388e+06 x=404c6c13 y=ff4c6d3d got=00000000; 10418286, x=000007f1 y=0000aafc
x/y         zero/inf/nan       33488702   99.999979           0          0; 6, x=3741673c y=00000000
x/y         extreme          2617654763   79.392350    16330829  1.678e+07 x=f0c39508 y=ff43950b got=00000000; 520214285, x=40800684 y=00800625
sqrt macro  moderate         1073741824  100.000000           0          0
sqrt macro  denormal            8388607   90.317153           0     0.7494 x=0031c2fd got=1f9f9e43
sqrt macro  zero/inf/nan       16777218   99.999976           0          0; 4, x=00000000
sqrt macro  negative         2139095039    0.000000           0          0; 2139095039, x=80000001
sqrt macro  extreme          1056964608   99.825556           0     0.7492 x=00802a5b got=2000152b
invm(x,y) flagged 0 lanes, in 0 of them it wrote y/x

Special values in x and y
function    inputs                count   rounded %     > 1 ulp    max ulp worst input; wrong kind (count, example)
invm        moderate                 36   83.333333           0     0.5714 x=40e00000 y=3f800000 got=3e124924
invm        denormal                121   69.421488          34  2.097e+06 x=7f7fffff y=00800000 got=00000000
invm        zero/inf/nan            195   69.743590          10  2.097e+06 x=7f7fffff y=00000000 got=00000000; 44, x=00000000 y=00000000
invm        extreme                 132   93.939394           0     0.5714 x=40e00000 y=00800000 got=3e124924
x/y         moderate                 36  100.000000           0          0
x/y         denormal                125   45.600000          10  6.291e+06 x=c0400000 y=7f7fffff got=00000000; 51, x=00800000 y=00000001
x/y         zero/inf/nan            195   31.282051           0          0; 120, x=00000000 y=00000000
x/y         extreme                 128   76.562500          10  1.468e+07 x=40e00000 y=7f7fffff got=00000000; 20, x=7f7fffff y=00800000
invm(x,y) flagged 0 lanes, in 0 of them it wrote y/x
```
