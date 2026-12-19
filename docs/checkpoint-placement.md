# Row 4 checkpoint placement

## Observed forks

A late sibling can match hundreds of tokens of the previous sequence
without sharing its final recurrent state. The first experiment adds
a checkpoint at the exact mismatch during replay. This is opt-in via
`--observed-forks` in the [replay harness](agent-replay.md). The server
keeps the existing schedule by default.

The session computes the common token count before rewind. It resumes
from live state or an exact compatible checkpoint, then feeds up to the
observed fork before capturing. A branch must diverge before the last
prompt token. Exact repeats, live appends, first use, explicit slot
restoration and visual prompts do not trigger this extra split. A
checkpoint or planned message boundary within 255 tokens before the
fork also suppresses it. This initial threshold uses the existing
256-token minimum for long prompt snapshots.

This experiment uses the history of the selected slot. It does not scan
other busy histories or use benchmark parent links to predict forks.
An interrupted feed can publish only the boundaries it actually reached.
The harness limits the trial to text in RAM, with no draft model. Zero
RAM disables extra splits.

## Other placement policies

The [session](../src/serve/generate.cpp) tests each policy separately against
the periodic schedule. All use the same token comparison, linear lookup and
[state validation](../src/runner/state.cpp). A matching KV prefix supplies
a candidate position. Restoring it requires all the segment rows and whole
buffers needed at that position. The final prompt token still runs through
selection. A repeat can therefore reuse at most the prompt length minus one.

* `turns` updates the replaceable checkpoint before the last prompt token
  for prompts of at least 256 tokens, even if the new suffix is short.
  Restoring that exact boundary avoids another capture. The existing
  last-message split remains available for edited tool results.
* `tail` tries one extra checkpoint at an existing feed boundary, at least
  256 tokens in. The remaining distance must fit in the chunk just completed.
  It skips a mandatory capture or a position just before final selection.
  The store rejects a duplicate or another optional checkpoint on the same
  path. A conservative headroom check allows for two snapshots of the
  current size. The optional capture cannot evict other entries and goes
  first under local or pooled pressure. It never resets the periodic timer.
* `space64` and `space256` keep the newest intermediate state in each
  aligned interval. `cap3` instead removes older intermediates until at
  most three remain, where possible. Both protect the earliest ancestor,
  known forks, current ends and entries with other readers. The
  [store](../src/runner/checkpoints.cpp) compares the full prefix before
  pruning. Unrelated paths remain eligible for normal budget eviction.
  Spacing acts at admission, so it can reduce retained memory without
  avoiding the original transfer.

These are RAM retention hints. Named snapshots and the disk format stay
unchanged. No placement option changes the model's arithmetic.

## Reproduction

Use the [replay build and environment](agent-replay.md). Assign the
frozen row 3 build directory to `before` and the experimental build to
`after`. The timing run alternates the order of the two executables.
The independent diagnostic pass requires an unused verification directory.

```sh
out=build/multi-agent-cache/4
scripts/checkpoint_placement_traces.sh "$after" "$out/traces"
"$after/qwen4_agent_diagnostics" "$MODEL" "$PLE" 2 1024 \
  "$out/traces/late-320.json" --observed-forks --verify "$out/check"
scripts/bench_agent_replay.sh "$before" "$after" "$out/traces/late-320.json" \
  2 1024 "$out/paired" --placement-pair periodic observed
scripts/bench_agent_replay.sh "$before" "$after" "$out/traces/edit.json" \
  2 2048 "$out/edits" --placement-pair periodic tail
```

For each trial run the diagnostic binary once with `--verify` and once
without. Use only the latter for memory and transfer totals. Cold checks
allocate their own state. Compare the verification directory's `logits.f32`
against the periodic reference with `cmp`, and compare each turn's IDs and
finish reason. The [trace generator](../scripts/checkpoint_placement_traces.sh)
uses fixed token histories and serialized tool responses.

