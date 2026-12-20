# Local job-store responsiveness probe

This opt-in Linux probe starts one real stdio server with a private SQLite
file and a loopback model endpoint that always returns HTTP 503. It submits
retained research jobs, exercises their insert and failure writes, and sends
sequential pings concurrently. It records individual ping latencies and
p50/p95/p99/max, job outcomes, model/search request counts, sampled server
RSS/PSS and sizes of the database and SQLite sidecars. It does not record
requests, responses, job IDs or provider bodies. RSS/PSS may be null if procfs
is inaccessible. Samples are observations, not a complete peak measurement.

Build the stdio binary separately. From the repository root, for example:

```sh
nice -n 19 taskset -c 0 node mcps/web-tools/tests/job-load.mjs \
  --binary "$PWD/mcps/web-tools/target/debug/zero-web-tools" \
  --output "$PWD/mcps/web-tools/target/job-load-evidence.json" \
  --seconds 10 --concurrency 2 --ping-ms 100 --job-interval-ms 100
```

`--binary` and `--output` are required. The output must not already exist;
its containing directory must exist and be disk-backed (the probe rejects
Linux tmpfs and ramfs). The probe creates the evidence file with mode 0600
and its temporary database directory with mode 0700 on the same filesystem.
It removes the database directory after collecting the last sample. Evidence
is retained even if the run fails after the output file is created; inspect
`outcome`, `failure` and `child_exit` rather than assuming success.

`--seconds` is 2–600 (default 10), `--concurrency` is 1–4 (default 2), and
`--ping-ms` and `--job-interval-ms` are 20–10000 (default 100). At the end
of the load interval, in-flight RPCs may take up to 12 seconds to finish;
shutdown then has a bounded grace period. Ping intervals are measured after
each response, so this is not a fixed-arrival-rate load generator. The final
sample is taken after workers have returned and before the server shuts down.

Only loopback provider traffic is configured, and the model returns 503; no
real search or model service is contacted. This does not simulate slow, full,
read-only or corrupt storage, does not measure storage durability, and has no
pass/fail performance threshold. Compare separately saved runs on the target
filesystem and host under consistent settings before drawing conclusions.

For a Linux-only slow-sync comparison, compile the optional interposer and run
the same workload through the wrapper. It adds 50 ms to each `fsync` or
`fdatasync` on this harness's private job database and journal; it does not
delay all possible filesystem operations or reproduce a real slow disk.
Choose a new report and count file for each run:

```sh
cc -shared -fPIC -O2 -o mcps/web-tools/target/slow-storage-sync.so \
  mcps/web-tools/tests/slow-storage-sync.c
ZERO_READINESS_BINARY="$PWD/mcps/web-tools/target/release/zero-web-tools" \
ZERO_READINESS_PRELOAD="$PWD/mcps/web-tools/target/slow-storage-sync.so" \
ZERO_READINESS_SYNC_LOG="$PWD/mcps/web-tools/target/slow-sync-count" \
  nice -n 19 taskset -c 0 node mcps/web-tools/tests/job-load.mjs \
  --binary "$PWD/mcps/web-tools/tests/slow-storage-server.sh" \
  --output "$PWD/mcps/web-tools/target/job-load-slow.json" \
  --seconds 30 --concurrency 4 --ping-ms 20 --job-interval-ms 20
wc -c mcps/web-tools/target/slow-sync-count
```

Each byte in the count file represents one delayed sync. Confirm the count is
nonzero: otherwise the run did not exercise the injected delay. The wrapper
sets `LD_PRELOAD` only for the test server, not the Node harness. Use it only
with the local fixture and a disposable database.
