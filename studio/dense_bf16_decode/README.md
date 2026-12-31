# dense_bf16_decode

`y[r] = sum_j w[r][j] * x[j]` with BF16 weights, 32 rows a group. The engine runs it at `k` 2048 and 128 or 512 rows
(attention `qsa_k`, `qsa_q`) and for PLE.

Tests are in `tests/` (1 to 130 rows, `k` 64 to 2048), timing cases in `bench/` (`e128`, `e512`, `e4096`, `1g`).

## 2026-12-31: asm-check findings

Shipped `variants/block-ahead-cache`, same bits. Against the kernel before it: 1.07-1.08x at 128 rows, 1.01x at 512
and 4,096, level at the `1g` shape.

- One block load of a turn's 256 bytes of `x` (`d32x64t`) in place of four gathers.
- The next turn's loads go out ahead of this turn's `mad`s; the last turn jumps over them.
- No `(W)` sends. Before, the fused partner of a thread past the last row stored zeros past `count` in `y`, when `count`
  was no multiple of 4. The engine passes multiples of 4 only.
- Weights `uc.ca`, `x` `ca.ca`: level with the default.
- The two row tails in the order `asm-check --order` printed.

Left: `shared` (both threads of a pair load `x`). Without a matrix instruction, sharing it takes SLM and a barrier a
turn; not tried.

**Wrong bits:** `x` read from the block response by `<8;2>` regions in the `mad`s, or by `:f` `mov`s with `<2;1,0>`.
`:ud` `mov`s with the same regions are right. All load, store and jump changes passed on their own; only the float
operands with a stride failed.

| Variant | What it is | Result |
|---|---|---|
| `rows4` | four rows a thread | exact; 0.87x at 128 rows, 1.02x at 4,096 |
| `grf256` | 256 registers | exact; level |
| `x-block` | block load of `x`, no load-ahead | exact; 1.03-1.04x at 128 rows |
| `block-ahead` | load-ahead with predicated loads | exact; as `-jump`, with three `edges` notes |
| `block-ahead-jump` | load-ahead, jump over the last loads | exact; 1.07x at 128 rows |
| `block-ahead-cache` | `-jump` with cache settings | shipped |
