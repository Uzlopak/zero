# conv

The causal convolution over QKV before every DeltaNet: 64 heads of 128 channels, the first 32 (Q and K) L2 normalized, one dispatch in each of the
DeltaNet layers, for 1 token (decode), 1-8 (MTP) and up to 1,024 (prompts).

Ships `norm-behind-next` (2026-12-29, below). Before it shipped `block-messages` (2026-12-24), and before that `lane-addresses`.

## Results (2026-12-24)

GPU time a layer in us, 30 layers in a row with their own taps and history (`timing/layers.cpp`); an unchanged copy gave 0.997-1.003, once 0.985 at 1024.
The studio resets the buffers before each run, which leaves the caches cold: one token takes 40 us there and 8 here.

| tokens | lane-addresses | **block-messages** | block-messages-simd8 | token-ranges |
|---|---|---|---|---|
| 1 | 8.3 | 8.1 (1.02-1.03) | 1.02 | 0.83 |
| 2 | 9.5 | 9.0 (1.05) | 1.05 | 0.83 |
| 3 | 10.7 | 10.0 (1.06-1.07) | 1.06 | 0.83 |
| 4 | 11.9 | 11.0 (1.08) | 1.07 | 0.84 |
| 8 | 16.3 | 14.6 (1.12) | 1.11 | 0.96 |
| 64 | 80 | 66 (1.20) | 1.20 | 1.10 |
| 256 | 270-287 | 251-258 (1.09-1.13) | 1.12 | 1.06 |
| 512 | 534 | 492 (1.08-1.09) | 1.05-1.06 | - |
| 1024 | 1073 | 1005 (1.06-1.07) | 0.99-1.01 | 0.98 |

- `block-messages`: x and y as whole 64-byte lines through scalar pointers instead of a 64-bit address a lane, the next token's x loads as soon as the
  window has moved on, no local ids, plain jumps. 1,024 tokens run at 67 GB/s, close to the limit of 69.5.
- `block-messages-simd8`: 16 threads of 8 channels, half a line a message. Level up to 256 tokens, 3-6 % behind at 512 and 1,024.
- `token-ranges`: a thread takes all 128 channels of a head for a range of tokens, so it needs no barrier and no shared memory. Short runs wait for one
  long chain of loads instead of eight short ones.
- `grf256`: 256 registers for `lane-addresses`, 0.99 in `bench/1g`.

Not worth a variant, on top of `block-messages`:

- Four tokens a barrier: the barrier costs nothing that could be saved. Without normalized heads, so without any barrier, 64 tokens take 66.0 us against 66.5.
  The same for `block-messages-simd8` with its 16 threads: 1,068 us without a barrier and 1,067 with one at 1,024 tokens.
- `{Compacted}` on all 27 of 138 instructions that allow it: 2,208 to 1,992 bytes, same bits, 0.997-1.003 at every size in three runs.
- Cache hints. y past the caches (setting 1): 0.86 at 1 token, 0.30 at 1,024. y with setting 6: 0.97-1.01. x with setting 1: 0.99-1.02.
  History past the caches: 0.85 at 1 token, 1.00 from 64 on, unlike the DeltaNet states.

## On the plain list (2026-12-29): the times above overstate everything that fits the L2

`timing/layers.cpp` used the timed list, whose event after each dispatch writes the caches back. With `PLAIN=1` it times the plain list, as the
engine records it. us a layer:

| tokens | 1 | 8 | 64 | 256 | 1024 |
|---|---:|---:|---:|---:|---:|
| timed list | 8.3 | 14.5 | 66 | 253 | 1030 |
| plain list | 6.0 | 7.5 | 24 | 255 | 1050 |

What limits it, by probes (`probes/`, wrong results), speed against shipped:

| tokens | 1 | 8 | 64 | 256 | 1024 |
|---|---:|---:|---:|---:|---:|
| `one-input-address`: every input load from L1 | 1.01 | 1.01 | 0.99 | 2.18 | 1.35 |
| `no-stores` | 1.01 | 1.06 | 1.13 | 3.07 | 2.16 |

Up to 64 tokens loads do not limit it; from 256 it runs at the memory limit. Without normalized heads, so without the barrier (`EXTRA=0`), 64 tokens
take 18.8 instead of 24.0 us: the "barrier costs nothing" below was a timed-list result.

Variants against shipped, medians of three runs; 1, 2 and 4 tokens of `early-first-input` with seven runs:

