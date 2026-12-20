//! Opt-in per-process numeric diagnostics. Updates never perform I/O or accept
//! user-provided labels. Duration buckets are disjoint, with inclusive upper
//! bounds of 1, 10, 100, 1,000 and 10,000 ms and a final overflow bucket.
//! Snapshots are approximate while updates are concurrent; each value is atomic.
//! Attempt counters count actual network sends, while operation/failure and
//! cancellation counters count whole logical operations; retries make their
//! denominators different. RateDenied counts exhausted token buckets;
//! CoordinationFailure counts other returned coordination errors. Duration observations
//! include cancelled operations, tracked by the corresponding cancellation
//! counter. JobCancelled counts active jobs stopped during service shutdown.
use serde::Serialize;
use std::{
    sync::{
        OnceLock,
        atomic::{AtomicU64, Ordering},
    },
    time::Duration,
};

#[derive(Clone, Copy, Debug)]
#[repr(usize)]
pub enum Counter {
    SearchAttempt,
    SearchFailure,
    PageAttempt,
    PageFailure,
    ModelAttempt,
    ModelFailure,
    CoordinationFailure,
    ExtractionStarted,
    ExtractionTimeout,
    JobStarted,
    JobFailed,
    SearchOperation,
    SearchCancelled,
    ModelOperation,
    ModelCancelled,
    PageOperation,
    PageCancelled,
    PermitCancelled,
    ExtractionQueueCancelled,
    JobCancelled,
    RateDenied,
    InternalPanic,
}

#[derive(Clone, Copy, Debug)]
#[repr(usize)]
pub enum DurationMetric {
    Search,
    Page,
    PermitWait,
    ExtractionQueue,
    Model,
}

pub const COUNTER_COUNT: usize = 22;
pub const DURATION_COUNT: usize = 5;
pub const BUCKET_COUNT: usize = 6;
const BOUNDS_MS: [u64; BUCKET_COUNT - 1] = [1, 10, 100, 1_000, 10_000];

/// The array indices are the corresponding enum discriminants; each duration
/// row contains the bucket counts in ascending-bound order.
#[derive(Debug, Clone, PartialEq, Eq, Serialize)]
pub struct Snapshot {
    pub counters: [u64; COUNTER_COUNT],
    pub durations: [[u64; BUCKET_COUNT]; DURATION_COUNT],
}

pub struct Metrics {
    enabled: bool,
    counters: [AtomicU64; COUNTER_COUNT],
    durations: [[AtomicU64; BUCKET_COUNT]; DURATION_COUNT],
}

impl Default for Metrics {
    fn default() -> Self {
        Self::new(false)
    }
}

impl Metrics {
    pub fn new(enabled: bool) -> Self {
        Self {
            enabled,
            counters: std::array::from_fn(|_| AtomicU64::new(0)),
            durations: std::array::from_fn(|_| std::array::from_fn(|_| AtomicU64::new(0))),
        }
    }

    pub fn increment(&self, counter: Counter) {
        if self.enabled {
            self.counters[counter as usize].fetch_add(1, Ordering::Relaxed);
        }
    }

    pub fn observe(&self, metric: DurationMetric, duration: Duration) {
        if self.enabled {
            let bucket = BOUNDS_MS
                .iter()
                .position(|&bound| duration <= Duration::from_millis(bound))
                .unwrap_or(BUCKET_COUNT - 1);
            self.durations[metric as usize][bucket].fetch_add(1, Ordering::Relaxed);
        }
    }

    pub fn snapshot(&self) -> Snapshot {
        Snapshot {
            counters: std::array::from_fn(|i| self.counters[i].load(Ordering::Relaxed)),
            durations: std::array::from_fn(|i| {
                std::array::from_fn(|j| self.durations[i][j].load(Ordering::Relaxed))
            }),
        }
    }
}

static GLOBAL: OnceLock<Metrics> = OnceLock::new();

/// Configure before the first call to `global`. Reconfiguration is rejected.
pub fn configure(enabled: bool) -> Result<(), &'static str> {
    GLOBAL
        .set(Metrics::new(enabled))
        .map_err(|_| "Metrics already initialized")
}

/// If not configured first, diagnostics remain disabled for this process.
pub fn global() -> &'static Metrics {
    GLOBAL.get_or_init(Metrics::default)
}

/// Do not expose panic payloads, which can contain untrusted or private input.
/// Operators can enable numeric diagnostics to observe the count instead.
pub fn install_privacy_panic_hook() {
    std::panic::set_hook(Box::new(|_| global().increment(Counter::InternalPanic)));
}

/// Observe elapsed time even if an asynchronous operation is cancelled.
pub(crate) struct Timer {
    started: std::time::Instant,
    duration: DurationMetric,
    cancelled: Counter,
    complete: bool,
}
impl Timer {
    pub(crate) fn new(duration: DurationMetric, cancelled: Counter) -> Self {
        Self {
            started: std::time::Instant::now(),
            duration,
            cancelled,
            complete: false,
        }
    }
    pub(crate) fn complete(mut self) {
        self.complete = true;
    }
}
impl Drop for Timer {
    fn drop(&mut self) {
        global().observe(self.duration, self.started.elapsed());
        if !self.complete {
            global().increment(self.cancelled);
        }
    }
}
