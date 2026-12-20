# Matched Web Tools measurements

At measurement time the Rust source directory was named `mcps/web-tools-rust`;
it has since been renamed to `mcps/web-tools`. The provenance below retains
the paths and digests recorded for that run. It also predates the shared MCP
native CPU build configuration, so the results do not measure that setting.

On 2026-12-20, three alternating-order fresh-process runs compared the TypeScript and Rust stdio servers with the same local SearXNG and deterministic model fixture. Each process handled ten searches and three retained research jobs. The servers, controller and fixture provider ran on CPU 0 at nice 19. A separate `zero` process was observed using approximately 317% CPU across other cores at the start, and VS Code processes were present; the other `zero` process was not restricted to another CPU, so scheduler, cache and thermal contention cannot be ruled out. These are small, local measurements, not exclusive-machine benchmarks.

The model was a local canned response, and public page names were blocked by a DNS shim. Research therefore used labeled search-excerpt fallback. The numbers do **not** represent real network latency, model inference, successful page fetching, search relevance or real-world research quality. The 25 ms PSS sampler also perturbs a one-core run and may miss short peaks.

## Server RAM and latency

Values are medians of the three process-level measurements. RSS and PSS are snapshots 150 ms after the workload; peak RSS is each process's lifetime `VmHWM`, not a per-request allocation. Later-search time is the median of the nine calls after each process's first search, then the median across processes. Times are controller wall time including MCP IPC and local fixture traffic.

| Measurement | TypeScript | Rust |
| --- | ---: | ---: |
| After initialization, RSS / PSS | 159.60 / 136.29 MiB | 9.65 / 7.54 MiB |
| After ten searches, RSS / PSS | 160.72 / 136.76 MiB | 11.91 / 9.77 MiB |
| After three research jobs, RSS / PSS | 162.20 / 138.26 MiB | 12.36 / 10.22 MiB |
| Process-lifetime peak RSS | 168.25 MiB | 12.36 MiB |
| Initialization and tool discovery | 696.33 ms | 17.09 ms |
| First search | 20.35 ms | 4.25 ms |
| Later search | 3.14 ms | 0.54 ms |
| Retained research job | 8.79 ms | 1.18 ms |

The 25 ms sampler caught one or two active search samples and one or two active research samples in each TypeScript run, and **zero** in each uncoordinated Rust run. Consequently there is no measured active-PSS peak for those Rust calls. Kernel peak RSS captures the process lifetime but cannot attribute a peak to a particular call. Rust first-search times ranged from 1.99 to 7.66 ms across processes; these short operations are especially sensitive to scheduling.

## Optional coordinator, measured separately

This is a **Rust-only** measurement, not a matched comparison with TypeScript. The coordinator used its own private database and separate search, model and page buckets with capacity 10,000, a 1,000 ms refill interval and zero wait. These calls were not rate-limited; they include reservation and SQLite work. Each round ran after its paired TypeScript and uncoordinated Rust processes, so order is another limitation.

| Measurement | Rust default | Rust with coordinator |
| --- | ---: | ---: |
| After initialization, RSS / PSS | 9.65 / 7.54 MiB | 9.88 / 7.76 MiB |
| After three research jobs, RSS / PSS | 12.36 / 10.22 MiB | 12.60 / 10.48 MiB |
| Process-lifetime peak RSS | 12.36 MiB | 12.60 MiB |
| Initialization and tool discovery | 17.09 ms | 17.12 ms |
| Later search | 0.54 ms | 5.75 ms |
| Retained research job | 1.18 ms | 26.85 ms |

Coordinated later-search per-process medians ranged from 4.63 to 9.20 ms, and research medians from 24.18 to 75.48 ms. This variability, the tiny fixture and background activity preclude a general performance claim. Coordinated runs produced the same search card text and report text/citations as their uncoordinated Rust counterparts.

## SQLite files and filesystem RAM

All TypeScript, Rust and coordinated Rust snapshots showed a 12,288-byte job database plus an 8,720-byte journal. Each occupied 12,288 allocated bytes, for 24 KiB allocated in the temporary directory at the post-research snapshot. `/tmp` was `tmpfs` on this machine: these filesystem pages are **not included** in the process PSS table. Allocated blocks are not an exact measure of resident or swapped memory, and transient files between snapshots may be missed.

The optional coordinator database was separately placed in a private directory on the home filesystem, which was `ext4`; it measured 12,288 bytes and 12,288 allocated bytes after the workload. It was not on `/tmp` tmpfs. The benchmark removes both temporary directories after each process.

## HTML extraction

Extraction was measured in separate workers calling the production TypeScript and Rust extraction functions, rather than through the MCP server. The workers processed the same 24 saved test fixtures, a 1,000-paragraph synthetic article, a 4,000-row synthetic table and three previously captured public documentation pages, in the same order. Worker JSON transport and module loading are included in memory; per-page elapsed times are measured inside the worker. They are not whole-server RAM or live fetch times.

