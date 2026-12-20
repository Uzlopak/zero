# Web Tools: coordination between stdio processes

The first phase of this plan is implemented as opt-in, same-host shared rate
budgets for Rust Web Tools. Each MCP client can continue to launch its own stdio server;
no HTTP listener or separate coordinator process is required. The initial goal
is a shared request-rate budget, not shared research jobs or a claim that the
aggregate RAM cost of several server processes disappears.

## Current behavior

Each process creates its own randomly named temporary SQLite job database by
default, keeps its own active-job map and applies its own limits unless the
separate rate coordinator is configured.
`WEB_TOOLS_DB` can retain one process's jobs, but it is **not a shared
coordination database**: the job store takes an exclusive lifetime lock, and
startup treats previously running jobs as interrupted. Pointing multiple
processes at the same path will not safely synchronize them. Stdio job owners
are currently identified as `stdio`; cross-process job access would also need
an explicit ownership model.

The search client, public-page fetcher and model client have separate outbound
request paths. Search and page reads can retry; page reads can redirect; model
POSTs are not automatically replayed. A limit applied only to an MCP tool call
would miss actual network attempts.

The [Web Tools README](../mcps/web-tools/README.md) documents configuration.
The implementation uses Linux boot-relative time and rollback-journal SQLite;
it rejects unsupported filesystems. It does not share Retry-After cooldowns,
concurrency slots, or research jobs. The checks and measurements below describe
the intended verification and must not be read as a claim that every case has
already been tested.

## First phase: shared request rates

1. Add an **opt-in, separate coordination database**, with one stable path
   shared by the cooperating processes. Keep the existing per-process job
   databases and their lifecycle unchanged. The same coordinator can be used by
   an HTTP-enabled process if configured to join the same group, but stdio is
   the primary use case.
2. Select an explicitly configured or verified per-user persistent state
   directory on a local filesystem. Do not silently use a random temporary
   name: processes must agree on the path, and `/tmp`, `TMPDIR` and runtime
   directories can be RAM-backed or differ between clients. Create and validate
   private directory/file ownership and permissions, handle symlinks safely,
   and never unlink or replace a live database or its journal files.
3. Configure limits explicitly per coordination group and provider/account or
   normalized public origin. Do not infer that two credentials share a quota,
   and do not store credentials, query text, page contents, or full URLs. A
   named group lets processes intentionally share a budget; different users,
   providers and accounts remain isolated unless configured otherwise. Reject
   conflicting policy or schema versions rather than silently combining them.
4. Reserve a rate permit in a short atomic SQLite transaction immediately
   before **each actual outbound attempt**: every search request and retry,
   each page request, retry and redirect hop, and each model request. Preserve
   the existing destination validation and redirect policy. A permit committed
   before dispatch is not refunded on cancellation or an ambiguous failure;
   this can waste capacity but avoids accidental over-admission. Do not add
   retries to model POSTs.
5. Start with a configurable token bucket where its burst semantics match the
   chosen provider's quota. A token bucket does not guarantee every possible
   rolling-window quota: add a different algorithm only when a configured
   provider requires it. Do not invent a universal default rate or promise to
   obey an upstream quota that has not been configured. A validated, bounded
   `Retry-After` cooldown may be shared only within the affected origin/account
   scope; a public page must not pause unrelated providers.
6. Use short `BEGIN IMMEDIATE` transactions and commit before network I/O; no
   transaction stays open while a request or timer waits. SQLite permits only
   one writer at a time, and `BEGIN IMMEDIATE` can encounter `SQLITE_BUSY`.
   Evaluate rollback journal versus WAL for this write-heavy, low-RAM workload
   rather than assuming either is cheaper. SQLite WAL coordination requires
   participating processes to be on the same host and does not work across a
   network filesystem. [SQLite transactions](https://www.sqlite.org/lang_transaction.html),
   [SQLite WAL](https://www.sqlite.org/wal.html).
7. Keep database work off the single-thread Tokio runtime, with a bounded work
   queue and bounded busy wait. Waiting for a permit uses cancellable timers,
   not a CPU spin; do not promise global FIFO fairness unless it is implemented
   and tested. On a locked, corrupt, inaccessible or full coordinator database,
   return a bounded, actionable error rather than silently bypassing the shared
   limit. A process crash releases its SQLite locks; committed reservations
   remain conservative.

## Time, restart and concurrency

Rate calculations need a clock comparable across processes. On Linux, evaluate
a shared boot-relative monotonic clock and boot identifier, including suspend
and reboot behavior; a Rust `Instant` cannot simply be serialized as a stable
cross-process timestamp. Treat a boot change or uncertain clock conservatively.
If a wall-clock fallback is offered, document its limitations: clamping a
backward jump does not by itself prevent an early refill after a forward jump.
Use the existing validated and capped `Retry-After` handling for provider
headers, translating dates carefully into the coordinator's clock domain.

Request rate and in-flight concurrency are distinct. **Do not implement shared
concurrency by simply expiring a lease:** a live process may be paused or miss
a heartbeat, causing the lease to expire while its request still runs. If a
shared concurrency cap is needed, evaluate kernel-held per-slot locks or a
properly fenced lease protocol, including descriptor inheritance, process
death, suspension, deadlines and cleanup. PID-only ownership is insufficient
because PIDs can be reused. This is a separate phase from rate reservations.

## Verification and rollout

- Start several real stdio child processes with the same coordinator, release
  simultaneous requests against local providers, and verify aggregate limits
  across search, page reads, redirects, retries and model requests. Verify that
  separate groups, accounts and origins do not interfere.
- Test cancellation before and after reservation; `429`/`503` cooldown scope;
  process death during a transaction and during a request; restart and simulated
  clock/boot changes; concurrent first initialization; configuration mismatch;
  lock contention; read-only/full/corrupt storage; permission and symlink
  failures; and absence of secrets and private query data in the database.
- Measure idle and active RSS/PSS for one and several stdio processes, database
  and journal disk writes, lock wait time, throughput and event-loop latency
  against the current implementation using identical fixtures. Include a
  disk-backed directory and identify any tmpfs measurements explicitly. Do
  not claim a RAM saving until measured.
- Roll out behind explicit configuration, retain the current behavior when no
  coordination group is configured, and document paths, quotas, failure mode
  and limitations. Coordinate retained jobs across processes only as a separate
  design: it requires changing the exclusive job store, ownership, restart
  recovery and active-worker tracking.
