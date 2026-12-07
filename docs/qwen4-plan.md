# Qwen4-35B-A3B in zero: plan

Status: steps 1–4 done, 2026-12-07.
Reference implementation: `src/models/qwen4exp.cpp` in llama.cpp `e07f2c6cb`.
Files: `UD-IQ4_XS/…-00001-of-00002.gguf` plus the Q8_0 engram passed with `--ple`.
Shard 2 (an IQ4_NL copy of the engram) is never opened.

## The model

| | |
| --- | --- |
| Trunk | 40 layers, width 2048; block 40 is the MTP drafter (not loaded) |
| Token mixer | 30 gated delta-net (GDN) layers, 10 attention layers (every 4th) |
| Hyper-connections | 4 residual streams, low rank 256; replace layer norms and the output norm |
| MoE | 256 experts, 8 used, expert width 512, plus a gated shared expert of 512 |
| Attention | 16 query / 2 KV heads of 256, sigmoid output gate, sparse selection (QSA) |
| Engram (PLE) | layer 1 only; 3-gram, 16 table rows of 128 per token |
| Vocabulary | 248320 |

| Format | Tensors | GB | zero today |
| --- | --- | ---: | --- |
| IQ4_XS | expert gate and up | 11.41 | none |
| Q4_K | expert down | 6.04 | decoder (Vulkan) |
| Q5_K | embedding, GDN qkv+gate | 1.46 | none |
| Q8_0 | most dense projections | 0.88 | yes |
| Q6_K | output head, hyper-connection up | 0.55 | type known, no kernel found |
| F32, BF16, F16 | norms, PLE, indexer | 0.16 | check per kernel |

## Does it fit and how fast can it be

The machine has 30 GiB of RAM, shared with the GPU. Shard 1 is 19.1 GiB
(about 18.6 GiB without block 40). With a 32k context, FP32 KV adds 1.25 GiB,
indexer keys 0.3 GiB and recurrent state under 0.1 GiB, so about 20.5 GiB
before scratch buffers. 19 GiB was available with the desktop running when this
was measured. **This is the first thing to prove** (step 1). Weights must be
streamed into device buffers without a second resident copy.

One decoded token reads roughly 2.5 GB of weights: 1.0 GB experts, shared
expert and hyper-connections, 0.8 GB GDN, 0.4 GB output head, 0.3 GB attention.
At the measured 69.5 GB/s streaming limit that caps decode near 28 tok/s.
Real speed will be lower.

## Reuse

| Part | Source | Work |
| --- | --- | --- |
| Q8_0 projections, norm, conv, GDN, embedding, sampler | Qwen3.5 kernels | adapt shapes; GDN gate is sigmoid, not SiLU |
| Attention | Qwen3.5 `attn*` | 256-wide heads, 2 KV heads, sigmoid gate on the output |
| RoPE | Qwen3.5 | base 1e7, 64 dims; text positions are equal in all M-RoPE sections |
| MoE routing | Inkling's Vulkan MoE is the nearest design | new for Level Zero and for IQ4_XS / Q4_K |
| Hyper-connection mix and combine | none | new |
| PLE gate and dilated conv | none | new |
| QSA indexer and block selection | none | new |

QSA keeps the best 512 blocks of 4 tokens plus the unfinished tail. **Up to
about 2048 tokens every block is kept, so it equals ordinary causal attention.**
The first working model can therefore stop at a 2048 context and add QSA later.

## Engram

- Row indices: for n = 2 and 3, XOR the last n token IDs, each multiplied by its
  `ple.layer_multipliers` entry (64-bit), then for each of 8 heads take it modulo
  `head_vocab_sizes[h]` and add `head_offsets[h]`. EOS (248044), or a missing
  predecessor, makes that position and all older ones read as EOS.
- The CPU computes the indices and reads the 136-byte Q8_0 rows from disk into a
  shared buffer. The GPU dequantizes them and does everything else. This is the
  agreed exception to "per-token work runs on the GPU".
- One token needs 16 random reads. Issue them together; measure cold and warm.
- The GPU selects the next token, so the host reads its ID before it can fetch
  that token's rows. Decode already makes this round trip once per token.

## Steps

Each step ends with a check against llama.cpp tensor dumps
(`llama-eval-callback`), and follows the tests-first rule.

1. **Fit probe** (done, `ze_qwen4_fit`). Allocate and fill the weight and state buffers.
   Result with the desktop running and a 2 GiB floor: weights (18.54 GiB) and a
   2048 context fit with 2.2 GiB left; a 32768 context stopped about 1 GiB short
   with 20.4 GiB available at the start. Scratch buffers are not counted.
