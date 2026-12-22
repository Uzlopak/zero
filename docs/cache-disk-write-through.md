# Plan: write the prompt cache to disk as it is made

Status: implemented on 2026-12-22 except step 7, the check with the real model.
[disk-cache.md](disk-cache.md) describes the behaviour. Where it differs from the
plan below:

- Rows are already copied to host memory at capture when disk caching is on, so
  the write after a reply needs no GPU work.
- A segment file is named by a random id alone.
- A deleted conversation's RAM copies are dropped by each slot at its next
  checkpoint lookup, not at once, and a row in use is not refused.
- The view's list is read only while the Cache tab is open.
- `zero cache list` and `zero cache rm` are not built.

## Problem

`--cache-disk DIR` ([disk-cache.md](disk-cache.md)) writes a checkpoint when it
leaves the RAM store, and at sleep or clean shutdown. With the default limits
(2048 MiB, 32 entries) one user's conversation can stay in RAM for hours, so
nothing is on disk. A crash, `kill -9`, the OOM killer or a lost GPU ends the
process and the next one reads the whole prompt again.

Each file is also a complete copy, so writing more often would write the same
KV rows again and again.

## Goal

After a crash, the next turn of a conversation reads at most its last reply, its
new message and `W` tokens more. Each write holds only what is not on disk yet.
No new flag: `--cache-disk` does it.

## Layout

A checkpoint is already a chain of KV row segments plus state kept whole (the
recurrent memory and conv histories, about 66 MB). Store them the same way:

| File | Holds | Size with NVFP4 KV |
| --- | --- | --- |
| Segment `.qzr` | KV rows for positions `[from, to)` | 11,200 bytes per token |
| State `.qzc` | tokens, draft position, the whole buffers, and the list of its segments with their checksums | about 66 MB |

- A segment file gets a random name, not one derived from its tokens. The same
  tokens read in different chunks, or decoded, do not give bit-identical rows,
  and a state must be restored with the rows it was made with.
- A segment in memory remembers its file, including one loaded from disk, so a
  continued conversation reuses it.
- Segments are written and renamed into place first, the state file last. A
  crash in between leaves the previous checkpoint usable and some unreferenced
  segments, which startup removes.
- The start cache uses the same class, so it gets the same layout.
  `--prompt-cache FILE` keeps its format.
- Files in the old format are removed at startup. Each costs one cold read.

## Writing

**When.** After the reply is on the wire, where `complete_turn` runs today
(`serve/api.cpp`), while the request still holds its slot. Only the owning
sequence may copy live GPU rows, so this needs no timer and no other thread
touching the GPU. The reply is not delayed; the slot's next request is, by the
copy.

**What.** The slot's longest checkpoint, normally the one just before the last
prompt token. Other checkpoints are written on eviction, as now.

**How often.** Write when that checkpoint does not extend the slot's last
write-through state, or extends it by at least `W` tokens. Start with `W = 1024`,
about 2 s of reading at the measured rate.

**How.** Copy the rows of segments that have no file yet, then hand them and the
whole buffers to the background writer. Segments already on disk are not copied
from the GPU. Never wait: if a write is pending or running, skip, and the next
turn tries again. Eviction and shutdown writes wait as they do now. The
one-snapshot limit and the free-memory headroom check apply.

A segment that shares its rows through a device KV prefix is exported to host
rows first, as `--prompt-cache` does.

**Failure.** A failed write is reported once on stderr and never fails the
request. A GPU failure during the copy still does, as for any checkpoint.

## Reading, limits and removal

- Startup reads each state file's header, tokens and segment list. A state with
  a missing segment is removed, as are segments no state lists.
- A restore opens all its files while it holds the index lock, then reads them
  without it. A file removed meanwhile stays readable through its descriptor.
- A damaged segment is removed with every state that lists it. A shorter state
  on the same chain still works.
- `--cache-disk-max-size` counts both kinds. Trimming removes the least recently
  used state, then the segments that nothing lists any more.
