# dense_proj_q8_m8

`dense_proj_q8` for the 2 to 8 tokens of an MTP check. 16 lanes, one row a thread.

## Tiles of eight rows (2026-12-24)

New weight order: `studio/q8_xmx_a16/README.md`. Two versions with the shipped bits, against the kernel that read rows in order, 4 tokens, one large
allocation:

| Version | 4,096 x 2,048 | 2,048 x 8,192 | 2,048 x 512 | 512 x 2,048 | 256 x 8,192 |
|---|---:|---:|---:|---:|---:|
| **shipped**: 16 lanes | 1.047x | 1.011-1.017x | 1.014x | 0.947x | 0.997x |
| `simd8-two-rows-ahead`, 256 registers | 1.00x | 1.01x | 0.96x | 0.90x | 1.046x |

At 8 tokens the shipped kernel has 0.98-0.99x (2,048 x 8,192) and 1.012x (2,048 x 512), the SIMD8 version 0.88-0.89x.

`simd8-four-rows` (2026-12-24, written from scratch, 256 registers, group 64, 32 rows a group): four rows share each load of the activations and their
sums run side by side in `acc0`-`acc3`. Same bits, one run against the shipped kernel:

| Tokens | 512 x 2,048 | 2,048 x 512 | 2,048 x 8,192 | 4,096 x 2,048 |
|---:|---:|---:|---:|---:|
| 2 | 1.01x | 0.95x | 0.98x | 0.89x |
| 4 | 1.11x | 0.96x | 0.97x | 0.79x |
| 6 | 1.22x | 1.00x | 0.99x | 0.73x |
| 8 | 1.28x | 1.06x | 1.09x | 0.79x |

Not shipped because of the 4,096-wide matrix; why it is slow there is open. A float `add` with sources of stride 2 gave wrong sums: separate even and
odd lanes with integer moves first.

## Uniform branches (2026-12-24): `lane-branches` replaced

All 16 lanes always take the same way, but the compiler branched per lane (`goto`/`join`) and wrote 350 lines of final sums. The shipped version jumps once
for the thread and adds each token's lanes with 10 instructions, written by hand; the token blocks of the loop are still the compiler's. Same bits.
It returns without output unless `k` is a multiple of 256, as the packer demands; before, it was 32.

The jump out for a row that does not exist stays `goto`/`join`: threads run in pairs and a `jmpi` takes one way for both. Here the row counts are
whole tiles of eight, so a pair never splits today.

`short-addresses` also replaces the blocks of tokens 1-7: a lane's four loads share the high address half, 20 address instructions instead of about 36.

| Tokens | Version | 2,048 x 8,192 | 4,096 x 2,048 | 2,048 x 512 | 512 x 2,048 |
|---:|---|---:|---:|---:|---:|
| 2 | **shipped** | 1.00x | 1.00-1.02x | 1.01x | 1.01x |
| 2 | `short-addresses` | 0.98x | 0.97x | 0.98x | 0.97x |
| 4 | **shipped** | 1.01x | 1.00x | 1.01x | 1.01x |
| 4 | `short-addresses` | 1.00x | 0.99x | 1.01-1.02x | 1.07x |
| 8 | **shipped** | 1.00x | 1.02x | 1.02x | 1.01x |
| 8 | `short-addresses` | 1.02x | 1.00-1.02x | 1.02x | 1.12x |

MTP rounds have 2 to 4 tokens, where `short-addresses` loses about what it gains; it would suit rounds of 8. Its loss at 2 tokens comes from the block of
token 1 (with the compiler's block there it is gone); why is open. Load order, compaction and the wait before the jump do not matter.

## `shared_down_verify` compacted (2026-12-28): slower

The shipped text assembled with the skill's `igacompact` (259 instructions, 7 % less code) gives the same bits and takes 6-9 %
more at 1 token (0.033-0.035 to 0.036-0.038 ms) and 11 % more at 8 (0.056-0.058 to 0.063-0.065 ms), three runs. Cause not looked for.

## Four rows a thread (2026-12-25): `simd8-four-rows` ships as `shared_down_verify`

Only for the shared expert's down projection when drafts are checked (512 channels, 2,048 rows): on wider inputs it is as low
as 0.73x. `check.cpp`, 40 layers with their own weights, same bits:

| tokens | 1 | 2 | 3 | 4 | 5 | 6 | 7 | 8 |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| speed | 1.00 | 1.02 | 1.07 | 1.08 | 1.14 | 1.11 | 1.13 | 1.16 |

## `bank-free` (2026-12-31): shipped, level

The 23 bank findings of `asm-check` are gone, same bits:

- The last token's two `x` loads land in `r108`-`r123` instead of `r18` and `r10`, 32 registers below their weights.
- One source of one `sel` and one of each pair in the tokens' final sums moved to a register of another bank.

Exact at every count from 1 to 8 tokens. Level in 16 cases (2,048x512, 512x2,048, 4,096x2,048, 2,048x8,192 at 1, 2, 4, 8
tokens: 0.99-1.01x), so memory sets the pace. Left: `shared`, and report lines.
