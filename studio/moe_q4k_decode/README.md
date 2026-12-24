# moe_q4k_decode

## Missing waits added 2026-12-24

The four rounds of eight products read their sums eight instructions after they were written, without a wait: the distance that failed in
`dense_q5k_m8`. Here no wrong result was ever seen, 0 of 149,970 dispatches before and 0 of 150,000 after, beside two small dispatches without a barrier.
The waits stay as they are free: 71.9 us before and after. Older variants in this folder may still have the gap.
