# gdn_replay

The delta nets of a verify pass (speculative decoding), shipped since 2026-12-23 in place of a deferred `gdn` followed
by `gdn_accept`. A pass may not write the state, because its tokens can still be rejected. The old pair read the 2 MB
state twice a round: `gdn` for the outputs, `gdn_accept` to apply the accepted tokens. `gdn_replay` applies the accepted
tokens of the round before, stores the state, and goes on with the new ones, so it reads the state once.

What accepting a token takes is in a log per layer: the key, the decay and the deltas of each head. The log has two
halves; `pending = {count, half}` says which half to read, and the pass writes the other one. No other kernel changes,
and passes of any width share the log. The host side is `src/speculation/gdn_pending.*`. Until the next pass the state in
memory lacks the accepted tokens, so every other reader calls `settle()` first, which runs the kernel without new tokens.

## Results (2026-12-23)

GPU time of 30 layers, median of 150 interleaved runs (`check.cpp`); a second run agreed within 0.02 ms:

| new tokens | accepted | gdn_accept + gdn | gdn_replay | saved |
|---|---|---|---|---|
| 2 | 1 | 2.99 ms | 2.06 ms | 0.93 ms |
| 2 | 2 | 3.00 ms | 2.10 ms | 0.90 ms |
| 3 | 2 | 3.06 ms | 2.18 ms | 0.88 ms |
| 4 | 2 | 3.12 ms | 2.28 ms | 0.85 ms |
| 4 | 4 | 3.19 ms | 2.40 ms | 0.80 ms |
| 8 | 3 | 3.45 ms | 2.67 ms | 0.78 ms |
| 8 | 8 | 3.58 ms | 2.85 ms | 0.73 ms |

In the model (`zero bench --generate`, MTP, 192 tokens, order old new new old, 6 samples a side): 72.09 to 71.27 ms a
round on bench-code, 61.20 to 60.49 on bench-prose, 1.15 % and 1.17 % faster; the ranges do not overlap. pp2048 603.4 to
605.6 and tg64 23.2 to 23.4 tok/s are noise: those paths do not use it.

Same tokens as one-at-a-time decoding: greedy, sampled, NVFP4 and DFlash. Checkpoints and two sequences in one pass are
bit-identical. Leaving `settle()` out of the checkpoint makes `qwen4_ze_check --state --draft` fail, as it should.

## State stores past the caches: ships (2026-12-24)

`store-uncached` stores the state with 0x04023584 instead of 0x04003584; `store-cached` is the version before. GPU time of 30 layers, median of 240
interleaved runs, two processes; an unchanged copy gave 0.998-1.001:

| new tokens | accepted | store-cached | store-uncached | speed |
|---|---|---|---|---|
| 0 | 2 | 1.94 ms | 1.88 ms | 1.03 |
| 2 | 1 | 2.04 ms | 2.01 ms | 1.02 |
| 2 | 2 | 2.08 ms | 2.04 ms | 1.02 |
| 3 | 2 | 2.16 ms | 2.10 ms | 1.03 |
| 4 | 2 | 2.26 ms | 2.17 ms | 1.04 |
| 4 | 4 | 2.36 ms | 2.24 ms | 1.05-1.06 |
| 8 | 3 | 2.67 ms | 2.47 ms | 1.08 |
| 8 | 8 | 2.83 ms | 2.63 ms | 1.07-1.08 |

## Variants

- `inputs` (not built: other arguments): reads the round before's `mixed`, `alpha` and `deltas` instead of a log. 0.85-0.96 ms
  saved, a little more at 4 and 8 tokens because it writes no log, but the engine would have to keep two sets of those
  buffers for every width and record each pass twice.

## Pitfall

The setup taken from `gdn` reuses `r3` for the lane offsets, so `heads` (r3.4) is gone after it.

## Running the timing

```sh
mkdir -p build/studio/replay_check
cp build/ze/gdn_replay.bin build/studio/replay_check/
# The old pair is no longer in shaders/.
cp -R studio/_archive/gdn_accept/variants/log1p-ahead build/studio/replay_check/accept
cp -R studio/gdn/variants/rows4-a64 build/studio/replay_check/deferred
ocloc asm -file gdn_accept.bin -dump build/studio/replay_check/accept -device arl-h
ocloc asm -file gdn.bin -dump build/studio/replay_check/deferred -device arl-h
cp build/studio/replay_check/accept/gdn_accept.bin build/studio/replay_check/deferred/gdn.bin build/studio/replay_check/
cd build && g++ -O2 -std=gnu++23 -fno-exceptions -march=native -ffp-contract=off -I../src ../studio/gdn_replay/check.cpp \
  -o studio/replay_check/check libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a \
  libjinja_template_json_writer.a libsimdjson.a librapidyaml.a -ldl -lze_loader
./studio/replay_check/check studio/replay_check
```

## A math result in its own register (2026-12-31)

`variants/math-result-apart` moves three results to `r18`, `r17` and `r19`, so that no other dword of a result's register is read while the
`math` runs: Intel's compiler waits for the whole register there (`asm-check`, `tokens`). Nothing was seen to go wrong before. No wait
added. `asm-check --renamed`: 0 differ. Checked by the engine test. Shipped. Timed old against new (`ze_studio --repeat 30`) on `bench/verify8.yaml` (added with this): old/new 0.996, level. In the model (Qwen4-35B-A3B, NVFP4 KV, order new, old, old, new): `mtp` and `ngram` generation level.
