# dit_norm_out

## A math result in its own register (2026-12-31)

`variants/math-result-apart` moves one result to `r8`, so that no other dword of a result's register is read while the
`math` runs: Intel's compiler waits for the whole register there (`asm-check`, `tokens`). Nothing was seen to go wrong before. No wait
added. `asm-check --renamed`: 0 differ. Checked by the engine test. Shipped. Timed old against new (`ze_studio --repeat 30`) on `bench/image-1024.yaml` (added with this): same output, old/new 1.003, level.
