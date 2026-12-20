use zero_web_tools::progress::{Activity, Progress};
#[test]
fn progress_reports_phases_and_counts_without_external_content() {
    let progress = Progress::new();
    assert!(progress.summary().contains("Planning research"));
    progress.update(Activity::Searching);
    progress.update(Activity::Query);
    progress.update(Activity::Reading);
    progress.update(Activity::Page);
    progress.update(Activity::Source);
    let summary = progress.summary();
    assert!(summary.contains("Reading pages"));
    assert!(summary.contains("1 search"));
    assert!(summary.contains("1 page"));
    assert!(summary.contains("1 source"));
    progress.update(Activity::Writing);
    assert!(progress.summary().contains("Writing report"));
}

#[tokio::test]
async fn burst_updates_coalesce_and_preserve_bounded_totals() {
    let progress = Progress::new();
    let mut receiver = progress.subscribe();
    progress.update(Activity::Searching);
    for _ in 0..100 {
        progress.update(Activity::Query);
    }
    receiver.changed().await.unwrap();
    let summary = receiver.borrow_and_update().clone();
    assert!(summary.contains("100 searches"), "{summary}");
    assert!(summary.len() < 200);
    assert!(!receiver.has_changed().unwrap());
    progress.update(Activity::Reading);
    receiver.changed().await.unwrap();
    assert!(receiver.borrow().contains("Reading pages"));
}

#[test]
fn nested_activity_contributes_to_one_bounded_summary() {
    let progress = Progress::new();
    for event in [
        Activity::Searching,
        Activity::Query,
        Activity::Query,
        Activity::Reading,
        Activity::Page,
        Activity::Page,
        Activity::Source,
        Activity::Writing,
    ] {
        progress.update(event);
    }
    let summary = progress.summary();
    assert!(summary.contains("Writing"), "{summary}");
    assert!(summary.contains("2 searches"), "{summary}");
    assert!(summary.contains("2 pages"), "{summary}");
    assert!(summary.contains("1 source"), "{summary}");
    assert!(summary.len() <= 200, "{summary}");
}

#[tokio::test]
async fn slow_subscribers_receive_latest_snapshot_and_are_independent() {
    let progress = Progress::new();
    let mut slow = progress.subscribe();
    let mut fast = progress.subscribe();
    assert!(!slow.has_changed().unwrap());

    progress.update(Activity::Searching);
    fast.changed().await.unwrap();
    assert!(fast.borrow_and_update().contains("Searching"));
    progress.update(Activity::Query);
    progress.update(Activity::Query);
    progress.update(Activity::Reading);

    slow.changed().await.unwrap();
    let latest = slow.borrow_and_update().clone();
    assert!(latest.contains("Reading pages"), "{latest}");
    assert!(latest.contains("2 searches"), "{latest}");
    assert!(!slow.has_changed().unwrap());
    assert!(fast.has_changed().unwrap());
    assert_eq!(*fast.borrow_and_update(), latest);

    drop(slow);
    progress.update(Activity::Writing);
    fast.changed().await.unwrap();
    assert!(fast.borrow_and_update().contains("Writing"));
}

#[tokio::test]
async fn subscriber_created_after_burst_gets_current_counts() {
    let progress = Progress::new();
    progress.update(Activity::Reading);
    for _ in 0..27 {
        progress.update(Activity::Source);
    }
    let mut receiver = progress.subscribe();
    let snapshot = receiver.borrow_and_update().clone();
    assert!(snapshot.contains("Reading pages"), "{snapshot}");
    assert!(snapshot.contains("27 sources"), "{snapshot}");
    assert!(snapshot.len() <= 200, "{snapshot}");
    assert!(!receiver.has_changed().unwrap());
    progress.update(Activity::Writing);
    receiver.changed().await.unwrap();
    let latest = receiver.borrow_and_update().clone();
    assert!(latest.contains("Writing") && latest.contains("27 sources"));
}
