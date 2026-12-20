# Matched Web Tools benchmark

This compares the actual TypeScript and Rust stdio MCP servers with the same
local SearXNG and deterministic model fixture. It runs ten searches and three
retained research jobs per fresh process and checks the search result order,
answer text and cited source. The fixture URLs are `.invalid`; the supplied
Linux `LD_PRELOAD` shim rejects non-loopback DNS lookups, so both servers use
search-excerpt fallback for research. The fixture provider and benchmark
controller run separately and are excluded from server memory measurements.

HTML extraction is measured separately because the production public-page
connector correctly refuses loopback fixtures. Each language runs its actual
production extraction function in a persistent worker against the same 24 saved
HTML fixtures and two generated documents. The worker's JSON input/output and
parsing overhead are included. Results compare exact Markdown, metadata and
whitespace-normalized Markdown; no browser scripts execute. This is a fixture
comparison, not a relevance assessment or a realistic search-engine quality
score. It does not measure live page fetching, network behavior, true model
generation, concurrent clients, or the whole-server cost of extracting HTML.

If three separately captured public documentation pages are available, set
`ZERO_BENCH_LIVE_DIR` to their directory. The harness reads `rust-book.html`,
`sqlite-when.html` and `mdn-promise.html` once and supplies their original page
URLs as bases to both extractors. The files are not included in the repository;
record the capture date and content hashes when reporting results, because the
upstream pages can change. Fetching them is the only public network activity
required for this optional corpus; the timed MCP workloads remain offline.

## Reproduce on Linux

Prerequisites: Node 26, the historical TypeScript source and its dependencies,
a Rust toolchain and a C compiler. The TypeScript server is no longer in the
working tree; extract the measured Git snapshot below. The commands assume any
Cargo dependencies are cached. The
benchmark uses a SQLite file in a temporary directory for each server process;
its filesystem pages are not included in process RSS/PSS. Check whether the
temporary filesystem is RAM-backed on the test machine.

```sh
BENCH_TARGET="$PWD/mcps/web-tools/target"
mkdir -p "$BENCH_TARGET/historical-source"
git archive 67ab251e6603a23f8f8835f4933dfe5fdaf707a1 mcps/web-tools | tar -x -C "$BENCH_TARGET/historical-source"
BENCH_TS_SOURCE="$BENCH_TARGET/historical-source/mcps/web-tools"
npm ci --prefix "$BENCH_TS_SOURCE"

CARGO_BUILD_JOBS=1 CARGO_TARGET_DIR="$BENCH_TARGET" nice -n 19 taskset -c 0 \
  cargo --config mcps/.cargo/config.toml build --offline --locked --release --manifest-path mcps/web-tools/Cargo.toml
CARGO_BUILD_JOBS=1 CARGO_TARGET_DIR="$BENCH_TARGET" nice -n 19 taskset -c 0 \
  cargo --config mcps/.cargo/config.toml build --offline --locked --release --manifest-path mcps/web-tools/benchmarks/extractor/Cargo.toml
cc -O2 -shared -fPIC -o "$BENCH_TARGET/benchmark-offline-dns.so" \
  mcps/web-tools/benchmarks/offline_dns.c -ldl

nice -n 19 taskset -c 0 node mcps/web-tools/benchmarks/compare.mjs \
  "$BENCH_TS_SOURCE" "$BENCH_TARGET/release/zero-web-tools" \
  "$BENCH_TARGET/release/zero-web-extraction-bench" "$BENCH_TARGET/benchmark-offline-dns.so" \
  "$BENCH_TARGET/benchmark-results.json"
node mcps/web-tools/benchmarks/summarize.mjs "$BENCH_TARGET/benchmark-results.json"
```

The first allowed CPU may differ from CPU 0 in a container; select an allowed
CPU with `taskset -pc $$`. The default is three alternating-order rounds;
`ZERO_BENCH_ROUNDS` accepts an integer from 1 through 10. Run when unrelated
work is quiet. The controller and fixture server inherit the same affinity and
compete for that one CPU, equally for both implementations. The DNS shim
assumes a dynamically linked Linux binary and must not be used for production.
The benchmark passes a small explicit child environment rather than inherited
credentials or proxies.

Setting `ZERO_BENCH_COORDINATED=1` adds a **separate Rust-only** run per
round with the optional SQLite coordinator enabled. The three configured
search, model and page buckets each have capacity 10,000, a 1,000 ms refill
interval and zero allowed wait, so this workload is not throttled. Its timing
and memory include reservation/database work; there is no corresponding
TypeScript coordinator, so do not treat it as a matched cross-language run.
Each coordinated process uses its own temporary coordination database and
never connects to a real provider. Its private directory is created under the
user's home directory and removed after the process exits, because the
coordinator rejects tmpfs and group-writable ancestors. If that home is not on
a verified local disk with safe ancestors, set `ZERO_BENCH_COORD_BASE` to an
appropriate private local-disk directory. The regular job database remains in
the system temporary directory.

For the optional captured pages, prefix the comparison command with
`ZERO_BENCH_LIVE_DIR="$PWD/mcps/web-tools/target/benchmark-live"` after
placing the three named HTML files there. This uses the captured files only;
the benchmark itself does not fetch them.

To capture a fresh optional corpus, use the URLs in [PILOT.md](PILOT.md), a
bounded transfer such as `curl --location --max-time 15 --max-filesize 524288`,
and the three filenames listed above. Record each response status, byte count,
capture time and SHA-256. A fresh capture can differ from the pilot even when
the URL is unchanged.

```sh
mkdir -p "$BENCH_TARGET/benchmark-live"
curl --fail --location --max-time 15 --max-filesize 524288 \
  --output "$BENCH_TARGET/benchmark-live/rust-book.html" \
  https://doc.rust-lang.org/book/ch01-01-installation.html
curl --fail --location --max-time 15 --max-filesize 524288 \
  --output "$BENCH_TARGET/benchmark-live/sqlite-when.html" \
  https://www.sqlite.org/whentouse.html
curl --fail --location --max-time 15 --max-filesize 524288 \
  --output "$BENCH_TARGET/benchmark-live/mdn-promise.html" \
  https://developer.mozilla.org/en-US/docs/Web/JavaScript/Reference/Global_Objects/Promise/resolve
sha256sum "$BENCH_TARGET"/benchmark-live/*.html
```

`idle` and `after_*` are `/proc/<pid>/smaps_rollup` snapshots after 150 ms
without a request. `peak_rss_kib` is process-lifetime `VmHWM`. Active RSS and
PSS are sampled at 25 ms during each workload; short operations can complete
between samples. They are sampled maxima, not guaranteed true peaks, and the
sampler itself affects latency. `elapsed_ms` is measured inside each extractor;
MCP timings are controller wall time including IPC and local fixture traffic.
All are process measurements, not total system, provider, or filesystem RAM.
The result also records temporary database file sizes and allocated blocks
before shutdown. Those are filesystem allocations, not measurements of which
pages are resident, and must not simply be added to PSS.

The historical TypeScript evaluation harness in the extracted `eval/` folder
supports reviewed retrieval and agent-quality studies with real endpoints. Its
smoke fixture and this benchmark do not establish production answer quality.
