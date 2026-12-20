# Web Tools

This crate implements the Web Tools MCP server in Rust, including the 13 tool
contracts, help resources, search and retained research jobs. Its tool schemas
are stored in `schemas/` and are shared with the engine's schema tests.

The default transport is stdio. HTTP is optional at build time and must be
explicitly enabled at runtime.

See the [production readiness plan](../../docs/web-tools-production-readiness.md)
for the remaining validation before unattended deployment.
The commands below are run from the repository root and explicitly load the
[native CPU build configuration](../README.md); binaries target this machine.

```sh
CARGO_BUILD_JOBS=1 cargo --config mcps/.cargo/config.toml run --release --manifest-path mcps/web-tools/Cargo.toml -- --tools=web_search,web_fetch
CARGO_BUILD_JOBS=1 cargo --config mcps/.cargo/config.toml run --release --manifest-path mcps/web-tools/Cargo.toml --features http -- --http
```

HTTP listens on loopback; configure `WEB_TOOLS_PORT`, `WEB_TOOLS_ORIGIN` and
`WEB_TOOLS_TOKEN` for HTTP. `WEB_TOOLS_ENABLED` controls
which tools may be selected. `SEARXNG_URL` specifies the SearXNG JSON endpoint;
`MODEL_URL`, `MODEL_NAME` and `MODEL_KEY` configure the research model.

Stdio accepts newline-delimited frames of at most 1 MiB and admits at most 16
concurrent requests and notifications. It applies backpressure when saturated;
later input, including cancellation, can wait behind a pending request. If
admission or output remains blocked for 30 seconds, the session closes. Output
frames are limited to 4 MiB; an oversized response is replaced by a correlated
error. Progress notifications may be dropped under output pressure. Cancelled
request IDs can be reused: internally each request has its own generation.
If the earlier response is already being written, reuse waits for that write.
The total active client-ID budget is 256 KiB. Oversized input closes the
session. These limits do not bound total process memory.

Page decoding and extraction run in a separate, short-lived process, one at a
time per server. A timed-out or cancelled extraction is terminated before the
next one begins. On Linux, an extraction worker is also killed if its parent
dies. On Linux, after the stdio pipe closes, a watchdog allows six seconds for
graceful exit and then forces exit with code 124; pending responses may be
lost, and temporary files may remain. Normal shutdown also bounds service drain,
job-store cleanup and runtime shutdown. Retained unfinished jobs are marked
cancelled on restart. The operating system can delay even forced termination
while a process is stuck in uninterruptible kernel I/O. Extraction subprocesses
add startup and transient memory overhead.

By default, the server creates an owner-only, randomly named SQLite database in
`$XDG_CACHE_HOME/zero/web-tools/`, or `~/.cache/zero/web-tools/` when
`XDG_CACHE_HOME` is unset, empty or relative. The cache and home paths must be
absolute. The server creates its cache directory with private permissions and
requires an existing `web-tools` directory to be private and not a symlink.
It deletes the database on clean shutdown. `TMPDIR` does not select this database
location. A cache directory can itself be RAM-backed; choose a disk-backed
`XDG_CACHE_HOME` if that matters for your deployment.
Set `WEB_TOOLS_DB` to a persistent file on disk to retain and recover jobs
across server restarts. `WEB_TOOLS_DB=:memory:` explicitly selects an in-memory
database. A forced process termination can leave temporary files behind.
Model JSON and retained job results are limited to 120 nested collections so
their storage and MCP response envelopes remain within the JSON parser's depth
limit. Deeper results fail rather than being saved in an unreadable state.
Job-store I/O runs on a blocking worker, one operation at a time per process;
up to 32 external
operations may be queued or executing, and further operations return a busy
error. A storage operation that never returns can still delay job completion
and shutdown.
Separate stdio processes do not share active jobs. They can optionally share
outbound request rate limits through a separate SQLite database on the same
Linux host.

