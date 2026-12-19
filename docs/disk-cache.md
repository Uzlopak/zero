# Disk prompt cache

A **RAM prompt cache** saves the work Zero already did to read a prompt.
It keeps the prompt token IDs, attention keys and values, and recurrent
state in system memory. When a later request starts with the same tokens,
Zero can restore a matching checkpoint and read only the remaining tokens.
It still generates the answer afresh. For example, an exact repeat of a
321-token prompt [reused 320 tokens](feature-benchmarks.md) and processed
the last one to start generating.

With `--parallel 2` through `--parallel 8`, a slot can restore a completed
RAM checkpoint from a busy sibling. This works with disk caching disabled.
The [two- and four-request benchmark](ram-ttft.md) measures the time to
the first token on each path.

Use `--cache-ram 0` to disable these in-memory checkpoints. The active
sequence still needs its own state. The cache for expert weights has a
separate budget.

Use `--cache-disk DIR` to reuse Qwen4 prompt checkpoints after RAM eviction,
a restart or an idle unload. It is off by default. The CLI and server accept
the same cache flags.

```sh
build/zero serve -m "$MODEL" --ple "$PLE" \
  --cache-disk "$HOME/.zero-prompts" --cache-disk-max-size 8192 \
  --cache-ram 2048 --ctx-checkpoints 32
```

Zero creates the final directory with mode `0700` if its parent exists. Choose
a dedicated location on a local filesystem. An existing directory must belong
to the current user and deny access to group and other users. Zero rejects
a symlink at the final path and holds an exclusive directory lock. All
`--parallel` slots of the same server share it. A second process needs a
different directory.

**Checkpoints contain private prompt tokens and model state.** Files use mode
`0600` and contain unencrypted data. Anyone with access to the same account
may read it. Stop Zero before removing the directory to clear the cache.
Use a trusted location outside any served static files.

## Choosing limits

- `--cache-disk-max-size MIB` limits the total published checkpoint files
  across slots and models in this directory. The default is 8192 MiB.
  The size must be positive and requires `--cache-disk`. Leave space for
  one temporary file while the next checkpoint is written.
- `--cache-ram MIB` defaults to 2048 MiB shared across server slots.
  A busy slot can use the full budget. Restoring a sibling's checkpoint
  adds a local reference and charges its backing storage only once.
  Eviction removes the least recently used references across slots until
  enough storage is free. A shared buffer stays charged until its last
  owner releases it.
- `--ctx-checkpoints N` defaults to 32 entries per slot. Set the count or RAM
  limit to zero for disk-only caching. Capturing and restoring still need working memory.
- `--prompt-cache FILE` remains a separate explicit save file. Its size falls
  outside the directory limit. See [server behavior](server.md#behaviour).

## What gets reused

The server keeps checkpoints at eligible message boundaries and before the
last token of a long prompt. A repeated request can reuse at most all but
its final token, which must be processed to select the next token.
An edit after a tool call can reuse an earlier checkpoint only if all tokens
through that checkpoint still match. The recurrent state cannot rewind to
an arbitrary common prefix.

Zero first checks the slot's usable live state, then its RAM checkpoints,
then longer matching RAM checkpoints from sibling slots. A shared index
holds weak references, so it cannot keep evicted entries alive. Only the
owning sequence may copy live GPU rows to host memory. Other slots can
read the checkpoint once all its rows are present. A restored entry also
counts against the receiving slot's budget and shares the same backing
bytes. A single slot can still defer copying rows until overwrite.

When disk caching is enabled, Zero indexes the token headers of saved
entries on startup. It reads
the state buffers only for a matching candidate. An estimate compares the
additional tokens saved with the bytes to read. The initial assumptions
are 1 GiB/s storage and 256 prompt tokens/s, so each additional token
justifies up to 4 MiB of disk I/O. These are heuristic settings. A short
extension of a usable RAM checkpoint may be faster to process directly.

When a checkpoint leaves the RAM store, the owning sequence copies its data
into an independent heap snapshot. A background writer handles one snapshot
at a time. A second eviction can wait for the writer. Sleep and clean
shutdown drain pending writes and save eligible remaining entries. Zero
skips snapshots that exceed the cap or available memory reserve. An abrupt
stop can lose pending writes.

Each entry contains a complete checkpoint. The writer stages it privately,
evicts the least recently used files as needed, then publishes it atomically.
A successful disk lookup updates recency across restarts. On startup Zero
cleans up abandoned temporary files and applies any smaller limit.
[Model and layout checks](cache-identity.md) prevent reuse after incompatible
changes. A checksum covers checkpoint data and metadata. A damaged entry
is a miss and a shorter valid prefix can still be used. The checksum detects
accidental corruption and provides no authentication.

## Verify reuse

The server exposes cumulative checkpoint counters at `GET /metrics`.
Automatic restores use four source labels. `local_ram` means the requesting
slot already retained the checkpoint. `shared_ram` means a sibling retained
it. `pending` comes from a snapshot queued for writing. `disk` comes from
a published checkpoint file. Live prefix extensions and explicit slot or
prompt files are tracked separately by `zero_prefix_starts_total`.

| Metric | What it counts |
| --- | --- |
| `zero_checkpoint_restores_total{source}` | Successful automatic restores |
| `zero_checkpoint_restore_seconds_total{source}` | Time spent finding and applying successful restores, including any disk read |
| `zero_checkpoint_restore_bytes_total{source}` | Bytes copied to the GPU, excluding rows already in place |
| `zero_checkpoint_evictions_total{tier}` | RAM or disk entries evicted for capacity or memory pressure |
| `zero_checkpoint_disk_bytes_total{operation}` | File sizes for successful reads and publications, labeled `read` or `write` |

Divide the increase in restore seconds by the increase in restore count
for the same source to get mean restore latency. Request TTFT also includes
scheduling and processing the uncached tail. Counters reset on engine reload.

Run `ctest --test-dir build -R 'disk_cache|qwen4_checkpoints' --output-on-failure`
for the host checks. For an end-to-end comparison, use one server slot,
a new private directory and a fixed prompt of at least 256 tokens. Request
one generated token, repeat the request, then shut down cleanly, restart
with the same files and options and repeat once more. Compare time to the
first generated token and cached token counts across the cold, RAM and disk
requests. With `--ctx-checkpoints 1`, submit a different long prompt between
two copies of the original to exercise eviction without restarting.

## Arc 140T check

A Qwen4 run used a 2,048-token context, MTP, 16 expert slots per layer,
one sequence, one RAM checkpoint and a 1,024 MiB disk cache. The test
repeated a 433-token prompt, sent a different long prompt to evict the
first, then repeated the first prompt again. The same binary and files
were used for restart and wake. All five replies contained `Tree`.

| Request | Cached tokens | Server `prompt_ms` |
| --- | ---: | ---: |
| Cold | 0 | 6,757 |
| Immediate repeat | 432 | 138 |
| After eviction | 432 | 188 |
| After restart | 432 | 458 |
| After idle unload | 432 | 413 |

Each row is a single observation. The timer includes selection of the first
token. It excludes server startup and the time to wake the model. In this
run, reported system-wide available memory rose by 4,573 MiB during idle
unload. The figure includes changes in other processes and reclaimable memory.
