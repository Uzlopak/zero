# Benchmark prompts

Each UTF-8 file contains a single user message with no trailing newline.
The CLI wraps it in Qwen4 ChatML with thinking turned off.

| File | Workload |
| --- | --- |
| `qa200.txt` | Standard QA200 workload used for decode and prefill comparisons. |
| `prefill570.txt` | Longer prefill stress workload, also called stress570 in benchmark reports. |
| `german97.txt` | Short German explanation prompt for quick captures. |

The numbers in the filenames are historical workload labels. Actual token
counts depend on the tokenizer and chat template.

For a trace, set `MODEL` to the first Qwen4 GGUF shard and `TABLE` to its
engram table. Run one capture at a time from the repository root.

```bash
./scripts/trace_graph_decode.sh -m "$MODEL" --ple "$TABLE" -p "$(cat prompts/qa200.txt)" -n 32
./scripts/trace_graph_prefill.sh -m "$MODEL" --ple "$TABLE" -p "$(cat prompts/prefill570.txt)" -n 1
```

The graphs are written to `build/trace/`. Use [zero bench](../docs/inference-benchmark.md)
for throughput comparisons.
