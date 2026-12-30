# How we sped up Qwen4 prefill on Arc 140T

The most useful question was **what can the next output reuse?** A token can
reuse decoded weights. An output row can reuse activations. A recurrent row can
reuse a key, a query and two gates. Once we knew which work we could share, we
could decide whether another tile was worth the registers.

This guide covers the handwritten Xe kernels through `681c457`. The shape of a
matrix tile below is **tokens × output rows per native SIMD8 subgroup**. For
experts, tokens are entries in one expert's routing list. A work-group contains
several subgroups. The [dispatch code](../src/runner/prefill_record.cpp) sets
the grid, and the linked assembly files show what each subgroup does. The
adjacent OpenCL baselines sometimes use older tile sizes.

| If the problem is… | Start here |
| --- | --- |
| A larger tile runs slower | [Register budget](#budget-the-registers-before-widening-a-tile) |
| The matrix engine waits on memory or FP32 work | [Scheduling](#schedule-the-next-operation-before-the-current-one-finishes) |
| Every subgroup repeats the same unpacking | [IQ4_XS layout](#move-repeated-data-rearrangement-out-of-the-hot-loop) |
| Gates or reductions repeat across outputs | [HC, GDN and MTP](#reuse-work-outside-matrix-multiplication) |
| A whole pass, dispatch or memory round trip looks avoidable | [Earlier optimizations](#earlier-optimizations) |
| The trace improved but the model barely moved | [Acceptance checks](#decide-whether-to-keep-a-change) |

## What changed in the model benchmark

Each row compares a change with its own baseline on Arc 140T, using Qwen4
35B-A3B IQ4_XS and the BF16 engram. The numbers are percentage changes in
**median unprofiled throughput** from [`zero bench`](inference-benchmark.md).
PP measures prompt processing at the given length. TG32 measures generation
separately. Positive means faster. The comparisons use different baselines and
run counts, so the percentages cannot be added.

| Commit | Change | PP512 | PP1024 | TG32 |
| --- | --- | ---: | ---: | ---: |
| `1c48d94` | GDN shares loads across two rows | +2.68% | — | −0.13% |
| `7366785` | IQ4_XS forms pair indices with a nibble swap | +0.51% | +1.09% | −0.08% |
| `5af4f74` | Q5_K fits 48 × 8 in 128 registers | +1.19% | +1.81% | +0.11% |
| `a51e207` | Q8/A16 doubles output rows to 32 | +1.66% | +3.04% | −0.46% |
| `246eeb0` | Joint IQ4_XS doubles routed entries to 64 | +1.96% | +1.10% | +0.02% |
| `3db9573` | Q5_K grows to 64 × 16 in 256 registers | +1.29% | +2.47% | +0.10% |
| `bcdf573` | Q4_K down uses 24 × 32 and staggered waits | +0.62% | +0.30% | −0.06% |
| `9bbcd45` | HC down uses 32 × 24 and two activation buffers | +3.28% | +1.79% | flat |
| `db7a4fa` | HC up mixes 32 tokens in stream pairs | +1.03% | +0.29% | −0.03% |
| `f0b06a2` | HC combine and norm handles 16 channels at a time | +0.74% | −0.17% | flat |
| `dd4225f` | GDN shares loads across eight rows | +1.81% | +2.82% | −0.01% |
| `6ac48dd` | Six IQ4_XS consumers share a new packed layout | +0.88% | +0.57% | +0.07% |
| `400926d` | Q5_K pipelines value and error loads | +1.19% | +0.85% | +0.20% |
| `27c98ec` | Q5_K overlaps DPAS with FP32 updates | +0.63% | +0.15% | flat |
| `681c457` | Q4_K down grows to 32 × 32 | +0.63% | +1.54%¹ | +0.48%¹ |

A dash means no result is quoted. The Q5_K overlap row includes the follow-up
runs. To inspect any change alongside its measurements, use the short hash,
for example `git show 3db9573`.

¹ One unusually slow baseline affected both PP1024 and TG32. The last row
includes all runs. The median of the six **paired** PP1024 changes was +0.74%,
and four of six favored the new kernel. The median of 14 paired TG32 changes
was +0.04%. PP128 split two pairs each way, with pooled median −0.18% and
mean +0.47%. Treat generation and short prompts as inconclusive. The clearest
result was PP512, from 660.30 to 664.47 tokens/s over 36 samples per build.

## Budget the registers before widening a tile

On this target one general register (GRF) holds eight FP32 values. An 8 × 8
DPAS output therefore needs eight GRFs to stay live. Count the independent
outputs first, then add operands, addresses, headers, products in flight and
the thread payload. This is a lower bound for a fully resident FP32 tile.

| Work kept live | Calculation | GRFs for sums alone |
| --- | --- | ---: |
| Q5_K, 48 tokens × 8 rows | 48 × 8 / 8 | 48 |
| Q8/A16, 16 tokens × 32 rows | 16 × 32 / 8 | 64 |
| Q5_K, 64 tokens × 16 rows | 64 × 16 / 8 | 128 |
| Q4_K, 32 entries × 32 rows | 32 × 32 / 8 | 128 |
| Joint IQ4_XS, 64 entries × 8 rows × gate and up | 64 × 8 × 2 / 8 | 128 |

The 128-GRF mode can keep more hardware threads available to hide latency.
The 256-GRF mode lets a thread keep more useful work in flight. A 64 × 16
Q5_K tile consumes the entire smaller budget before loading a single operand.
The earlier 48 × 8 kernel fit because it kept one set of eight decoded rows
and staged activations in shared local memory (SLM). Both decisions improved
throughput at different points in the series.

**Unrolling and keeping data live are different costs.** The
[Q8/A16 kernel](../shaders/qwen4/dense/q8_xmx_a16/.text.q8_xmx_a16.asm)
steps through four consecutive 32-channel blocks per loop, reusing registers.
It keeps four eight-row panels for the current work and shares them across
two eight-token tiles. Each activation now feeds 32 rows. `A16` describes
the INT16 activation split into signed high and unsigned low bytes. The
32-row tile leaves that representation unchanged. The best 128-GRF trial
lost 1.03% at PP512. In a separate trace the selected 256-GRF kernel went
from 110.33 to 96.87 ms across 190 projections.

## Schedule the next operation before the current one finishes

### Q5_K projection

The [Q5_K assembly](../shaders/qwen4/dense/dense_q5k_prefill/.text.dense_q5k_prefill.asm)
uses three kinds of overlap. Each one depends on a different register becoming
free.

1. **Hide the work-group barrier.** Half the subgroups publish FP16 values and
   half publish their rounding errors. Signal the barrier, decode private
   weights while peers arrive, then wait before reading the shared tile. Even
   a subgroup with no live output rows must reach the barrier.
2. **Hide the next load.** Both eight-row products read the same activation
   tile. Once both have consumed its value registers, refill those registers
   from SLM. The error registers have their own last reader. Keep the 256-channel
   block header and fifth bits through all eight 32-channel steps.
3. **Hide part of the next matrix product.** The matrix engine writes one
   result to `r116..123` and the other to `r244..251`. After the first result's
   scale updates, start the next tile's DPAS in the freed range. The FP32
   pipeline can still finish rows 8–15 from the other range. Keep the current
   activation sum in `r112` through the final minimum update.

The useful distinction in handwritten scheduling is **last read versus result
ready**. A send may have consumed an address while its data is still in flight.
Wait for source consumption before overwriting an address or payload. Wait for
destination completion before reading the result. A global wait at each step
would serialize independent work. Removing a necessary wait can give rare,
input-dependent corruption.

Wider rows also have a cost. Compared with 64 × 16, the 32 × 24 trial lost
0.69% at PP512 and 24 × 32 lost 2.96%. Both reused the decoded weights across
fewer tokens. These experiments changed both dimensions, so they cannot
isolate the effect of row count alone.

### Q4_K expert down projection

The [Q4_K assembly](../shaders/qwen4/moe/moe_q4k_f16/.text.moe_q4k_f16.asm)
first grew to 24 entries × 32 rows. Each set of eight rows starts decoding as
soon as its own header and panel arrive. The 32-entry version needed another
32 accumulator GRFs. Here is how it fits in 256.

| Registers | Lifetime |
| --- | --- |
| `r4..99`, `r213..244` | Keep all 32 × 32 FP32 sums through the reduction. |
| `r100..163` | Decode four weight tiles once per 32-channel step. |
| `r164..179`, `r197..212` | Alternate activation tiles. The second range holds headers until scale extraction finishes. |
| `r245..252`, `r180..187` | Alternate products. Rebuild a tile of ones in the second range after its last product feeds the FP32 updates. |

Multiplying by ones gives the activation sum used by the Q4_K minimum term.
After that DPAS reads tile 0, refill its buffer with tile 2 while tile 1 is
available in the other buffer. Repeat for tiles 1 and 3. Unrolling adjacent
steps lets the low nibble use a mask directly and the high nibble use a fixed
four-bit shift. Each output still receives its scale and minimum updates in
the original order.

Here is the critical stretch of route tile 0, simplified to show dependencies.
The two loads can run while the FP32 pipeline consumes the sum.

```text
DPAS $0        read tile 0 from r164..179 and compute its sum in r245..252
wait $0.src    the activation registers can now be overwritten
load $1, $2    fetch tile 2 into r164..179
wait $1,2.src  release both load addresses for reuse
wait $0.dst    the sum is now safe to read
MAD            apply the minimum term for tile 0
               process tile 1 using the other activation buffer
wait $1, $2    tile 2 must be ready before its first DPAS
```

Two work-groups start at entries 0 and 32 and advance by 64. An expert with
73 routes exercises both groups, the next iteration and a partial final
eight-entry tile. The [known-answer test](../src/layers/moe_joint_test.cpp)
reverses the routes, alternates contributing weight blocks and checks that
padding stays untouched. This catches a wrong route or stale buffer even if
the output still looks numerically plausible.

## Move repeated data rearrangement out of the hot loop

The [joint IQ4_XS kernel](../shaders/qwen4/moe/moe_iq4xs_joint/.text.moe_iq4xs_joint.asm)
computes gate and up from one activation and writes the combined result
directly in the down projection's FP16 layout. Three changes built on this.

* **Look up two channels at once.** Swap the middle nibbles of a 16-bit word
  so that each byte indexes two adjacent channels. A 256-entry SLM table
  holds one four-byte pair per index, 1 KiB total. Start activation reads
  alongside panel reads and alternate address registers for the gathers.
* **Reuse the decoded pair.** Going from 32 to 64 routed entries let eight
  token tiles share gate and up weights. Load paired panels, retain headers
  over a 256-channel block and prefetch the next activations during DPAS.
  This version kept a 64-work-item group. Layer zero has its own A16 path.
* **Do the swap once during packing.** The [weight packer](../src/layers/dense.cpp)
  now arranges 32 rows as four groups of eight. Each full strip has 256 bytes
  of headers followed by four sets of 64-channel panels. Inside a panel the
  byte offset is `32 * word + 4 * lane`. A SIMD8 read gets the same word from
  eight rows. Four subgroups now cover the strip in a 32-work-item group.

That last change affected `moe_iq4xs`, `_a16`, `_f16`, `_joint`, `_m` and
`_m8`. The [resident loader](../src/runner/weights.cpp) and
[streamed expert reader](../src/runner/expert_reader.cpp) must agree on every
byte. [Packed expert format v2](expert-streaming.md) rejects stale files.
The codebook and the FP32 reduction order stayed the same.

**Why stop at 64 entries?** A 96-entry trial needed 192 GRFs for sums and
gave up an activation buffer on long lists. It lost 4.41% at PP512 and 3.85%
at PP1024. A 128-entry tile would need all 256 GRFs just for sums. Two
64-entry passes sharing a lookup table lost 1.03% and 0.77%. In one recorded
prompt only 537 of 6,519 nonempty expert lists exceeded 64 entries, yet they
carried about half the assignments. Replay the actual list lengths to test
both the busy experts and the many short tails.

## Reuse work outside matrix multiplication

* **[HC down](../shaders/qwen4/hc/hc_down_prefill/.text.hc_down_prefill.asm)**
  uses 256 GRFs for up to 32 tokens × 8 rows. Each input feeds two
  sets of four independent dots. Keep four inputs in flight by reusing
  the address and unpack registers once the weights are ready. Refill
  the first two buffers during the dots. Use the last two as reduction
  scratch before refilling them. This cuts the number of workgroups per
  token tile from 65 to 33. The last group repeats the four gate reads
  in its upper lanes and writes only the four valid outputs. Each lane
  is an output row. A weight and its activation never share a register
  bank.
* **[HC up and mix](../studio/_archive/hc_up_mix_batch16_old/variants/shipped/.text.hc_up_mix_batch16.asm)**
  changes the group from 16 tokens × 128 channels to 32 × 64. Each lane owns
  one channel. Gather across tokens, transpose once, then broadcast each
  activation across eight channels and reuse it for two streams. Fetch the
  next weight octet as the second stream finishes. All four gate vectors
  stay in 256 GRFs through mixing. Eight tokens at a time are summed in
  `acc0`-`acc7`. The historical `batch16` name remains.
* **[HC combine and pack](../shaders/qwen4/hc/hc_pack/.text.hc_pack.asm)**
  uses 128 GRFs. Combine the residual once, then use it for the sum of
  squares and the FP32 product with the next norm weight. Store the
  product as 16 vectors of eight lanes in the engram's key scratch.
  Each projection reads a 128-channel part in two block loads. At the
  model entrance and after the engram, pack the incoming residual directly.
  Since 2026-12-25 the product is stored below 128 tokens only: from there
  `hc_down_prefill_long` reads the residual and the norm weights itself.
* **[Gated DeltaNet prefill](../shaders/qwen4/deltanet/gdn_prefill/.text.gdn_prefill.asm)**
  first paired two recurrent rows in 128 GRFs. The 256-GRF version keeps
  eight 128-float rows in `r32..159` and shares keys, queries, sigmoid and
  decay across them. Offset the key and query banks by two GRFs to reduce
  conflicts with state reads. Tokens still advance in sequence. Preserve the
  lane reduction tree and the rounding of state times decay before the fused
  update. Compare the final state as well as the visible output.
* **[MTP draft projection](../shaders/qwen4/dense/dense_q5k_m8/.text.dense_q5k_m8.asm)**
  (`7d6eba8`) shares one embedding across four residual streams. Compute its
  FP32 lane sums once, then continue each residual in its original order.
  The isolated projection fell from 0.201 to 0.098 ms. Separate-process
  speculative throughput rose 0.82% overall and changed direction when the
  run order reversed. This was a different workload from the PP/TG table.

## Earlier optimizations

These are the earlier commits that led to the current kernels and execution
paths. They span several versions of the model runner. The timings below
come from individual commit records. Some measure one dispatch, others a
whole model. Early batching and later precision changes also had different
numerical baselines. Compare the two sides of each experiment directly.

### Put data in the order the next instruction needs

* **Feed XMX directly** (`3622023`, `7693c0c`). An early Level Zero Q8
  kernel on the preceding model used the order
  `[eight-token tile][block][word][token within tile]`. The packer kept a
  block in registers for both passes. The consumer issued the next loads
  before the current epilogue. Its whole-model profile tied the compiled
  tiled version. This is the earliest example here of a schedule later
  reused in Qwen4.
* **Replace gathers with adjacent reads** (`c2cb5b8`, `8f2e44b`,
  `c6081a2`). Pack eight tokens' values and rounding errors into tiles.
  The Q5_K copy subgroups went from eight token reads to two block reads.
  Combining adjacent 128-byte SLM messages then cut 40 reads to 20 per
  inner step. For the first tiling change, Q5_K fell from 212.93 to
  189.31 ms in the profile, packing rose from 4.33 to 5.98 ms, and
  unprofiled PP1024 stayed near 480 tokens/s.
* **Shorten address calculations where the range is proven** (`9bc2e0e`,
  `6e60f22`). Use stateful 32-bit offsets and subgroup block writes for
  buffers the host checks are below 4 GiB. Keep 64-bit addressing where a
  projection can cross that range. The FP16 packer saved about 5% per launch.
* **Keep fields for the lifetime of a block** (`380a840`, `0ba0556`).
  A Q5_K block has 256 weights. Its header and fifth bits serve eight
  32-channel steps, while each nibble panel serves two. Cache them for
  those lifetimes and advance the block address once. Caching metadata
  gained 0.57% at PP1024. The later panel and load-scheduling change
  gained another 1.07% in its own comparison. The current schedule
  reloads some panels to free registers for activations.

### Use exact integer identities in the decoder

The Q4_K and Q5_K changes (`9833950`, `0ba0556`) are easier to see with
two unsigned values, `a` and `b`, each at most 31.

```text
(a + 256*b) * 257 = a + 256*(a+b) + 65536*b
```

The middle byte is at most 62, so no carry can reach the next byte. Mask
out the middle byte and the two values now occupy separate 16-bit halves.
The FP16 bit pattern `0x6400` represents 1024, where adjacent representable
values differ by one. Insert the integer in the low mantissa bits and
subtract 1024 to recover the exact value. For example, 3 and 12 become
1027 and 1036 before subtraction. This builds a DPAS pair in one packed
word. The combined IQ4_XS and Q4_K load and unpack change in `9833950`
raised mean PP512 by 1.57% and PP1024 by 1.51%.

The former XMX HC down kernel (`9bbcd45`) used a related identity for signed Q8.
Zero-extend each byte and XOR with `0x6480`. Flipping bit 7 maps
`−128…127` to `0…255`. The resulting half represents `1152 + q`.
Subtract 1152, including for the endpoint `q = −128`. These transformations
preserve the stored numbers exactly.

### Amortize weight traffic across a prompt

* **Grow the batch in stages** (`202865e`, `7517c01`, `e31f0b3`). The
  original Qwen4 path grouped experts over 32 tokens. Later experiments
  grew chunks to 256 and then 1,024. The 1,024-token version kept attention
  slices at 256 and capped individual Q5_K dispatches at 512, so activations
  and partial sums stayed manageable. GPU time on a 5,000-token prompt
  fell from 2.74 to 2.40 ms/token for the combined changes.
* **Traverse the grid in reuse order** (`e31f0b3`, `ec8a220`). Schedule
  nearby queries against the same key segment. In the engram projection,
  let a row tile serve a 512-token slice. The latter cut projection time
  from 0.11 to 0.05 ms/token. Neither change required a larger per-thread tile.
* **Decode weights once for both activation planes** (`5717527`,
  `0b89c59`). The original DeltaNet Q5_K projection read the same weights
  in separate passes for the rounded value and its error. Reusing the
  decoded weights cut its time from 2.11 to 1.43 ms per prompt token.
* **Share across subgroups when a private tile is too small** (`0b45a64`,
  `373100f`). A 64 × 128 work-group tile decoded each Q5_K weight once
  per 64 tokens. Later, shrinking SLM from 35 to 17.5 KiB let two groups
  reside on a core. The extra barrier paid off, with kernel time moving
  from 0.42–0.47 to 0.28–0.31 ms/token. The later 128-GRF redesign used
  two smaller buffers for a different tile.

### Give each expert a compact list

1. **Find routes once** (`8b5eeb9`). Work-items mark an SLM bitmap per
   expert over 256-token windows and record each slot in four bits. Walking
   the set bits preserves token order. At 1,024 tokens grouping dropped
   from 1,950 to 131 microseconds per call.
2. **Pack once per list** (`7937af4`, `661c9b0`). Round counts up to
   eight and scan them to get each expert's start. Lay out activations
   in list order so every output slab can load them directly. A group
   beyond the live list exits uniformly before setting up the SLM table
   and reaching its barrier.
3. **Interleave eight rows** (`f6d9478`, `83fbe10`). At model load,
   place the same field of neighboring Q4_K or IQ4_XS rows side by side.
   The IQ4_XS gate/up kernel alone used 19% less time at 512 tokens.
   The later 32-row format extends this idea across four subgroups.
4. **Remove the intermediate arrays** (`9af878c`). Keep gate and up
   products in registers, apply SiLU and emit the down kernel's packed
   input. This removed 32 MiB of FP32 scratch at 1,024-token capacity.
   PP512 improved 2.19% and PP1024 improved 1.80%.
5. **Batch the scatter** (`9e45c58`). Fetch eight route IDs together,
   compute byte offsets with SIMD8 and place two eight-column results in
   adjacent registers for one 64-byte store. Mean PP512 rose from 552.08
   to 557.83 tokens/s. The current kernel writes 32 columns of a live
   route with one 128-byte store.
6. **Share an expert across the exact prompt tile.** The 16- and 32-token
   DFlash 2 expert and HC up kernels described here are archived in
   `f31361d`. The current default uses ordinary prefill with taps, following
   the [tail comparison](rfc-dflash2-qwen4.md). In `moe_iq4xs_m16`
   and `moe_q4k_m16`, SIMD8 lane `l` searches the eight route IDs for
   tokens `l` and `l+8`. The first match owns all 16 bits of the token
   mask. Duplicate groups exit before the IQ4_XS codebook barrier.
   The owner keeps a separate FP32 sum per match and writes each result
   to its original slot. IQ4_XS overlaps three activation reads with
   codebook lookups. Q4_K loads 64 activations per match, uses the first
   32 for the low nibbles and keeps the other 32 for the high nibbles.
   The 256-GRF layout holds all 16 of those loads in `r112..239`.
7. **Widen the search while bounding the live sums.** In
   `moe_iq4xs_m32` and `moe_q4k_m32`, lane `l` also searches tokens
   `l+16` and `l+24`. A 32-bit mask lets tokens in opposite halves
   share one read of the expert weights. When more than 16 tokens
   choose the same expert, each half elects its own first match.
   This keeps the same 16 accumulator slots and FP32 operation order
   even when all 32 tokens choose the same eight experts.
   On the Arc 140T with Qwen4 35B IQ4_XS, the combined 32-row graph,
   expert pair and HC up kernel cut a standalone 32-token prefill from
   274.2 to 241.4 ms against `f36a3ab`. The full 552-token DFlash 2
   prompt rose from 413.4 to 430.2 tokens/s over 20 warm pairs at a
   1,024-token context. Both measurements exclude profiling runs.

### Fuse only where the data dependency allows it

* **Hyper-connections** (`061d53a`, `9510e22`). Produce packed operands
  directly from normalization and compute gates inside the mixer. Then
  normalize the next connection's input while its residual is still in the
  combine kernel's registers. At 512 tokens that pair fell from 1,190 to
  861 microseconds. Skip the fusion where an engram convolution changes the
  residual before the next norm.
* **HC gate reuse** (`847605b`, `f5a1b61`, `d880b0c`). Reuse Q6_K gate
  weights across 16 tokens, keep a smaller tail path, make 32-channel
  activation segments contiguous and retain four streams' gates in registers.
  The 16-token step alone improved PP1024 by 1.17%. The later stream-pair
  schedule doubled the number of tokens again.
* **Exact HC prefill**. The first 16-token HC down kernel interleaved two
  independent FP32 dots, reusing each input for four output rows. The
  shared projection retains the decode reduction distances of 4, 2 and
  1 and sums the 16 parts in order. `hc_up_q6k_m16` keeps two expanded
  Q6_K rows and their scales in registers across the entire tile. Two
  activation buffers let it load one token while projecting the previous
  one. After the barrier, each SIMD8 subgroup mixes one token.
* **Use both dimensions of an HC up tile.** The original
  `hc_up_q6k_m32` projected two rows for one token at a time. Four
  FP32 rows reused the inputs more, but took longer in the first
  comparison. To fit two tokens as well, keep only the high word of
  each expanded Q6_K integer. The low word is zero for every code
  from −32 to 31. Four rows now fit in 64 GRFs. Scales, activations
  and accumulation stay FP32. Interleave eight independent dots
  and load both tokens in part order 0, 2, 1, 3 for each half.
  The workgroup covers 16 columns and stages 8 KiB of gates.
  Subgroups `2g` and `2g+1` mix adjacent SIMD8 strips for tokens
  `g`, `g+8`, `g+16` and `g+24`, reusing the four norm weight strips.
  Across 80 captured projections the mean of five paired GPU timing
  medians fell from 129.0 to 124.2 microseconds per projection. A
  local build of the unprofiled benchmark with DFlash2 enabled averaged
  153.94 and 154.45 PP32 over 48 samples per version. The exact tail
  was 32 tokens in those tests, so the kernel accounted for a smaller
  fraction of longer prompts. Both modes now use `hc_up_mix_batch16` for
  full tiles.
* **Check the reduction order before sharing HC up.** Plain prefill
  accumulates groups of eight inputs per lane. The exact kernel forms
  four-input dots and reduces across lanes in decode order. On 80 captured
  projections the largest difference in mixed output was only 3.82e-6.
  On the 129-token prefix of `prompts/prefill570.txt`, the first expert
  change occurred in layer 2. Across the 128 batched tokens and 40 layers,
  613 of 5,120 top-eight sets changed. Mean KL against decode on the eight
  standard cuts rose from 4.00e-7 to 2.69e-3 nats. Launching all 32-token
  tiles in one grid matched separate exact launches bit for bit. At 512
  tokens the 80 HC up calls took 89.6 ms in that grid versus 68.3 ms with
  the plain kernel, averaged over three profiled passes on the Arc 140T.
  The first six PP512 samples per build gave mixed results. A longer
  unprofiled PP512 comparison with 20 samples per build favored the
  plain kernel in both run orders, averaging 637.1 versus 617.5 tokens/s.
* **Reuse SLM across stream pairs.** The first 32-token HC down trial
  doubled the partial sums to 40 KiB and slowed the kernel. Moving the
  sum of squares into the packer and processing streams in pairs cut
  this to 16 KiB for four rows. Eight rows use 32 KiB. Subgroup `g`
  folds the first stream pair for tokens `g` and `g+16` into four
  registers. After a barrier, the last two streams reuse that SLM.
  The final weighted sum visits streams in decode order.
* **Check the rounding inside the dot product.** On the Arc 140T,
  splitting each FP32 input losslessly into three BF16 components still
  changed results with floating-point DPAS. Even one DPAS per multiply-add
  differed from decode on 4,361,970 of 10,485,760 sampled 16-channel dots
  across 80 HC connections. The SIMD8 FP32 control matched every dot.
* **Measure the whole exact tail.** A trial packed the FP32 products
  `x*w` once for all 65 workgroups, leaving reciprocal RMS scaling until
  after the ordered dot products. Storing each 128-channel part as 16
  vectors of eight lanes allowed two block reads. The packer and projection
  matched decode and were faster in isolation. On the 32-token DFlash2
  graph, the original averaged 223.2 ms, packed SIMD8 221.0 ms and packed
  SIMD8 with integer DPAS for Q8 expansion 233.3 ms over 26 runs each.
  The small SIMD8 gain did not hold across repeated 552-token prompt and
  128-token generation runs. Those trials packed in a separate pass.
* **Account for fusion when comparing plain HC down with exact HC down.**
  On Qwen4 35B IQ4_XS, replacing plain XMX with the packed FP32 projection
  for full 32-token tiles reduced PP512 from 634.7 to 546.9 tokens/s.
  Fusing the preceding residual update into the packer narrowed the gap
  in a second comparison, from 615.6 to 585.9 tokens/s. Each comparison
  used four unprofiled samples per variant. TG128 changed by less than
  0.5%. The FP32 variants produced identical logits to each other on eight
  prefixes of `prompts/prefill570.txt`. Mean KL against decode fell from
  8.47e-4 to 4.00e-7 on that fixture. This changes plain prefill numerics.
* **Use one FP32 path for plain and exact prefill.** Both graphs now
  [record the same pair of kernels](../src/runner/hc_prefill.hpp).
  Full 32-token tiles and 8-, 16- and 24-token tails share the same
  arithmetic. On the Arc 140T, 24 unprofiled PP512 samples per variant
  averaged 641.4 tokens/s for the former XMX path, 609.2 for fused FP32
  and 612.4 after interleaving four rows and pairing tokens in the
  reduction. TG128 averaged 23.68, 23.64 and 23.58 tokens/s respectively
  over eight samples per variant. Smaller dispatches of 32–256 tokens
  cost more than they saved in cache traffic. The isolated projection
  improved by about 5%, but the PP512 difference between FP32 schedules
  was within run-to-run variation. Both produced the same logits on all
  eight prefixes.
  With the 552-token DFlash2 prompt, seed 42, seven draft tokens and
  a 1.1 repeat penalty over 64 tokens, the FP32 schedules accepted
  94 of 163 drafts. The previous XMX run accepted 98 of 143 and generated
  different text. That makes TG128 sensitive to the changed draft workload.
* **Time both sides of a layout change.** Assigning one token to each
  SIMD8 lane lets HC down broadcast Q8 weights and replace horizontal
  shuffles with vector additions. A transposed layout sped up the
  projection, but the packer had to scatter the products. Packing
  eight tokens together reduced that cost. On 512 captured tokens, the
  three-buffer token mapping saved 31 µs in the projection and added
  70 µs in the packer compared with the first eight-row channel mapping.
  The fastest schedule kept the original 128-GRF packer and used four
  input buffers in the projection.
* **Reuse each input across eight rows.** On the Arc 140T with Qwen4
  35B IQ4_XS, eight unprofiled samples per variant in both run orders
  averaged 604.6 PP512 for four-row FP32 (`b2aad40`), 642.2 for eight-row
  FP32 and 652.6 for the former XMX path (`e6e6a00`). TG128 averaged
  23.68, 23.66 and 23.67 tokens/s respectively. These runs used seed 42
  and a 1.1 repeat penalty over 64 tokens. Both FP32 schedules produced
  bit-identical logits on all eight prefixes, with mean KL against
  single-token decode unchanged at 4.00e-7 nats.
* **Check the cost of expanding weights again.** Sixteen rows of 128
  FP32 weights fill all 256 GRFs. To leave space for inputs and sums,
  the 16-row trial held the Q8 bytes in 64 GRFs and expanded four rows
  at a time for each four-token panel. With 32 tokens, reusing SLM after
  each stream cut storage from 64 to 32 KiB and projection time from
  1.66 to 1.14 ms on 512 captured tokens. Eight rows took 0.88 ms.
  After fixing the gate address predicate to cover all eight lanes,
  8 rows × 32 tokens averaged 632.2 PP512 and 23.67 TG128 versus
  617.7 and 23.70 for 16 rows × 16 tokens.
* **Hold the token count fixed when testing more rows.** With 32 tokens
  per tile, doubling the rows from 8 to 16 cut the workgroups from 33
  to 17. PP512 fell from 621.7 to 606.5 in the first pair and from
  638.5 to 632.4 in the reverse order. Across eight unprofiled samples
  per variant, 8 × 32 averaged 630.1 PP512 and 16 × 32 averaged 619.4.
  Both averaged 23.71 TG128. All three tile shapes matched the eight
  saved FP32 logit vectors byte for byte.
* **Widen the signed Q8 integers once per stream.** Every integer from
  −128 through 127 has an exact BF16 representation. Convert the codes
  to FP32 and pack their upper words in registers. The discarded lower
  words are all zero. Apply each block scale in FP32 after the same
  four-channel dots as decode. This fits 16 rows × 128 codes in 128
  GRFs, leaving room for four FP32 inputs. As the last four rows finish
  using an input, refill its buffer for the next panel. On 512 captured
  tokens the projection fell from 1.14 to 0.88 ms in one comparison.
  Eight unprofiled samples per variant averaged 617.2 PP512 for the
  previous 16 × 32 schedule, 636.6 for this one and 632.0 for 8 × 32.
  The two run orders disagreed on which of the latter two was faster.
* **Split a 32 × 32 tile across two sets of subgroups.** With 256
  work-items, each set of 16 SIMD8 subgroups handles 16 output rows
  in its own 32 KiB of SLM. Both sets load the same inputs. The last
  workgroup computes only the four gate rows and the first set writes
  them. A second design used 128 work-items and reused 32 KiB in two
  sequential phases. It was slower on a single 32-token tile.
  In a fresh comparison with eight unprofiled samples per variant,
  8 × 32, 16 × 32 and parallel 32 × 32 averaged 635.3, 625.1 and
  634.6 PP512 respectively. TG128 averaged 23.66, 23.65 and 23.68.
  All three matched the saved FP32 logits. The 8- and 32-row schedules
  traded places when the run order reversed, so the extra shared memory
  and larger workgroup had no clear throughput benefit.
  On the 552-token DFlash2 prompt, all three generated identical text
  and accepted 94 of 163 drafts. The first two 16-row runs reached
  413 and 410 tokens/s, then 381 and 337 on the repeat. This variation
  makes the apparent DFlash2 speedup inconclusive.
* **Check the stride before replacing gathers with block reads.** In
  the 32 × 32 HC down trial, each SIMD8 subgroup reads 128 Q8 bytes per
  row. The next row starts 8,192 bytes later. A scalar load per row
  needed extra moves to recover the four-byte dot order, taking 1.012 ms
  versus 0.936 ms with gathers on 512 captured tokens. Four adjacent
  FP16 scales fit in one eight-byte read per row. Broadcasting each
  scale to two lanes, fetching norms during the final part reduction
  and interleaving four independent stream sums reduced kernel time
  from 0.942 to 0.917 ms in one run. The gain disappeared in the model.
  Eight unprofiled samples per variant averaged 630.8 PP512 for 8 × 32,
  628.7 for the previous 32 × 32 and 626.0 for the revised 32 × 32.
  TG128 averaged 23.67, 23.67 and 23.68 respectively. Five-token
  verification dispatches `hc_down_verify` separately.
* **Separate the short-tile gain from the model result.** The 8 × 32
  port loaded four scales at a time, converted the aligned low byte
  of each Q8 word directly to FP32, and fetched the third stream while
  reducing the first two. It prefetched norms during the last reduction
  and interleaved two weighted sums. The last group has only four gate
  rows. Skipping the unused dots and lane reductions cut a single
  32-token projection from 99–103 to 88–90 microseconds in three paired
  trials. In the model, PP32 averaged 214.4 tokens/s before and 212.4
  after across 64 samples per version. A separate 24-sample PP512 check
  averaged 635.5 and 634.3, with medians of 636.2 and 636.3. Without
  the gate shortcut, the port averaged 633.7 against a fresh 637.6
  baseline. The shortcut version matched all eight logit snapshots
  and the dense and sparse DFlash2 states. Keep the original 8 × 32.
* **DeltaNet** (`5084b37`, `afccca9`). One SIMD8 subgroup owned a complete
  output head, reducing in registers and avoiding an SLM barrier. That
  helped decode (5.1 to 4.4 microseconds per call) and was flat at 1,024
  tokens. A later joint alpha/beta projection shared the rounded input
  and its error, saving 60 launches per chunk on the 35B model.
* **Attention** (`3675204`, `fc66bee`, `25182f3`, `2367824`). Use the
  empty-segment marker to avoid writing or reading unused value sums.
  Preserve the ordered FP32 fold. Share pooled QSA keys across two queries
  and restrict the dense grid to visible 64-key runs. Keep the sparse
  layout available for queries that need it.
* **Produce the next operand in place** (`d97f1da`, `2367824`, `2316afb`,
  `a4b8b34`). The higher-precision prefill path introduced paired integer
  DPAS projections. DeltaNet output and attention merge then packed their
  results directly. When INT16 became the default, the first routed layer
  could reuse the shared expert's packed activations. Later routed layers
  still use FP16 inputs. These commits established the numerical baseline
  for the later scheduling experiments.

### Reduce work on the decode and verification paths

| Technique | Earlier commits | What changed |
| --- | --- | --- |
| Assign rows to SIMD8 subgroups | `cc977bd`, `cb4dcaf`, `008a1f2` | Q5_K gives a subgroup one row with uniform scales. HC up uses contiguous nibble reads. BF16 engram shares an activation read across two rows. |
| Pair adjacent reads | `b135f97`, `1f8193a` | Consume both halves of a Q4_K weight and activation pair, and pair IQ4_XS sub-block reads. |
| Lossless router storage | `03549ba`, `e5fc11c` | When every FP32 low word is zero and tiles are complete, store the high words and restore the bits before FMA. Keep the full representation otherwise. Share the matrix across execution paths. |
| Specialize the sampler | `4c57862` | Omit sampler packets for greedy selection. At top-p 1 use a shorter path that preserves the sequential draw. Overlap engram reads with trunk work. TG128 at top-p 1 rose 1.60%. |
| Verify several tokens together | `53c0576`, `eeda3cc`, `a850b84`, `70196e3` | Share expert weights, batch down projections and gather matching routes in SIMD8. Test every sharing count and inactive slot. |
| Start memory requests earlier | `b476eaf`, `d4aa749`, `d843dda` | Prefetch wide verifier activations and the next gate/up panels. Move the screen byte transpose to its packer and guard the final read. |
| Skip known work | `65c0dff`, `07bb6ac`, `bcee088` | Prepare MTP cache rows in eight-token tiles and omit draft-head work for known tokens. Compare the next draft's logits and acceptance decisions. |
| Preserve a wider logical reduction | `b5dc72b` | The DFlash2 BF16 projection uses vector block reads and native SIMD8 operations in the original logical SIMD16 accumulation order. |

The router and HC reduction changes in `03549ba` together saved 40 MiB of
router reads per token on the tested model and raised mean TG128 from
23.106 to 23.466 tokens/s. The follow-up removed redundant copies. A shorter
instruction sequence alone did less for the MTP screen. Its complementary
DPAS dots (`cc98635`) matched all 248,320 scores, with throughput inside
measurement noise.

An earlier adaptive draft experiment (`9d18b11`) had the GPU write indirect
launch arguments so later drafts could be skipped. A signalling barrier made
those arguments visible to the command streamer. Greedy wall-clock results
ranged from −4.2% to +2.4% across four prompts in a single alternating run.
This is a reason to compare accepted tokens per second on varied prompts
whenever a change affects how much speculative work runs.

### Save submissions and graph recording

* `e565dbc` submitted prepared layer lists together and synchronized once per
  physical chunk. `cee472b` and `3fd764b` batched engram and verifier work.
  This targets time between dispatches that a kernel-only timer misses.
* `799d8af` used the verifier for exact prompt remainders. `77e6906` kept a
  bounded set of recently used graphs for changing prompt lengths. Replay
  tests change the inputs and exercise eviction so a cache hit cannot
  accidentally reuse previous data.
* `2c2430c` combined ready sequences into eight-row target passes while
  keeping recurrent state, sampling and caches separate. Measure aggregate
  throughput and per-request latency separately for concurrent workloads.

### Two shortcuts that needed a second look

* **Zero spills can still tie.** The first handwritten Q4_K down kernel
  (`f3a30a4`) eliminated 352 bytes of spills and still took 0.25 ms/token.
  The later improvements shared more work and changed the load schedule.
* **Deleting an instruction can delete a delay.** Moving nine IQ4_XS
  bookkeeping values out of scratch (`f08b86f`) shortened the distance
  between instructions. Long lists exposed missing waits around predicates
  that passed the small fixture. `2d45435` restored those dependencies and
  added a 517-token, 2,048-channel case. Test long lists after rescheduling.

## Decide whether to keep a change

1. **Locate the cost.** Collect a separate GPU trace and group calls by
   projection or routing shape. On a 552-token trace, Q4_K down took 109.24
   of 990 ms. Saving 6% there saves about 0.66% of total GPU time if everything
   else stays constant. That is the scale of gain to look for in the model.
2. **Check the neighbors.** In paired PP512 traces the Q5_K span fell by
   3.36 ms while the following work grew by 0.54 ms. At PP1024 both spans
   shrank. The measurements gave no consistent evidence of a downstream
   regression. Compare the producer, the gap and the consumer together.
3. **Check bytes and resource use.** Exercise the tile boundary and one
   entry on either side, inactive rows, multi-block reductions and changing
   inputs. Check the loaded kernel's SIMD width, GRF count, spills and scratch.
   Run the [assembly check](../scripts/check_ze_asm.sh) and the full test
   suite. For `681c457`, eight logit snapshots and saved states at 552 and
   1,080 prompt tokens matched byte for byte. Mean KL against single-token
   evaluation stayed at 0.00084661473096051107 nats. The requirement is
   equality with the baseline, which already has nonzero KL.
4. **Measure unprofiled throughput.** Use the same model, engram, runtime
   settings and seed. Alternate baseline and candidate in ABBA and BAAB order.
   Record per-launch results and pooled medians. If TG moves when only prefill
   changed, inspect run-to-run variation before assigning a cause.

For a shader-only change with unchanged dispatch, freeze both complete kernel
directories and run each arm with the same executable. For a dispatch or
packing change, pair each build with its matching kernels and packed files.
Here is one arm of the recent comparison, with the paths supplied by the caller.

```sh
export ZERO_KERNELS="$kernel_dir"
./build/zero bench -m "$model" --ple "$engram" -p 128  -n 32 -r 9 --seed 42 -o json
./build/zero bench -m "$model" --ple "$engram" -p 512  -n 32 -r 9 --seed 42 -o json
./build/zero bench -m "$model" --ple "$engram" -p 1024 -n 32 -r 7 --seed 42 -o json
```
