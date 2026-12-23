# ple_bf16_batch

y = W x for BF16 weights, two rows by eight tokens a thread. Until 2026-12-23 the engine ran it for the last eight tokens of a prompt piece; the
tests also compared `ple_bf16_wide` and `dflash2_bf16` with it.

`ple_bf16_wide` gives the same bits and is 1.5 to 1.8 times as fast at eight tokens (numbers in `studio/ple_bf16_wide/README.md`), so it runs
them now. `variants/shipped-tok8` is the kernel as it shipped, for grid `{n / 16, m / 8}` and group 128. `tok16` became the first `ple_bf16_wide`.