2. **Loading** (done). `Qwen4Config`, shard 1 alone, `--ple`; reject a wrong or short table.
3. **Engram on the host** (done). Hash and row reads. The dequantized rows of a
   4-token prompt with an EOS match llama.cpp, in values and total sum.
4. **CPU reference.** Decoders for IQ4_XS, Q5_K and Q6_K, then one layer of each
   kind, hyper-connections and PLE. Independent of the GPU code, per AGENTS.md.
   **Done** for the whole trunk: `build/qwen4_check MODEL ENGRAM TOKEN...
   [--logits FILE]` compares with `llama-debug --save-logits`. Decoders equal
   ggml's bit for bit. On prompts of 5, 19 and 24 tokens the likeliest token
   matches; logits differ by up to 1.8 (rms 0.36) because llama.cpp quantizes
   activations to 8 bits and the reference stays FP32. With ggml's dot products
   and F16 K/V substituted in, layers 0–5 were identical for a one-token prompt.
   llama.cpp used F16 K/V even with `-ctk f32 -ctv f32` in `llama-debug`.
   Tolerances for later GPU checks must be against this reference, not llama.cpp.
5. **Kernels**, in this order: new format decoders, hyper-connections, GDN layer,
   attention layer, MoE, PLE, head.
   **Format decoders done** (`shaders/ze/dense_{iq4xs,q4k,q5k,q6k}`, single token,
   FP32): warm, 8-row-per-group runs at IQ4_XS 60–68, Q4_K 71, Q5_K 72, Q6_K
   62–64 GB/s on the 140T. Warm the GPU up before timing; cold runs read half.
   **Hyper-connections done** (`src/qwen4_ze_hc.*`: norm, Q8_0 down, SiLU, Q6_K up,
   mix, combine), checked against the CPU operations. Not yet profiled.
   **GDN layer done** (`src/qwen4_ze_gdn.*`): Qwen3.5 `conv` and `gdn` kernels, a
   sigmoid output kernel, checked against the CPU operations over five tokens.
   **Attention layer done** (`src/qwen4_ze_attn.*`): FP32 KV, new `attn_g8` (8 query
   heads per KV head), Qwen3.5 prep and merge; checked up to position 2046.
   **Mixture of experts done** (`src/qwen4_ze_moe.*`): routing on the GPU, expert
   decoders that take the expert from the route buffer. Not yet profiled.
   **Engram input, embedding and head done** (`src/qwen4_ze_ple.*`,
   `src/qwen4_ze_head.*`). Sampling is wired up in the whole-model runner.
6. **Whole model, context ≤ 2048.** Greedy tokens match; `zero --prompt/--conversation`
   with the Qwen4 chat template; `zero bench`.
   **Runner done** (`src/qwen4_ze.*`, `build/qwen4_ze_check MODEL ENGRAM build/ze
   [--layers N] TOKEN...`): on the real weights all 40 layers, the logits and the
   greedy token match the CPU reference (5e-6 relative). `zero -m MODEL --ple
   ENGRAM` runs on it at about 12 tok/s. The load check counts `GPUReclaim` as
   free. **`zero bench` done** (`--ple`): pp128 12.3 tok/s, tg64 10.9 tok/s.
   Batched prompts (decided 2026-12-07) follow Strata: experts grouped over the batch, matrix engine,
   FP16 or int8 activations, drift measured against the exact result. Grouping kernel `moe_group` done;
   next the grouped expert products and the batched graph. **Batched graph done** (chunks of 32):
   pp512 16.9 to 31.9 tok/s. Open: drift (KL 0.03 nats on one 35-token check, from activation
   rounding), then batched Q5_K and Q6_K.
7. **QSA**, then longer contexts.
8. **Speed:** batched prefill, per-kernel profiles. MTP drafting after that.
9. **Vulkan** port, then Q8_0 KV on both.

The riskiest kernel is the IQ4_XS expert projection: it is 56% of the weights and
its codebook-and-sign blocks are awkward to decode on a GPU.

## Decisions

- **Backends.** Level Zero first, then Vulkan once the whole model matches the
  CPU reference and llama.cpp. The user wants Level Zero and is considering
  Vulkan too ("maybe also do vulkan").
- **KV precision.** FP32 for now. Q8_0 KV is wanted later; the llama.cpp command
  in use has `-ctk q8_0 -ctv q8_0`, so compare against an F32 KV run until then.
- **Open:** if it does not fit with the desktop running, a shorter context or a
  closed desktop. Choose after step 1.

## Not included


Images, MTP drafting in the first version, the Q8_0 and BF16 main-model files,
and `zero serve` support.
