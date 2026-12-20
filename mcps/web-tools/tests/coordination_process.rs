#![cfg(target_os = "linux")]
use std::{
    path::PathBuf,
    process::{Command, Stdio},
    time::Duration,
};
use zero_web_tools::coordination::{Coordinator, RatePolicy};

fn policy() -> RatePolicy {
    RatePolicy {
        capacity: 1,
        refill_interval: Duration::from_millis(200),
        max_wait: Duration::from_secs(5),
    }
}
fn uptime() -> f64 {
    std::fs::read_to_string("/proc/uptime")
        .unwrap()
        .split_whitespace()
        .next()
        .unwrap()
        .parse()
        .unwrap()
}

#[test]
fn coordination_child() {
    let Some(db) = std::env::var_os("ZERO_COORD_CHILD_DB") else {
        return;
    };
    let result = PathBuf::from(std::env::var_os("ZERO_COORD_CHILD_RESULT").unwrap());
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()
        .unwrap();
    runtime.block_on(async {
        let coordinator = Coordinator::open(db.into(), "shared".into()).unwrap();
        coordinator
            .reserve("provider:account", &policy())
            .await
            .unwrap();
        std::fs::write(result, uptime().to_string()).unwrap();
    });
}

#[test]
fn locking_child() {
    let Some(db) = std::env::var_os("ZERO_COORD_LOCK_DB") else {
        return;
    };
    let ready = std::env::var_os("ZERO_COORD_LOCK_READY").unwrap();
    let connection = rusqlite::Connection::open(db).unwrap();
    connection.execute_batch("BEGIN IMMEDIATE; UPDATE budgets SET credits=interval_ms WHERE group_name='shared' AND scope='provider:account';").unwrap();
    std::fs::write(ready, "locked").unwrap();
    // The parent terminates this process while its transaction is open.
    std::thread::park();
}

#[test]
fn real_processes_share_the_rate_budget_even_during_first_initialization() {
    let home = std::env::var_os("HOME").expect("HOME for private test directory");
    let dir = PathBuf::from(home).join(format!(
        ".zero-coordination-process-test-{}",
        uuid::Uuid::new_v4()
    ));
    let db = dir.join("rates.sqlite");
    let exe = std::env::current_exe().unwrap();
    let mut children = Vec::new();
    for i in 0..4 {
        let result = dir.join(format!("result-{i}"));
        let child = Command::new(&exe)
            .args(["--exact", "coordination_child", "--nocapture"])
            .env("ZERO_COORD_CHILD_DB", &db)
            .env("ZERO_COORD_CHILD_RESULT", &result)
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .spawn()
            .unwrap();
        children.push((child, result));
    }
    let mut times = Vec::new();
    for (child, path) in children {
        let output = child.wait_with_output().unwrap();
        assert!(
            output.status.success(),
            "child failed: {} {}",
            String::from_utf8_lossy(&output.stdout),
            String::from_utf8_lossy(&output.stderr)
        );
        times.push(
            std::fs::read_to_string(path)
                .unwrap()
                .parse::<f64>()
                .unwrap(),
        );
    }
    times.sort_by(f64::total_cmp);
    assert!(
        times[3] - times[0] >= 0.50,
        "permits were not spaced: {times:?}"
    );
    std::fs::remove_dir_all(dir).unwrap();
}

#[test]
fn lock_contention_is_bounded_and_process_death_rolls_back() {
    let home = std::env::var_os("HOME").expect("HOME for private test directory");
    let dir = PathBuf::from(home).join(format!(
        ".zero-coordination-crash-test-{}",
        uuid::Uuid::new_v4()
    ));
    let db = dir.join("rates.sqlite");
    let ready = dir.join("ready");
    let coordinator = Coordinator::open(db.clone(), "shared".into()).unwrap();
    let p = RatePolicy {
        capacity: 1,
        refill_interval: Duration::from_secs(30),
        max_wait: Duration::from_millis(150),
    };
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()
        .unwrap();
    runtime
        .block_on(coordinator.reserve("provider:account", &p))
        .unwrap();
    let mut child = Command::new(std::env::current_exe().unwrap())
        .args(["--exact", "locking_child", "--nocapture"])
        .env("ZERO_COORD_LOCK_DB", &db)
        .env("ZERO_COORD_LOCK_READY", &ready)
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .unwrap();
    let deadline = std::time::Instant::now() + Duration::from_secs(3);
    while !ready.exists() && std::time::Instant::now() < deadline {
        std::thread::sleep(Duration::from_millis(10));
    }
    if !ready.exists() {
        let _ = child.kill();
        let output = child.wait_with_output().unwrap();
        panic!(
            "locking child failed to start: {}",
            String::from_utf8_lossy(&output.stderr)
        );
    }
    let start = std::time::Instant::now();
    let error = runtime
        .block_on(coordinator.reserve("provider:account", &p))
        .unwrap_err();
    assert!(
        start.elapsed() < Duration::from_secs(2),
        "unbounded lock wait: {error}"
    );
    child.kill().unwrap();
    child.wait().unwrap();
    let error = runtime
        .block_on(coordinator.reserve("provider:account", &p))
        .unwrap_err();
    assert!(
        error.to_string().contains("permit"),
        "an uncommitted permit was not rolled back: {error}"
    );
    drop(coordinator);
    std::fs::remove_dir_all(dir).unwrap();
}

#[test]
fn a_contended_reservation_succeeds_after_the_lock_is_released() {
    let home = std::env::var_os("HOME").expect("HOME for private test directory");
    let dir = PathBuf::from(home).join(format!(
        ".zero-coordination-unlock-test-{}",
        uuid::Uuid::new_v4()
    ));
    let db = dir.join("rates.sqlite");
    let ready = dir.join("ready");
    let coordinator = Coordinator::open(db.clone(), "shared".into()).unwrap();
    let p = RatePolicy {
        capacity: 1,
        refill_interval: Duration::from_secs(30),
        max_wait: Duration::from_secs(2),
    };
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()
        .unwrap();
    runtime
        .block_on(coordinator.reserve("provider:account", &p))
        .unwrap();
    let mut child = Command::new(std::env::current_exe().unwrap())
        .args(["--exact", "locking_child", "--nocapture"])
        .env("ZERO_COORD_LOCK_DB", &db)
        .env("ZERO_COORD_LOCK_READY", &ready)
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .unwrap();
    let deadline = std::time::Instant::now() + Duration::from_secs(3);
    while !ready.exists() && std::time::Instant::now() < deadline {
        std::thread::sleep(Duration::from_millis(10));
    }
    if !ready.exists() {
        let _ = child.kill();
        let output = child.wait_with_output().unwrap();
        panic!(
            "locking child failed to start: {}",
            String::from_utf8_lossy(&output.stderr)
        );
    }
    let release = std::thread::spawn(move || {
        std::thread::sleep(Duration::from_millis(150));
        child.kill().unwrap();
        child.wait().unwrap();
    });
    let result = runtime.block_on(coordinator.reserve("provider:independent", &p));
    release.join().unwrap();
    result.unwrap();
    drop(coordinator);
    std::fs::remove_dir_all(dir).unwrap();
}
