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

## How it is measured

- A thread reads `tm0` around 16384 turns of a loop. The variant `wide` runs every body twice; the difference of the two
  kernels is the instructions alone. Subtracting an empty loop does not work: the loop's own branch overlaps the body.
- "Latency": each instruction waits for the one before. "Apart": independent instructions.
- Under load, a group of 128 threads fills one Xe core and a barrier precedes every loop, so all threads of an EU run the
  same instruction. Without it, one thread timed `add` while its neighbours ran `math`.
- An EU serves its threads unevenly: the favoured ones run as if alone. The per-EU column is therefore the slowest
  thread's time, by which all the work is done: an upper bound. It is close for the math instructions (`invm` and `rsqtm`:
  all threads within 7 %) and too coarse to rank the ALU instructions among themselves.
