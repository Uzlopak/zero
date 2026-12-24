# vision_expert_rank

Sort key of the experts for image prompts: the last route and the length of each expert's list.

## Threads in pairs (2026-12-24): `paired-threads` not shipped

Neighbouring groups of one thread form a pair and may have different counts, so the variant skips the load of an empty list with a flag instead of a
jump. Same bits, same time: 4.6 us both.
