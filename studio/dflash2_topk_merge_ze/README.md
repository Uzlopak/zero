# dflash2_topk_merge_ze

The 16 best of a row's candidate lists, one row a thread. The draft head runs it after `dflash2_topk_ze` (`src/dflash2/ze_draft.cpp`):
7 rows and 32 lists. Cases: `bench/engine.yaml` (7 rows) and `bench/one-row.yaml`, both with the split stage in front, as the merge needs
its sorted lists. Bits against the CPU: `ctest -R dflash2_ze_topk`.

## one-thread (shipped 2026-12-30)

A hand-written merge of the lists in place of the compiled kernel: lane l holds the head of list l and the entry after it, and 16 rounds take
the best head. No jump depends on the data, so a fused pair never splits. 117 instructions against 2,129, group 8 against 128, no SLM and
no barrier. `asm-check` has no finding (the compiled kernel had 307).

- **It needs each list sorted** (best first, ties by lower id), which `dflash2_topk_ze` writes. The compiled kernel did not.
- **It takes at most 32 lists.** The engine asks for 32.
- Same bits: the two bench cases, and the CPU reference at 7 rows, 32 and 5 groups, vocabularies 248,320, 100,003 and 700, heavy ties.
- Time on the engine's list (`--repeat 30 --plain 50`), split and merge together, ms a call:

  | rows | compiled | one-thread | unchanged copy |
  |---:|---:|---:|---:|
  | 1 | 0.108 | 0.086 | 1.000x |
  | 7 | 0.578 | 0.556 | 1.000x |

Found on the way: `:uw` counts words, so the low half of `r7.3:ud` is `r7.6:uw`. `r7.3:uw` gave an output mask that was always empty, and no
`asm-check` rule saw it.

## Row counts 1 to 7 (2026-12-30)

Old compiled kernel against `one-thread`, `--repeat 30 --plain 50`, same output at every count. The time is the whole case,
the old `dflash2_topk_ze` in front included, so the difference is the merge's own gain. The engine always drafts 7.

| Rows | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---:|---:|---:|---:|---:|---:|---:|
| old | 0.108 | 0.201 | 0.266 | 0.345 | 0.423 | 0.504 | 0.591 |
| one-thread | 0.086 | 0.172 | 0.243 | 0.322 | 0.401 | 0.478 | 0.556 |
