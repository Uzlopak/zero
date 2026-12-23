# DFlash 2: approaches still open (2026-12-11)

State: verify trunk widened to 8 rows (`_m8` forks). Fixed-width tok/s, `-md`, greedy, 128 tokens:

| prompt | 3 drafts | 5 drafts | 7 drafts |
|---|---|---|---|
| code (366 tokens) | 32-34 | 36.5 | 35.4 |
| JSON from a table | 42.6 | 54.0 | 61.3 |
| chat | 24.7-26.4 | 23.6-24.1 | 20.9-21.3 |

Plain decoding is about 23 tok/s, MTP on the code prompt 40.8. Excluded: anything that changes numerics or quantizes, draft-vocabulary trimming.
Sources: Strata, inferzero, granit, vllm, llama.cpp (see `others.md` for the per-project tables).

## Speculation policy (no new kernels, output unchanged)

| # | Approach | Source | Why viable | Expected | Status |
|---|---|---|---|---|---|
| 1 | Adaptive verify width from the walk's per-row confidences (verify only drafts above a cost-based threshold) | vLLM V2, granit | 8-row verify exists; fixed width loses on chat (24.7 to 20.9) and code peaks near 5 | JSON keeps ~61, chat/code stop losing | | DONE 2026-12-11 (Dflash2Width; code 34.4, JSON 60.6, chat 26.2 tok/s)
| 2 | Online recalibration of confidence to acceptance, per bin | vLLM V2 | makes #1 self-correcting per prompt; static tables lose ~5% on English | small on top of #1 | | DONE inside #1
| 3 | Drafting guard: ms/token with and without drafting, drafting off when it loses | inferzero I4 | floors chat at plain decode | removes loss on bad prompts | | BUILT AND REMOVED: it misfired on code and gained nothing over #1
| 4 | Switch drafter by recent accepted drafts per step (DFlash2 vs MTP), probe every 8 steps | inferzero | MTP wins on code (40.8 vs 36.5), DFlash2 on JSON | best of both | needs both drafters loaded; not started |

## Cheaper drafts (new per-token piece, on the GPU, exact output)

| # | Approach | Source | Why viable | Expected | Status |
|---|---|---|---|---|---|
| 5 | Draftless n-gram lookup before the model drafter (hash of last 24 tokens, long drafts); a copied step skips the drafter | llama.cpp L1, granit G5, inferzero P1 | repeated code/JSON; inferzero +26..39% on code edits on an Arc iGPU | largest on structured text | BUILT 2026-12-11 as --spec-ngram-size-n (opt-in; +10-18% on repeated text, neutral elsewhere at N>=5) |
| 6 | Verify wider than 8 rows, for #5's long drafts only | llama.cpp | forks are a `TOKENS` change; ~10 ms per extra row | depends on #5 | |

## Step cost (measure first)

| # | Approach | Source | Why viable | Expected |
|---|---|---|---|---|
| 7 | Idle-gap audit: GPU-busy vs wall per speculative step (host time today: commit 2.0, follow 2.3, draft 11.6 ms) | inferzero I1/I2 | idle GPU between submissions is free time | unknown |
| 8 | GRF audit (128 vs 256) and per-kernel bandwidth table against 69.5 GB/s | inferzero I18 | targets tuning at kernels under 70% | 1-5% each |
| 9 | Fuse small verify kernels (dense_bf16_decode m-token, gdn_accept, hc kernels); fold commit and follow into the next submission | our todo 4-6 | ~3 ms + 1-2 ms of ~100 ms | ~4-5% |
| 10 | Verify trunk tuning for the 8-row forks (75-80 ms of the ~102 ms step; shared with MTP) | ours | biggest block | largest, hard |
| 11 | Ingest 3.3 ms (all GPU work in ple_bf16_batch): fewer dispatches | ours | drafter-side | small |

## Order

1, 3, 2, then 7 (decides 9), then 4. #5/#6 wait for a decision.
