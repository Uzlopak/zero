# gdn_out_prefill

The DeltaNet output step of prompts: norm, gate and the packing for the next projection. Compiled from
`gdn_out_prefill.cl`; test `qwen4_ze_gdn_out_q16_test`.

## `banks` (2026-12-30): `variants/sums-off-bank` shipped

11 `mad`/`add`/`mul`/`sel` collisions, all outside loops (about 8 clocks a thread, so no speed to see). Five partial
results move to other registers on the three paths, and `r43.5` is read from a copy in `r116` where its bank met a row's.
`asm-check --renamed`: 0 differ. The test, `ctest` (601 of 601) and the model's logits (`qwen4_ze_check --text`) are
unchanged; `zero bench` is in `../q8_xmx_a16/README.md`, together with the other changes of the day.
