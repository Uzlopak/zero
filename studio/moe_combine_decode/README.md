# moe_combine_decode

The expert sum and the residual add in one dispatch: `moe_sum` then `hc_combine`. Despite the name it also serves
prompts (their last layer) and the MTP check (`studio/moe_sum/README.md`).

## `loads-early` (2026-12-29): shipped

Loads sent as soon as their addresses are known, addresses formed in SIMD8, registers moved off the bank collisions that
`asm-check --report` listed. Against the kernel before, a plain list of 40 layers (`timing/variants.cpp`), two runs:

| variant | 1-32 tokens | 64 | 128 | 256-1,024 |
|---|---|---|---|---|
| `loads-early` | 1.07-1.17 | 1.09 | 0.97-1.00 (five runs) | 1.00 |
| `channels16` | 1.00-1.11 | | | |
| `loads-early-compacted` | level with `loads-early` (within 3 %) | | | |

All give the same bits: ordinary values, both gate clamps, specials, and the 4 GiB boundary sweep.

- `channels16`: 16 channels a thread and `d32x16t` messages. It clears the `lines` finding and loses to `loads-early` at
  every count.
- `loads-early-compacted`: 7,416 bytes against 7,800, the same speed, so the tags are not shipped.

Findings left: `stall` (36 clocks once a thread, the chain of the sum's additions) and `lines` (32-byte stores; see
`channels16`).
