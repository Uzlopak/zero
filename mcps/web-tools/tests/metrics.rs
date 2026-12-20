use std::{sync::Arc, thread, time::Duration};
use zero_web_tools::metrics::{Counter, DurationMetric, Metrics};

#[test]
fn disabled_metrics_remain_zero() {
    let metrics = Metrics::default();
    metrics.increment(Counter::SearchAttempt);
    metrics.observe(DurationMetric::Page, Duration::from_secs(1));
    let snapshot = metrics.snapshot();
    assert!(snapshot.counters.iter().all(|&count| count == 0));
    assert!(snapshot.durations.iter().flatten().all(|&count| count == 0));
}

#[test]
fn duration_boundaries_are_inclusive_and_snapshots_are_numeric() {
    let metrics = Metrics::new(true);
    metrics.increment(Counter::SearchFailure);
    for value in [0, 1, 2, 10, 11, 100, 101, 1000, 1001, 10000, 10001] {
        metrics.observe(DurationMetric::Search, Duration::from_millis(value));
    }
    let snapshot = metrics.snapshot();
    assert_eq!(snapshot.counters[Counter::SearchFailure as usize], 1);
    assert_eq!(
        snapshot.durations[DurationMetric::Search as usize],
        [2, 2, 2, 2, 2, 1]
    );
    let json = serde_json::to_value(snapshot).unwrap();
    assert!(
        json["counters"]
            .as_array()
            .unwrap()
            .iter()
            .all(|v| v.is_u64())
    );
    assert!(
        json["durations"].as_array().unwrap().iter().all(|row| row
            .as_array()
            .unwrap()
            .iter()
            .all(|v| v.is_u64()))
    );
}

#[test]
fn concurrent_observations_are_not_lost() {
    let metrics = Arc::new(Metrics::new(true));
    let workers: Vec<_> = (0..8)
        .map(|_| {
            let metrics = metrics.clone();
            thread::spawn(move || {
                for _ in 0..10_000 {
                    metrics.increment(Counter::JobStarted);
                    metrics.observe(DurationMetric::ExtractionQueue, Duration::from_millis(5));
                }
            })
        })
        .collect();
    for worker in workers {
        worker.join().unwrap();
    }
    let snapshot = metrics.snapshot();
    assert_eq!(snapshot.counters[Counter::JobStarted as usize], 80_000);
    assert_eq!(
        snapshot.durations[DurationMetric::ExtractionQueue as usize],
        [0, 80_000, 0, 0, 0, 0]
    );
}

#[test]
fn panic_hook_counts_without_emitting_payload() {
    const CHILD: &str = "ZERO_METRICS_PANIC_CHILD";
    if std::env::var_os(CHILD).is_none() {
        let output = std::process::Command::new(std::env::current_exe().unwrap())
            .args([
                "--exact",
                "panic_hook_counts_without_emitting_payload",
                "--nocapture",
            ])
            .env(CHILD, "1")
            .output()
            .unwrap();
        assert!(output.status.success());
        assert!(!String::from_utf8_lossy(&output.stdout).contains("private-panic-payload"));
        assert!(!String::from_utf8_lossy(&output.stderr).contains("private-panic-payload"));
        return;
    }
    zero_web_tools::metrics::configure(true).unwrap();
    zero_web_tools::metrics::install_privacy_panic_hook();
    assert!(std::panic::catch_unwind(|| panic!("private-panic-payload")).is_err());
    assert_eq!(
        zero_web_tools::metrics::global().snapshot().counters[Counter::InternalPanic as usize],
        1
    );
}
