# qsa_select

The cell list of each token of a run: the `blocks` blocks of 32 positions with the largest scores, in position order,
and the tail. Shipped: compiled from `qsa_select.cl`, an 8-bit radix select with an SLM atomic histogram and a barrier
a step. At decode it is one group a token and 10 calls a token (about 54 us each in the 2026-12-24 profile, 0.54 ms).

## Variants

| variant | what | state |
|---|---|---|
| replicate | compiler: four histogram copies | earlier trial |
| rank | compiler: the rank's digit found by one scan | earlier trial |
| both | the two above | earlier trial |
| block-search | hand edit of the shipped loop: the serial histogram search replaced by a suffix search over block loads | |
| register-select | hand-written from the start: the keys stay in registers, one SLM exchange and barrier a pass | |

`register-select` needs its own `.ze_info` (`require_disable_eufusion: true`: threads loop different counts). The host
arguments, grid and group are the shipped kernel's, so shipping it is the dump folder alone.

Cases: `tests/qsa_select.yaml`, `_single`, `_decode`, `_noise`, `_wide` (stride 16384, more keys than a thread's
register window), `_ties` (all scores equal), `_few` (7 blocks, rows narrower than 32). Bench: `bench/decode.yaml`,
`decode-long.yaml`, `1g.yaml`.

## Results (2026-12-25)

Speed against the old compiled kernel (`variants/shipped-serial-search`), same bits in all seven test cases:

| variant | one token (`decode`) | one token, long (`decode-long`) | prompt | prompt, long |
|---|---:|---:|---:|---:|
| `register-select` | 4.10x | 1.98x | 1.88x | 1.16x |
| `both` | 3.25x | 1.46x | 2.70x | 1.52x |

So two kernels ship: `both` as `qsa_select` (prompts; the `.cl` with its two switches in `ze-options`) and `register-select`
as `qsa_select_decode` (one token). `block-search` gives other bits and does not ship.
