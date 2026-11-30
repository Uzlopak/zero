# Benchmark prompts

These UTF-8 files preserve the existing benchmark inputs byte for byte,
including their lack of a trailing newline. The exporter applies the model's
Inkling chat template; the files contain only the user message.

| File | Workload |
| --- | --- |
| `qa200.txt` | Standard QA200 workload used for decode and prefill comparisons. |
| `prefill570.txt` | Longer prefill stress workload, also called stress570 in benchmark reports. |
| `german97.txt` | Short German explanation prompt for quick captures. |

The numeric names come from the historical Inkling-2 Mini chat-formatted
workloads. Token counts depend on the tokenizer and chat template; use the
capture node's `prompt_tokens` field for the actual count.

From the repository root, run one capture at a time:

```bash
./scripts/export_mermaid_decode.sh --prompt-file prompts/qa200.txt
./scripts/export_mermaid_prefill.sh --prompt-file prompts/qa200.txt
./scripts/export_mermaid_expert_prefill.sh --prompt-file prompts/qa200.txt
```

For the longer workload:

```bash
./scripts/export_mermaid_expert_prefill.sh --prompt-file prompts/prefill570.txt --output build/mermaid_expert_prefill_570.mmd
```

All three profiling scripts default to five retained samples and one excluded
warmup. Keep prompt contents and sample settings fixed across comparisons.
