# Preliminary stdio memory comparison

21 December 2026, Linux, Node.js 26.14.0, native-CPU optimized Rust release
build with the HTTP feature disabled. The servers ran one at a time, pinned to one CPU at low priority. Three
fresh processes per implementation handled MCP initialization, the exact
expression `2^1024+sqrt(4/9)`, `differentiate(x^3+2*x-5)`, `sqrt(2)` at
50 significant digits in approximate mode, and conversion of 32 °F to °C.
The arithmetic fractions, approximate values and conversion results agreed;
the derivatives were mathematically equivalent and formatted differently.
The TypeScript symbolic call starts its Cortex
worker thread; Linux process RSS and PSS include that thread.

| State | Rust RSS range | TypeScript RSS range | Rust PSS range | TypeScript PSS range |
| --- | ---: | ---: | ---: | ---: |
| Initialized | 4,244–4,332 KiB | 110,588–111,720 KiB | 1,984–2,012 KiB | 80,625–81,674 KiB |
| After exact arithmetic | 4,476–4,564 KiB | 111,156–112,240 KiB | 2,036–2,059 KiB | 81,113–82,166 KiB |
| After differentiation | 4,480–4,580 KiB | 190,192–191,968 KiB | 2,040–2,075 KiB | 158,616–160,136 KiB |
| After approximation | 4,492–4,604 KiB | 190,304–192,088 KiB | 2,052–2,099 KiB | 158,728–160,268 KiB |
| After unit conversion | 4,492–4,608 KiB | 190,648–192,368 KiB | 2,052–2,104 KiB | 159,040–160,536 KiB |

RSS and PSS were read from `/proc` immediately after each response; these are
resident snapshots, not allocation totals or controlled peak-load measurements.
The symbolic implementations are not feature equivalent: Rust handles only a
bounded polynomial subset, while Cortex handles substantially more. The
measurements do not predict memory for those missing features or concurrency.

The TypeScript server has since been removed. To reproduce the comparison,
check out a revision containing it separately, run `npm ci` in that checkout's
`mcps/calculator` directory, build Rust as described in the parent README, then run:

```sh
CALCULATOR_TYPESCRIPT_DIR=/path/to/old-checkout/mcps/calculator node mcps/calculator/benchmarks/stdio-memory.mjs
```

Without `CALCULATOR_TYPESCRIPT_DIR`, the script measures only Rust. It prints
JSON for each run, including response time and `VmHWM` as
reported by Linux. These short single-request timings are diagnostic only and
are not a throughput benchmark.
