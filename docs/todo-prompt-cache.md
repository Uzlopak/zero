# Prompt cache and server prompt path: to do

All items below were implemented on 2026-12-13. The behaviour is described in [server.md](server.md) ("Behaviour").
Comparisons with other engines are from their source and changelogs, not from running them.

## Verify what is built

- [x] Edited last message with `-md` on a real server: a longer and a shorter edit gave the cold replies byte for
      byte, with drafts accepted about as often (30 of 54 against 31 of 56 cold, 36 of 58 against 34 of 53). For this
      the one-at-a-time tail no longer reaches back before the last message.
- [x] How often do real clients resume? `opencode` 2.4.3, three turns in one session (7 requests): 79% of prompt
      tokens came from the cache (54,371 cached, 14,689 read); starts were 1 fresh, 3 extended, 2 snapshot, 1 reset.
      A short sample: watch `zero_prefix_starts_total` over longer sessions.

## Gaps

- [x] **More checkpoints, in host RAM**: at the last message's start, about every 8192 tokens, and before the last prompt
      token. Not at earlier message starts: each split cost a cold read 0.1-0.5 s (8 to 280 tokens in a piece). Those of one conversation share its KV rows.
      `--cache-ram` (2048 MiB) and `--ctx-checkpoints` (32) limit them; the least recently used go first.
- [x] **`--draft` (MTP) checkpoints**: they hold the block's position and the last residual.
- [x] **`--prompt-cache` with `--draft`**.
- [x] **Several states on disk**: the file holds every checkpoint kept, a shared KV segment once.
- [x] **Command-line chat**: follow-ups extend the state, except when a draft runs past the end token with other
      tokens. With drafting, a checkpoint before the last prompt token now covers that.

## Smaller

- [x] Resumed and cold reads are split into the same chunks when resuming where the edited last message begins or
      before the last token of a repeated prompt. With the state up to there read from a prompt, plain and `--draft`
      replies matched cold ones byte for byte. Replies this server decoded are not bit-identical to a cold read of
      them, so a multi-turn conversation can still be worded differently.
- [x] `-ub` and the `zero bench` chunk text now say 1024.

## Left as it is

- A history under 256 tokens takes no checkpoint: reading it again is cheap.
- A disconnect during a long prompt is noticed every 1024 tokens.

## Speed against e07271c

`zero bench` (pp2048, tg128, `-r 5`, three alternating runs each): 491 t/s and 23.2 t/s on both.

`zero serve`, `timings.prompt_ms` of cold reads, medians of four alternating rounds:

| Prompt | e07271c | new |
| ---: | ---: | ---: |
| 2,158 | 5,151 ms | 5,132 ms (-0.4%) |
| 4,147 | 9,479 ms | 9,444 ms (-0.4%) |
| 10,941 | 26,249 ms | 25,968 ms (-1.1%) |

Follow-up turns (measured before the last change to the splits): 234-507 ms against 571-603 ms.

A split is what costs: the pieces after the last message's split are offset, and a place every 8192 tokens then cut
one in two (1,000 ms for a 360-token piece). That checkpoint is now taken after whichever piece passes 8192, and
earlier message starts get none. Checkpoints against `--cache-ram 0` cost about 45 ms on the short prompts.

- Checkpoints are host allocations (`ZeMemory::host`) with one GPU copy each way; a freed recurrent-state block is
  reused. A checkpoint takes about 10 ms, a restore 4-7 ms. Copying into the heap through a pinned buffer took 15-18 ms,
  and straight into it 72-118 ms.
- The chat's KV rows stay in the state and are copied out only before a reset or a restore overwrites them
  (`rewind()`, 20-30 ms after a 2,000-4,000 token chat). A chat that only grows never copies them.