For this deployment, [the shared launcher](bin/web-tools-shared) reads
`~/.config/zero/web-tools-rates.json` (or the equivalent under
`XDG_CONFIG_HOME`), and uses `~/.local/state/zero/web-tools/rates.sqlite` (or
the equivalent under `XDG_STATE_HOME`) with group `local-agents`. Configure
each stdio client to launch this script instead of the binary directly. It
does not configure `SEARXNG_URL` or `MODEL_URL`; provide those separately.
On the current machine, the configured provisional policy allows a burst of one request and
refills one token per second for search, model, and each public page origin,
with a five-second maximum wait. Adjust the JSON file to the actual providers'
rules before relying on it for quota compliance. An [example file](config/rate-limits.example.json)
is provided for other installations; the launcher fails if its policy file is
missing instead of running without coordination.

`WEB_TOOLS_RATES_FILE`, `WEB_TOOLS_COORD_DB`, `WEB_TOOLS_COORD_GROUP`, and
`WEB_TOOLS_SERVER_BINARY` may override the launcher's paths and group. All
agents sharing a quota must still use the same database, group, scope and
policy. A process started directly without coordinator settings does not join
the shared budget. The launcher expects the release binary under this checkout's
`target/release`; rebuild it after changes or provide `WEB_TOOLS_SERVER_BINARY`.

Alternatively, configure the environment explicitly:

```sh
export WEB_TOOLS_COORD_DB="$HOME/.local/state/web-tools/rates.sqlite"
export WEB_TOOLS_COORD_GROUP="my-agents"
export WEB_TOOLS_RATE_LIMITS='{"search":{"scope":"search-account","capacity":2,"refill_ms":1000,"max_wait_ms":5000},"model":{"scope":"model-account","capacity":1,"refill_ms":1000,"max_wait_ms":5000},"page":{"capacity":2,"refill_ms":1000,"max_wait_ms":5000}}'
```

Create the parent directories with private permissions; the final database
directory may be created by the server. Use an absolute path on a supported
local disk filesystem, separate from `WEB_TOOLS_DB`; supported Linux filesystem
types are ext3, ext4, XFS, Btrfs, F2FS and ZFS. RAM-backed, network and
unrecognized filesystems are rejected. The database persists across restarts. All three
environment variables are required when enabling coordination; leave all
unset for the default independent behavior. Rules may include any nonempty
combination of `search`, `model`, and `page`. Each is a token bucket with the
given burst capacity, one token replenished every `refill_ms`, and a maximum
per-attempt wait in milliseconds. Capacity is 1–10,000, refill is 1–3,600,000
ms and maximum wait is 0–300,000 ms; zero wait makes one nonblocking attempt.
These example rates are illustrative: set
them to match the provider's actual policy.

Search and model scopes are operator-chosen labels identifying the shared
provider/account quota; use the same label only where traffic shares a quota.
Groups are 1–100 characters and provider labels are 1–64 characters; use
ASCII letters, digits, dots, underscores or hyphens.
Page budgets are separate per public origin. Processes using the same database,
group and scope must agree on capacity and refill interval. Labels must not
contain credentials. Each network attempt, including retries and redirect
hops, consumes a permit. Configuration or storage errors fail closed. Shared
in-flight concurrency, shared jobs and shared `Retry-After` cooldowns are not
implemented. See the [coordination plan](../../docs/web-tools-coordination-plan.md)
for the design and remaining verification.

Optional process diagnostics can be enabled with `WEB_TOOLS_METRICS=stderr`.
They emit approximate numeric snapshots every 30 seconds and on clean shutdown;
stdout remains reserved for MCP. Reporting is best-effort and bounded when
stderr is stalled. Snapshots contain no request text, URLs, credentials or
arbitrary labels. Counter and duration array indices and bucket boundaries are
documented in [metrics.rs](src/metrics.rs). Snapshots are cumulative since
process start. The final snapshot can miss work still being cancelled during
shutdown; abrupt termination or a blocked stderr can lose snapshots entirely.
Network-attempt counters count individual sends; operation,
failure and cancellation counters count whole operations, so retry attempts
must not be used as their denominator. `RateDenied` counts exhausted token
buckets; `CoordinationFailure` counts other coordination errors, including
storage, queue and policy failures.
Panic payloads are suppressed because they can contain private input; with
metrics enabled, `InternalPanic` records their count without recording content.

