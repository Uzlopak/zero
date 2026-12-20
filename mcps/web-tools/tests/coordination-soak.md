# Local shared-coordination soak

Run this Linux-only, opt-in harness from the repository root after building the
`zero-web-tools` binary. It launches at least three real stdio processes against
one private coordination database, separate per-process on-disk job databases
and a loopback-only fake SearXNG server. It
sends concurrent synthetic searches, kills and restarts one participant between
requests, counts successful calls, permit denials, other errors and observed
HTTP attempts, and checks a conservative aggregate token-bucket upper bound.
The sample report includes per-process RSS/PSS and coordination database file
sizes; files and `report.json` remain in a private random directory under HOME.
No queries, response contents, environment variables or credentials are logged.

```sh
CARGO_BUILD_JOBS=1 CARGO_INCREMENTAL=0 \
  CARGO_PROFILE_DEV_DEBUG=0 CARGO_PROFILE_TEST_DEBUG=0 \
  CARGO_TARGET_DIR="$PWD/mcps/web-tools/target" \
  nice -n 19 taskset -c 0 cargo --config mcps/.cargo/config.toml build --manifest-path mcps/web-tools/Cargo.toml
nice -n 19 taskset -c 0 node mcps/web-tools/tests/coordination-soak.mjs
```

Configure with `SOAK_SECONDS` (2–3600, default 30), `SOAK_PROCESSES` (3–32,
default 3), `SOAK_CAPACITY` (1–10000, default 3), `SOAK_REFILL_MS` (1–3600000,
default 1000), `SOAK_INTERVAL_MS` (10–60000, default 100), `SOAK_SAMPLE_MS`
(100–60000, default 1000), `SOAK_BINARY` and `SOAK_BASE`. The base must already
be on a private local disk; tmpfs and NFS are rejected, but other filesystem
arrangements must be verified by the operator. Remove the reported workspace
when the evidence is no longer needed. Each run creates a fresh bucket; never
point this test at a production coordination database.

Set `SOAK_PING=1` to send an MCP ping immediately after each search request,
without waiting for the search response. The report records ping count, errors,
mean and maximum latency, plus the first 10,000 individual samples. This measures
round-trip responsiveness under this workload; it does not prove that the
search handler was still executing when each ping was handled. Set
`SOAK_RESULT_BYTES` to a number from 0 to 1,572,864 to pad the local provider's
JSON response to that many bytes (or the small fixture minimum, whichever is
larger). The default 0 uses the small fixture. The padding is a JSON field, so
the server parses it but it does not appear in search results. The actual byte
count is included in the report. Higher admission capacity may be needed to
exercise repeated large responses rather than mostly permit denials.

The bound includes initialization, 100 ms of timing allowance and one extra
refill for rounding and arrival skew. Nonzero exit means an unexpected error, missing restart,
accounting mismatch or exceeded bound. Sampling is not a peak-memory measurement,
and database/journal snapshots may change or disappear on shutdown. The run does
not prove provider quota compliance, real-provider availability, production
quality, persistent job recovery, storage-fault handling, or sustained behavior
at the intended deployment scale. The fixture always returns success and the
restart occurs between calls, so it does not exercise death during a transaction.
