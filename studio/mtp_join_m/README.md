# mtp_join_m

The MTP block's input: the normed token embedding beside each normed stream of the trunk's residual.

## 2026-12-30: one norm over the four residual streams

Until then each stream was normed on its own. SGLang and llama.cpp take one RMS over all 4 x 2048 values, as the block was
trained; the CPU reference had the same mistake, so no test showed it. Every group now sums the whole residual of its token.
`variants/joint-norm` is the shipped kernel. 14 us a draft instead of 11. The old kernel and its `stateless` variant are in
`studio/_archive/mtp_join*_old`.

On the model (NVFP4, six prompts, old against new kernel with the same program):

| | Old | New |
|---|---|---|
| First draft alone, every draft verified, 256 tokens a prompt | 680 of 854 | 679 of 854 |
| 3 drafts with the draft-length rule, greedy and temperature 0.7 | 1547 of 2336 (66.2 %) | 1540 of 2310 (66.7 %) |
| Generation time of those 12 runs, mean of 2 rounds | 74.15 s | 74.08 s |

Output is the same tokens either way. Kept because it is what the block expects, not for speed. The draft-length rates in
`draft_rule.hpp` were measured with the old norm and were left as they are.