| Variant | 1 | 2 | 4 | 8 | 16 | 64 | 128 | 256 | 1024 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| `early-first-input`: the first input load beside taps and history | 1.016 | 1.016 | 1.000 | 1.002 | 0.999 | 1.000 | 1.002 | 1.007 | 1.014 |
| `norm-sum-banks`: the two `banks` lines gone | | | | 0.999 | 1.004 | 1.002 | 0.991 | 0.995 | 1.000 |
| `input-past-l1`: cache setting 2 on the input | | | | 1.008 | 1.005 | 1.005 | 1.002 | 1.006 | 1.004 |
| `compacted` | | | | 1.000 | 1.003 | 1.000 | 0.996 | 1.006 | 1.012 |
| `token-ranges` (again) | 0.756 | | | 0.797 | 1.014 | 1.254 | 1.538 | 0.968 | 0.905 |
| `token-ranges-compacted` | 0.747 | | | 0.792 | 1.007 | 1.259 | 1.545 | 0.980 | 0.913 |
| unchanged copy | 1.001 | | | 1.000 | 0.996 | 1.001 | 0.995 | 1.002 | 0.993 |

`token-ranges` between those sizes: 1.11 at 24 tokens, 1.12 at 32, 1.16 at 40, 1.21 at 48, 1.31 at 80, 1.33 at 96, 1.05 at 160, 1.10 at 192. As a
second kernel that the engine picks by token count (24 to 192) it would pay; not built. It also runs without EU fusion and has 104 bank collisions
that `asm-check` counts at 114 clocks a loop pass, neither tried.

### Shipped: `norm-behind-next` (2026-12-29)

Two steps, each clearing `asm-check --report` lines. Same bits: the three tests, y and history against the kernel before (`timing/compare.cpp`,
up to 96 heads and 1,024 tokens), and every buffer across a 4 GiB line at each 256 bytes (`timing/boundary.cpp`, 890 placements; a copy with
any one of the three carry sites broken fails it).

- `waits-filled` (`stall`, `edges`, `cache`, `banks`): the first input load goes out beside the taps; the counter, addresses and window move
  between the mads; the input's address stands still after the last token instead of a predicated load; cache setting 2 on the loop's input
  load and output store; the pair sums' halves in different banks.
- `norm-behind-next` (`latency`): a token's sum goes to SLM, the next token is convolved, then the sum comes back and the norm ends.

| against the kernel before | 1 | 8 | 16 | 64 | 128 | 256 | 1024 |
|---|---:|---:|---:|---:|---:|---:|---:|
| `waits-filled` | 1.018 | 1.004 | 1.011 | 1.010 | 0.999 | 0.991 | 0.999 |
| `norm-behind-next` | 1.004 | 1.013 | 1.024 | 1.042 | 1.011 | 1.002 | 0.997 |
| unchanged copy | 1.000 | 1.000 | 1.000 | 1.003 | 1.001 | 1.015 | 1.001 |

Nine runs, `norm-behind-next` against `waits-filled`: 0.992 at 1 token, 0.991 at 2, 0.998 at 4, 1.003 at 8, 1.021 at 32, 1.022 at 64,
1.015 at 96 (unchanged copy 1.000-1.001).

Store cache setting against the default: 2 level (0.996-1.002), 4 0.987-1.000, 6 0.95-0.98 at 1-16 tokens and 1.02-1.03 at 64-128.

A trap met on the way: the loop's copy of the sum-out code lacked the two instructions that pick the SLM half. The three tests passed; only
`compare.cpp` with 64 heads showed wrong rows.

`slots` and `barrier` stay: they come from the group summing the norm in SLM. Without it one thread needs all 128 channels, 256 registers and a
split of the tokens (`token-ranges` above: faster from 24 to 192 tokens, slower at 1-8 and from 256). `gdn` holds all of K and Q a thread and
could end the norm itself; not built.

**Fusion ceiling.** Only the 32 normalized heads (`HEADS_RUN=32`), as if `gdn_prefill` convolved the value heads itself: 80-94 instead of 255 us at
256 tokens, 500-508 instead of 1025 at 1024. About 1 % of a long prompt, less what `gdn_prefill` pays for the work.

## Tolerance

SiLU and the norm use the GPU's approximate exp2, reciprocal and rsqrt. The kernel is off by 2.0e-7 to 2.4e-7, so the limit is 5e-7 (loose). It still
shows a swapped tap and an exp2 factor of 1.4427 instead of 1.442695 as WRONG. Another order of the sum is within it: that shows only as `differs`
from the shipped kernel. `timing/compare.cpp` compares two versions bit by bit at any shape.
