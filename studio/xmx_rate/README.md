# xmx_rate

What one FP16 `dpas.8x8` costs on the Arc 140T, and how chains of them fill the matrix units (2026-12-25). Hand-written loops of eight `dpas.8x8` a round;
`bench/all-threads.yaml` fills the GPU (8.39 million `dpas`), `bench/one-group.yaml` runs one group. Run with `--kernels build/studio/xmx_rate/chain1`.

| Variant | Eight `dpas` of a round | All threads, ms | One group, ms |
|---|---|---:|---:|
| `chain1` | one chain | 0.528 | 1.20 |
| `chain2` | two chains | 0.533 | 0.745 |
| `chain4` | four chains | about 0.528 | 0.599 |
| `indep` | eight products into `null` | about 0.528 | 0.59 |
| `chain4-mads` | four chains and 32 `mad` | 0.545 | |

- With all threads at work the chain length does not matter: **15.9 billion `dpas` a second**, about 8.8 clocks each per XVE at 2,176 MHz.
- With one group it does: a `dpas` takes about 40 clocks until its result.
- **The counter `xmx%` reads 41-42 at this full rate** (39 with the `mad`s). Read it against that, not against 100.
