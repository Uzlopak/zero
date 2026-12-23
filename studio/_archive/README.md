# Archived kernel versions

`gdn_accept`, `ple_bf16_batch` and `ple_gate_old` are whole studio kernels, tested and measured, that stopped shipping on 2026-12-23; see their READMEs. The rest:

Assembler versions recovered on 2026-12-22 from `~/.codex/worktrees` that differed (comments and spacing ignored) from
everything then in `shaders/` and `studio/`. Layout: `<kernel>/<first 8 hex of the code hash>/`, holding the `ocloc
disasm` dump, the sibling `.cl` where one existed, and `SOURCE` (date and path of every copy found).

All of them assemble with `ocloc asm -device arl-h`. None has been run or tested: some may be broken intermediates, and
a kernel whose arguments or layout have since changed needs its own case. Nothing here is built. To use one, copy its
folder to `studio/<kernel>/variants/<name>/` and run that kernel's cases.
