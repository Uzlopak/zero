# Qwen-Image 2.1 in Zero

Status, 2026-12-24: the host side has started. `src/qwen-image/` holds the three
loaders, the sigma schedules, the noise generator and the PNG writer;
`src/reference/qwen-image/` holds FP32 references of the DiT, text encoder and VAE
decoder. The references were checked against stable-diffusion.cpp (step 0,
`tests/qwen-image/oracle.dgl`, 256x256): with F32 weights and one-block models
the text encoder agrees to 2e-6 and the DiT to 3e-5 once ggml's remaining
rounding is mimicked; the VAE agrees to 3e-4.

The VAE decoder runs on the GPU (step 2): `shaders/qwen-image/vae/`, recorded
as one batch by `src/qwen-image/vae_gpu.cpp`, FP16 convolution inputs and
weights on the matrix engine. On sd.cpp's 256x256 latent its pixels differ from
sd.cpp's by 3e-5, and at 512x512 it differs from the FP32 reference by 3e-4
(`qwen_image_vae_check` writes the PNG). Activations share one block
planned from a dry run of the recording (`src/qwen-image/scratch.hpp`): device
buffers, weights included, are 1.25 GB at 512x512 and, in the strips used from
1024x1024 up, 2.1 GB there and 6.1 GB at 2048x2048; the
plan's 1.5-2 GB estimate assumed FP16 tensors. Where the activations need more
than the driver's 4 GB for one allocation, one block of that size takes most of
them and the rest get their own. Not done yet: the middle attention stores its
whole score matrix, and nothing is timed or tuned.

The DiT (`shaders/qwen-image/dit/`, `dit_gpu.cpp`) and the text encoder
(`shaders/qwen-image/text/`, `text_gpu.cpp`, one layer at a time) run on the GPU
too, with INT16 activations in the large GEMMs and FP16 attention.
`qwen_image_check` runs prompt to PNG. At 256x256, against the FP32 reference:
conditioning 1.6e-3, first DiT step 1.4e-4; the 8-step latent is within 7e-3 of
sd.cpp's. 512x512 and 1024x1024 produce images but have no oracle. Device
buffers for the DiT are 4.6 GB at 256x256 and 5.8 GB at 1024x1024, the text
encoder's 0.9 GB. `zero image` (step 5) runs, and `zero serve --diffusion-model` (or `qwen-image` in the
`zero` menu) serves a page and `POST /v1/images/generations` on 127.0.0.1, one image at a
time, loading each stage per request. Chat and images in one server take turns, see [idle.md](idle.md). Not done: any timing or tuning (step
6), read-ahead for the text layers, and buffer reuse inside the DiT.

D1 is decided: INT16 (A16) for the large weight GEMMs, FP16/BF16 for attention
and the VAE convolutions. D2-D5 follow the recommendations below.

Zero has no image generation today. This plan adds Qwen-Image 2.1 text-to-image,
starting with the 8-step Turbo weights, on the Level Zero engine and Xe assembly
kernels. Editing, CFG for the base model, and a server endpoint follow later.

