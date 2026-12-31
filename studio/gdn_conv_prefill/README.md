# gdn_conv_prefill

`gdn_prefill` that also convolves the value heads (2026-12-29). The DeltaNet convolution of Q and K is followed by their
norm; V has none, and only the state scan reads it. So `conv` now takes the 32 key and query heads (grid 32 instead of 64)
and the scan takes each V value from the QKV projection, convolves it and applies `x / (1 + exp(-x))` in registers. The
value heads' history moves with it.

- Arguments: those of `gdn_prefill`, then the QKV projection, the convolution taps and the history. So it is not a studio
  case: `check.cpp` compares it with `conv` + `gdn_prefill`, and `src/layers/gdn_conv_prefill_test.cpp` does the same in
  `ctest`, including the offset views of a paired recording.
- Used for prompts, single and paired. Decode (`gdn_decode`, `gdn_lazy_`) and the MTP check (which keeps the
  convolution's input until the accepted prefix is known) keep `conv` over all heads.
- A thread loads its four taps (16 bytes) and three past inputs (12 bytes) once, without waiting, and stores the last
  three inputs at the end.

## Results

Arc 140T, both GPU locks, same bits at 0, 1, 2, 3, 8, 64, 256 and 1,024 tokens (delta, state, history, two chunks in turn).
Times of `conv` (64 heads) + `gdn_prefill` against `conv` (32 heads) + this kernel, eight pairs a list:

| Tokens | plain list | timed list |
|---|---|---|
| 1,024 | 1.147-1.153x | 1.135-1.141x |
| 256 | 1.121-1.135x | 1.084-1.100x |
| 64 | 1.011-1.017x | 1.077-1.081x |
| 24 | 1.00x | 1.055x |
| 8 | 1.000-1.006x | 1.021-1.027x |

In the model (`zero bench -ctk nvfp4 -ctv nvfp4`, old and new in turns), every new run was above every old one:

| Test | old, t/s | new, t/s | |
|---|---|---|---|
| pp1024, 3 runs each | 1004.4, 1010.0, 1005.5 | 1016.3, 1013.6, 1014.9 | +0.8 % |
| pp2048, 2 runs each | 1011.5, 1010.6 | 1023.4, 1024.8 | +1.3 % |
| tg128, 3 runs each | 23.97, 23.98, 23.97 | 23.98, 23.98, 23.96 | level |

`qwen4_ze_check --batched` gave the same KL, largest logit difference and top tokens as before (1,183 and 2,413 tokens),
and `paired_prefill_bench` (also `--edges`) the same logits and expert counts as separate prompts.

## Tried

- Loading the taps and history after the state loads and waiting for them there cost 1.3 % at 8 tokens; they are now sent
  behind the state loads and waited for before the first use.
- `variants/conv-spread`: the convolution's steps between the rows of the first dot product (sum in a register, as
  `acc0-7` are busy). `asm-check`'s stall estimate fell from 136 to 111 clocks a token and one `mad` got three registers of
  one parity. Level with the shipped form (1.137-1.141x timed, 1.151-1.153x plain at 1,024), so the simpler one stays.

## asm-check --report

Against `gdn_prefill`: no errors or warnings, the same bank collisions (8). New: three `lanes` findings (the taps and
history messages could be block messages; once a thread), one stall of 43 clocks in the setup, and the stall estimate a
token rises from 87 to 136 clocks.

## Check program

```sh
g++ -std=c++23 -O2 -fno-exceptions -Isrc studio/gdn_conv_prefill/check.cpp -Wl,--start-group build/libqwen4_ze.a \
  build/libzero_ze.a build/libzero_core.a build/librapidyaml.a build/libsimdjson.a -Wl,--end-group -lze_loader -lpthread \
  -o build/gdn_conv_prefill_check
```

It loads `conv.bin` and `gdn_prefill.bin` from `build/ze` and the new kernel from `build/gdn_conv_prefill/kernel/`, or
from the file `GDN_CONV_BIN` names (assemble a copy of the folder there with `ocloc asm -file gdn_conv_prefill.bin
-dump COPY -device arl-h` and read its output).

## `banks` findings (2026-12-30): `variants/factor-off-bank` shipped

The eight collisions are gone: `r30`, the factor all 128 state registers are multiplied by, shares a bank pair with
`r62`, `r94`, `r126` and `r158`, and the state spans all sixteen pairs, so a copy in `r240` serves those four. One scalar
`mov` a token. Same bits at all eight token counts of `check.cpp`; three alternating runs level (1,024 tokens, plain
list: 1,951-1,963 us before, 1,949-1,956 after).

Left: `shared` (both threads of a pair load their head's K and Q; passing them over would take SLM and a barrier a
token), one `latency` (the gates are asked for at the top of the token that uses them), and the report notes on the
state loads in the setup (`lanes`), the 32 KB token stride of the QKV projection (`stride`) and the history's 12 bytes a
channel (`lines`), which are layouts other kernels read.

## A load beside its address (2026-12-31)

`variants/load-beside-address` builds the address of its first load in `r10`, not in the register the load answers in: Intel's compiler never lets a `send` answer over its payload on this
chip (`asm-check`, `forms`). No studio case; checked by the engine test. `asm-check --renamed`: 0 differ. Shipped; not timed.
