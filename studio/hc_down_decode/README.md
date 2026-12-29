# hc_down_decode

The kernel in `shaders/` since 2026-12-26 was studied in `../hc_down_decode_xmx/README.md`. The one before it, with its cases, reference and
variants, is in `../_archive/hc_down_decode_old/`.

## The norm pass loads ahead (2026-12-29, not shipped yet)

`asm-check`'s `ahead` rule flagged the norm loop: 8 turns, each waiting for its own two loads. `variants/norm-loads-ahead` sends
all 16 loads first (into r40-r167, tokens `$0`-`$15`) and unrolls the 8 turns. `check.cpp`: rows and norms bit-identical to the
shipped kernel over 384 runs at 256 and 260 rows.

| one dispatch | shipped | variant |
|---|---:|---:|
| `check.cpp`, weights from memory (eight matrices in turn), three runs of 960 | 48.9-49.3 us | 46.5-46.9 us |
| `ze_studio bench/one.yaml --plain 5`, weights cached | 20 us | 1.04x |

`probes/one-norm-turn` runs one turn of the eight (wrong results): 1.10-1.12x cached, the most the norm loop can give.
`ze_studio` calls it `same` when it follows the shipped kernel, whose partial sums are still in local memory: `check.cpp` runs
another input in between, and rejects the probe. Not measured in the model.

## No stalls, one bank collision (2026-12-29, shipped)

`variants/no-stalls`: the variant above with every `stall` finding cleared and the bank collisions removed, same bits (`check.cpp`,
384 runs; setup, unpacking and renames also by `asm-check --renamed`).

- Norm pass: two turns' 32 squares take turns, each quarter's sum in its own register; the rest of the eight turns is done a step
  for all eight at once. The loop body no longer uses `a0` (partials go to `r37.0..7` by name).
- Setup: the address chains take turns (the second row chain moved from `r10.1/r10.2` to `r10.3/r10.4`).
- Each step's unpacking: all eight blocks a level at a time (moves, shifts, `bfn`, subtractions), where it was block by block.
- Banks: the step's factor in `r18.1`, the converted scales in `r237/r235`, partial adds through `r59`, final sums renamed.
  Left: `r240 + r241` once (a block load's two registers; a copy would cost more) and two integer `bfn` (report).

| one dispatch | shipped | norm-loads-ahead | no-stalls |
|---|---:|---:|---:|
| `check.cpp`, weights from memory | 48.0-50.4 us | 1.05x | 1.05x, level with norm-loads-ahead |
| `ze_studio --plain 5`, weights cached, two runs | 21-24 us | 1.04x | 1.05-1.06x |

At 256 rows (grid 32, cached, two runs) the same: 1.05-1.07x. Full `ctest` 596/596. Not measured in the model (`zero bench`).

## Every finding cleared: the ceiling (2026-12-29, `no-findings-weights-l1uc` shipped)

Shipped on the user's word, level with the stall-free kernel before it. At 256 rows (cached, two runs) 1.03x; full `ctest` 596/596.

What the other `asm-check` findings are worth, against the shipped (stall-free) kernel:

| variant | what it changes | from memory (`check.cpp`, two runs of 960) | cached (`--plain 5`, two runs) |
|---|---|---|---|
| `variants/no-findings` | factor without the indirect read, `bfn` banks, block SLM store, last float collision; same bits | 1.00x | 1.00-1.01x |
| `variants/no-findings-weights-l1uc` | and weights uncached in L1; same bits | 1.00x | 1.02-1.03x |
| `variants/no-findings-weights-l1s` | and weights streaming in L1; same bits | 1.00x | 1.01-1.03x |
| `probes/no-shuffles` | and no copies into the `dpas` layout (wrong rows): the ceiling of a new weight order | 1.005x | 1.04x |

All within or near the a-copy's spread (0.96-1.04). Not tried: `edges` (needs padded buffers; it would save two `cmp` a step).

A dispatch reads about 2.3 MB in 46 us, 50 GB/s, against the machine's streaming limit of about 69.5 GB/s: what is left is not in
these findings.

Two mistakes on the way, neither flagged by `asm-check`: a predicated `mov (4|M0)` on a flag written by a `(1|M0)` `and` (lanes
1-3 stale), and `mov r19.0:f r19.1:f`, which reads the aligned lanes and ignores the offset. Both changed only the four gate rows.
