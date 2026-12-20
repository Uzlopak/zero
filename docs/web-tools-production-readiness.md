# Web Tools production readiness

This document records the readiness work implemented and what remains to be
validated for a particular deployment. Local fixtures and short stress runs do
not establish provider availability, real-world research quality, or a maximum
process memory footprint. No release thresholds are assumed here.

For the intended stdio deployment, the operator accepted the documented
backpressure and cancellation behavior, the kernel I/O limit on forced
termination, and the possibility of leftover temporary files or unfinished
work. This acceptance does not establish provider availability or result
quality.

## Stdio transport

[stdio.rs](../mcps/web-tools/src/stdio.rs) owns newline framing and JSON-RPC
classification. Input is capped at 1 MiB per frame; output is capped at 4 MiB
per frame. [stdio_admission.rs](../mcps/web-tools/src/stdio_admission.rs)
bounds admitted work to 16 requests and notifications and bounds reserved IDs.
The output queue is bounded. An oversized response is replaced by a correlated
error. Progress notifications may be dropped when output is saturated.

Backpressure can hold subsequent input, including cancellation, behind a
pending request. The session closes after 30 seconds of blocked admission or
output. Each incoming request gets a distinct internal ID, allowing a client
to reuse an ID after cancellation without confusing late responses. Reuse
waits if an earlier response is already being written. The active client-ID
budget is 256 KiB. Oversized input also closes the session. These are
operational constraints, not a total-memory guarantee.
Malformed, ambiguous traffic is handled conservatively; the process tests cover
request and notification classification, cancellation, ID reuse, pipelined
pings and stalled readers. The 1,000-ping test exercises a continuously
reading client. A maliciously malformed, truncated frame cannot always reveal
whether it was intended as a request or a response.

Before unattended deployment, measure peak and retained RSS/PSS under the
actual number of agents and representative large responses; decide whether
the saturation and cancelled-ID policies suit the clients in use.

## Page and job work

A [shared page deadline](../mcps/web-tools/src/page_budget.rs) covers fetching,
waiting for the single extraction worker, decoding and extraction. In the MCP
server, decoding and extraction run in a child process. Timeout or cancellation
terminates the child, and its permit remains held until it is reaped. Linux
workers also receive a parent-death signal. Direct library callers that do not
enable the worker retain the in-process blocking-thread behavior. Search has a total cooperative deadline
across permit waits, network attempts, retries and backoffs. Bounded synchronous
JSON processing cannot be interrupted in the middle of a poll.

Extraction regressions check child cancellation, reaping, subsequent work and
Linux parent death; the in-process library fallback has a separate cancellation
test. The job recovery
subprocess test uses an on-disk database, kills the server and checks completed
and interrupted jobs after restart. The opt-in [job load harness](../mcps/web-tools/tests/job-load.md)
exercises repeated writes and pings with a local fake model and samples memory.
Existing storage failure tests cover several write and recovery failures.

Job-store SQLite operations run on a serialized blocking worker, with a bounded
queue for external requests. Completion and shutdown are not rejected when that
queue is full. On Linux, a separate stdio watchdog observes pipe hangup without
consuming input and forces process exit with code 124 after six seconds if
graceful shutdown has not completed, including during startup. This can leave
temporary files or interrupt work; retained running jobs are recovered as
cancelled. HTTP has bounded signal-triggered drain and job cleanup but does not
use the stdio watchdog. An operation already executing cannot be safely stopped
as a thread; the operating system can delay process death during uninterruptible
kernel I/O.

Still required for the deployment: run representative large-page and job
workloads long enough to establish peak and retained memory, responsiveness and
the effect of parser timeouts. Test slow, full, read-only and corrupt storage
under the actual filesystem and concurrency. A process blocked in
uninterruptible kernel I/O can outlive a user-space shutdown deadline.

## Search provider

The server queries a configured SearXNG JSON endpoint directly; it does not
provide or operate that endpoint. The 15-second total search deadline bounds
cooperative retry work, and tests cover provider failures, retry delays and
cancellation. Shared coordination is a token bucket, not a shared concurrency
limit or Retry-After cooldown.

