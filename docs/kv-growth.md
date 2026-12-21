# Row 7 · Transactional KV growth and rewind

The runner keeps the [row 6b layout](split-kv.md). A slot owns a
stable virtual range for each writable buffer. An immutable prefix, when
present, lives at a separate GPU address. Only attention K and V subtract
the shared boundary. Raw and pooled index keys still use absolute positions.

## Before dispatch

[Write preparation](../src/runner/kv_growth.cpp) takes a half-open range
of token positions per slot. It rejects a write that starts inside the
shared prefix even when its end falls in the private tail. For an append
inside already mapped capacity it makes no allocations, copies or mappings.
At a page crossing, the planner rounds the additional backing to the
allocator's commit granule, capped at the end of the virtual reservation.
The existing mappings stay in place even when a page ends mid-row.

The scheduler serializes operations on siblings. Before a joint proposal,
the runner checks the maximum number of rows each participant could write.
It includes lookahead and the preceding MTP position where needed. Before
a restore it uses the incoming checkpoint's split while the old history
and bindings are still live. The growth transaction checks aggregate
headroom against the existing 1 GiB reserve and pins the current prefixes.
Each device allocation still checks free memory. This check is local to
the dispatch. Admission across requests belongs to row 8.

The allocator maps and clears only new pages. It checks final capacities
and prefix identities before returning control to the caller. A failure
trims the attempted buffers in reverse order, including a partially grown
last buffer. Rollback reports a failed trim and continues cleaning up the
other buffers. The dispatcher can only start after successful preparation.

## Rewind into a shared prefix

The runner needs the exact recurrent state for the target branch. A token
match alone cannot reconstruct it. Given a complete host checkpoint,
[rewind](../src/runner/kv_rewind.cpp) compares token IDs up to the current
shared boundary and retains the matching rows of the existing publication
when the normal sharing policy allows. A shorter view carries its own
logical end. The allocation and every sibling's end stay unchanged.

[Restore](../src/runner/state.cpp) reserves private space using that new
end before changing history. It sends the divergent K/V suffix straight
to the start of the private tail in the same GPU copy batch as the index
keys and recurrent snapshot. If the checkpoint ends at the split, this
copies zero attention bytes. The next append writes a complete private
row, including at a split that falls partway through a physical page.
No eager or deferred copy of the discarded page fragment is needed.

The old binding remains pinned through synchronization. A successful
restore invalidates graphs that captured the old boundary and installs the
new binding. Every successful restore and every fresh sequence then returns
the private pages above the new end (`release_tail`), after a compaction,
a discarded reply or an unrelated earlier conversation in a reused slot.
It keeps the first mapping, which recorded graphs bind, and while a request
holds a growth claim, every page up to the claim's horizon. The claim was
sized against those pages, so the request can never grow past it. A transfer failure resets
the affected slot. The [restore test](../src/runner/checkpoint_restore_test.cpp)
fails the first, middle and last copy and retries each one. Short views
charge the entire allocation once while any reader remains. Named saves
export the longest referenced range once and slice it for shorter views.
Speculative execution continues to use private KV.

The [scheduler test](../src/serve/scheduler_test.cpp) cancels one request
inside a simulated joint pass. Both participants drain, only the surviving
request emits a token, and the cancelled slot can be erased. The
[session test](../src/serve/session_contract_test.cpp) covers a stop or
interruption partway through a group of accepted draft tokens.

## Reproduce