A coordination database is limited to 10,000 groups and 100,000 scopes per
group. Reaching a limit fails closed; existing buckets are never evicted. To
switch to a fresh database safely, stop all participants and wait at least the
longest configured `capacity × refill_ms` after the last attempt before
starting them with the new path. Never remove a database or journal while
participants are using it.

The saved HTML corpus compares 24 fixtures against TypeScript output, including
exact Markdown text and metadata. Passage-ranking tests cover late matches,
Unicode, fenced examples, safe URL clipping and secondary research queries.
Tests exercise
connector address validation, TLS hostname verification, scoped redirects,
decoded response limits, per-session and sessionless cancellation, interrupted
research handoff, SQLite write failures and recovery, citation formatting,
duplicate evidence, and a complete research flow using a locally served
extracted page. They do not reproduce the entire historical TypeScript suite or
establish real-world search and research quality. The [test coverage audit](docs/test-audit.md)
maps individual TypeScript and Exa test declarations to Rust coverage and records
cases that still need closer review.

Run the current tests with:

```sh
CARGO_BUILD_JOBS=1 cargo --config mcps/.cargo/config.toml test --manifest-path mcps/web-tools/Cargo.toml
CARGO_BUILD_JOBS=1 cargo --config mcps/.cargo/config.toml test --manifest-path mcps/web-tools/Cargo.toml --features http
```

For an additional interoperability check with the JavaScript MCP SDK, install
the test-only development dependencies, build with `--features http`,
and run from the repository root:

```sh
npm ci --prefix mcps/web-tools
cargo --config mcps/.cargo/config.toml build --manifest-path mcps/web-tools/Cargo.toml --features http
node mcps/web-tools/tests/sdk-smoke.mjs "$(pwd)/mcps/web-tools/target/debug/zero-web-tools"
```

The SDK smoke test uses local search and model fixtures and invokes all 13
tools over both transports, including a blocked private URL, research and
polling.
It accepts `MCP_CLIENT_PACKAGE_ROOT` if the SDK dependencies are installed
outside `mcps/web-tools`. For a stdio-only build, set
`MCP_TEST_TRANSPORTS=stdio` to run the same checks without HTTP.

For the broader deterministic SDK workflow, build the test-only fixture and
pass its Cargo-reported executable to the script (requires `jq`):

```sh
fixture_binary=$(cargo --config mcps/.cargo/config.toml test --manifest-path mcps/web-tools/Cargo.toml --features http --lib --no-run --message-format=json | jq -r 'select(.reason == "compiler-artifact" and (.target.kind | index("lib")) and .profile.test and .executable != null) | .executable' | tail -n 1)
ZERO_WEB_TEST_WORKER_EXECUTABLE="$PWD/mcps/web-tools/target/debug/zero-web-tools" \
  node mcps/web-tools/tests/workflow-fixture.mjs "$fixture_binary"
```

This test serves local search, model and HTTPS page fixtures over both MCP
transports. Its loopback resolver exists only in the ignored test fixture;
production URL and DNS validation remain in force. The environment variable
makes that fixture invoke the actual extraction worker; without it the library
fixture uses in-process extraction.

For the optional browser integration test, install the chat app's development
dependencies, build Zero with its chat UI, and build the Rust server with HTTP:

```sh
npm ci --prefix web-ui/apps/chat
cmake -S . -B build -DZERO_BUILD_WEB_UI=ON -DZERO_WEB_UI_DIR=
cmake --build build --parallel 1 --target zero
cargo --config mcps/.cargo/config.toml build --manifest-path mcps/web-tools/Cargo.toml --features http
node mcps/web-tools/tests/browser.mjs
```