The architecture facts below come from stable-diffusion.cpp at e368242
(`~/workspace/stable-diffusion.cpp`: `src/model/diffusion/qwen_image_2_1.hpp`,
`src/model/vae/wan_vae.hpp`, `src/conditioning/llm_conditioner.cpp`,
`src/runtime/denoiser.hpp`) and from the headers of the local weight files.
The section [Corrections](#corrections-to-the-pasted-summary) lists the claims
in a pasted web summary that those sources contradict.

## Weights on disk

`~/models/Qwen-Image-2.1/`:

| File | What it really is | Size |
| --- | --- | ---: |
| `Qwen-Image-2.1-Turbo-AD-Q4_K.gguf` | Turbo DiT, ComfyUI names (`model.diffusion_model.*`), no GGUF metadata. 32 blocks. `to_q/k/v/out` are Q5_K in 8 layers and Q4_K in 24. `img_mlp.gate_up` (fused, 4096→24576) and `img_mlp.out` are Q4_K, `modulation.1` is Q8_0, and the small tensors are BF16. `img_in.weight` is stored as `[64, 4096]`, not flattened. | 4.2 GB |
| `Qwen-Image-2.1-Turbo-Uncensored-Q8_0.gguf` | Despite its name, this is the **text encoder**: `general.architecture = qwen3vl`, `general.name = Qwen3-VL-8B-Instruct-Abliterated-Uncensored`. Everything is Q8_0, with 36 blocks, hidden size 4096, 32/8 heads, head dim 128, FFN 12288, M-RoPE sections 24/20/20 and base 5e6. | 8.7 GB |
| `qwen_image_2.1_vae_bf16.safetensors` | VAE encoder and decoder, 238 BF16 tensors | 0.68 GB |

There is no Qwen3-VL-8B mmproj, so editing needs a further download
(`mmproj-Qwen3VL-8B-Instruct-F16.gguf`). The text encoder is abliterated, so its
conditioning differs from the official encoder's. Every oracle comparison must
therefore use this same file.

## The model

```
prompt ──► Qwen3-VL-8B (prefill only, 36 layers) ──► hidden states after layer 36, no final norm
                                                     drop the system-prompt rows ─► context [T, 4096]
noise [64, H/16, W/16] ──► DiT × N steps (Euler, flow matching) ──► latent ──► VAE decoder ──► RGBA
```

**Text encoder.** The prompt is
`<|im_start|>system\nComprehend and analyze the provided prompt.<|im_end|>\n<|im_start|>user\n{prompt}<|im_end|>\n<|im_start|>assistant\n`.
An empty prompt becomes `" "`. The encoder runs the prompt once and takes the
residual stream after the last block, without `output_norm`. It then drops the
system tokens. The trailing `<|im_end|>…assistant\n` tokens stay. The LM head
and `output_norm` are never used. With text only, every M-RoPE section sees the
same position, so text-only M-RoPE equals 1-D RoPE. DeepStack only matters for
image tokens.

**DiT** (single stream, 32 blocks, hidden 4096, 32 heads × 128, SwiGLU 12288):

- `txt_in`: RMSNorm with weight `(1 + w)` → Linear 4096→4096 → GELU → Linear.
- `img_in`: 1×1 patchify of the 64-channel latent → Linear 64→4096 (BF16).
- Time: sinusoidal(256) of `[t·1000, 0]` → `linear_1` → SiLU → `linear_2` →
  SiLU → `modulation.1` (4096→16384, **one tensor shared by all 32 blocks**).
  This gives four 4096-wide chunks (attention-in scale, attention gate,
  MLP-in scale and MLP gate), each with two rows: row 0 for the generated image
  at timestep t, and row 1 for the prefix at timestep 0. Scales apply as
  `(1 + s)` and gates as `tanh(g)`. There is no shift.
- Block: LayerNorm (no affine, eps 1e-6) → modulate → Q, K, V → per-head
  RMSNorm (`norm_q`, `norm_k`) → 3-axis RoPE (axes 16/56/56, base 10000) →
  attention → `to_out` → `x += tanh(gate) ⊙ h` → LayerNorm → modulate →
  `gate_up` → SwiGLU → `out` → gated residual.
- Positions: a text token at sequence position p gets `(p, p, p)`. An image
  segment gets `(p, h − (H − H/2), w − (W − W/2))`, and then p advances by
  `max(H, W)`.
- Mask: text segments are causal. An image segment attends to everything
  before it and to itself without a mask. The generated image is the last
  segment and attends to everything.
- Output: LayerNorm, scale `(1 + norm_out.linear(time row 0))`, `proj_out`
  4096→64, unpatchify.

The prefix (text, and reference images when editing) is modulated with
timestep 0, and it never attends to the generated image. Its K/V is therefore
identical in every step. Zero computes it **once, in a separate pass before
step 0**. Every denoising step then runs only the image tokens against
`[prefix K/V ; image K/V]` with no mask. sd.cpp instead does the joint pass in
step 0 and reuses the K/V from step 1 on. Both give the same values, up to the
order of summation.

**Schedule.** Turbo uses the fixed sigmas
`1.0, 0.978453, 0.95418, 0.926626, 0.89508, 0.845148, 0.704534, 0.414568, 0.0`
(8 steps, CFG 1, so one pass per step). The base model uses the Flux shift with
base shift 0.5 at 256 tokens and max shift 0.9 at 8192 tokens, `shift_terminal`
0.02. Diffusers samples it without guidance by default (`true_cfg_scale` 1.0). The timestep is σ·1000. Weights cannot tell Turbo from
base (the DiT GGUF has no metadata), so the schedule is a flag.

**VAE decoder.** Wan 2.2 style, z_dim 64, 4 output channels (RGBA), dec_dim 144,
dim_mult 1/2/4/8/8, 16× spatial. It has `CausalConv3d` layers whose temporal
kernel is 1, so a still image is pure 2-D. It also has channel `RMS_norm` with
`gamma` (not GroupNorm), SiLU, a middle attention block (one head, 1152
channels, over H/16·W/16 tokens), nearest 2× upsampling followed by a 3×3 conv,
and `DupUp3D` shortcuts. sd.cpp notes that the temporal shortcut factors still
change channel grouping for a single frame, which needs checking against the
reference. Latents are de-normalized per channel (64 means and stds, in
`wan_vae.hpp`) before decoding. sd.cpp scales every VAE conv by 1/128 to stay
inside the FP16 range. Images must be multiples of 32.

## Where the time goes

Matrix work per Turbo image (estimates, not measured):

| Resolution | DiT tokens | DiT per step | 8 steps | VAE decode |
| --- | ---: | ---: | ---: | ---: |
| 512² | 1024 + T | ~15 TFLOP | ~125 TFLOP | ~2.5 TFLOP |
| 1024² | 4096 + T | ~66 TFLOP (57 GEMM, 9 attention) | ~530 TFLOP | ~10 TFLOP |

The text encoder costs about 2·8.2e9·T FLOP, which is ~3 TFLOP for 200 tokens.
It runs once.

This is **compute-bound**, not bandwidth-bound. One step reads the 4.2 GB of
DiT weights once, which takes ~60 ms at the 69.5 GB/s ceiling, against seconds
of matrix work. At the 33–50 % that 8-lane GEMMs reach on the 140T
(docs/others.md I17), 1024² costs ~4–6 s per step, or **~30–45 s per image**,
and 512² costs ~8–11 s. FP32 vector code peaks at ~4.8 TFLOPS, which would mean
over 2 minutes for 1024². Activation precision therefore decides speed (D1).
Quantization level matters for memory, not for speed.

Matrix-engine peaks: 128 EUs, a `dpas.8x8` every ~16 clocks per EU, 2.35 GHz.

| Operands | `dpas.8x8` depth | Peak | Evidence |
| --- | ---: | ---: | --- |
| FP16 / BF16 | 16 | ~38 TFLOPS | measured ~17 G `dpas.8x8`/s ≈ 35 TFLOPS |
| INT8, and u4/s4 × s8 mixed | 32 | ~77 TOPS | Intel's GPU figure |
| u4/s4 × u4/s4 (and u2) | 64 | ~154 TOPS | estimate; unmeasured |

TechPowerUp lists FP16 77 TFLOPS and INT4/INT2 308 TOPS. Our measured FP16
contradicts its FP16 row, and 32-bit channels hold 8 four-bit values, which
gives 2× INT8, not 4×. `ocloc asm` accepts `dpas.8x8` with u4×u4, s4×s4, u4×b
and u2×u2 for `arl-h` (tried on a scratch copy of `screen`), and Zero's draft
screen already runs u2×b. The spike in step 0 measures the rates.

**Decoding cost.** With 32-token tiles, the XMX does ~64 FLOP per decoded
weight (~1.8 ps), and decoding takes ~4 vector operations (~1.7 ps). The two
are about equal, so the GEMMs must decode each weight once per work-group and
reuse it across many tokens. Qwen4 generation does not have this cost, because
its one token tile decodes each weight once while streaming at the bandwidth
limit. Qwen4 prefill does: decoding is ~30 % of `moe_iq4xs_f16`
(2026-12-12 breakdown).

Memory: 8.7 + 4.2 + 0.7 GB of weights, which is ~13.6 GB if everything stays
resident. The machine has 30 GB, and 17 GB were free on 2026-12-21. At 1024² the
DiT activations are ~0.5 GB, and the prefix K/V is
2 · 32 layers · T · 4096 · 2–4 B (~100–200 MB for T = 200). VAE activations at
1024² are ~0.3 GB per 144-channel FP16 tensor. Tiling is not needed up to about
2 MP and is deferred.

## What Zero has and what is new

| Need | Existing | New work |
| --- | --- | --- |
| GGUF, safetensors, tokenizer | `src/format/gguf*`, `safetensors.cpp`, `src/text/tokenizer` | DiT tensor map with config taken from shapes, VAE map, `qwen3vl` config |
| Q8_0 / Q5_K batched GEMM, FP16 activations | `dense_q8_f16`, `dense_q5k_f16(_tiled)`, `q8_xmx_*` | tiles for M = 1k–8k tokens (prefill uses 1024-token chunks), fused epilogues |
| Q4_K batched GEMM | `moe_q4k_f16` (expert-grouped) | dense fork |
| BF16 batched GEMM | `dense_bf16_prefill` | small projections (`img_in`, `txt_in`, `norm_out`, `proj_out`, time) |
| Causal prefill attention | Qwen4 `attn_*` (head 256, QSA, KV cache) | head-128 GQA variant for the text encoder |
| Non-causal long attention | `vl_attention_*` (vision heads) | XMX flash attention, head 128, queries × [prefix ; image] |
| Norms, SwiGLU, RoPE | `swiglu`, RMSNorm kernels, `vision_rope` | LayerNorm + modulate, per-head RMSNorm + 3-axis RoPE, gated residual |
| Conv2d | `asr_stem_conv_tile`, `vl_patch_conv_xmx32_128` | implicit-GEMM 3×3 conv on XMX, RMS_norm + SiLU, 2× nearest, VAE attention |
| Image output | Wuffs decodes only | PNG (RGBA) writer |
| CPU references | `reference_ops`, `qwen4_reference` | text encoder, DiT, Euler, VAE decoder |

Code goes in a new area `src/qwen-image/`, and kernels in
`shaders/qwen-image/{text,dit,vae}/`. Both names are added to the area list in
AGENTS.md. Kernels follow the house rules: hand-kept Xe asm, SIMD8 by default,
`ZeMemory::device` buffers, and per-step work recorded once and replayed for
each step.

## Loading on demand

Image generation is occasional, so no Qwen-Image weights stay resident between
requests by default. The three stages run one after another, and each loads
its weights when it starts and frees them when it ends. Peak memory is
therefore the largest stage, not the 13.6 GB sum.

| Stage | Weights | Loading | Resident peak | Read time at ~2.4 GB/s |
| --- | ---: | --- | ---: | ---: |
| Text encoder | 8.7 GB | streamed layer by layer | ~1.2 GB | ~3.5 s |
| DiT | 4.2 GB | whole, for the request | ~5 GB with activations | ~1.7 s |
| VAE decoder | 0.4 GB (decoder half) | whole | ~1.5–2 GB at 1024² | ~0.2 s |

The read rate is what the Qwen4 loader achieved with per-layer O_DIRECT
read-ahead (19.9 GB in 8.3 s, `src/format/read_ahead.cpp`). GPU allocation
added 0.9–4 s there.

- **The text encoder streams.** It makes a single prefill pass, so layer i+1
  can be read in the background (the `read_ahead` pattern) while layer i
  computes, using two ~0.23 GB layer buffers. Reading takes about as long as
  loading the whole file, but the peak drops from 8.7 GB to ~1.2 GB. The
  embedding table (0.66 GB) loads whole for the GPU gather, and
  `output.weight` is never read. The output rows (`[T, 4096]` FP32) stay on
  the device for the DiT.
- **The DiT loads whole.** All 8 steps use every layer. Streaming it would
  read 34 GB per image. At 1024² that would hide behind compute (~0.15 s per
  layer per step against ~55 ms to read 131 MB), but not at 512². Per-step
  streaming is deferred as a low-memory fallback.
- **The VAE loads its decoder after the DiT is freed.** The encoder half loads
  only for editing.
- **Cost per cold image:** ~5–6 s of reading plus allocation, against
  ~30–45 s of generation at 1024² and ~8–11 s at 512².
- **Optional keep-alive.** After a request, the DiT, the VAE and the last
  prompt's conditioning and prefix K/V can stay resident for an idle timeout,
  like `--expert-cache-idle-timeout`. Follow-ups with a new seed or a small
  prompt change then skip the reads. The default is 0, which frees
  immediately.
- **Memory check before each stage.** Read MemAvailable against the stage's
  need plus the reserve (`--fit-target` logic). If it does not fit, report the
  shortfall instead of swapping.
- **Page cache.** O_DIRECT (as Qwen4 uses) keeps nothing in RAM after a free.
  Buffered reads would leave reclaimable page cache behind, which makes a
  second image load faster when memory is free. Measure both.
- **Benchmarks** time generation with the weights already loaded (AGENTS.md)
  and report load times separately.

Running beside `zero serve` with Qwen4:

- Memory is the user's to manage (decided 2026-12-21). Zero does not shrink
  Qwen4 or coordinate with it. A stage that does not fit fails with the
  shortfall, as above.
- GPU sharing (decided 2026-12-21): chat comes first, and the image runs as
  background work in small chunks. A 1024² image needs ~30–45 s of GPU time.
  Yielding only between denoising steps (~4–6 s each) would delay a chat
  reply's first token by seconds and stall every streamed token until the
  next step boundary.
  - The image is a low-priority work type in `SequenceScheduler`
    (`src/serve/scheduler.hpp`), beside decode, prefill and step. Completed
    submissions are already its scheduling boundary.
  - Chunks: a few DiT layers (~0.15 s per layer at 1024², ~35 ms at 512²),
    one text-encoder layer (matching its per-layer streaming), one VAE
    decoder block.
  - Between chunks, any waiting chat decode or prefill runs first. A chat
    request waits at most one chunk, and the image slows only while chat
    is active.
  - No starvation: while chat streams without pause, the image still gets
    one chunk after every `burst_limit_` (8) chat turns, so it keeps
    making progress.
  - The image's buffers (prefix K/V, latents, activations) stay on the
    device while it waits. Chunking does not change results.
  - Overhead: 8 steps × 32 layers ≈ 256 extra submissions per 1024² image,
    tens of µs each, against 30–45 s of work.
  - Limit: Level Zero cannot preempt a dispatch, so a long Qwen4 prefill
    delays the image for as long as it runs. Acceptable for background
    work.

## Corrections to the pasted summary

| Pasted claim | What the sources show |
| --- | --- |
| Conditioning is `[seq_len, 3584]` | 4096, the Qwen3-VL-8B hidden size. 3584 is Qwen2.5-VL-7B, the encoder of Qwen-Image 1.x. |
| "Last hidden states or a penultimate layer" | The output of block 36, before `output_norm`, with the system tokens dropped. |
| Per-layer AdaLN-Zero with scale, shift and gate | One shared `modulation.1` for all blocks. It applies scale `(1+s)` and a `tanh` gate, with no shift. Its two rows (t and 0) are why the prefix cache is exact. |
| Image tokens use "chunk/block-level causal" masks | Each image segment sees all earlier tokens plus itself, without a mask. The generated image sees everything. |
| Reuse the existing FlashAttention kernels | Zero's attention kernels are KV-cache and QSA decode/prefill kernels with head 256. Long non-causal head-128 attention is a new kernel. |
| VAE: GroupNorm, tiles under 500 MB | Channel RMS_norm with `gamma`. No tiling is needed at 1024² (~0.3 GB per tensor). |
| "Bandwidth-bound at 69 GB/s, Q4_K maximizes throughput" | Compute-bound (~66 TFLOP per 1024² step). Weight reads take ~60 ms per step. |
| Turbo "fits in ~4.5 GB" | That is the DiT alone. The text encoder adds 8.7 GB (Q8_0) and the VAE 0.7 GB. |
| Milestone 1 uses conditioning dumped from PyTorch | No PyTorch is needed. sd.cpp's DGL `tensor::save` writes `.npy` files of the conditioning, noise, latents and pixels, so sd.cpp serves as the oracle. |
| `img_in.weight` may be flattened `[256, 1024]` | The local file stores `[64, 4096]`. The loader still checks `comfy.gguf.orig_shape.*`, which is cheap. |

## Decisions needed

- **D1 Activation precision.** The rules allow lower-precision activations only
  when you say so. The recommendation is to follow the agreed prefill exception
  (prompt-path-follows-strata):
  - Feed weights, decoded to FP16 in registers, and FP16 activations into
    `dpas`, which is exact with FP32 accumulation.
  - Keep the residual stream, norms, modulation, softmax and the Euler update
    in FP32.
  - Store the prefix K/V in FP16, because the attention kernel reads it as
    FP16.
  - Measure drift against the FP32 CPU reference: per-step latent RMS error
    and final-pixel PSNR.
  - FP16 risks overflow where sd.cpp already guards against it (`to_out` is
    forced to F32 on Vulkan and ROCm, and VAE convs are scaled by 1/128).
    BF16 `dpas` avoids the overflow but has 3 fewer mantissa bits. The VAE can
    choose separately.

  The alternative is FP32 throughout, which is ~7× slower (see above).

  **INT16 option.** The A16 form that Qwen4 prefill already uses (two integer
  `dpas` passes) runs at the FP16 rate. It feeds Q4_K weights as u4 without
  decoding and cannot overflow. See [integer-dpas.md](integer-dpas.md).

  **INT8 option (only with your yes, after FP16 works).** Q4_K weights are
  exactly `u4 · (d·sc) − dmin·m` per 32-value block, so `u4 × s8` `dpas` keeps
  the weights exact. It runs at the INT8 rate (~2× FP16) and needs no weight
  decoding. The block offset becomes one correction per block,
  `dmin·m · Σ activations`. Q5_K and Q8_0 weights fit s8 exactly. Only the
  activations are rounded, to INT8 with a scale per token or block. It is kept
  only if per-step latent error and final PSNR against the FP32 reference hold
  up on fixed seeds. INT4 activations (u4×u4) are rejected, because 16 levels
  cannot hold DiT activation outliers.
- **D2 CLI.** llama.cpp has no image command. The recommendation is
  `zero image`, using sd-cli's flag names: `--diffusion-model`, `--llm`,
  `--vae`, `-p`, `-W/-H`, `--steps`, `--sigmas qwen-image-2.1-turbo`,
  `--cfg-scale`, `-s`, `-o`, `--rng`, and later `-r` and `-n`.
- **D3 PNG writer.** Either a small in-tree encoder (stored deflate, CRC and
  Adler, ~100 lines, no dependency, large files) or a vendored encoder.
- **D4 Noise.** Initial noise is made once per image, not per token. The
  recommendation is to port sd.cpp's `cuda` (Philox) RNG on the CPU, so that a
  seed gives sd.cpp's exact noise and runs can be compared end to end. A GPU
  version risks last-ulp differences in log/sin/cos.
- **D5 Scope order.** Turbo text-to-image first, then base model with CFG, then
  editing, then the server.

## Plan

Each step writes its colocated tests first. Routine ctests use 1–2 DiT blocks,
2 encoder layers and latents of at most 8×8. Full-model checks are manual tools
in the style of `qwen4_ze_check`. Benchmarks and model runs wait for a yes.

### 0. Oracle and fixtures

- Build sd.cpp (CPU backend, plus Vulkan for a speed baseline later) in its own
  build directory.
- Write a DGL script, beside the fixtures, that loads the three local files and
  saves these with `tensor::save`: the conditioning, the noise, the sigmas,
  the final latent, the de-normalized latent and the decoded pixels. Use 256²
  and 512², seed 42, one short prompt, one with quoted text and one RGBA
  prompt. Running `sample` one sigma pair at a time gives per-step latents.
- Add a C++ `.npy` reader (`src/format/npy.cpp`) with a test.
- **Spike (a timing run, so ask first).**
  - A microbenchmark of `dpas.8x8` throughput in FP16, s8×s8, u4×s8 and
    u4×u4, run back to back in one batch with the clock read through unitrace.
  - One GEMM prototype at the DiT shape (4096 tokens × 4096 → 24576, Q4_K) in
    two versions: FP16 activations, and u4×s8 with INT8 activations.
  - The result is TOPS per kernel, which replaces the estimates above and
    shows how far the tile design is from the ~50 % ceiling.
- ggml's CPU K-quant dot products quantize activations to Q8. sd.cpp is
  therefore an approximate oracle, compared by tolerance. Zero's own FP32
  reference is the strict one.

### 1. Loaders and CPU references

- DiT loader. It takes the config from shapes, as sd.cpp does: layer count,
  hidden size, fused or split MLP, head dim. It rejects missing or ill-shaped
  tensors with a `Status`, and repacks Q/K/V into one fused projection at load
  where all three share a type (the bits stay the same).
- VAE loader for the decoder (the encoder comes in step 7), and a `qwen3vl`
  config that skips `output.weight` (0.6 GB).
- FP32 CPU references on `reference_ops`: encoder prefill, one DiT step, the
  Euler loop and the VAE decoder. They must be independent of the GPU code.
  Check them against the step 0 dumps.

### 2. VAE decoder on the GPU

- Kernels: implicit-GEMM 3×3 conv (XMX), bias fused; RMS_norm + SiLU;
  nearest 2× read straight into the next conv; the `DupUp3D` shortcut; middle
  attention; de-normalization; RGBA8 output.
- PNG output (D3).
- Check: decode the sd.cpp latent and compare with the CPU reference and with
  sd.cpp's pixels. This produces the first visible image without the DiT.

### 3. DiT on the GPU

- **Prefix pass, once per prompt.** It covers `txt_in`, all blocks with time
  row 1 and causal text attention, and it stores K/V per layer. The prefix's
  final hidden rows are not needed after the last block.
- **Step, replayed N times.** Time embedding and modulation rows → `img_in` →
  32 × [LN+modulate → fused QKV GEMM → q/k RMSNorm+RoPE → attention against
  [prefix ; image] → `to_out` with a gated-residual epilogue → LN+modulate →
  `gate_up` with a SwiGLU epilogue → `out` with a gated-residual epilogue] →
  output norm and `proj_out` → Euler update. The sigmas live in a device table,
  so a step needs no host work.
- GEMMs: dense Q4_K and Q5_K tiles for M up to 8k, and BF16 for the small
  projections. This is where the time goes. The design is built to decode each
  weight once:
  - large token tiles;
  - each weight tile decoded once per work-group into SLM and shared by all
    its subgroups;
  - Q4_K/Q5_K repacked at load into `dpas` operand order, still 4/5-bit and
    bit-identical, so that unpacking leaves the inner loop.

  Report TOPS for each kernel from the first version on.
- Attention (~15 % of the work at 1024²): an XMX flash kernel with head 128,
  32 heads and FP32 softmax, laid out so that queries sharing a key block run
  together (the `attn_qsa` grid lesson).
- Check: one step on sd.cpp's conditioning and noise against the CPU
  reference; 8 steps against sd.cpp's final latent; a drift report (D1).

### 4. Text encoder on the GPU

- Dense Qwen3 prefill only: Q8_0 embedding gather on the GPU, RMSNorm,
  `dense_q8_f16` projections, q/k norm + RoPE (base 5e6, with a comment at the
  point of use that text-only M-RoPE equals 1-D RoPE), causal GQA 32/8
  attention at head 128, and the SwiGLU MLP.
- It keeps no KV cache and has no LM head. The output stays on the device for
  `txt_in`.
- Check: hidden states against the CPU reference and the sd.cpp dump.

### 5. `zero image` end to end (Turbo)

- Flags per D2, seeded noise per D4, and the Turbo preset plus the Flux shift
  schedule.
- Sizes must be multiples of 32.
- `--trace` reports encoder, prefix, per-step and VAE times.
- Residency follows [Loading on demand](#loading-on-demand): stage by stage,
  with the text encoder streamed, peaking at ~5 GB. If a stage does not fit,
  it reports the shortfall.
- Check: an end-to-end PNG against sd.cpp with the same seed. Images should
  match visually, with PSNR reported.

### 6. Performance

- Report TOPS per kernel against the 35 TFLOPS f16 peak, aiming for ≥ 50 % in
  the DiT GEMMs.
- Profile attention and the VAE conv. Fuse epilogues only where the profile
  shows a cost.
- Baseline: sd.cpp Vulkan on the same machine, with the same files, size, seed
  and steps.
- Accept a change only on repeated unprofiled end-to-end timings. Profile runs
  stay separate.
- In order of expected gain:
  1. GEMM efficiency from ~33 % toward ~50 % of 38 TFLOPS. At 1024² this is
     roughly 45 s → 30 s per image.
  2. Attention.
  3. The INT8 option from D1, if agreed.
- Skipped:
  - Decoding the DiT to FP16 at load. It needs 14 GB and doubles the operand
    bytes per `dpas`, which is the limit I17 found.
  - INT4 activations.
  - Step skipping or caching of DiT outputs (TeaCache-style). These
    approximate the model.

### 7. Later: CFG, editing, server

CFG, editing and the server are done; see the sections below.

- **Editing.** This needs the Qwen3-VL-8B mmproj with DeepStack (Zero's vision
  tower implements the merger without DeepStack), `<imageN><|vision_start|>…`
  slots, the VAE encoder, and reference latents as prefix segments with image
  positions. Sizes align to 32.
- **Cross-request reuse.** The same prompt with a new seed reuses the
  conditioning and the prefix K/V, keyed by a hash of the prompt tokens.
- **Server.** OpenAI `/v1/images/generations` and `/v1/images/edits`
  (`b64_json`). Qwen4 (~18 GB) and this pipeline (13.6 GB) do not both fit in
  30 GB, so that combination needs a residency policy before it is offered.
- **Previews.** TAEQI2.1 (sd.cpp `taesd.md`) for fast step previews.

### Guidance (works since 2026-12-25)

`zero image --cfg-scale N --negative-prompt TEXT`, `cfg_scale` and `negative_prompt` in the server's request, and the
guidance field on the page. Off at 1 (the default).

- The text encoder reads both prompts, and the DiT runs the prefix pass for each and keeps its keys and values. A step runs the
  image once against each, P and N, and takes `N + scale (P - N)` as the velocity; `dit_rows` combines them. This is plain
  classifier-free guidance, without APG or FreSca.
- When editing, both prompts see the pictures, and both prefixes hold their keys: each picture then takes twice the memory.
- On the GPU against the CPU reference the guided velocity differs by 5e-5 to 2e-4 (small random models). Unguided pictures
  kept their bytes.
- One 768x768 picture each, loading included: Turbo 21 s without and 39 s with a scale of 3; the base model (25 steps) 62 s and
  123 s with a scale of 4.

### Large pictures (works since 2026-12-25)

Sides are multiples of 32 up to 2752, at most 4.3 megapixels, which takes in the model's native 2048×2048, 2752×1536
and 2528×1696. From 1024×1024 pixels up the VAE decoder runs in strips and gives the same bytes (`docs/image-kernels.md`).

- One Turbo picture at 2752×1536 and one at 2048×2048 took 178 and 179 s each, loading included (one run). Most of it
  is denoising: the attention grows with the square of the pixel count.
- Editing at these sizes and the base model at these sizes are untested.

### Editing (works since 2026-12-25)

`zero image --image FILE --mmproj FILE`, `"image"` in `POST /v1/images/generations` or `/v1/images/edits`, and the upload on the
page. Up to three pictures (`--image` repeated, `"image"` as a list), which the prompt calls image 1, 2 and 3; each is fitted to
at most 1024x1024.

- Three is the limit of the DiT's 16,384 prefix tokens: a 1024x1024 picture brings 4,096. Each also takes about 2.4 GB while
  denoising (its keys and values in all 32 blocks), which the memory check counts.
- The page shrinks each picture before uploading; the request limit is 32 MiB for `/v1/images/` and stays 8 MiB elsewhere.

- The picture goes two ways: through the vision tower (`vision_gpu.cpp`, the tower of `src/qwen-vl` with 4,096-wide mergers and
  DeepStack after blocks 8, 16 and 24) into the text encoder, and through the VAE encoder into the DiT's prefix.
- `dit_rope` and `text_qkv` take positions from a buffer, `dit_attn_pack` a list of how many keys each token sees.
- The CPU reference of the tower (`src/reference/qwen-image/vision.cpp`) agrees with llama.cpp's CPU path to 5.2e-4, 1.1e-3 and
  1.7e-3 for the DeepStack rows and 4.8e-3 for the last ones (one 320x256 picture), when both round the pixels to FP16. In FP32 the
  last rows differ by 2.4e-2: the tower is that sensitive to its input.
- On the GPU, against the CPU references: text encoder with two pictures 3.6e-4 to 4.9e-4, DiT with pictures 1.5e-5 to 1.1e-4 (small
  random models), vision tower with the real projector 1.3e-3 to 3.8e-3 (64 and 196 cells, pixels in FP16 on both sides).
- One 1024x1024 edit with Turbo took 75 s, loading included (one run). It followed the prompt and kept the rest of the picture.
- The mergers' GELU is the exact form in the reference and the tanh form in `vl_merger_pack` and llama.cpp. For the first DeepStack
  rows that changes the difference to llama.cpp from 2.7e-3 to 2.4e-3, for the others by less than 1 %.

## Parallel packages

The shared header and host–shader ABI (buffer layouts, the activation dtype per
D1, and the modulation-row layout) are agreed first. After that, three
packages can run at once with exclusive paths:

- A: VAE (`src/qwen-image/vae*`, `shaders/qwen-image/vae/`).
- B: DiT (`dit*`, `shaders/qwen-image/dit/`).
- C: Text encoder (`text*`, `shaders/qwen-image/text/`).

The orchestrator owns CMake, the CLI, the fixtures and the integrated GPU runs.
