# Arc 140T feature benchmarks

Measured on 2026-12-18 with Qwen4-35B-A3B UD-IQ4_XS, its Q8_0 engram,
FP32 KV, 96 packed disk-backed expert slots per layer, 16 readers and one
sequence. The model ran on the Intel Arc 140T via Level Zero. The runs
were unprofiled and serialized under the [GPU guard](../scripts/benchmark_gpu_guard.sh).
The [individual samples](feature-benchmark-samples.csv) include the first measured repetition.

**For this short code request, plain decoding returned the answer fastest.**
DFlash2 had the highest decode rate after the first token. For a service
handling repeated prompts, keeping the model awake and reusing a checkpoint
saved more time than any of the decoding differences measured here.

## GPU sampling

These measurements predate the optimized sampling kernels. See the
[follow-up comparison](sampling-optimization.md) for a fresh baseline,
the optimized results and output checks on the same fixtures.

The [fixed-input harness](inference-benchmark.md) replayed identical IDs
at seed 42, temperature 0.7 and top-p 0.9. Each row gives the mean and
sample standard deviation in tokens/s across four runs. PP128 processes
128 prompt tokens and makes one selection. TG32 makes 32 selections.
The percentage compares TG32 with the mean of the opening and closing
controls. Both controls use temperature and top-p alone.

| Configuration in run order | PP128 | TG32 | TG change | TG runs 2–4 mean |
| --- | ---: | ---: | ---: | ---: |
| Control, start | 207.29 ± 2.08 | 19.79 ± 2.03 | — | 20.80 |
| DRY, multiplier 0.8, window 512 | 205.38 ± 2.68 | 18.81 ± 1.94 | -5.2% | 19.79 |
| Top-k 40 and min-p 0.05 | 207.82 ± 2.36 | 19.23 ± 2.06 | -3.1% | 20.26 |
| Typical p 0.9 | 203.59 ± 0.31 | 17.30 ± 1.77 | -12.8% | 18.19 |
| XTC, probability 0.5, threshold 0.1 | 206.28 ± 3.59 | 19.32 ± 2.03 | -2.6% | 20.33 |
| All five, default order | 203.91 ± 0.81 | 16.49 ± 1.72 | -16.9% | 17.35 |
| All five, alternate order | 202.80 ± 1.10 | 16.27 ± 1.72 | -18.0% | 17.13 |
| Control, end | 209.35 ± 2.63 | 19.89 ± 1.93 | — | 20.85 |

The first TG repetition read 526 experts in every configuration. Later
repetitions read 110, 109 and 109. The last column shows how much that
first pass affected the mean. Every PP repetition read 598 experts. The
largest individual decode cost came from typical sampling. The small
difference between filter orders needs more repetitions before choosing
an order for speed. Changing the order also changes which tokens survive.

- The default order was DRY, top-k, min-p, typical and XTC.
- The alternate order was DRY, typical, XTC, top-k and min-p.
- Real-model correctness was checked separately. For the six-token prompt
  `A!A!A!`, a bias of +100 on A and +50 on B selected A. Setting DRY to
  500 with no sequence breakers selected B. The deliberately high multiplier
  makes a missed repetition visible. The throughput test used 0.8.

## Real speculative generation

[Generation mode](generation-benchmark.md) used the [code fixture](../prompts/bench-code.txt),
176 rendered prompt tokens, a 2,048-token context, greedy selection, seed
42 and 24 emitted tokens. Each mode ran one warmup and three measured
requests. All 12 answers had identical token IDs and stopped at the length
limit. TTFT and decode rates are arithmetic means. End-to-end throughput
divides total emitted tokens by total wall time, including prefill.

| Mode | Width | TTFT (ms) | Decode (tokens/s) | End to end (tokens/s) | Drafts accepted / proposed |
| --- | ---: | ---: | ---: | ---: | ---: |
| plain | 0 | 1948 | 18.92 | 7.59 | No proposals |
| mtp | 3 | 2865 | 16.86 | 5.67 | 48 / 69 |
| ngram | 7 | 2786 | 17.04 | 5.80 | No proposals |
| dflash2 | 7 | 2848 | 21.47 | 6.12 | 69 / 69 |

MTP accepted 21/27 first proposals, 15/21 second proposals and 12/21
third proposals. DFlash2 accepted all 69 proposals on this fixture. The
n-gram drafter made no proposals. This short continuation gives little
evidence about acceptance on other tasks or long responses.

