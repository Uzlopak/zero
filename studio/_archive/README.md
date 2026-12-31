# Archived kernel versions

`gdn_accept`, `ple_bf16_batch` and `ple_gate_old` are whole studio kernels, tested and measured, that stopped shipping on 2026-12-23; see their READMEs.
`expert_plan_old` is the least-recently-used expert planner, replaced on 2026-12-25. Its state is one word longer than today's, so it must not run with today's engine.
`hc_up_mix_row_old`, `hc_up_mix_gdn_decode_old`, `hc_up_mix_batch16_old` and `hc_up_mix_gdn_old` are the up mixes until 2026-12-30: `hc_up_mix_1`
replaced the first two, `hc_up_mix_32` the other two.
`mtp_join_old` is the one-token MTP join, a test comparison until 2026-12-30; it norms each residual stream on its own, which `mtp_join_m` did too
until then, so it does not match today's kernel. `mtp_join_m_old` holds the `stateless` variant of the same time and norm.
`dense_q8_f16` is a compiled Q8_0 projection with FP16 activations that only its own test ran, until 2026-12-31; `variants/shipped/` is the kernel
that was in `shaders/`.
`dense_iq4xs` and `dense_q4k` are whole studio kernels, the dense products over IQ4_XS and Q4_K weights, that only their own test ran, until
2026-12-31; see their READMEs. `variants/shipped/` is the kernel that was in `shaders/`.
`hc_up_mix_pack16/variants/` holds seven tested variants of `hc_up_mix_gdn` that read the activations a token a row, the order used until 2026-12-23.
`dense_q5k_gdn/variants/` (three) and `dense_q5k_prefill/variants/` (nine) hold measured variants that read the weights row by row, the order used
until 2026-12-24. `hc_up_mix_batch16/variants/` holds seven that read the activations a token a row. Their results are in `studio/dense_q5k_gdn/README.md` and `studio/dense_q5k_prefill/README.md` and
`studio/_archive/hc_up_mix_batch16_old/README.md`.
`variants/` of `dense_proj_q8`, `dense_proj_q8_m8`, `gdn_proj` (three), `gdn_rates` and `q8_xmx_a16` read Q8_0 weights row by row, also the order until
2026-12-24. 
`dit_gemm`, `dit_pack`, `dit_qkv`, `text_gemm`, `vae_conv` and `vae_prep` are the image kernels until 2026-12-25, with other arguments and layouts than today's.
Their cases, references and variants are here too: they must not run with today's kernels of the same name. Check programs: `studio/dit_block`,
`studio/vae_block`.
`hc_down_decode_old`, `hc_down_verify_old` and `hc_down_prefill_old` are the down projections until 2026-12-26, with their cases, references and
variants; `variants/shipped/` is the kernel that was in `shaders/`. They added in another order than `hc_down_prefill_long`, so prompts and generation
gave different bits, and read the Q8_0 words row by row: they must not run with today's engine. Today's were studied in `studio/hc_down_decode_xmx`,
`studio/hc_down_verify_xmx` and `studio/hc_down_prefill_xmx`. `hc_down_prefill_long_old/variants/` holds the long kernel's variants from before the
same day, its shipped one included, which read the words row by row too. The rest:

Assembler versions recovered on 2026-12-22 from `~/.codex/worktrees` that differed (comments and spacing ignored) from
everything then in `shaders/` and `studio/`. Layout: `<kernel>/<first 8 hex of the code hash>/`, holding the `ocloc
disasm` dump, the sibling `.cl` where one existed, and `SOURCE` (date and path of every copy found).

All of them assemble with `ocloc asm -device arl-h`. None has been run or tested: some may be broken intermediates, and
a kernel whose arguments or layout have since changed needs its own case. Nothing here is built. To use one, copy its
folder to `studio/<kernel>/variants/<name>/` and run that kernel's cases.

`moe_iq4xs_joint_table-copies-mad/` is a `moe_iq4xs_joint` variant with WRONG output, kept for research (2026-12-28): it forms the SLM address by an integer
`mad` with a `:ub` source. See `studio/moe_iq4xs_joint/README.md`.