The diagnostic fields `matching_kv` and `cached` distinguish the matching
extent from the usable boundary. `fork_at` is the attempted capture
position, with zero meaning none. `prefill_feeds` counts feeds before the
final selection. `recurrent_bytes` sums copied whole-state buffers and
`slot_checkpoints` counts retained entries in the selected slot. A
capture attempt can fail to retain anything under memory pressure.

## First GPU checks

The reference is the accepted row 3 build at `d4b3eb2`. Both variants
used the Arc 140T, Qwen4 35B-A3B, BF16 engram, NVFP4 keys and values,
two slots with 1,024 positions each (1,536 for the 1,024-token fork), seed 42,
four generated tokens and
2,048 MiB checkpoint RAM unless specified. Each run checked for resident
experts and disabled profiling. Local commands, fixture hashes and
logit files are under `build/multi-agent-cache/4/`.

The revised build’s 35 turns below matched independent cold requests and the reference
logit files byte for byte. The verifier also compared IDs and finish
reasons. Numbers in the last two columns are cached tokens in turn order.

| Trace | Row 3 periodic schedule | Observed forks |
| --- | --- | --- |
| 320 shared tokens | 0, 0, 0, 0 | 0, 0, 320, 320 |
| 319 shared tokens | 0, 0, 0, 0 | 0, 0, 319, 319 |
| 1,024 shared tokens | 0, 0, 0, 0 | 0, 0, 1,024, 1,024 |
| 320 shared, 96 MiB | 0, 0, 0, 0 | 0, 0, 320, 320 |
| Earlier end replaced in the same slot | 0, 256, 0, 0, 0 | 0, 256, 0, 576, 576 |
| Earlier end retained on another slot | 0, 256, 256, 256, 256 | 0, 256, 256, 576, 576 |
| 320 shared, sampled follow-up | 0, 0, 0, 0, 335 | 0, 0, 320, 320, 320 |
| 320 shared, zero RAM | 0, 0, 0, 0 | 0, 0, 0, 0 |

For the ancestor cases, prepend the first 257 tokens of the parent to
the 576-token fixture as a separate seed request. Use `--split-seeds`
to keep the seed slot occupied for the next turn. Its 256-token end
then survives in the other slot. The first branch restores 256 and
replays 320 tokens to reach the new checkpoint at 576.

For sampling, use temperature 0.7 on the 320-token fixture and append
a fifth turn with token 1800 added to the fourth prompt. The last two
siblings each feed just 16 tokens, below the existing minimum for an
end snapshot. The follow-up therefore evaluates 17 tokens instead of
two. This is a reason to compare turn-end placement separately.

## Capture cost and a tight budget

The first implementation retained the old end-snapshot rule. At 2,048 MiB,
the four requests took 4.397 s with row 3 and 3.661 s with observed forks
by median. The experiment finished sooner in all five pairs. The first
late sibling took 1,039 ms to its first token versus 891 ms. The two
later siblings took 573 and 419 ms versus 1,060 and 885 ms.

At 96 MiB only one checkpoint fits. Saving the 335-token end evicted
the new 320-token fork immediately. All siblings missed and the number
of evictions rose from three to six. The revised experiment measures
the existing 256-token end-snapshot threshold from the captured fork.
A short suffix no longer triggers another full recurrent copy. A suffix
of at least 256 tokens still qualifies. Exact repetition of a short
branch can therefore replay its suffix instead of just its last token.

The following counts use separate diagnostic runs without the verifier's
cold requests. Device-to-host bytes include all transfers in the wave.
The default budget here is 2,048 MiB. Add `--ram 96` to reproduce the
one-checkpoint case.

