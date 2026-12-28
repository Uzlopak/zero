# What instructions cost on the Arc 140T

2026-12-26, `arl-h`, 8 lanes, EU clocks (`tm0` counts at the GPU clock: 2.26-2.29 GHz in the runs), median of 5 runs.
`build/opcodes/ze_opcodes_timing [--runs N] [--raw]`, kernel `timing` and its variant `wide`.

| Instruction | Latency, one thread | Apart, one thread | Apart, per EU of 8 threads, at most |
|---|---|---|---|
| `add:f` | 9 | 2.62 | 1.52 |
| `mul:f` | 9 | 2.62 | 1.56 |
| `mad:f` | 11 | 2.62 | 1.38 |
| `mad:f`, BF16 `src1` | 10 | 2.63 | 1.68 |
| `mov` BF16 to FP32 | 9 | 2.62 | 1.69 |
| `add:d` | 9 | 2.62 | 1.19 |
| `add3:d` | 10 | 2.62 | 1.35 |
| `and:ud` | 9 | 2.62 | 1.21 |
| `bfn:ud` | 10 | 2.63 | 1.36 |
| `dp4a:d` | 10 | 2.62 | 1.35 |
| `math.inv` | 18 | 4.00 | 4.18 |
| `math.rsqt` | 18 | 3.97 | 4.21 |
| `math.exp` | 18 | 4.15 | 4.16 |
| `math.invm` | 22 | 23.01 | 5.02 |
| `math.rsqtm` | 22 | 22.00 | 3.96 |
| `madm` | 11 | 2.62 | 1.34 |

- **`invm` and `rsqtm` gain nothing** over `inv` and `rsqt`: 22 clocks of latency for 18, one a thread every 22-23 clocks
  for 4, and per EU 5.0 for 4.2 (`invm`) or about equal (`rsqtm`). They also need `madm` steps before they are a result.
- `madm` costs what `mad` costs.
- `add3`, `bfn` and `dp4a` cost about what a two-operand instruction costs. One `add3` for two `add`s saves an issue and,
  in a chain, 8 clocks.
- A BF16 `src1` of `mad` costs nothing over FP32; no `mov` to FP32 is needed first.
- Not timed: `dpas`, sends, the spliced forms of `forced_pow` and `forced_srnd`.

## Two sources on one register bank

2026-12-28, variants `timing/variants/banks` and `banks-wide`: slots 1-8 read two registers of one bank (`r16`, `r17`;
`r22`, `r23`) or of two (`r16`, `r18`; `r21`, `r23`). Clocks an instruction and EU of the **median** thread, the same in
7 runs:

| Instruction | Two banks | One bank |
|---|---|---|
| `add:f` | 0.48 | 0.82 |
| `sel:f` | 0.40 | 0.85 |
| `add:d` | 0.73 | 0.86 |

Variants `banks-integer` and `banks-integer-wide`, the same pairs in slots 1-10, 7 runs:

| Instruction | Two banks | One bank |
|---|---|---|
| `cmp:f`, writing `f0.0`, `f0.1`, `f1.1` in turns | 0.71 | 1.13 |
| `and:ud` | 0.74 | 0.85 |
| `mul:d` by a word | 0.70 | 0.83 |
| `shl:d` | 0.73 | 0.86 |
| `sel:d` | 0.71 | 0.80 |

With every `cmp` writing `f0.0` it was 1.88 against 2.00: each waited for the flag of the one before (16 clocks one
thread, 15 on two banks), which hid the collision.

Variants `banks-more` and `banks-more-wide`, pairs in slots 1-16, 7 runs. Each pair's loop is new and stands in front
of the slot's base loop, which then runs once:

| Instruction | Two banks | One bank |
|---|---|---|
| `or:ud` | 0.69-0.70 | 0.82 |
| `xor:ud` | 0.70 | 0.83-0.84 |
| `shr:ud` | 0.70 | 0.80-0.81 |
| `asr:d` | 0.69-0.71 | 0.81-0.82 |
| `add3:d` | 0.69 | 0.83 |
| `bfn.0x96:ud` | 0.69-0.70 | 0.83 |
| `dp4a:d` | 0.70 | 0.81 |
| `csel:f` | 0.55 | 0.83 |

Slot 17 is `csel:f` with `r16`, `r18`, `r20`, three of one parity on three banks: 0.41. That is no slower than the mixed
`r16`, `r19`, `r20` of slot 14: sixteen of them took 107 clocks a turn against 110 (one bank: 137). A `mad` loses time
to three of one parity.

The table of this program takes the slowest thread and did not show it: `add:f` came out slower on two banks (1.67
against 1.52). So take `--raw`. To run it, put the two `.bin` of `build/studio/_opcodes/timing/banks*` as
`DIR/timing/base` and `DIR/timing/wide`, and pass `--kernels DIR --runs 1 --raw`; slot `s` costs
(wide median - narrow median) / 64.

## How it is measured

- A thread reads `tm0` around 16384 turns of a loop. The variant `wide` runs every body twice; the difference of the two
  kernels is the instructions alone. Subtracting an empty loop does not work: the loop's own branch overlaps the body.
- "Latency": each instruction waits for the one before. "Apart": independent instructions.
- Under load, a group of 128 threads fills one Xe core and a barrier precedes every loop, so all threads of an EU run the
  same instruction. Without it, one thread timed `add` while its neighbours ran `math`.
- An EU serves its threads unevenly: the favoured ones run as if alone. The per-EU column is therefore the slowest
  thread's time, by which all the work is done: an upper bound. It is close for the math instructions (`invm` and `rsqtm`:
  all threads within 7 %) and too coarse to rank the ALU instructions among themselves.