The test uses Chromium with GPU disabled and local search/model fixtures. It
checks discovery, permission decisions, cancellation, private URL rejection and
research resumption. `ZERO_BROWSER_ENGINE`, `ZERO_WEB_RUST_BINARY`,
`ZERO_PLAYWRIGHT_ROOT` and `CHROME_BIN` override the default paths. Set
`ZERO_BROWSER_LIVE_URL` to a public page to additionally exercise a real page
fetch; the default run does not depend on a live public site. To exercise the
deterministic local HTTPS page as well, build the test fixture as above and set
`ZERO_WEB_TEST_FIXTURE_BINARY="$fixture_binary"` for the browser command.
This uses the test-only resolver and the actual HTTP MCP transport.

## Earlier TypeScript comparison

Before the release-profile optimization below, three fresh processes of each
server were initialized on 2026-12-20, listed
the two default tools, and ran one `web_search` against the same local SearXNG
fixture returning five results. The TypeScript copy and production source were
verified identical for the server modules used; Node was v26.14.0. The Rust
server was built in release mode without the HTTP feature, using one build job
and no link-time optimization. An unrelated one-core C++ build was also active.
The fixture server was a separate process and is excluded from both measurements.

| Stage | TypeScript median RSS / PSS | Rust median RSS / PSS |
| --- | ---: | ---: |
| After initialization and discovery | 161.9 / 123.2 MiB | 13.9 / 11.5 MiB |
| After one search | 164.0 / 125.1 MiB | 17.6 / 15.2 MiB |

Numbers come from Linux `/proc/<pid>/smaps_rollup`, sampled 150 ms after each
stage. They are process measurements, not total system memory. The Rust default
SQLite file was in `/tmp`, which is a RAM-backed `tmpfs` on this machine; its
filesystem pages are not included in process RSS. TypeScript used its default
in-memory SQLite database. This fixture does not exercise HTML extraction,
research jobs, multiple concurrent clients, or the optional HTTP feature, and
therefore does not establish full-workload equivalence or a production RAM
bound.

## Release memory optimization

The release profile uses size optimization, thin LTO and one code generation
unit. HTML extraction also releases intermediate page copies as soon as they
are no longer needed. On the same Linux machine, five alternating fresh
processes of the original and optimized stdio-only builds each initialized,
listed two tools, and ran 20 searches against a local five-result SearXNG
fixture. The medians below use `/proc/<pid>/smaps_rollup`; the search snapshot
was taken 150 ms after the final response.

| Stage | Original RSS / PSS | Optimized RSS / PSS |
| --- | ---: | ---: |
| After initialization | 12.9 / 10.5 MiB | 10.6 / 8.2 MiB |
| After 20 searches | 16.7 / 14.4 MiB | 12.8 / 10.5 MiB |

Median first-search latency was 2.14 ms before and 1.94 ms after; median
subsequent-search latency was 0.31 ms before and 0.32 ms after. These local
measurements are too small to establish real-world latency. Each temporary
SQLite database used 12 KiB, plus a 4 KiB journal allocation, on this machine's
RAM-backed `/tmp`; those filesystem pages are not included in process RSS.
Builds and benchmark processes were limited to one CPU core.

Separately, a standalone extraction probe parsed an approximately 1.83 MiB
synthetic page containing 8,000 paragraphs. The median peak process RSS across
three runs fell from 22.6 to 21.3 MiB without a table, and from 28.7 to
25.0 MiB with a table requiring normalization. This measures the extractor,
not the full MCP server or arbitrary websites. The extracted text lengths and
the HTML regression fixtures matched; measured extraction times stayed around
38 ms and 44 ms respectively. The size-optimized release profile was used for
both extraction measurements.

On Linux, use the following commands to reproduce the table case and compare
two already-built binaries. Omit `table` to probe a plain page.

```sh
cargo --config mcps/.cargo/config.toml run --release --example extraction_memory_probe --manifest-path mcps/web-tools/Cargo.toml -- table
node mcps/web-tools/examples/compare_memory.mjs /absolute/path/to/old /absolute/path/to/new
```

These are fixture measurements, not production memory bounds; extraction and
research workloads can use substantially more RAM.