| Policy | MiB | Evaluated / replayed | Device to host, bytes | Unique retained bytes | Evictions |
| --- | ---: | ---: | ---: | ---: | ---: |
| Row 3 | 2,048 | 1,344 / 960 | 279,643,648 | 279,643,648 | 0 |
| First trial | 2,048 | 704 / 320 | 205,992,576 | 205,992,576 | 0 |
| Revised | 2,048 | 704 / 320 | 139,653,504 | 139,653,504 | 0 |
| Row 3 | 96 | 1,344 / 960 | 279,643,648 | 69,910,912 | 3 |
| First trial | 96 | 1,344 / 960 | 478,155,904 | 69,923,072 | 6 |
| Revised | 96 | 704 / 320 | 139,653,504 | 69,742,592 | 1 |

The revised 320-token experiment used one prefill feed on the parent,
two on the first sibling and one each on the remaining requests. Each
of the first two requests copied 66,158,592 bytes of whole state. The
later siblings needed no captures. With the larger budget the selected
slot retained two checkpoints, compared with three in the first trial.
At 96 MiB the only eviction replaced the parent's end with the shared
fork. The revised path reduced host writes by 50% against the row 3
control at either budget.

## Revised timing and scope

With the original 2,048 MiB limit, each build ran one discarded warmup
and five measured waves in alternating order. Times below are medians.
TTFT is measured from request arrival, separately for each turn.

| Policy | Workflow, s | Turns/s | Parent TTFT, ms | First sibling, ms | Second sibling, ms | Third sibling, ms |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Row 3 | 4.509 | 0.887 | 1,031 | 880 | 1,159 | 883 |
| Revised | 3.672 | 1.089 | 1,078 | 1,014 | 511 | 420 |

The revised build finished sooner in all five pairs, reducing the
workflow median by 18.6%. The first sibling cost 134 ms extra. A
workload with only one returning branch may never recover that cost.
The fixture deliberately serializes requests, so it tests reuse after
publication and does not measure simultaneous cold starts.

## Return paths and memory cost

The other policies passed 50 more cold comparisons, including a compacted
history, a 96 MiB tail check and a return to an edited tool result.
Logits matched the row 3 files byte for byte. The token fixtures generate
one token per turn to leave a precise live boundary. The tool fixtures
generate up to four. `edit` and `tailappend` use a 2,048-token context.

The table gives periodic and trial values in that order. Each whole-state
copy costs 66,158,592 bytes. Transfer totals include whole state and KV.
Counts are from separate diagnostic runs without cold requests. All
histories here ran on one selected slot. After a branch its entry count
includes both histories.

| Trace and trial | Evaluated tokens | Replayed tokens | Whole copies | Host writes, bytes | Final entries |
| --- | ---: | ---: | ---: | ---: | ---: |
| `turns`, turns | 722 / 482 | 242 / 2 | 1 / 3 | 69,731,712 / 203,865,216 | 1 / 1 |
| `append`, turns | 640 / 640 | 0 / 0 | 1 / 5 | 69,731,712 / 337,998,720 | 1 / 1 |
| `loop`, turns | 541 / 541 | 1 / 1 | 5 / 8 | 336,576,000 / 535,458,816 | 5 / 5 |
| `edit`, tail | 4,080 / 2,032 | 2,304 / 256 | 3 / 4 | 244,139,136 / 287,396,608 | 3 / 4 |
| `tailappend`, tail | 1,520 / 1,520 | 0 / 0 | 1 / 2 | 81,379,712 / 147,550,464 | 1 / 2 |
| `return`, space64 | 556 / 556 | 5 / 5 | 5 / 5 | 336,576,000 / 336,576,000 | 5 / 5 |
| `return`, space256 | 556 / 582 | 5 / 31 | 5 / 6 | 336,576,000 / 403,037,312 | 5 / 5 |
| `return`, cap3 | 556 / 582 | 5 / 31 | 5 / 6 | 336,576,000 / 403,037,312 | 5 / 4 |

Cold prefill used one feed on the short token traces and two on the
longer and tool traces under both schedules. On the repeated 400- and
480-token prompts, the short-turn policy restored 399 and 479 tokens
instead of 319. It saved no work when every turn appended new tokens.
The compacted final prompt reused zero tokens with both schedules.

