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

With one slot and no disk cache, a checkpoint's KV rows stay in the active
context and count against the limit only once they are copied out, before being
overwritten. A limit of a few hundred MiB then keeps checkpoints at any length.
With several slots or a disk cache, rows are copied at once.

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

## Start cache

`--start-prompt-cache` keeps a checkpoint at the conversation start, after
the system prompt and tools. Later requests with the same system prompt and
tools, such as a new session or a conversation after compaction, restore it
and read only what follows. `--start-cache-dir DIR` also writes that
checkpoint to disk, so it survives a restart. The directory needs
`--start-prompt-cache` and must differ from `--cache-disk`. It follows the
same directory rules as `--cache-disk`.

```sh
build/zero serve -m "$MODEL" --ple "$PLE" \
  --start-prompt-cache --start-cache-dir "$HOME/.zero-start" \
  --start-cache-max-size 2048
```

- Each distinct system prompt and tools is written once. Zero does not write
  the same tokens again.
- `--start-cache-max-size MIB` limits the directory. The default is 2048 MiB.
  Zero removes the least recently used files first.
- A checkpoint takes 66 MB plus 11,200 bytes per token with NVFP4 KV, about
  168 MB at 9,100 tokens.
- With the directory, the copy in RAM is an ordinary entry. Without it, the
  most recently used one stays in RAM and is evicted last; older ones are
  ordinary entries.
- Under memory pressure the checkpoint is taken as an ordinary one and not
  written.
- `--start-prompt-cache` is a `zero serve` option.
- A restore checks the model layout and the exact tokens. A missing, damaged
  or unreadable file is a miss: the prompt is read again and the request
  does not fail. A damaged file is deleted and named once on stderr.

## Choosing limits

- `--cache-disk-max-age DAYS` deletes checkpoints not used for that long. The
  default is 30; `0` keeps them until the size limit needs the room. A restore
  from disk or RAM counts as use. It is checked at startup, at each write and
  lookup, and hourly. `--start-cache-max-age` does the same for conversation
  starts, also 30 days.
- `--cache-disk-min-tokens N` leaves shorter conversations unwritten: reading
  them again is quick, and each would cost a state file of about 66 MB. The
  default is 1000, about 2 s of reading. Saved conversation starts are exempt.
- A write that would leave less than 1 GiB free on the filesystem is skipped and
  said once on stderr. Nothing is deleted to make room for it.
- `--cache-disk-max-size MIB` limits the total published checkpoint files
  across slots and models in this directory. The default is 8192 MiB.
  The size must be positive and requires `--cache-disk`. Leave space for
  one temporary file while the next checkpoint is written.
- `--cache-ram MIB` defaults to 2048 MiB shared across server slots.
  A busy slot can use the full budget. Restoring a sibling's checkpoint
  adds a local reference and charges its backing storage only once.
  Disk-enabled sessions use LRU for RAM eviction. Eligible parallel
  RAM-only sessions use [saved time per MiB](server.md#parallel-checkpoint-eviction).
  A shared buffer stays charged until its last owner releases it.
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
at a time. A second eviction of the same model layout and token prefix
reuses the pending job. A different prefix can wait for the writer.
Matching requests can read the pending snapshot before publication.
Sleep and clean shutdown drain pending writes and save eligible remaining
entries. Zero skips snapshots that exceed the cap or available memory
reserve. An abrupt stop can lose pending writes.

A checkpoint is stored as a state file and segment files. A segment
(`zero-seg-*.qzr`) holds the KV rows of a range of positions. A state
(`*.qzc`, about 66 MB) holds the tokens and the recurrent memory and names its
segments, so checkpoints of one conversation share their rows and a segment
already stored is not written again. Segments are renamed into place first and
the state last, and older states are removed only after that. A damaged segment
takes every state that names it. A state with a missing segment and a segment no
state names are removed at startup, as are files from the older one-file format.
Readers open all their files before releasing the index lock. Reads, writes and
renames run outside it.

## Written after each reply

Under `zero serve`, once a reply has been sent the slot's newest checkpoint is
handed to the writer, unless the conversation grew by less than 1024 tokens
since its last such write. It never waits: while another write runs, it is
skipped and the next reply tries again. The state written two writes earlier in
that conversation is then removed. After a crash, a conversation therefore reads
again at most its last reply, its new message and about 1024 tokens. A power loss
can damage files, since they are not synced; the checksums make those misses.
`zero_checkpoint_write_through_total{result}` and
`zero_checkpoint_write_through_seconds_total` in `/metrics` count these writes
and the time slots spend preparing them.

## Listing and deleting

The Cache tab of `zero serve`'s [terminal view](server.md#terminal-overview)
lists both disk caches, one row per conversation, with the size that deleting it
frees. `Enter` shows the start of its last message, `d` deletes it and `D` all of
them. A running server holds the directory lock, so delete there rather than by
hand. A deleted conversation is dropped from RAM when its slot next looks at its
checkpoints, and nothing that holds its rows is written again. A conversation
still live in a slot keeps its GPU state until the slot moves to another one.
A successful disk lookup updates recency across restarts. On startup Zero
cleans up abandoned temporary files and applies any smaller limit.
[Model and layout checks](cache-identity.md) prevent reuse after incompatible
changes. A checksum covers checkpoint data and metadata. A damaged entry
is a miss and a shorter valid prefix can still be used. The checksum detects
accidental corruption and provides no authentication.

## Verify reuse

The server exposes cumulative checkpoint counters at `GET /metrics`.
Automatic restores use five source labels. `local_ram` means the requesting
slot already retained the checkpoint. `shared_ram` means a sibling retained
it. `pending` comes from a snapshot queued for writing. `disk` comes from
a published checkpoint file and `start_cache` from a `--start-cache-dir` file.
Live prefix extensions and explicit slot or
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

## Parallel eviction and restart

With `MODEL` and `PLE` set, run
[`scripts/bench_checkpoint_disk.sh`](../scripts/bench_checkpoint_disk.sh)
from the repository root. The script runs the same eight requests
(`A A B C D E F A`) with two slots, a 160 MiB RAM budget, 257-token
prompts, NVFP4 KV and resident experts. It checks generated IDs,
finish reasons and restore sources, then measures writer contention
with two of the actual checkpoints. Files under
`build/multi-agent-cache/10/disk.*/` include private checkpoint data.

One Arc 140T diagnostic run measured time to first token in milliseconds.
The process restart reopens the same files and may benefit from the
operating system's file cache. Startup is outside the timer.

| Run | First A | Immediate repeat | Final A | Evaluated tokens | Bytes read | Bytes written | Final flush, ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| RAM only | 771 | 53 | 540 | 1,800 | 0 | 0 | 0 |
| Empty disk cache | 639 | 49 | 128 | 1,544 | 69,029,433 | 414,176,598 | 71.3 |
| Restart | 202 | 48 | 90 | 8 | 483,206,031 | 0 | 0.1 |

The final disk restore reused 256 tokens. A repeat measured 110 ms
for this restore versus 560 ms to rebuild. Both restarts evaluated
exactly one token per request and neither trace stalled on the writer.
The [isolated writer check](../src/bench/checkpoint_spill.cpp)
holds the first write until it checks a pending lookup and a duplicate
spill. Both took under 0.01 ms. Staging 69,025,792 bytes took 30.4 ms.
After releasing the writer, staging the other checkpoint took 76.6 ms
including a 46.9 ms queue wait. Draining took another 25.7 ms.
These single observations measure the individual paths. They cannot
predict cold-storage throughput.

## Earlier single-slot Arc 140T check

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
