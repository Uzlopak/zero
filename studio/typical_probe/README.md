# typical_probe

## Read past the row, fixed 2026-12-28 (`pair-uniform-limit`, shipped)

Both block loops (`LMassBlocks`, `LCutoffBlocks`) left with `jmpi` on the thread's own next id: `id + 2055 >= vocab`. Threads
2n and 2n+1 run fused and the even one's flag decides for both. For `vocab % 2048` in 8-255 with `vocab % 16` in 8-15, the even
thread stayed for a round that the odd one should have left before. The odd thread's tail then started one round too far, and
its first step has no lane mask: up to 8 logits past the row entered the sums, and typical sampling kept other tokens. Qwen4's
248,320 is not such a size.

The fix is one `or` per loop, `(id + 2055) | 8`, so that both threads test the odd thread's ids. The even thread then leaves a
round earlier at those sizes, and its tail loop takes the rest.

- `compact_test` puts 20.0 behind the row, inside the buffer. The old kernel fails it at width 2056.
- Against `sampler_chain`, at 396 widths, 1 and 3 rows and four `typical_p` values (3,168 runs): the old kernel differed in 1,408,
  at exactly the 176 widths the condition above gives; the new one in none.
- Time at 248,320 logits, three processes, the nine dispatches summed, old against new: 1 row 1,083-1,100 us against
  1,086-1,102 us (0.2-0.3 % slower, a second copy of the old kernel within 0.4 %), 8 rows 2,469-2,496 us against 2,466-2,496 us.

`build/asm-check --only pairs` still reports the two jumps: the rule does not see that the `or` makes them equal.
