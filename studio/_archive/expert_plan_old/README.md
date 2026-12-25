# expert_plan_old

The least-recently-used expert planner, shipped as `expert_plan` until the score planner of 2026-12-25
(`studio/expert_plan/README.md`). The kernel in these files is still called `expert_plan`; `variants/shipped` is the one that shipped,
`expert_plan_old.cl` its baseline. All are the files of commit 5fe86e09, the last where it ran.

**Do not run it with a later engine.** It keeps a clock in word 512 of its state, so the state is 513 words. The score planner's is 512,
and this kernel would write past the buffer.

To run the cases again, move the folder to `studio/expert_plan_old` and rename the kernel.
