# expert_lists

Makes one layer's expert lists after `moe_group` when experts are cached on disk. `counts` holds four arrays of `n` words:

| Words | Lengths of |
|---|---|
| `[0, n)` | experts without a slot, by expert |
| `[n, 2n)` | all cached lists |
| `[2n, 3n)` | cached lists whose weights are in their slots |
| `[3n, 4n)` | cached lists whose weights are being read |

`starts` and `order` keep their two halves. A list's position is the same in the last three arrays, with length 0 where it does not
belong, so one `starts`/`order` half serves all three. Prompts compute the lists in `[2n, 3n)` while the others are read.

## Variants

- `hit-miss`: what ships since 2026-12-26.
- `shipped-one-list`: the kernel before it, without the last two arrays (`BROKEN`).
- `sg16`: `BROKEN`.

## A load beside its address (2026-12-31)

`variants/load-beside-address` loads the second plan word into `r96` instead of `r75`, which held half of the load's own
address. Intel's compiler never lets a `send` answer over its payload on this chip (`asm-check`, `forms`). Same bytes on
`bench/1g` and `tests/`. `asm-check --renamed`: 0 differ. Shipped; not timed.
