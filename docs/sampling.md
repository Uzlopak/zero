# Sampling and token probabilities

Use `--top-k N` and `--min-p P` to set defaults when starting
[`zero serve`](server.md). Both default to zero, which disables the filter.
Chat Completions and Completions accept per-request overrides. A request
can set either value to zero to disable a server default.

| Request field | Accepted values | Effect |
| --- | --- | --- |
| `top_k` | Nonnegative integer | Keep up to K candidates, breaking equal scores by lower token ID |
| `min_p` | Number from 0 to 1 | Keep candidates with at least this fraction of the highest probability |
| `logit_bias` | Object with decimal token IDs as keys and values from −100 to 100 | Add the given adjustment to each token's score |
| `logprobs` | Boolean | Report the log probability of each visible output token |
| `top_logprobs` | Integer from 0 to 20 with `logprobs: true` | Include up to this many highest-scoring alternatives |

For example, with a Qwen4 model served locally under the alias `qwen4`,
request up to three alternatives for each output token.

```sh
curl -sS http://127.0.0.1:8080/v1/chat/completions \
  -H 'Content-Type: application/json' \
  -d '{
    "model": "qwen4",
    "messages": [{"role": "user", "content": "Name one planet."}],
    "temperature": 0.7, "top_p": 0.9, "top_k": 40, "min_p": 0.05,
    "logprobs": true, "top_logprobs": 3, "max_tokens": 16
  }'
```

Use the loaded model's [tokenizer](server.md) to choose bias IDs. For
example, `"logit_bias":{"123":-5,"456":2}` discourages ID 123 and encourages
ID 456. A negative bias lowers the score without guaranteeing exclusion.
Out-of-vocabulary IDs and nonfinite or out-of-range values are rejected.

## Selection order

For each target row, including rows in a speculative verification pass, the
GPU applies these operations in the default order below. Optional
[advanced filters](advanced-sampling.md) let you insert DRY, typical
sampling and XTC, and reorder them with top-k and min-p. Log probabilities
are always taken after all enabled filters.

1. Apply [repetition, presence and frequency penalties](repeat-penalty.md).
2. Mask tokens disallowed by the active grammar or forced marker.
3. Add `logit_bias`. A finite adjustment cannot restore a masked token.
4. Apply exact top-k. If fewer than K tokens are eligible, keep all of them.
5. Apply min-p. For a positive cutoff P and maximum score M, keep scores
   greater than or equal to `M + ln(P)`. A cutoff of 1 keeps the tied maxima
   that survived top-k.
6. Apply temperature and nucleus sampling (`top_p`) to select a token.
   A temperature below 0.0001 selects greedily.

**Reported log probabilities use the distribution after step 5.** The
GPU normalizes the remaining scores with log-softmax. These natural-log
values exclude temperature and top-p, so a greedy selection can still have
a negative log probability. Alternatives are ordered by score with the same
ID tie-break as top-k. The selected token can also appear among them.
Only the rows that contribute to the answer are eligible for reporting.

## Response formats

On `/v1/chat/completions`, inspect `choices[0].logprobs.content`. Each
entry has `token`, `bytes`, `logprob` and `top_logprobs`. Each alternative
has the first three fields. A token can end inside a UTF-8 character.
Concatenate its unsigned `bytes` with adjacent entries before decoding.
The JSON `token` string substitutes U+FFFD for incomplete sequences.

On `/v1/completions`, a numeric `logprobs` from 0 to 20 also requests that
many alternatives. The response has parallel `tokens`, `token_logprobs`,
`text_offset` and `top_logprobs` arrays. Offsets count Unicode characters
from the beginning of the generated text. Each alternatives object maps
token strings to scores. If several tokens render as the same string, the
highest-ranked one supplies its value.

For streaming requests, read the probability field on each choice that
delivers visible text. The parser can hold bytes across events to complete
a character or resolve a possible stop sequence. When one token crosses
two events, each visible fragment carries that token's score. Hidden
reasoning, tool-call syntax and matched stop sequences receive no output
entries. If a structured answer was rewritten and cannot be matched to the
original token bytes, the corresponding probability field is omitted.
