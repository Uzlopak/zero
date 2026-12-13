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

- [x] **More checkpoints, in host RAM**: at the last message's start, at message starts 1024 or more tokens apart, at
      least every 8192, and before the last prompt token. Those of one conversation share its KV rows.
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

`zero serve`, `timings.prompt_ms`, medians of five alternating rounds:

| Prompt | Cold, e07271c | Cold, new | Follow-up turn, e07271c | Follow-up turn, new |
| ---: | ---: | ---: | ---: | ---: |
| 2,144 | 5,117 ms | 5,130 ms (+0.3%) | 598 ms | 234 ms |
| 4,147 | 9,423 ms | 9,395 ms (-0.3%) | 571 ms | 504 ms |
| 10,927 | 25,872 ms | 26,290 ms (+1.6%) | 603 ms | 507 ms |

Checkpoints on against `--cache-ram 0`, both the new build, four alternating rounds: 5,134 / 5,094, 9,421 / 9,376 and
26,159 / 26,232 ms. So they cost about 45 ms on the short prompts and nothing measurable on the long one; the long
prompt's gap to e07271c is not the copies (the prompt is now also split at message boundaries: not measured apart).

- Checkpoints are host allocations (`ZeMemory::host`) with one GPU copy each way; a freed recurrent-state block is
  reused. A checkpoint takes about 10 ms, a restore 4-7 ms. Copying into the heap through a pinned buffer took 15-18 ms,
  and straight into it 72-118 ms.
- The chat's KV rows stay in the state and are copied out only before a reset or a restore overwrites them
  (`rewind()`, 20-30 ms after a 2,000-4,000 token chat). A chat that only grows never copies them.