A temporary local RustXNG v1.1.0 server supplied that JSON interface successfully
in a one-query MCP integration test. It was stopped and not configured as the
deployment provider. RustXNG queries its configured external sources; Exa is a
separate search service with its own index, rather than a SearXNG endpoint. See
the [migration assessment](mcp-rust-migration.md) for the test and its limits.

The opt-in [search evaluation harness](../mcps/web-tools/tests/search-eval.md)
accepts an explicitly selected endpoint and reviewed query corpus; its mock mode
makes only local requests. Select the deployment's endpoint, verify ownership,
JSON support, quotas, credentials and availability expectations, then evaluate
relevance, errors and latency against operator-approved criteria. Decide from
that provider's policy whether shared cooldown or concurrency controls are
needed. No real-provider quality or availability claim follows from mock tests.

## Extraction and research

The extraction pipeline preserves the leading article heading that Readability
could previously remove as a duplicate of the title. Regression tests include
hidden and unsafe content. The checked-in, independently authored
[production corpus](../mcps/web-tools/tests/fixtures/production/) exercises
prose, code, tables, multilingual text and unsafe links. The original captured
page comparison remains historical evidence and is not a substitute for this
corpus or a real-world quality review.

A local end-to-end research test uses a fake search provider and model, checks
that page text is identified as untrusted, and checks citation to a usable page
rather than an unusable search excerpt. A fake model cannot prove resistance to
prompt injection. Review representative real results, source selection, retained
facts and citations with the intended provider and model, including hostile and
unusable pages, before accepting research quality.

## Coordination and operations

Separate stdio processes can share rate limits using a separate Linux local-disk
SQLite database. Jobs remain per process. Configuration and storage errors
fail closed. The [coordination soak harness](../mcps/web-tools/tests/coordination-soak.md)
starts multiple real server processes with separate on-disk job databases and a
local fake provider, checks aggregate admissions, exercises restart and samples
memory and responsiveness. It is not a substitute for a sustained run with the
intended number of agents and deployment configuration.

For this machine, the operator accepted a provisional capacity of one request,
refilling once per second, for search, model and each page origin. The shared
launcher reads the policy from the user's configuration directory and uses the
private state database documented in the [README](../mcps/web-tools/README.md).
Two launcher-started processes were verified against a local provider; their
requests were separated by 1,018 ms. This policy is a local safeguard, not
evidence of a real provider's quota. Every cooperating client must use the
launcher or explicitly supply the same coordination settings; direct launches
without those settings remain uncoordinated.

`WEB_TOOLS_METRICS=stderr` enables best-effort numeric counters and duration
histograms without query text, credentials, page content or arbitrary labels;
stdout remains MCP-only. Metrics can be lost when stderr is blocked or the
process is terminated. Attempt counters and operation counters have different
semantics; see the [README](../mcps/web-tools/README.md) and
[metrics.rs](../mcps/web-tools/src/metrics.rs). Panic payloads are suppressed
to avoid leaking input. Configure collection and retention if operational
visibility is required.

Browser integration has been exercised against an isolated build of this
checkout's engine and UI, with GPU use disabled. The default job database is a
random file under the user's cache directory; its filesystem may still be
RAM-backed. Set `WEB_TOOLS_DB` to an appropriate persistent disk path if jobs
must survive restarts. Determine retention, backup,
crash cleanup and rollback procedures. Native CPU builds are specific to the
build machine's features and should be built and verified for each intended
target; keep a known-good Rust artifact for rollback.

Run the multi-process soak with the intended configuration, including startup,
contention, cancellation, death/restart, policy mismatch and storage failures;
compare against explicit quality, availability, latency and resource limits.
The [test audit](../mcps/web-tools/docs/test-audit.md) records adapted tests and
intentional differences; it does not establish production readiness by itself.

## Local observations