On each 1,360-token edit, the matching extent was 1,152. The optional
checkpoint at 1,024 left 128 tokens of replay and 208 changed tokens.
At 96 MiB the guard skipped the tail and retained just the normal end.
On exact appends the extra 66 MB bought no reuse.

The tool loop retained five entries before the edit with periodic or
64-token spacing, four with 256-token spacing and three with the cap.
The latter two lost the 400-token checkpoint, so the edited result
resumed at 374 and evaluated 41 tokens instead of 15. Final unique
host bytes were 336,576,000 for periodic and 64-token spacing,
336,878,720 for 256-token spacing and 270,720,128 for the cap.

## Paired timing

The integrated build repeated the comparisons on the same Arc 140T with
resident experts, profiling off, token-match routing and the row 3 shared
budget. Each line uses one discarded warmup and five alternating measured
pairs with fresh processes. Times are medians in milliseconds. The last
column measures arrival to first visible token on the affected returns,
in trace order. A tool-only response can have no visible token.

| Trace and trial | Row 3 workflow | Trial workflow | Change | Return TTFT, row 3 → trial |
| --- | ---: | ---: | ---: | --- |
| `turns`, turns | 2,797 | 2,202 | −21.3% | 276 → 48 and 385 → 48 |
| `append`, turns | 3,155 | 3,260 | +3.3% | 536 → 559 on the final append |
| `edit`, tail | 7,902 | 4,735 | −40.1% | 2,451 → 1,120 and 2,672 → 941 |
| `tailappend`, tail | 4,024 | 4,231 | +5.2% | 569 → 603 on the final append |
| `return`, space64 | 4,269 | 4,297 | +0.7% | 391 → 389 |
| `return`, space256 | 4,370 | 4,538 | +3.8% | 400 → 616 |
| `return`, cap3 | 4,316 | 4,529 | +4.9% | 389 → 623 |

Short-turn and near-tail snapshots won every pair on repeats and edits
respectively. Both incurred extra copies on exact appends, which ran
slower in four of five pairs. The cap saved 19.6% of final host memory
at a cost of 234 ms on the edited return. Neither spacing interval
saved final host bytes on this trace. Leave all three pruning trials
disabled outside explicit replay comparisons.

The integrated build also rechecked 17 turns with observed forks,
bringing its independent cold checks to 67 turns across 16 runs.
The 4,096-token case used 4,608 positions per slot. The parent and
first sibling each evaluated 4,112 tokens in five prefill feeds plus
final selection. Both later siblings restored 4,096 and evaluated only
16, saving 8,192 evaluations against row 3. Seeded sampling with a
follow-up, the 320-token fork and zero checkpoint RAM also matched
the reference logit files, selected IDs and finish reasons.

## Integrated fork comparison

The final build won all five pairs against each frozen build on
`late-320`. Median workflow and per-turn TTFT in milliseconds follow.
Each comparison had its own control and candidate waves.

| Build | Workflow | Parent | First sibling | Second | Third |
| --- | ---: | ---: | ---: | ---: | ---: |
| Row 3 | 4,506 | 1,072 | 895 | 1,095 | 883 |
| Observed forks | 3,631 | 966 | 1,162 | 431 | 415 |
| Row 0 | 4,488 | 1,071 | 883 | 1,110 | 883 |
| Observed forks | 3,607 | 993 | 1,012 | 438 | 413 |

The observed policy reduced elapsed time by 19.4% against row 3 and
19.6% against row 0. First-sibling overhead varied from 129 to 267 ms.
Later siblings avoided the 320-token replay in every measured wave.

## Throughput and responsiveness controls

