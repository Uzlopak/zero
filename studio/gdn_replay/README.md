# gdn_replay

`gdn` and `gdn_accept` in one kernel, for speculative decoding. Not in the engine and not in `shaders/`.

Today a round reads the delta-net state twice: the verify pass runs a deferred `gdn` that leaves the state alone,
then `gdn_accept` applies the accepted tokens. `gdn_replay` loads the state once, applies the accepted tokens of the
round before (`px4`, `palpha`, `pdeltas`, `pending[1]` of them), stores the state, and goes on as `gdn` with the new
tokens. With no new tokens it only settles the state; with none pending it is `gdn`.

`variants/rows4` is written by hand from the shipped `gdn` (4 rows a thread, 128 registers, no spills), grid (2, heads).
`gdn_replay.cl` states what it computes.

## Results (2026-12-23)

Bits: state, y and deltas equal the chain's in all 648 comparisons (0-8 pending tokens, 0/1/2/3/4/8 new ones, deferred
and storing). No GPU resets.

GPU time of 30 layers, device memory, median of 150 interleaved runs:

| new tokens | pending | gdn_accept + gdn | gdn_replay | saved |
|---|---|---|---|---|
| 2 | 1 | 2.98 ms | 2.04 ms | 0.95 ms |
| 2 | 2 | 2.99 ms | 2.06 ms | 0.92 ms |
| 4 | 2 | 3.23 ms | 2.28 ms | 0.95 ms |
| 4 | 4 | 3.21 ms | 2.35 ms | 0.87 ms |
| 8 | 3 | 3.44 ms | 2.55 ms | 0.89 ms |
| 8 | 8 | 3.65 ms | 2.79 ms | 0.87 ms |

An MTP round takes 60-72 ms, so this is about 1.2-1.6 % of MTP generation at best. Plain decoding and prompts gain
nothing. Not measured in the model.

## What the engine would need

- Last round's `mixed`, `alpha` and `deltas` of every layer must outlive the next verify pass, which overwrites them
  before `gdn` runs: two sets, swapped each round.
- A pending count per sequence, and a settling run before anything else reads the state: plain decoding, a prompt,
  a prompt-cache snapshot, a verify graph of another width, joint sequences.
- `conv_commit` and `ple_accept` stay in the commit batch.

## Running the check

```sh
STUDIO_KERNEL=gdn_replay scripts/studio_build.sh
mkdir -p build/studio/replay_check
cp build/ze/gdn.bin build/ze/gdn_accept.bin build/studio/gdn_replay/rows4/gdn_replay.bin build/studio/replay_check/
cd build && g++ -O2 -std=gnu++23 -fno-exceptions -march=native -ffp-contract=off -I../src ../studio/gdn_replay/check.cpp \
  -o studio/replay_check/check libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a \
  libjinja_template_json_writer.a libsimdjson.a librapidyaml.a -ldl -lze_loader
./studio/replay_check/check studio/replay_check
```
