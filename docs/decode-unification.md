# NVFP4 first: check its decode path, leave f32 where it is

Plan, written 2026-12-25. Nothing here is built; build a stage only when asked.
It replaces a plan to move f32 onto NVFP4's decode path.

## Goal

NVFP4 comes first, and committed checks show that it is right: close to the CPU
reference, with the same bits whether a token arrives in a prompt or is
generated. f32 keeps working as it does today, with no say in NVFP4's design or
speed.

That keeps a known flaw of f32, which this plan accepts: in a text session a
token gets different logits in a prompt and when generated. A conversation whose
history is processed again can therefore continue differently from one that kept
its state.

## Today

NVFP4 decodes and verifies on the prompt graphs
(`src/runner/prefill_record.cpp`, chosen by `Qwen4Ze::packed_trunk()` since
`e8f80ab0`). So do image sessions in both formats. f32 text sessions decode on
the older graph (`src/runner/record.cpp`, `src/layers/`). Prompts in both
formats run the prompt graphs, except some f32 tokens left over from multiples
of eight.

| Check | Shows | Leaves open |
|---|---|---|
| `qwen4_ze_check`, default run, with or without `--nvfp4` | The older graph is close to the CPU reference | NVFP4's path: the run traces layer by layer, which records no prompt graphs |
| `qwen4_ze_prefill_exact_check` | With NVFP4, `forward()` and `prefill()` leave the same state after a prompt's first 8 tokens. Prompt piece sizes agree with each other. | `forward()` against a prompt's logits, or against pieces wider than 8 |
| `qwen4_ze_packed_check` | NVFP4 speculation continues as `forward()` does | |

No committed check compares NVFP4's path with the reference. Mean KL against the
FP32 CPU reference, measured 2026-12-24 on 256 tokens of each of two texts, a
point every 8 tokens:

| | Text 1 | Text 2 |
|---|---|---|
| NVFP4 format alone, in the reference | 0.021 | 0.039 |
| NVFP4 on the GPU | 0.024 | 0.039 |
| f32 on the GPU, generating | 2.5e-11 | 2.0e-3 |
| f32 on the GPU, prompts | 4.8e-4 | 6.2e-3 |

With NVFP4, prompts and generating gave the same bits. `qwen4_kv_kl` measures
the first row; the GPU rows have no committed tool.

## Stages

One at a time. Stages 1 and 2 add checks and change no kernel or runner code, so
neither needs a benchmark. If the [expert residency](expert-residency.md)
changes to the prompt graphs are still uncommitted, build and test them first,
so a failed check has one cause.

### 1. NVFP4 decoding against the CPU reference

A new check, in its own file: load with batching on and tracing off and feed
tokens through `forward()`. On the same tokens run `Qwen4Reference` twice, plain
and after `store_nvfp4()`. At each point take the KL from the plain (FP32)
reference, once for the GPU and once for the NVFP4 reference.

- The question is whether the GPU is further from the FP32 reference than the
  format alone is. In the table it is, by 0.003 on one text and by less than
  0.001 on the other.
- Report mean and worst KL and top-token mismatches.
- KL between the GPU and the NVFP4 reference is not the measure, because ties
  between experts dominate it. Over two texts of 3,072 tokens with an NVFP4
  cache, the fast arithmetic was 0.018 from FP32 arithmetic, and changing only
  the last digit of the expert inputs gave 0.005.
- Run it again with `--qsa`, which brings sparse attention to a short context.
- Set the allowed margin from runs on several texts. The check cannot see an
  error much smaller than the format's own loss. Kernel tests and stage 2 are
  what hold the bits.
- The reference takes about 4 s a token and runs twice, so this is an opt-in
  run, not a ctest.

Only logits are compared, because residuals cannot be read from the prompt
graphs. Per-layer tracing there is worth building only if this check finds
something to locate.

**Pass:** on each text the GPU is no further from the FP32 reference than the
format alone plus the margin, with and without `--qsa`.

### 2. The same bits at every prompt width

Extend `qwen4_ze_prefill_exact_check`: with NVFP4, run a prompt through
`forward()` token by token on one side and through `prefill()` on the other.
Compare the last token's logits bit for bit and the saved state byte for byte.
Both matter: the last layer's output reaches the logits and not the state, and
the check's later `forward()` calls are the same code on both sides.

- 40, 128 and 1,024 tokens: other kernels take over as pieces grow.
- Past 2,048 tokens, with the model's own sparse budget (a smaller one drops the
  fused sparse kernel): `attn_qsa_prefill_nvfp4` and the paired scorer.
- A piece that straddles the switch from dense to sparse attention.
- Two pieces of 1,024 that share expert reads.

This does not reach shared prefixes and paired prompts (`--parallel` above 1),
or image sessions. Whether a straddling piece matches `forward()` is not known.
A mismatch is reported before any fix that changes output bits.

**Pass:** every case is identical.

### 3. Write the rules into `AGENTS.md`

Add the rules below, so that later work follows them. Needs agreement.

## Rules for f32

- f32 speed never gates an NVFP4 change. NVFP4 is judged on its bits, the two
  checks above, and unprofiled `zero bench -ctk nvfp4 -ctv nvfp4` for both pp
  and tg.
- f32 correctness does gate it: ctest, the default `qwen4_ze_check` run without
  `--nvfp4` (f32 text decoding against the reference), and the f32 cases of
  `qwen4_ze_prefill_exact_check` (prompt piece sizes against each other). f32
  prompts have no check against the reference.
- f32 gets no new kernels and no tuning.
- f32 text decoding stays on the older graph, and `packed_trunk()` keeps
  requiring NVFP4.
- The older code is not only f32's. NVFP4 takes its output head from it
  (`src/layers/head.cpp`), runs the MTP draft block on it and shares several
  kernels. Before changing a kernel's bits or arguments, see whether
  `src/layers/` or `src/runner/record.cpp` loads it. If so, the change goes into
  a copy: the older graph keeps the old kernel, and the prompt graphs of both
  formats take the new one, with no format switch. Each copy keeps a test. A fix
  for a wrong result is different: it goes into the old kernel and every copy.
  A speedup with the same bits stays shared.
- f32 prompts therefore follow NVFP4: their output can change whenever NVFP4's
  does.

## Why f32 text decoding stays off the prompt graphs

- It would lose precision: FP32 activations would become INT16 and FP16.
  `AGENTS.md` allows that only on request. f32 image sessions already decode
  this way.
- f32 prompts would likely get slower. Their 2 to 7 leftover tokens usually
  share one verifier pass today and would run one at a time. Not measured.
- NVFP4 gains nothing from it.
- It would not leave one implementation. The older code stays for the head and
  the draft block, and NVFP4 prompts have fused attention with no f32 form.

## If f32 is reconsidered

- **Delete it,** once NVFP4 is the default and nobody needs f32. The f32 cache
  kernels and the format switches go. The older code stays for what NVFP4 and
  the checks take from it.
- **Unify it** only if NVFP4 keeps its bits and `zero bench` speed at every
  step, f32 kernel changes go into copies, and the precision loss is agreed.
  Dropping the format condition from `packed_trunk()` alone would break
  `exact_rows` (NVFP4 hard-coded), paired prompts, `can_share_kv`, speculation
  and joint speculation.

## Not decided here

The CLI's default KV type is f32: plain `zero`, `zero serve` and `zero bench`
run the path this plan freezes unless given `-ctk nvfp4 -ctv nvfp4`. Changing
the default is a separate decision.