## Checkpoints, slot controls and wake latency

These are loopback HTTP wall times, including response delivery. Each of
three rounds used a new 321-token prompt, greedy selection and one generated
token. The server kept one checkpoint in 256 MiB of RAM, with a 1 GiB disk
cache and a two-second idle timeout. An unrelated long request evicted
the RAM entry. Before each wake request the script verified that the server
reported sleeping. Warm OS file caches were allowed.

| Operation | Median (ms) | Range (ms) | Cached / prompt tokens |
| --- | ---: | ---: | ---: |
| New prompt | 2085.22 | 1836.07–2147.21 | 0 / 321 |
| Repeat from RAM | 48.12 | 47.47–48.45 | 320 / 321 |
| Repeat after RAM eviction | 99.19 | 90.26–120.58 | 320 / 321 |
| Repeat after idle unload | 2188.58 | 2143.40–2445.49 | 320 / 321 |
| Save named slot | 111.82 | 89.27–128.59 | — |
| Erase live slot | 3.47 | 2.56–3.70 | — |
| Index a named restore | 0.66 | 0.62–0.93 | — |
| Append one token to live state | 45.89 | 44.61–49.96 | 321 / 322 |
| Append one token after restore | 81.64 | 81.56–82.52 | 321 / 322 |

The 81,420,967-byte slot file held the full prompt. The restore endpoint
only indexed it. The next matching request loaded and verified the state.
It reused 321 tokens of a 322-token prompt and matched the live continuation
in all three rounds. An exact repeat of the saved 321 tokens alone cannot
reuse that entire state because Zero needs a final token to select a reply.
Automatic checkpoints retain the state immediately before that final token.
RAM, disk and wake results all matched the original one-token reply.

## HTTP features

The server used greedy selection, no drafter, a 2,048-token context and
disabled prompt checkpoints. The client measured complete HTTP responses
on loopback using curl. The first request of each kind warmed the server
and was excluded. Counts and template rendering used ten measurements each.
The generation requests used three each, except for the four paired
log-probability measurements. The latter alternated order on the same
prompt after warming both paths. All generation rows reported zero cached
prompt tokens.

| Operation | Input / output tokens | Median (ms) | Range (ms) |
| --- | ---: | ---: | ---: |
| Chat token count | 29 / — | 0.266 | 0.174–0.758 |
| Responses token count | 29 / — | 0.256 | 0.179–0.844 |
| Messages token count | 29 / — | 0.275 | 0.185–0.632 |
| Apply chat template | — | 0.265 | 0.177–0.530 |
| JSON Schema, reasoning budget 0 | 65 / 8 | 1629.516 | 1628.779–1647.061 |
| JSON Schema, reasoning budget 8 | 65 / 16 | 1837.436 | 1803.184–1864.577 |
| Continue assistant message | 34 / 6 | 1238.850 | 1201.082–1275.505 |
| Code infill | 13 / 7 | 1135.756 | 1108.283–1140.230 |
| Text completion | 20 / 16 | 876.885 | 874.264–879.778 |
| Same completion, five alternatives | 20 / 16 | 910.055 | 905.669–920.462 |

The three count routes agreed on 29 tokens for “Name the capital of Italy.”
The constrained variant inserted schema instructions. Both budgets returned
`{"city":"Rome"}` and used exactly the requested 0 or 8 reasoning tokens.
The budget-zero request ran first in each pair, so expert locality differs.
The two timings describe those requests and do not isolate the cost of a
reasoning token.

The text prompt was `The numbers from one to one hundred are 1, 2, 3, 4,`.
The returned text matched across all four pairs of 16-token completions.
Five alternatives added 33.2 ms to the median request time (3.8%). An
initial mixed-workload trial was sensitive to which request followed
a different prompt. The table uses the separate repeated-prompt trial to
control for this. Completion latency includes computing and serializing
the probabilities.

The [continuation and infill](continuations.md) checks measured six and
seven tokens respectively. Infill returned the multiplication expression
and continued past the gap. A trailing space in the assistant prefix
`Mercury, Venus, and ` produced an incorrect continuation. A separate check
without the trailing space returned `Mars.`. These checks
establish timing and request handling only. Applications should evaluate
answer quality on representative text and use stop strings where appropriate.

## Recursive grammars