Run from the repository root in the Level Zero build environment.
Use the [resident model and engram](agent-replay-results.md#setup).
Set `BASELINE_DIR` to a separate build of row 6b (`70a7207`) containing
`zero`, `qwen4_agent_replay` and the matching `ze/` directory.

```bash
export BASELINE_DIR=/path/to/row-6b-build
cmake -S . -B build
cmake --build build --parallel 4
ctest --test-dir build --output-on-failure
scripts/check_kv_growth.sh
scripts/bench_kv_rewind.sh rewind
scripts/bench_kv_rewind.sh depth
out=build/multi-agent-cache/7
mkdir -p "$out"
build/qwen4_agent_replay --fixture cold-fork 7282 2 > "$out/crossing.json"
bash scripts/bench_agent_replay.sh "$BASELINE_DIR" build "$out/crossing.json" \
  2 8192 "$out/crossing" --prefix-pair share share
```

The [mapping failure test](../src/runner/kv_growth_test.cpp) uses actual
Level Zero buffers. It fails the first, second and last mapping of a
four-page extension, then the last mapping across two siblings. It checks
committed bytes, unchanged rows, owner counts, new-page initialization,
zero copies on growth and a successful retry. The [model check](../scripts/check_kv_growth.sh)
uses two agents with distinct 16-token private tails. It compares each
generated logit vector against a fresh run and checks cache boundaries.
At 288 bytes per row, the first 2 MiB page holds 7,281 complete rows and
224 bytes of the next row.

| Shared prompt length | KV layout | Follower restore bytes | Cold logit comparison |
|---:|---|---:|---|
| 7,281 | Private | 147,706,752 | Both agents exact |
| 7,282 | Shared | 105,773,312 | Both agents exact |
| 7,283 | Shared | 105,778,432 | Both agents exact |

Each agent generated four tokens. In all three cases the follower reused
the entire common prompt and evaluated its own 16 additional tokens.
The drop in transferred bytes comes from the existing row 6b sharing
threshold. Row 7 keeps that behavior during transactional growth.

## Two-agent page crossing

The unprofiled replay used a 7,282-token prefix, two slots, an 8,192-token
context and a 2,048 MiB checkpoint pool. After discarding one warmup per
build, five alternating pairs each evaluated 7,314 tokens per build and
generated eight. All experts were resident.

| Metric | Row 6b | Transactional growth |
|---|---:|---:|
| Median workflow | 14.304 s | 14.288 s |
| Workflow range | 14.205–14.534 s | 14.229–14.490 s |
| Median time to first token | 13.859 s | 13.850 s |

The 16 ms difference falls within run-to-run variation. Keep transactional
growth for the rollback guarantee.

## Rewind measurements

The [three-slot benchmark](../src/bench/kv_rewind.cpp) starts each trial
from the same shared root, eight tokens longer than the target. It compares
private restore with retaining a shorter view in the same binary. The
[script](../scripts/bench_kv_rewind.sh) drops one warmup per path and takes
medians of five alternating pairs with resident experts and profiling off.
Each cell gives private → retained. First append includes restore. Decode
is the mean per token for the next eight appends in each trial.

| Target rows | Restore, ms | Through first append, ms | Decode, ms/token | Restore bytes | Branch pages, MiB |
|---:|---:|---:|---:|---:|---:|
| 7,281 | 4.36 → 3.12 | 86.95 → 58.78 | 45.25 → 45.32 | 147,706,752 → 105,768,192 | 140 → 100 |
| 7,282 | 54.33 → 3.14 | 112.92 → 56.57 | 44.90 → 45.01 | 147,717,632 → 105,773,312 | 140 → 100 |
| 7,283 | 37.13 → 3.12 | 97.11 → 57.15 | 45.23 → 45.04 | 147,728,512 → 105,778,432 | 140 → 100 |
| 8,193 | 31.16 → 3.34 | 100.88 → 57.25 | 44.91 → 44.99 | 157,921,152 → 110,729,472 | 160 → 120 |

The 7,281-row case forces retention below the automatic threshold. Here
the first private append crosses the page boundary. At 7,282 rows the
private restore itself crosses it. Mapping costs vary. At 8,193 rows the
five times through first append ranged from 74.76 to 115.95 ms privately
and 56.50 to 59.95 ms with retention. The gain is in setup. Steady
decode differed by less than 0.5% in every case.

Branch pages count committed paged state after the first append while
the sibling still owns the original publication. Both paths also retain
that allocation of `5,760 × (target rows + 8)` bytes. At 8,193 rows this
is 47,237,760 bytes in both arms. These are branch and publication
measurements, excluding model weights and other slots. Retention saves
47,191,680 bytes of copies and 40 MiB of backing at that length.

All four cases matched cold logits after the first append and after
restoring a divergent row. A nested fork survived eviction of the root.
Two siblings at different boundaries produced the same joint token
choices as their independent runs. After the joint pass drained, one
slot reset, the other continued, and the nested fork resumed with exact
logits. Resetting the last slot released the publication and pool charge.

## Single-slot controls

The Arc 140T controls used unprofiled NVFP4 inference, seed 42, resident
experts and baseline, candidate, candidate, baseline order. At depth zero
each launch ran five repetitions, giving ten samples per build. At depth
8,192 each launch ran three repetitions, giving six samples per build.
The pooled medians include both slower prefill samples at depth 8,192,
531.13 tokens/s for row 6b and 528.24 for row 7. All four median changes
were under 0.3% in either direction.

| Throughput | Row 6b | Row 7 |
|---|---:|---:|
| PP512 at depth 0, tokens/s | 666.85 | 668.63 |
| TG128 at depth 0, tokens/s | 22.99 | 22.97 |
| PP512 at depth 8,192, tokens/s | 548.23 | 549.56 |
| TG128 at depth 8,192, tokens/s | 22.28 | 22.26 |

Use the `depth` command above for depth 8,192. For depth zero run the
following control.

```bash
for arm in a1 b1 b2 a2; do
  bin=build
  if [[ $arm == a* ]]; then bin=$BASELINE_DIR; fi
  ZERO_KERNELS="$bin/ze" "$bin/zero" bench -m "$MODEL" --ple "$PLE" \
    --expert-cache-max-slots 0 -ctk nvfp4 -ctv nvfp4 -p 512 -n 128 \
    -r 5 --seed 42 -o json > "$out/$arm.json" || exit 1
  jq -e '.runtime | .max_expert_cache_slots_per_layer==0 and
    has("expert_cache_file") and .expert_cache_file==null and .profiling==false' \
    "$out/$arm.json" || exit 1
done
```