On this machine, a 30-second, three-process run of the native stdio release
used a local fake search endpoint, 1 MiB padded responses and separate on-disk
job databases. It recorded 33 admitted and 826 denied searches, no unexpected
errors, one restart and 859 successful pings; maximum ping latency was 20.5 ms.
The largest sampled individual-process RSS was 15,944 KiB (PSS 7,544 KiB).
The [report](../mcps/web-tools/tests/coordination-soak.md) format records
periodic samples rather than true peaks; this run mostly exercised denial.

A separate five-second job-store run with two concurrent clients and a local
failing model recorded 66 expected job failures and no RPC or ping errors.
Its maximum sampled process RSS was 28,884 KiB (PSS 26,567 KiB). Neither run
establishes limits for real pages, a real provider, slower storage or a longer
deployment. Local reports are build artifacts and are not checked in.

### Additional local tests

On the same machine, a 120-second native-release coordination run used three
processes, 1.5 MiB synthetic search responses, a disk-backed coordination
database and separate disk-backed job databases. It recorded 2,457 admitted
searches, 879 denials, one participant restart, no unexpected errors and 3,336
successful pings. The largest sampled individual RSS was 17,776 KiB; the
maximum ping was 31.0 ms. This local run does not establish provider behavior
or a memory ceiling.

A local HTTPS fixture served 540 synthetic 1,918,985-byte HTML documents
through 180 `web_fetch` calls in batches of three concurrent calls, each with
three URLs. It reported no tool or per-URL errors. The optimized **test-only**
server uses a loopback resolver unavailable in production; its observed
high-water RSS was 85,816 KiB, and RSS two seconds after the workload was
61,576 KiB. Among 1,143 pings, p95 was 5.0 ms and the maximum was 32.9 ms.
This verifies the local workload, not production DNS, real-page quality,
long-term retention or a memory bound.

After enabling subprocess extraction, a separate local nine-page run used the
same synthetic page size, optimized test server and native worker. It finished
in 0.545 seconds with no reported page errors. Sampled combined parent/worker
PSS peaked at 59,459 KiB; the parent retained 20,663 KiB PSS two seconds later.
An earlier nine-page in-process run took 0.396 seconds, sampled 58,045 KiB peak
PSS and retained 40,958 KiB PSS. These are single runs with different sampling
intervals; neither sampled peak nor the timing difference is a reliable bound
or a general performance claim.

A 30-second job workload on disk with four concurrent clients and a local
failing model completed 1,782 expected failed jobs without RPC or ping errors.
Ping p95 was 31.1 ms. Repeating the workload with an injected 50 ms delay on
each SQLite database or journal sync produced 68 expected failed jobs, no RPC
or ping errors, and ping p95 of **1,090 ms** (maximum 1,366 ms). There were
549 delayed sync calls. This was the baseline before moving SQLite work off
the async runtime.

After the worker change, the same native-release, four-client, 30-second test
recorded 72 expected failed jobs, no RPC or ping errors, and 581 delayed syncs.
Ping p95 was 0.291 ms and maximum was 9.878 ms, versus 1,090 ms and 1,366 ms
before the change. A matching run without injected delay had p95 0.276 ms.
This verifies responsiveness for the local workload and injection; it is not
a guarantee for all storage, CPU contention, or stdio admission saturation.
The reproducible injection and workload are documented in the
[job-load harness](../mcps/web-tools/tests/job-load.md).

With a 32 KiB per-file limit applied only to the server process, a 25-second
job run returned 3,664 tool errors after 18 expected failed jobs, while pings
continued and the process exited cleanly. In a separate shorter run the same
limit caused 834 tool errors; after removing the limit the server restarted and
SQLite `integrity_check` returned `ok`. This simulates a file-size write
failure, not every full-disk failure. An unprivileged read-only database failed
startup and reopened after permissions were restored; a corrupt database failed
startup without changing its contents. Seventeen existing process/job failure
tests and 12 coordination unit tests also passed with their temporary directory
on disk. Slow or full storage, crashes during writes and recovery on the actual
deployment filesystem still need deployment-specific validation.

After the worker change, a six-second run with the same per-file limit returned
905 tool errors following 18 expected failed jobs, while 298 pings succeeded
and the process exited cleanly. This checks responsiveness during write
failures; the earlier restart and integrity check used the preceding build.