- After a new write-through state is published, remove the one two generations
  back in the same slot, if its tokens are a proper prefix of the new ones. This
  frees about 66 MB and no rows the newer states need. Keeping the previous one
  covers an edited last message.
- The estimate that decides whether a disk candidate is worth reading counts the
  state and all its segments.

## Cost

Total written by one conversation, writing every 1024 tokens (from the sizes
above, not measured):

| Conversation | Complete files (today's format) | Segments and states |
| ---: | ---: | ---: |
| 10,000 tokens | 1.1 GB | 0.7 GB |
| 30,000 tokens | 6.9 GB | 2.3 GB |
| 100,000 tokens | 61 GB | 7.6 GB |

One write is about 78 MB at any conversation length. Time on the slot is the GPU
copy of the new rows and the heap copy. The heap copy took 30 ms for 69 MB
([disk-cache.md](disk-cache.md)).

Files are renamed into place without `fsync`. That covers a crash of the
process, since the kernel still holds the data. After a power loss a file can be
damaged; the checksums make it a miss.

## Steps

Each starts with a failing test, and the tree stays usable after each.

1. Segment and state file formats: write, read and checksums. A round trip with
   shared segments, a missing one and a damaged one.
2. `DiskCache` index over both kinds: publication order, reference counts,
   trimming, startup cleanup, open-then-read. Spill, shutdown and the start
   cache (including its streamed write) move to the new layout here.
3. A write that skips instead of waiting and copies only segments without a
   file, and removal of superseded states.
4. Runner: `write_through()`, which picks the longest entry, applies `W`,
   materializes what is missing and submits.
5. Server: call it after delivery for every request with `--cache-disk`, with or
   without a session ID.
6. Trace and metrics: time on the slot, bytes written, skipped writes. Update
   `disk-cache.md`.
7. Check with the real model, experts resident: send a long prompt over several
   turns, `kill -9`, restart and repeat the last one. Expect the same tokens as
   a cold read and a cached count within one reply of the prompt. Then measure
   the time on the slot and the bytes written over an agent session.

## Cache tab in the terminal view

An eighth tab of `zero serve`'s view that lists what is on disk and removes it.
It covers `--cache-disk` and `--start-cache-dir`, and needs steps 1 and 2.

- **A row is a chain of states**, those whose tokens extend one another, so one
  conversation is one row. Columns: kind (conversation or start), tokens, size
  and last use. The head line shows the directory's total and limit.
- **Size** is what deleting the row would free: its states and the segments no
  other row uses.
- **No prompt text in the list.** `Enter` shows the start of the row's last user
  message, detokenized then. It is never written to the log, and leaving the tab
  drops it. A screen share therefore shows no prompt unless asked.
- **Delete** with `d`, then `y` to confirm. `D` removes every row, with its own
  confirmation. A deleted entry cannot be recovered; the next request with that
  prompt reads it cold.
- **The server deletes**, under the index lock. It also drops the matching RAM
  checkpoints, or eviction and shutdown would write them back, and cancels or
  waits out a pending write of those tokens. A row in use by a running request
  is refused and says so.
- The view asks for the list through the server, as it does for its other
  figures. There is no HTTP endpoint for listing or deleting.

`zero cache list` and `zero cache rm`, for a stopped server, can reuse the index
later. They need the directory lock, so they refuse while a server holds it.

Steps, after step 2:

1. `DiskCache`: list rows with their freeable sizes, and remove a row. Test
   shared segments and a pending write.
2. Server: drop the RAM copies, refuse rows in use, and pass the list to the
   view.
3. View: the tab, keys `8`, `Enter`, `d`, `D` and `y`, and the mouse. Update
   [server.md](server.md).

## Later, only if measurements ask for it

- **Keep the reply too.** The reply's state is not captured with `--cache-disk`
  today (parking is off), so the next turn reads it again. Capturing it costs
  another 66 MB write per turn, and helps only clients that send the reply back
  with the same tokens.
- **Join small segments.** Every capture makes a segment, so a long session has
  many small files. Merge them only if restores show it.