Run the [fixed control](multi-agent-cache.md#reproducible-controls)
in row 3, row 4, row 4, row 3 order with five repetitions per process.
Every process reported zero expert cache slots, a null expert cache
file and disabled profiling. Mean pp512 moved from 647.70 to 651.19
tokens/s. Mean tg128 moved from 22.538 to 22.542. These small differences
do not establish a throughput gain. The fixed control does no checkpoint
placement.

Use the [row 3 controls](checkpoint-pool.md) at 1,024 positions per slot,
2,048 MiB checkpoint RAM, periodic versus observed. Use one slot for solo
and four for the concurrent traces. The ten-agent control uses `--closed`.
For a reverse comparison, swap the builds and use
`--placement-pair observed periodic`. The table always shows row 3 first.
Workflow is the median of five waves. Latencies pool all measured requests
per build, with p95 omitted below 100 samples.

| Control | Workflow, s | Median TTFT, ms | p95 TTFT, ms | p95 request, ms |
| --- | ---: | ---: | ---: | ---: |
| Solo, four turns | 2.161 / 2.024 | 178 / 184 | — | — |
| Ten agents, 40 turns | 28.130 / 28.115 | 5,581 / 5,328 | 7,338 / 7,209 | 8,372 / 8,300 |
| Unrelated, 24 turns | 24.099 / 23.886 | 2,014 / 2,019 | 3,352 / 3,195 | 5,284 / 5,838 |
| Unrelated, reverse order | 24.066 / 24.063 | 2,028 / 2,019 | 3,230 / 3,432 | 5,218 / 5,391 |
| Solo, six conversations | 10.686 / 10.721 | 148 / 148 | 878 / 872 | 1,012 / 1,005 |
| Unrelated, confirmation | 24.158 / 24.154 | 2,037 / 2,055 | 3,347 / 3,196 | 5,477 / 5,163 |

The short solo trace restored the same 319-token boundary on every
return. The longer control used the six-conversation fixture described
in [row 3](checkpoint-pool.md). Throughput and median TTFT were effectively
unchanged. The ten-agent timing waves still had one or two cold starts
before publication. Placement does not coordinate concurrent misses.

In separate four-slot diagnostic runs all 64 turns agreed on IDs and
finish reasons. Both builds evaluated 3,608 tokens and replayed 1,038
on the tool trace, with 14 local and 24 shared restores. The unrelated
trace evaluated 7,680 tokens, replayed zero and wrote 1,673,561,088 bytes
to the host on both builds. Neither diagnostic encountered a new fork.

### Unrelated request latency

Full-request p95 was higher in the first two comparisons and lower in
the third. Pooling **all 15 pairs** gives 360 requests per build. Median
request time was 3,905 ms for both. TTFT p95 moved from 3,347 to 3,328 ms.
Full-request p95 moved from 5,289 to 5,391 ms (+1.9%). The 16 and 17
requests over 5.5 seconds all came from the opening burst of four
simultaneous arrivals. Among the remaining 300 requests per build,
p95 was 5,001 and 4,957 ms respectively.

The pooled difference is sensitive to individual waves. Recomputing
the same nearest-rank p95 after omitting each pair in turn gave differences
from −74 to +202 ms. Swapping the two build labels within each complete
pair in all 32,768 combinations gave an absolute difference at least as
large as the observed one in 19,968 cases. This sensitivity check keeps
correlated arrivals together. The measurements do not establish a
repeatable slowdown or rule out a small one. Keep the opening burst in
future comparisons.

## Decision

**Row 4 is complete as an opt-in replay implementation.** Keep the
periodic server schedule and use the frozen row 4 build with periodic
placement as the row 5 control. Observed forks pay off when multiple
siblings return. Short-turn ends and natural tails help repeated or
edited histories but waste transfers on append-only work. Keep the
spacing and cap modes available for reproducing the trade-offs. Do not
combine them or enable extra captures by default.

The integrated binaries, build settings, hashes and raw controls are in
`build/multi-agent-cache/4/policies/` locally. The initial fork trial
and tuned build are in `candidate/` and `tuned/` alongside it.
