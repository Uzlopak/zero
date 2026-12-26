# expert_pool_plan

## What ships

The planner for layers that share a pool of slots (`--expert-cache-max-slots` 64 and up,
[plan](../../docs/expert-residency.md#one-pool)). It runs once a layer and call, one group of 32 SIMD8 threads.
Since 2026-12-26 it is hand-written; [the `.cl`](expert_pool_plan.cl) gives the same words and stays as the readable
version.

- Each thread holds the owners and keys of `8 * ceil(capacity / 256)` slots of the pool in registers, loaded in blocks.
- One victim a round: each thread hands in its lowest key with that key's slot and owner, and after one barrier every
  thread picks the same victim from the 32. No thread scans another's slots.
- The ranking of the missed experts is `expert_plan`'s block search.

## Times

2026-12-26, [`time.cpp`](time.cpp), 40 layers, median of three runs, µs a layer:

| Slots | Step | `expert_plan` | compiled `.cl` | ships |
| --- | --- | ---: | ---: | ---: |
| 64 | decode, every route cached | 6.5 | 9.2 | 6.7 |
| 64 | decode, 1 route in 10 new | 9.2 | 33.8 | 11.6 |
| 64 | decode, half the routes new | 12.0 | 61.3 | 17.3 |
| 64 | prompt piece, 72 misses | 10.5 | 54.6 | 16.5 |
| 128 | decode, every route cached | 6.5 | 11.2 | 7.6 |
| 128 | decode, 1 route in 10 new | 8.6 | 27.9 | 11.3 |
| 128 | decode, half the routes new | 12.1 | 55.6 | 17.7 |
| 128 | prompt piece, 8 misses | 10.5 | 54.6 | 18.7 |
| 192 | decode, every route cached | 6.5 | 13.2 | 7.8 |
| 192 | decode, 1 route in 10 new | 8.0 | 21.5 | 10.0 |
| 192 | decode, half the routes new | 11.2 | 42.2 | 15.6 |

A step with a miss still costs more than with a cache per layer: at 64 slots about 0.1 ms a decoded token with 1 route
in 10 new and 0.2 ms with half new, over 40 layers. In the model, pooling did not make decoding faster at 64 slots
([measured](../../docs/expert-residency.md#checked-with-stage-6)).

## Bits

[`check.cpp`](check.cpp) runs two builds of the kernel and a sequential version on random pools: 1 to 20 members of 1 to
256 slots, prompt pieces, 1 to 8 rows, empty and disabled slots, tied scores. All words equal the compiled kernel's on
6,000 cases of six seeds. [`expert_pool_test`](../../src/runner/expert_pool_test.cpp) compares with the replayed rule,
and in the model `expert_cache_check` gave all-resident logits with f32 and NVFP4.

## Pitfall found

A flag read as a register can be stale. The first version took the lower (key, slot) of two lanes as `cmp (lt)f1.0`,
`cmp (eq)f1.1`, `(f1.1) cmp (lt)f1.1`, then `or f1.0 f1.0 f1.1`: the `or` read bit 0 of `f1.0` from before the first
`cmp`, despite `{A@1}`, and the wrong slot won. The minima are `sel`s now, and no new code reads a flag as a register.

## Variants

- `shipped-compiled`: the `.cl` as compiled, what ran before. About 3x slower on a step with misses.

## Build the two programs

From `build/`, after a build (`check` takes `OLD NEW [cases] [seed]`, `time` a kernel folder):

```
g++ -O2 -std=gnu++23 -fno-exceptions -I../src ../studio/expert_pool_plan/check.cpp -o studio/pool_check \
  libqwen4_ze.a libzero_ze.a libzero_core.a libzero_jinja.a libjinja_template_json_writer.a libsimdjson.a \
  librapidyaml.a -ldl -lze_loader
./studio/pool_check studio/expert_pool_plan/shipped-compiled ze 1000 1
```
