# Disk prompt cache

A **RAM prompt cache** saves the work Zero already did to read a prompt.
It keeps the prompt token IDs, attention keys and values, and recurrent
state in system memory. When a later request starts with the same tokens,
Zero can restore a matching checkpoint and read only the remaining tokens.
It still generates the answer afresh. For example, an exact repeat of a
321-token prompt [reused 320 tokens](feature-benchmarks.md) and processed
the last one to start generating.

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
  `--ctx-checkpoints N` defaults to 32 entries per slot. Set either to zero
  for disk-only caching. Capturing and restoring still need working memory.
- `--prompt-cache FILE` remains a separate explicit save file. Its size falls
  outside the directory limit. See [server behavior](server.md#behaviour).

## What gets reused

The server keeps checkpoints at eligible message boundaries and before the
last token of a long prompt. A repeated request can reuse at most all but
its final token, which must be processed to select the next token.
An edit after a tool call can reuse an earlier checkpoint only if all tokens
through that checkpoint still match. The recurrent state cannot rewind to
an arbitrary common prefix.

Zero first checks the usable live state and immutable RAM checkpoints across
slots. On startup it indexes the token headers of saved entries. It reads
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
