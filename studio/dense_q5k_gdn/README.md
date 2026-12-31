# dense_q5k_gdn

The input projections of a delta-net layer when one token is decoded: 64 Q8_0 rows (beta, alpha) and 12288 Q5_K rows (Q, K, V, gate),
all of width 2048. 30 layers read 17.3 MB of weights each, 519 MB a token: 7.3 ms of the 42 to 43 ms a token takes (plain decode).
Prompts and MTP verify passes use other kernels.

## At the memory limit (2026-12-23)

`check.cpp`: 30 layers with weights of their own, 60 interleaved rounds a run, median, the range over three runs. `read_bw` only reads
the same weights and does no arithmetic.

| variant | ms for 30 layers | GB/s | speed |
|---|---|---|---|
| **shipped** (weights: L1 uncached, L3 cached) | 7.29-7.36 | 70.5-71.2 | 1.00 |
| `weights-default` (no cache hint) | 7.31-7.33 | 70.8-71.1 | 0.99-1.01 |
| `weights-l1-cached` | 7.29-7.30 | 71.1-71.2 | 1.00-1.01 |
| `weights-l3-uncached` | 15.08-15.11 | 34.3-34.4 | 0.48-0.49 |
| read_bw | 7.36-7.37 | 70.5 | 0.99-1.00 |

So the kernel is as fast as reading its weights. Fewer instructions, two rows a thread or fewer reads of x cannot speed it up, and
were not built. `weights-l3-uncached` takes twice as long: a block's three loads share cache lines, which then come from memory again.

Reading differently does not raise the limit. Read-only loops over the same weights, all 70.3 to 71.1 GB/s: 64, 256 or 512 bytes a
thread in turn, a contiguous run of three rows a thread, and 256 bytes in turn with each of four cache hints.

All variants give the bits of the CPU reference (`exact`).

On 2026-12-24 the weights got a new order, eight rows interleaved in 32-byte pieces (`studio/dense_q5k_prefill/README.md`). The kernel is as fast as
before (1.00x). The Q8_0 rates came in tiles of eight rows the same day (`studio/q8_xmx_a16/README.md`): 1.003x, same bits. The three variants above read the old order and are in
`studio/_archive/dense_q5k_gdn/`.

## Power (2026-12-23)

Each looped for 5 s, six runs in alternating order, `perf stat -a -e power/energy-pkg/,power/energy-gpu/`, clock 2300 MHz in all:

| | package | GPU | package energy for the 30 layers |
|---|---|---|---|
| shipped | 20.1-20.3 W | 12.7-13.1 W | 148-150 mJ |
| read_bw | 12.7-13.1 W | 5.6 W | 94-98 mJ |

So arithmetic and the reads of x cost at most about 53 mJ a token, a third of this kernel's energy.

## Running the timing

```sh
STUDIO_KERNEL=dense_q5k_gdn scripts/studio_build.sh
cd build && g++ -O2 -std=gnu++23 -fno-exceptions -march=native -ffp-contract=off -I../src ../studio/dense_q5k_gdn/check.cpp \
  -o studio/q5_check libqwen4_reference.a libzero_ze.a libreference_ops.a libzero_core.a libzero_jinja.a \
  libjinja_template_json_writer.a libsimdjson.a librapidyaml.a -ldl -lze_loader
./studio/q5_check ze ze [VARIANT_DIR ...]
```

## `bank-free` (2026-12-31): shipped, level

The bank collisions `asm-check` finds are gone, same bits: the scales and minima of the 12,288 rows are in `r176` and `r19` (they were in `r24` and `r25`,
one bank; `r19` is odd, so no `mad` reads three even registers), the last row sums in `r79` and `r120`, two converted bytes in `r121` and `r122`,
and the reduction's last term in `r29`. 1.000x on `m1`, as expected at the memory limit.

Left: `shared` (both threads of a pair read all of x), `cache` (tried above), `lanes`, `latency` (the rate loop, which one group of 193 runs) and
`stall` (not tried).
