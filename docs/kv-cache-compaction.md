# KV cache compaction

Status (2026-12-22): implemented. Checked on the GPU and with real Codex,
OpenCode and Claude Code runs (see each step's status). Still open: the timing
benchmarks (anchor capture, time to first reply after compaction, unchanged
cold reads, and step 5's drafter comparison), recordings of pi, omp and Hermes
(not installed), and a GPU memory measurement with a shared KV prefix.

## What compaction means here

Agent clients (OpenCode, Codex, Claude Code, pi, omp, Hermes, the llama.cpp
and Zero web UIs) compact a conversation when it nears the context limit.
They ask the model for a summary, then continue from a new prompt:

```
before:  [system + tools] [user] [assistant] [tool] ... [assistant]
summary: [system + tools] [user] [assistant] [tool] ... [assistant] [user: "summarize"]
after:   [system + tools] [summary] [kept recent turns] [new user]
```

Qwen4 cannot drop or move tokens inside an existing state. The Gated
DeltaNet layers fold every token into a recurrent state, and the QSA indexer
and MTP block depend on the full prefix too. So compacting the KV cache in
Zero means:

1. reading the summary request as a live extension of the conversation;
2. resuming the post-compaction prompt from an exact checkpoint at the end of
   `[system + tools]`, so only the summary, the kept turns and the new user
   message are read again;
3. releasing the memory of the abandoned history.

Every step is exact: a resumed prompt must produce the same logits as a cold
run with the same prefill splits. Approximate methods (token eviction,
position shifting, merged or synthetic keys) change what the model computes.
They are listed under [rejected](#rejected-approaches) and need an explicit
decision before anyone considers them.

## What happens today

The [OpenCode compaction run](agentic.md#resume-after-context-compaction) from
2026-12-16 (`build/agentic/compact-action/workflow-1`, 32,768 context, NVFP4,
`--draft`) shows where the time goes. These are OpenCode's per-step token
counts:

| Request | Read | From cache | Note |
|---|---:|---:|---|
| Turn 1, first step | 9,110 | 0 | `[system + tools]` + first user message |
| Turn 1, last step | 21 | 13,211 | normal tool loop, ~99% reuse |
| Summary request | 14,316 | 0 | cold: the harness restarts Zero before compacting |
| Turn 2, first step (after compaction) | 1,448 | 8,192 | resumed at the periodic 8,192 checkpoint |
| Turn 2, later steps | 15–125 | 9,769–10,442 | normal tool loop again |

The summary was 486 tokens long.

Three observations:

* **The post-compaction prompt lost about 900 tokens of `[system + tools]`.**
  The usable checkpoint was the periodic one at
  [`place_period` = 8,192](../src/serve/generate.cpp), taken during the cold
  summary read. Turn 1 did capture the end of `[system + tools]`, because its
  `message_place` split is the start of the first user message. The restart
  dropped that capture in this run. Without a restart it usually survives:
  only `end` checkpoints replace shorter `end` ones, and every lookup marks
  the checkpoints on its path as recently used (corrected 2026-12-21). It is
  missing when the first request was not `[system + tools] [user]` (a resumed
  session, or the summary request read cold after a restart, as here), and it
  can be evicted under memory pressure. Nothing keeps that boundary on purpose.
* **The summary request shares the conversation prefix.** Without the restart
  it would be a live extension. The 8,192-token hit in turn 2 can only come
  from the summary request's own read, so OpenCode sends that request with the
  same system prompt and tools. Its 14,316 tokens are about the 13,553 tokens
  of the conversation plus the instruction. This is an inference from counts.
  Step 0 checks it token for token.
* **The replay fixture does not resemble a real compaction.** The `opencode`
  case in [`agent_fixtures.cpp`](../src/bench/agent_fixtures.cpp) replaces the
  whole history, system message included, with one user message. That is why
  [agent-replay-results](agent-replay-results.md) and
  [checkpoint-placement](checkpoint-placement.md) report 14 shared tokens and
  zero reuse for "the compacted request".

Costs at measured rates: cold prefill is about 430–670 tokens/s (server and
`zero bench`, depth 0–8K); decode is about 22–23 tokens/s without drafts. In a
compaction at the default thresholds this means:

| Phase | Today | After this plan |
|---|---|---|
| Summary request prefill (OpenCode, no restart) | live extension, if the template replays history identically | same, verified and tested |
| Summary request prefill (Codex, `tools: []`) | whole conversation again: ~15K tokens at 32K context (~30 s), ~130K at 262K (minutes) | instruction only, with step 4 |
| Summary decode, ~500 tokens | ~20 s plain, less with MTP | MTP + n-gram drafting, measured |
| Post-compaction prefill | up to 1,023 + `[summary + kept]` tokens; whole `[system + tools]` after eviction or restart | `[summary + kept]` only, plus at most 7 replayed tokens |

The summary decode is the largest single cost in OpenCode's flow. The
`tools: []` re-read is the largest cost in Codex's flow.

## How the reference engines do it

| Engine | What "compaction" is there | Applies to Zero? |
|---|---|---|
| llama.cpp server | Context shift: at a full context it removes `n_discard` tokens after `n_keep` (`seq_rm`) and shifts later positions (`seq_add`, RoPE K-shift). `--cache-reuse` moves matching chunks to new positions. Both are disabled when the memory cannot shift. | No. Removing tokens from attention KV leaves them in the GDN state and the indexer, so the result matches no prompt. It is an approximation. |
| llama.cpp web UI | Client-side summary at 80% of context, keeps the last 10 steps (≤20% of context), frames the summary as `This conversation was compacted...` after the system prefix ([`compaction.ts`](../../llama.cpp/ui/apps/chat/src/lib/utils/compaction.ts)). | It's a client. Its layout is `[system] [summary] [kept steps]`, the same shape the anchor (step 1) serves. |
| inferzero | Client-side: web UI Compact button and automatic compaction; returns llama-server's `exceed_context_size_error` so clients such as Pi compact and retry. | Zero already reports overflow before streaming. |
| janas | `POST /v1/responses/compact`: appends a summarize instruction, **drops the tools**, returns a `compaction` item whose `encrypted_content` is the plain summary and reads it back on input. Brebus summarizes at 80% and keeps the last two exchanges. | The endpoint, yes (step 4). Dropping the tools would lose the cache with Qwen4's template, so Zero keeps them. |
| Strata | `codex_compaction_cache` (opt-in): Codex compacts with `tools: []`, which rewrites the system block. Strata remembers the session's tools and renders the summary request with them. Measured: 84,895 of 84,997 tokens reused, 41 of 80,683 without. `env_to_user` moves per-project environment text out of the system prompt so a new session shares it. Tree-verify KV compaction (`qsa_tree_compact_kv_layers`). | The Codex problem, yes (step 4). Both Strata fixes change the prompt, which is why they are opt-in. Tree compaction does not apply: Zero drafts chains. |
| granit | `compact_tree_kv` / `compact_tree_rec`: moves the accepted tree path's KV rows and GDN records to contiguous slots after verification. `/v1/responses` replaces foreign `compaction` items with a `[Compacted context unavailable]` notice. | Only with tree drafts. |
| vLLM | No runtime compaction. Hybrid prefix caching stores GDN/Mamba checkpoints at `mamba_block_size` boundaries and the prompt tail. `enable_mamba_shared_prefix_checkpoint` adds one at an observed shared-prefix junction. | The same idea as Zero's periodic, last-message and observed-fork checkpoints. Step 1 adds the junction that is known in advance. |
| sglang | Lazy physical page compaction in the unified arena: full-attention KV, SWA KV and Mamba state grow from opposite ends. Live pages move toward their end behind in-flight forwards so freed bytes can serve the other pool, with remapping through a virtual→physical page table and a warm-up of the move kernel. | No. Each Zero slot has its own virtual reservation with physical pages committed on growth ([kv-growth](kv-growth.md)), so no fragmentation builds up between pools. |
| llm.asm | Nothing related. | — |

None of the eight engines compacts the KV cache itself (eviction, merging,
attention-matched synthetic keys) at runtime. The only engines that change a
compacted prompt (Strata) do it opt-in and say so.

## Plan

Steps are in order of payoff. Each starts with its colocated tests, red first.
Ask before every timing run ([AGENTS.md](../AGENTS.md)). Accept a speed change only on
repeated, unprofiled runs with all experts resident, baseline and candidate
built from the same harness and fixtures.

### Decisions (2026-12-21)

The goal is a robust implementation with little RAM.

* **One copy of the rows.** While the anchor's slot still holds the
  conversation, the anchor keeps only the 66 MB recurrent snapshot. When the
  slot moves on, `--start-cache-dir` takes the rows and they leave RAM; a later
  restore reads them back from disk. Without the directory, at most one full
  anchor stays in RAM, inside `--cache-ram` and evicted last. Under
  `--parallel`, slots share one immutable copy of the rows (the
  [split KV](split-kv.md) prefix), not one each.
* **Chunked copies.** Disk writes move the rows through a fixed staging buffer
  (16 MiB), straight from device memory to the file, without a full host copy.
  Restores read and verify the whole file into host memory before the state
  changes, and that copy stays in `--cache-ram` as an ordinary entry, so the
  next restore does not read the disk. Streaming restores to the device was
  considered and rejected: it saves no memory beyond the `--cache-ram` limit
  and reworks the path where a mistake corrupts model output.
* **Pressure.** Under memory pressure the anchor is taken as an ordinary
  checkpoint and not written to disk.
* **A cache problem is a miss.** A hash hit with different tokens, a wrong
  state key, a bad checksum, a short read, a full disk or a failed write falls
  back to reading the prompt. A bad file is deleted and logged once. The file
  header carries a checksum of the payload. Tokens and the state key are
  checked on every hit.
* **Writes.** Written once per anchor, in the background, with at most one
  write pending; a capture while one is pending is not written.
* **Codex.** Implement `POST /v1/responses/compact` only (step 4). It holds no
  state between requests. Strata's re-rendering is not implemented.
* **Clients.** Record OpenCode first (with and without the restart), then
  Codex, then Claude Code, pi and Hermes.
* **Web UI.** The vendored UI is ours: change its summary request (step 2),
  show the compact button always, add it to the conversation menu and turn
  automatic compaction on by default in the Zero build (step 7).
* **Recommended setup.** Once implemented, the recommended agentic server
  command (`docs/agentic.md`, `docs/server.md`) and the `zero connect` output
  include `--start-prompt-cache --start-cache-dir DIR`. The binary keeps both
  off by default.
* **Conversation start.** From the request's message roles. No anchor when
  roles are unknown (`/v1/completions` with a raw prompt) or the system block
  holds images. Keep the rounding to a multiple of 8.
* **Benchmarks** (each run asked first): unchanged cold reads (`zero bench`
  and the replay harness), time to first token in the compaction scenario,
  and the drafter comparison of step 5.
* **Exactness.** Every restore path (RAM, disk, shared between slots,
  `--draft`, DFlash 2) matches a cold run's logits, with failures injected at
  the first, middle and last chunk copy.

### 0. Make compaction visible and reproducible

* Add a per-request line to `CacheTrace` output with the matched KV, the
  restored checkpoint position, the conversation start (step 1) and the tokens
  read. Keep raw IDs out of metric labels.
* Rewrite the `opencode` fixture to match the real shape: the same `[system +
  tools]`, a summary request that appends an instruction to the full history,
  then `[system + tools] [summary] [kept turns] [user]`. Add a
  `compact-codex` variant whose summary request has `tools: []`, and a
  llama.cpp-UI variant that puts the summary right after the system prefix.
* Record one real request sequence per client that `zero connect` configures
  (OpenCode, Codex, Claude Code, pi, omp, Hermes). For each, note where the
  summary request first diverges from the conversation and where the
  post-compaction prompt diverges from the summary request. Settle the
  OpenCode inference above, and check that reasoning-effort headers and
  replayed assistant turns render identically in the summary request.
* Run the agentic `--compact` scenario once without the restart, so the
  summary request can extend live state.

Acceptance: the trace shows, per request, which boundary was used and why the
longer ones were not.

Status (2026-12-22): recorded with Codex 0.179.0, OpenCode 2.6.6 and Claude
Code 2.1.354. Codex and Claude Code needed server support for new request
fields first. Claude Code's attribution line changes after compaction and
voided the cache; `zero connect claude-code` now turns it off, after which
`/compact` and the next turn resume from checkpoints. pi, omp and Hermes are
not installed and not recorded.

### 1. Keep an anchor checkpoint at the conversation start

Status (2026-12-21): implemented and checked on the GPU with the compaction
fixture (a 2,457-token system prompt). Every turn matched a cold run bit for
bit; the post-compaction request restored 2,456 tokens and read 141. After a
restart the first request restored the anchor from `--start-cache-dir` and
read 27 tokens. With `--draft` and `--model-draft` (32 tokens per turn) the
token IDs matched cold runs, before and after a restart.

The post-compaction prompt, a new session in the same project and an
OpenCode subagent all share `[system + tools]` and diverge right after it.
Keep that boundary on purpose, behind the opt-in `--start-prompt-cache` (step 3):

* **Position.** The request renderer reports `conversation_start`: the token
  offset of the first message that is not a leading system or developer
  message. It has the roles, so this does not depend on scanning tokens for
  `<|im_start|>`. Round down to a multiple of 8 like `message_place`, and
  require at least `first_place` (256) tokens; below that, a re-read costs
  under half a second.
* **No extra prompt split in the common case.** On a conversation's first
  request (`[system + tools] [user]`) the anchor *is* the existing
  last-message split, so the capture is the one already taken there. It only
  gains an `anchor` reason. Extra splits are expensive (a 360-token piece took
  1 s; see `78e6787`), so a cold read splits at the anchor only when no anchor
  exists yet for that prefix. That happens once per distinct `[system + tools]`
  per server lifetime, and never with `--prompt-cache` (step 3).
* **Retention.** Add `anchor` to `CaptureReasons`. An anchor is not replaced
  by a longer end on the same path, is shared across slots (a shared restore
  creates a local reference), and is evicted last. Only the most recently used anchor is protected; an older
  one is an ordinary entry (as built, following the RAM decision above).
  It holds the recurrent snapshot (66,158,592 bytes, fixed) plus 11,200 bytes
  per token with NVFP4 (47,360 with FP32 KV) for the 10 attention layers'
  K/V, raw indexer keys and pooled keys: about 168 MB at 9,100 tokens with
  NVFP4. Only the 66 MB snapshot is extra while the slot still holds the
  rows; a saved or shared copy of the rows counts against `--cache-ram`
  (default 2,048 MiB) like any other checkpoint.
* **Restore.** No new path. `restore_checkpoint(prompt, beyond)` already
  picks the longest exact prefix. With the anchor present, the
  post-compaction request restores at `conversation_start` and replays at most
  7 tokens. When the slot's device KV still holds those rows (same slot as
  before), only the recurrent snapshot is copied.
* **Speculation.** The capture runs at a required boundary, like
  `message_place`, so it works with `--draft` and DFlash 2. Test that MTP and
  DFlash 2 tap state restored at the anchor give the same drafts as a cold
  run.

Tests first: `checkpoint_placement_test` (anchor reason, not replaced by a
longer end, retained under pressure, no extra split on a first turn),
`serve_test` (conversation start for leading system and developer messages,
summary-as-system, a prompt shorter than 256 tokens), and the
`checkpoint_restore_test` path with an anchor shared between two slots. Model
check: the rewritten `opencode` fixture with cold logit comparison on every
turn, plain, `--draft` and `--model-draft`.

Acceptance: the post-compaction request reads at most
`[summary + kept turns + user] + 7` tokens, its logits match the cold run, and
cold first requests are unchanged in `zero bench` and the replay harness
(no new split).

### 2. Make the summary request a live extension

Status (2026-12-22): checked with OpenCode 2.6.6 (32,768 context, NVFP4, MTP).
Without a restart the summary request read 664 tokens and reused 9,186, only
the instruction. The first request after compaction read 640 and resumed at
4,752 (system prompt and tools). With a restart and `--start-cache-dir` the
summary request resumed at 4,752 from disk, and the run passed all checks. In
both runs without a restart the model answered the next turn without calling
tools and claimed success; a control run without the start cache did the same,
so it is the model, not the cache.

OpenCode's summary request appends one user message to the conversation. It
should read only that message:

* Verify (step 0) that the replayed history renders token-identical to what
  the slot holds, including the last assistant reply. If a template rewrites
  earlier turns (dropping reasoning, normalising tool-call JSON), the
  divergence point is the last assistant reply's start. That boundary already
  holds a last-message checkpoint; record it in the trace.
* With `--parallel`, the request must route to the slot holding the
  conversation ([resume routing](resume-routing.md)). Add a replay case where
  another agent occupies the other slot.
* Keep the normal captures of the summary request, even though the
  conversation is abandoned after it: the client may retry the request. The
  anchor's retention keeps the useful state alive.

* **Zero web UI (vendored llama.cpp UI).** Its summary request leaves out the
  steps it keeps verbatim (`compactionCut`, 10 steps by default), so it
  diverges from the context at that cut. The recurrent state cannot drop the
  kept steps, and no checkpoint sits at the cut. The request then reads again
  from the anchor to the cut, most of the conversation. Change our copy so the
  summary request sends the same messages as a normal turn plus the
  instruction, telling the model to summarize what comes before the kept
  steps. The server then reads only the instruction. The request carries the
  kept steps' JSON in addition, which the server already holds. Record the
  change in `web-ui/VENDOR.md` and check summary quality in the agentic
  harness before keeping it.

Acceptance: in the no-restart OpenCode run, the summary request reads only
the instruction (about 760 tokens, inferred from the recorded counts) and its
logits match cold. The same holds for the web UI after its change.

### 3. `--start-prompt-cache`, `--start-cache-dir DIR`, `--start-cache-max-size MIB`

Status (2026-12-21): implemented; see [the start cache](disk-cache.md#start-cache).
Anchors are streamed to the file 16 MiB at a time from the live or
device-prefix rows (no host copy); restores read and verify the whole file
before the state changes. Checked on the GPU as in step 1.

Both are options, off by default.

* **`--start-prompt-cache`** (boolean) turns on step 1's anchor: capture at
  `conversation_start`, the `anchor` reason, with the state key and an exact
  token comparison on every hit. It is a `zero serve` option; the plain CLI
  rejects it, because a single prompt has nothing later to resume. In RAM the anchor is not replaced by a longer end
  and is evicted last. It counts against `--cache-ram`: 66 MB while its slot
  still holds the rows, the full size (~168 MB at 9,100 tokens with NVFP4) once
  the rows are saved or shared.
* **`--start-cache-dir DIR`** stores the anchors on disk so they survive
  restarts and idle unloads. It needs `--start-prompt-cache`, as
  `--prompt-cache-ro` needs `--prompt-cache`. There is one file per anchor
  (the `--cache-disk` file format: random names, the tokens in the header,
  a payload checksum). A file holds the tokens, the recurrent snapshot and the
  rows up to the anchor. Each file is written once, detached from the request
  path. At startup only the headers are indexed. A hit compares the tokens and
  restores the file (~0.1–0.2 s for 168 MB, against 14–21 s to read 9,100
  tokens). The directory follows the `--cache-disk` rules: mode `0700`, an
  exclusive lock, `0600` files written by atomic rename, no symlinks. It is
  separate from `--cache-disk` and `--prompt-cache`, where anchors stay
  ordinary entries. Hits count as `start` restores in the checkpoint
  metrics and the cache trace, apart from `--cache-disk` hits. Under memory
  pressure an anchor is taken as an ordinary checkpoint and not written.
* **`--start-cache-max-size MIB`** limits the total size of the anchor files
  in the directory. The default is 2,048 MiB, about 12 anchors of 9,100 tokens
  with NVFP4 or 4 with FP32 KV. It needs `--start-cache-dir` and must be
  positive. Before a new file is written, the least recently used files
  (by last restore or write) are removed until it fits, with room for the
  temporary file during the rename. An anchor larger than the whole limit is
  not written and stays in RAM only. Files in use by a running restore are
  never removed.

With all three options off, behaviour stays as it is today.

Tests first: options tests (all three flags; `--start-cache-dir` without
`--start-prompt-cache` and `--start-cache-max-size` without
`--start-cache-dir` rejected; a zero or invalid size rejected), pool tests for
anchor retention under pressure, a store test (write once, header index, hash
hit with a token mismatch, wrong state key, directory permissions, LRU
removal at the limit, an anchor larger than the limit, a file being restored
during removal), and the agentic
`--compact` scenario as it is today (with the restart) plus both options: the
first request after the restart restores the anchor.

### 4. Codex: compact on the server with the session's tools

Status (2026-12-21): implemented and checked with Codex 0.179.0. Codex does
not call `/v1/responses/compact`: with `remote_compaction = "v2"` it sends
`/v1/responses` ending in a `compaction_trigger` item, which Zero now renders
like that endpoint. In a real run at 32,768 context with MTP (compaction
forced at 9,000 tokens), the summary request read 1,864 of 10,751 tokens (the
last tool output and the instruction), and the next request reused 5,328 of
5,819 (system prompt and tools). `zero connect codex` writes this setting and
turns off the tools Zero cannot take.

Codex compacts locally with `tools: []` (`zero connect codex` writes
`remote_compaction = "unsupported"`). Qwen4's template writes tools into the
leading system block, so the summary request diverges a few hundred tokens in
and the whole conversation is read again. Two options:

* **`POST /v1/responses/compact` (preferred).** Accept the request in
  `protocol_history.cpp`, append Zero's summary instruction as a user message,
  **keep the request's tools and reasoning settings** so the rendered prefix
  matches the conversation, generate free text without constraints, and
  return a `response.compaction` object whose `compaction` item carries the
  summary in `encrypted_content`, as janas does. Accept `compaction` items on
  `/v1/responses` input (today they are rejected as unsupported) and render
  them as a user message with the summary. Then set `remote_compaction` to
  supported in `zero connect codex` once a real Codex run passes. The prompt
  is Zero's own, so the summary text differs from Codex's local compaction;
  check its quality in the agentic harness.
* **Strata's opt-in.** Remember the tools of each Codex `session_id` and
  render a `tools: []` summary request with them. This changes the client's
  prompt, so it can only ever be opt-in.

Tests first: protocol tests for the endpoint and for compaction items on
input, a cache test where the compact request extends a live conversation,
and the `compact-codex` fixture.

Acceptance: Codex's summary request reads only the instruction, and the
following request resumes at the anchor.

### 5. Shorten the summary decode

The summary repeats file names, identifiers and phrases from the
conversation, which suits prompt-lookup drafting. Both drafters are exact.

* Measure acceptance and tokens/s of MTP alone, `--spec-type ngram` alone and
  both on summary requests from the recorded fixtures (temperature 0 and the
  client's default). The recommended agentic setup runs `--draft` only.
* If n-gram drafting wins on summaries and loses elsewhere, choose the
  drafter per request from a measured signal, such as acceptance on the
  current request. Do not choose it from the text of the instruction.

Acceptance: `zero bench`-style repeated runs on the summary fixture, and no
loss on the normal tool-loop fixtures.

### 6. Release the abandoned history

After compaction the old conversation's checkpoints and KV pages match no
future request except a retry or a fork.

* Done: every successful restore, and every fresh sequence, returns the
  private KV pages above the new end (`Qwen4ZeWeights::release_tail`, called
  from `apply()` and `reset()`; [kv-growth](kv-growth.md)). It keeps the
  first mapping, which recorded graphs bind, and while a request holds a
  growth claim, every page up to the claim's horizon, so the request never
  grows past its claim. Before this, a restore trimmed only when it changed
  the shared prefix binding, and a slot held the backing of its longest
  conversation until admission ran short. This also covers `--draft`,
  DFlash 2 and n-gram drafting, where `trim_idle` releases nothing. The
  cost on a retry is remapping the discarded reply's pages as it regrows.
* Test: `kv_growth_test` (`release`) checks the claim horizon, the release
  down to the live rows, preserved rows, a rejected end and regrowth. Both
  rules were mutation-checked.
* Measured 2026-12-21 with every expert resident (two slots, private KV, a
  33,190-token history compacted to 2,597 tokens): after the post-compaction
  request the slot holds 78.6 MB, the same as a cold run of that prompt
  (414 MB before the change), and every turn matched a cold run bit for bit.
  With `--draft` it dropped from 456 MB to 86.5 MB and the token IDs matched.
* The measured run used private KV. A shared prefix (`--parallel` with sibling
  slots on one history) has no GPU measurement yet.
* Leave the old checkpoints to the normal eviction order, behind the anchor.
  Revisit only if a pressure fixture shows the anchor being evicted.

### 7. Web UI: make compaction visible and cheap

Status (2026-12-22): implemented. The summary request names where the summary
stops by the first kept step's opening words or tool call; a step count alone
was ignored by Qwen4. Checked against the model, not in a browser.

Our vendored llama.cpp UI already compacts, but hides it: the "Compact
conversation" button sits in the context gauge's panel and appears only with
more steps than it keeps verbatim (10 by default); `/compact` must be known;
"Compact automatically" is off. Changes in `web-ui/`, recorded in
`web-ui/VENDOR.md`:

* Always show the button in the gauge panel, disabled with a short reason
  until compaction is possible (for example "Needs more than 10 steps").
* Add "Compact conversation" to the conversation's menu as well, so it is
  reachable without the gauge and on mobile.
* Turn "Compact automatically" on by default in the Zero build
  (`VITE_PUBLIC_ZERO`), keeping the 80% budget.
* The summary request continues the live context (step 2).

Tests first: the chat app's unit tests for button visibility and its disabled
reason, the menu entry, the Zero default of the setting, and the summary
request's message list (the normal list plus the instruction). This package is
independent of the server steps. Auto-compaction becomes cheap only with steps
1–3, so ship the default change together with them.

## Rejected approaches

* **Context shift (llama.cpp `n_keep`/`n_discard`) and `--cache-reuse`.**
  These remove attention rows and shift RoPE positions. The GDN state,
  convolution history and QSA pooled index keys still contain the removed
  tokens, so the state matches no prompt. The kept turns of a compacted
  conversation cannot reuse their old KV either: their prefix and positions
  changed.
* **KV eviction or compression (SnapKV/H2O-style scoring, attention-matched
  synthetic keys).** These approximate what the model computes and fall under
  the numerics rule in [AGENTS.md](../AGENTS.md). None of the reference
  engines does it at runtime. Consider it only on an explicit request.
* **Physical page compaction (sglang).** Per-slot virtual reservations with
  committed pages do not fragment across pools. Trimming (step 6) is enough.
* **Tree-path KV compaction (granit, Strata).** Needed only for tree drafts.
  Zero verifies chains.
* **Pre-reading the post-compaction prompt during the summary decode.** The
  client's framing text and the summary come before the kept turns, so
  nothing after the anchor can be read before the summary is final. The gain
  is bounded by the summary's length (~500 tokens, about 1 s).
* **Moving environment text out of the system prompt (Strata `env_to_user`).**
  This changes the prompt. If cross-project sharing matters, raise it as a
  separate opt-in.

## Order and checkpoints

1. Step 0 (trace and fixtures); no behaviour change.
2. Step 1 (anchor) and step 6 checks; commit after the model check and the
   unchanged cold-read benchmark.
3. Step 2 verification; fix any history-rendering divergence it finds.
4. Step 3 (`--start-prompt-cache`, `--start-cache-dir DIR`, `--start-cache-max-size MIB`).
5. Step 4 (`/v1/responses/compact`), then the `zero connect codex` change
   after a real Codex run.
6. Step 5 (drafter measurements), only if the numbers justify a change.
7. Step 7 (web UI); the auto-compaction default ships with steps 1–3.