| Extraction-worker measurement | TypeScript | Rust |
| --- | ---: | ---: |
| Before first page, RSS / PSS | 133.31 / 110.13 MiB | 4.35 / 2.49 MiB |
| After all 29 inputs, RSS / PSS | 290.85 / 267.82 MiB | 9.21 / 7.17 MiB |
| Process-lifetime peak RSS | 290.85 MiB | 11.00 MiB |
| Sampled maximum active PSS, median of per-run maxima | 266.25 MiB | 7.05 MiB |
| 1,000-paragraph synthetic article | 161.91 ms | 5.61 ms |
| 4,000-row synthetic table | 751.38 ms | 33.97 ms |
| Sum of extractor elapsed times, 29 inputs | 1,673.67 ms | 49.74 ms |

The active sampler collected 65–75 samples per TypeScript extraction run but only 2–5 per Rust run; sampled PSS may miss Rust's true peak. Kernel peak RSS is a process-lifetime high-water mark. Workers can retain allocator memory after a page, so the final snapshot is not per-document memory.

| Captured page | Input bytes | TypeScript / Rust Markdown characters | TypeScript / Rust elapsed |
| --- | ---: | ---: | ---: |
| [Rust Book installation](https://doc.rust-lang.org/book/ch01-01-installation.html) | 30,726 | 6,942 / 6,694 | 136.83 / 1.21 ms |
| [When to use SQLite](https://www.sqlite.org/whentouse.html) | 21,223 | 13,950 / 13,764 | 41.81 / 1.24 ms |
| [MDN Promise.resolve()](https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise/resolve) | 170,717 | 9,311 / 9,274 | 106.94 / 3.32 ms |

These are medians of three calls at their positions in the fixture sequence, after earlier pages warmed each worker. The captured files are temporary and not committed; their URLs, capture date, hashes and observed structural differences are in [PILOT.md](PILOT.md). The Rust Book heading omission noted there remained present.

## Fixture agreement and quality limits

All 29 extraction inputs had the same success/error outcome across all three runs; one errored in both with the same error. Of 28 successful inputs, Markdown matched byte-for-byte on 24 and matched after whitespace normalization on 25. Titles, author/date metadata and discovered same-origin link lists matched on all 28. The differences were the three captured pages and the synthetic article; [PILOT.md](PILOT.md) describes the missing Rust Book heading and formatting differences. This is agreement with the existing implementation, not independent correctness or a representative sample of the web.

In every MCP round, both servers returned the fixture's three search URLs in order and the deterministic research answer with its expected citation. Their card strings differed: Rust inserted an extra blank line after each `Highlights:` label. This checks functional behavior, not search relevance. Ten public SearXNG JSON feasibility probes did not find a usable endpoint in this environment; their status and limits are in [PILOT.md](PILOT.md). No live-search or independent model-answer quality claim follows from the offline fixture.

## Reproducibility and provenance

Commands and the optional page-capture procedure are in [README.md](README.md). Three-round aggregate and individual timing/snapshot data are in [results-2026-12-20.json](results-2026-12-20.json); the file contains only fixture outputs and measurements, not public-page content or credentials. For this run, `ZERO_BENCH_ROUNDS=3`, `ZERO_BENCH_COORDINATED=1` and `ZERO_BENCH_LIVE_DIR` pointed to the captured-page directory. The fixture provider received 117 search requests and 54 model requests in total.

The checkout HEAD was `67ab251e6603a23f8f8835f4933dfe5fdaf707a1`, with the Rust Web Tools implementation staged and additional worktree changes. The combined SHA-256 of sorted per-file SHA-256 lines for the then-named `mcps/web-tools-rust/src` was `979f56841dbb3485a824ecac7051f357724dbb2be429ffbe73159b31e02c402c` after the release builds, before and after the measurement. `Cargo.toml` and the server `Cargo.lock` hashed to `7ea7d01573a731d3234ad86e6bfb62d689d1bf32e781f4a509df2e0fd409c37c` and `671527ab09ff12f7b038a58e29db6971a7f546703f3bd85855f83db98dd0392c`; the benchmark extractor lockfile hashed to `a3691f28a16770aa2eaaffe604ab6531497260e91fbaf60a957c1d7809c44a19`. The Rust server and extractor binaries hashed to `23ebf2c372b9fd6a002b2fa2d878d8bab96b2ffeb0c4b9375aa4aa1b00bd3033` and `6fc46fbef959acb58cf4dfe17384203f320d2049f00ae97a83509732d0894f8b`. The dependency-bearing TypeScript copy's production files matched the checkout. Node was v26.14.0, Linux kernel was `7.3.4-070304-generic`, and the CPU was an Intel Core Ultra 7 265H. These hashes identify this run; they are not security claims.
