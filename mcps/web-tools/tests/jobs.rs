use serde_json::json;
use std::{future::pending, time::Duration};
use zero_web_tools::jobs::Jobs;

#[tokio::test]
async fn jobs_are_owned_bounded_and_can_complete() {
    let jobs = Jobs::open(":memory:").unwrap();
    let id = jobs
        .start("alice", Duration::from_secs(5), async {
            Ok(json!({"text": "report"}))
        })
        .unwrap();
    assert!(jobs.get("bob", &id).is_err());
    let result = jobs
        .wait("alice", &id, Duration::from_secs(2))
        .await
        .unwrap();
    assert_eq!(result["status"], "completed");
    assert_eq!(result["output"]["text"], "report");
    for _ in 0..4 {
        jobs.start("alice", Duration::from_secs(5), pending())
            .unwrap();
    }
    assert!(
        jobs.start("alice", Duration::from_secs(5), pending())
            .is_err()
    );
}

#[tokio::test]
async fn waiting_does_not_cancel_retained_work() {
    let jobs = Jobs::open(":memory:").unwrap();
    let id = jobs
        .start("alice", Duration::from_secs(2), async {
            tokio::time::sleep(Duration::from_millis(40)).await;
            Ok(json!({"text":"done"}))
        })
        .unwrap();
    assert_eq!(
        jobs.wait("alice", &id, Duration::from_millis(1))
            .await
            .unwrap()["status"],
        "running"
    );
    assert_eq!(
        jobs.wait("alice", &id, Duration::from_secs(1))
            .await
            .unwrap()["status"],
        "completed"
    );
}

#[test]
fn recovers_running_jobs_and_preserves_owner() {
    let path = std::env::temp_dir().join(format!("zero-web-jobs-{}.db", uuid::Uuid::new_v4()));
    {
        let db = rusqlite::Connection::open(&path).unwrap();
        db.execute_batch(
            "CREATE TABLE jobs(id TEXT PRIMARY KEY, owner TEXT, expires INTEGER, state TEXT)",
        )
        .unwrap();
        db.execute(
            "INSERT INTO jobs VALUES (?1, ?2, ?3, ?4)",
            (
                "agent_run_test",
                "alice",
                i64::MAX,
                r#"{"id":"agent_run_test","success":true,"status":"running","outputReady":false}"#,
            ),
        )
        .unwrap();
    }
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    let state = jobs.get("alice", "agent_run_test").unwrap();
    assert_eq!(state["status"], "cancelled");
    assert_eq!(state["error"]["message"], "Server restarted");
    assert!(jobs.get("bob", "agent_run_test").is_err());
    drop(jobs);
    std::fs::remove_file(path).unwrap();
}

#[test]
fn malformed_persisted_states_fail_closed_without_exposing_contents() {
    let path = std::env::temp_dir().join(format!("zero-web-jobs-{}.db", uuid::Uuid::new_v4()));
    {
        let db = rusqlite::Connection::open(&path).unwrap();
        db.execute_batch(
            "CREATE TABLE jobs(id TEXT PRIMARY KEY, owner TEXT, expires INTEGER, state TEXT)",
        )
        .unwrap();
        for (id, state) in [
            (
                "a",
                r#"{"id":"a","status":"completed","success":true,"outputReady":true,"extra":"SECRET"}"#,
            ),
            (
                "b",
                r#"{"id":"b","status":"completed","success":true,"outputReady":false}"#,
            ),
        ] {
            db.execute(
                "INSERT INTO jobs VALUES (?1,'alice',?2,?3)",
                (id, i64::MAX, state),
            )
            .unwrap();
        }
    }
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    for id in ["a", "b"] {
        let state = jobs.get("alice", id).unwrap();
        assert_eq!(state["status"], "failed");
        assert!(!state.to_string().contains("SECRET"));
    }
    drop(jobs);
    std::fs::remove_file(path).unwrap();
}

#[tokio::test]
async fn closing_marks_running_jobs_cancelled_and_stops_work() {
    let jobs = Jobs::open(":memory:").unwrap();
    let id = jobs
        .start("alice", Duration::from_secs(60), pending())
        .unwrap();
    jobs.close().unwrap();
    let state = jobs.get("alice", &id).unwrap();
    assert_eq!(state["status"], "cancelled");
    assert_eq!(state["error"]["message"], "Service closed");
    assert!(
        jobs.start("alice", Duration::from_secs(60), pending())
            .is_err()
    );
}

#[tokio::test]
async fn file_database_persists_completed_jobs_and_rejects_a_second_owner() {
    let path = std::env::temp_dir().join(format!("zero-web-jobs-{}.db", uuid::Uuid::new_v4()));
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    assert!(Jobs::open(path.to_str().unwrap()).is_err());
    let id = jobs
        .start("alice", Duration::from_secs(2), async {
            Ok(json!({"text":"saved"}))
        })
        .unwrap();
    assert_eq!(
        jobs.wait("alice", &id, Duration::from_secs(1))
            .await
            .unwrap()["status"],
        "completed"
    );
    jobs.close().unwrap();
    drop(jobs);
    let reopened = Jobs::open(path.to_str().unwrap()).unwrap();
    assert_eq!(
        reopened.get("alice", &id).unwrap()["output"]["text"],
        "saved"
    );
    drop(reopened);
    std::fs::remove_file(path).unwrap();
}

#[tokio::test]
async fn active_progress_is_visible_only_to_the_owner() {
    use zero_web_tools::progress::Activity;
    let jobs = Jobs::open(":memory:").unwrap();
    let id = jobs
        .start_with_progress("alice", Duration::from_secs(2), |progress| async move {
            progress.update(Activity::Searching);
            std::future::pending().await
        })
        .unwrap();
    assert!(jobs.progress("bob", &id).is_err());
    let mut progress = jobs.progress("alice", &id).unwrap().unwrap().subscribe();
    tokio::time::timeout(Duration::from_secs(1), progress.changed())
        .await
        .unwrap()
        .unwrap();
    assert!(progress.borrow().contains("Searching the web"));
    jobs.close().unwrap();
}

#[tokio::test]
async fn retention_limit_counts_running_jobs_without_evicting_them() {
    let jobs = Jobs::open(":memory:").unwrap();
    let mut completed = Vec::new();
    for _ in 0..95 {
        let id = jobs
            .start("alice", Duration::from_secs(2), async {
                Ok(json!({"text":"saved"}))
            })
            .unwrap();
        assert_eq!(
            jobs.wait("alice", &id, Duration::from_secs(1))
                .await
                .unwrap()["status"],
            "completed"
        );
        completed.push(id);
    }
    let first = jobs
        .start("alice", Duration::from_secs(60), pending())
        .unwrap();
    let second = jobs
        .start("alice", Duration::from_secs(60), pending())
        .unwrap();
    assert!(jobs.get("alice", &completed[0]).is_err());
    assert_eq!(
        jobs.get("alice", &completed[1]).unwrap()["status"],
        "completed"
    );
    assert_eq!(jobs.get("alice", &first).unwrap()["status"], "running");
    assert_eq!(jobs.get("alice", &second).unwrap()["status"], "running");
    jobs.close().unwrap();
}