The [CLI grammar example](cli-schema.md#recursive-rules) produced `[(x)]`
in every run with MTP, top-k 10 and min-p 0.1. The same grammar ran with
the GPU call stack and with a four-rule depth bound. Each invocation started
a new process and loaded the model. The order was stack, bounded, bounded,
stack, stack, bounded. Times include loading, prompt processing, generation
and process exit.

| Grammar | Median wall time (s) | Range (s) |
| --- | ---: | ---: |
| GPU stack | 7.730 | 7.395–8.022 |
| Depth 4 byte automaton | 7.633 | 7.430–7.783 |

This short startup-heavy test cannot establish a per-token performance
difference. Whole-token rules separately produced `ABC` from IDs 32–34
and `<think>x</think>done` from named markers. The device test also
matched 80 nested pairs and rejected invalid speculative suffixes.

## Model inspection and memory fitting

These are whole-process wall times with warm filesystem caches. Each
command ran once to warm up, then ten times with output redirected to a
file. The fit checks used one sequence of 2,048 tokens, a 4 GiB reserve and
no RAM checkpoint budget. The preset supplied those same options and paths.

| Command | Median (ms) | Range (ms) |
| --- | ---: | ---: |
| `--inspect-model` | 60.08 | 56.83–66.54 |
| `serve --fit-dry-run` | 48.10 | 44.87–52.05 |
| Same dry run with `--preset` | 44.04 | 39.19–49.35 |

Both final dry runs proposed 234 expert slots per layer. This is a placement
estimate under the available memory at that moment. The throughput runs
explicitly used 96 slots for comparability. Setup timings include process
startup and file access, so the small difference between explicit flags
and the preset cannot be attributed to the parser alone.

## Reproduction and limits

Set `MODEL`, `PLE` and `DRAFT` to the GGUF, engram and DFlash2 paths. Use
a packed expert directory beside the model. Run in Bash from the repository root.
Keep the binary, kernels and launcher unchanged throughout a comparison.

```bash
cp build/zero build/zero-measured
cp scripts/benchmark_gpu_guard.sh build/guard.sh
export ZERO="$PWD/build/zero-measured" MODEL PLE DRAFT
fixed() {
  local name=$1
  shift
  bash build/guard.sh "$name" "build/$name.log" "$ZERO" bench \
    -m "$MODEL" --ple "$PLE" --expert-cache-max-slots 96 -p 128 -n 32 \
    --temp 0.7 --top-p 0.9 --seed 42 -r 4 -o json "$@"
}
fixed control
fixed dry --dry-multiplier 0.8 --dry-penalty-last-n 512
fixed topk --top-k 40 --min-p 0.05
fixed typical --typical-p 0.9
fixed xtc --xtc-probability 0.5 --xtc-threshold 0.1
all=(--dry-multiplier 0.8 --dry-penalty-last-n 512 --top-k 40 --min-p 0.05
     --typical-p 0.9 --xtc-probability 0.5 --xtc-threshold 0.1)
fixed combined "${all[@]}"
fixed reordered "${all[@]}" --samplers dry,typical_p,xtc,top_k,min_p
fixed control-end
generate=("$ZERO" bench --generate -m "$MODEL" --ple "$PLE"
          --expert-cache-max-slots 96 -c 2048 --prompt-file prompts/bench-code.txt
          -n 24 --warmups 1 -r 3 --seed 42 -o json)
bash build/guard.sh draft build/draft.log "${generate[@]}" --modes plain,mtp,ngram
bash build/guard.sh dflash build/dflash.log "${generate[@]}" --modes dflash2 -md "$DRAFT"
cp scripts/benchmark_server_features.sh build/server-features.sh
bash build/guard.sh server build/server.log bash build/server-features.sh
```

All measurements came from working copies based on `d0a627e` with GCC
15.2 and `-O2`. Each comparison used a frozen executable. The drafting,
fixed-input/cache and API/grammar groups respectively used binaries with
SHA-256 prefixes `0435c6de9e66`, `1656a200433a` and `4286a44ca818`. The
groups were collected as the benchmark controls and grammar support were
integrated. The CSV includes the measured repetitions in the tables. For generation and CLI rows,
the phase rate is decode-only and wall time includes the prompt.

The two-sequence dry run was 3,326 MiB short with a 4 GiB reserve,
2,048 tokens per sequence, zero RAM checkpoint budget and no drafter.
That build required one sequence for disk-backed experts. These results cannot predict
concurrent throughput, fully resident performance or model quality.
