# Typical sampling, XTC and DRY

Use these optional filters in single-prompt generation, interactive chat and
`zero serve`. The two [completion endpoints](server.md) accept per-request
overrides. Defaults leave the standard [sampling path](sampling.md) unchanged.

| CLI option | Request field | Default | Range or meaning |
| --- | --- | --- | --- |
| `--typical-p`, `--typical` | `typical_p` | 1 | Mass from 0 to 1. Set 1 to disable local typical sampling. |
| `--xtc-probability` | `xtc_probability` | 0 | Chance from 0 to 1 of excluding top choices. Set 0 to disable. |
| `--xtc-threshold` | `xtc_threshold` | 0.1 | Minimum probability to qualify for exclusion, from 0 to 0.5 |
| `--dry-multiplier` | `dry_multiplier` | 0 | Nonnegative repetition penalty scale. Set 0 to disable DRY. |
| `--dry-base` | `dry_base` | 1.75 | Exponential base of at least 1 |
| `--dry-allowed-length` | `dry_allowed_length` | 2 | Positive number of matching tokens allowed before penalizing the continuation |
| `--dry-penalty-last-n` | `dry_penalty_last_n` | −1 | Number of retained tokens to search. Set −1 for full history or 0 to disable. |
| `--dry-sequence-breaker` | `dry_sequence_breakers` | Newline, colon, double quote and asterisk | Repeat the flag or send an array of strings. |
| `--samplers` | `samplers` | `dry,top_k,min_p,typical_p,xtc` | Order of the five filters |

## Choose the filter order

Repetition, presence and frequency penalties run first, followed by grammar
masking and logit bias. The five configurable filters then run in order.
Each sees the scores left by the preceding filters. Log probabilities
describe the remaining distribution before temperature and top-p.

Use commas or semicolons on the command line. Quote a semicolon-separated
list so the shell passes it as one argument. HTTP accepts an array with one
filter name per entry. You can use `typical` as an alias for `typical_p`.
Unlisted filters follow in default order. Duplicates, unknown names and
empty lists are errors. Set a filter's control to its neutral value to
disable it.

For example, try local typical sampling before top-k on a code prompt.

```sh
build/zero -m "$MODEL" --ple "$PLE" -p 'Explain a binary search.' \
  --temp 0.7 --seed 42 --typical-p 0.9 --top-k 40 \
  --samplers typical_p,top_k -n 100
```

A Chat Completions request can combine a bounded DRY window with XTC.

```json
{
  "model": "qwen4",
  "messages": [{"role": "user", "content": "Write a short story about a lighthouse."}],
  "max_tokens": 128,
  "seed": 42,
  "dry_multiplier": 0.8,
  "dry_penalty_last_n": 512,
  "dry_sequence_breakers": ["\n", ".", "!"],
  "xtc_probability": 0.2,
  "xtc_threshold": 0.1,
  "samplers": ["dry", "xtc"]
}
```

## How each filter selects tokens

**Local typical sampling** ranks tokens by the distance between their
surprisal and the current distribution's entropy. It keeps the shortest
prefix whose total probability exceeds `typical_p`. Equal distances use
lower token IDs first. A setting of zero keeps the first typical token.
For standalone typical sampling, parallel histograms suggest a cutoff
that the GPU checks with the original FP32 sum. With top-k and min-p
in the default chain, the GPU can evaluate typical and XTC on the same
short list in local memory. See the
[optimization measurements and correctness checks](sampling-optimization.md).

**XTC** can remove highly probable choices. When its random gate opens,
it keeps the least probable qualifying token and all tokens below the
threshold. Ties among qualifying tokens leave the highest ID. With fewer
than two qualifying tokens, the distribution stays unchanged. A threshold
of zero makes every eligible token qualify. XTC uses a separate GPU draw
keyed by the seed and absolute token position, including at temperature
zero. Rejected proposals cannot advance the draw for a future position.

**DRY** discourages continuing a repeated token sequence. Suppose the
history ends in `A B` and an earlier `A B C` exists. With the default
allowed length of two, the score for `C` drops by the multiplier. If the
longest matching suffix has length L at least equal to the allowed length A,
the deduction is `dry_multiplier × dry_base^(L − A)`. A base of one gives
a constant deduction. The penalty saturates at the largest finite FP32
magnitude. Matches may overlap and include prompt tokens.

Breakers stop a match at the token containing the end of the matched byte
sequence. A breaker can span several tokens. Its entire byte sequence must
fall inside the current row's history window. For example, with a five-token
window and one token per letter, the final row of `zabcab` sees `abcab`.
The breaker `za` starts outside that window, so DRY still penalizes `c`.

The first custom CLI breaker replaces the defaults. Use
`--dry-sequence-breaker none` or send an empty
JSON array to remove all breakers. The list supports up to 64 strings of
1–256 bytes each. A bounded history window limits the search work on long
prompts.

## Verification

The GPU applies these filters to each target row, including speculative
and joint passes. Each row sees history up to its own input position.
The [GPU test](../src/runner/advanced_test.cpp) compares scores and retained
IDs against an independent scalar reference, including repeated tokens,
ties, masked scores, custom ordering and changes to a cached selection graph.
The [GPU comparison test](../src/runner/sampler_chain_test.cpp) also checks
each score bit for bit against the original kernels. Run both sets with
`ctest --test-dir build -R '^(advanced(_options)?|sampler_chain|sampler_compact|filters)$' --output-on-failure`.

The filter definitions follow the [llama.cpp sampler implementations](https://github.com/ggml-org/llama.cpp/blob/master/src/llama-sampler.cpp).
The seeded XTC draw and equal-score ordering are specific to Zero.
