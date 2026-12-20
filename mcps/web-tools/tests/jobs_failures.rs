use serde_json::json;
use std::time::Duration;
use zero_web_tools::jobs::Jobs;

#[test]
fn deeply_nested_model_output_is_rejected() {
    let nested = format!(
        "{{\"structured\":{}42{}}}",
        "[".repeat(1001),
        "]".repeat(1001)
    );
    let error = zero_web_tools::research::parse_model_json(&nested).unwrap_err();
    assert!(error.contains("nesting"), "{error}");
}

#[test]
fn legacy_overdeep_job_fails_safely_without_rewriting_its_database_row() {
    let path = fixture("");
    let mut value = json!(42);
    for _ in 0..121 {
        value = json!([value]);
    }
    let raw = json!({"id":"old","status":"completed","output":{"structured":value}}).to_string();
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute(
        "INSERT INTO jobs VALUES (?1,?2,?3,?4)",
        rusqlite::params!["old", "alice", i64::MAX, raw],
    )
    .unwrap();
    drop(db);
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    let state = jobs.get("alice", "old").unwrap();
    assert_eq!(state["status"], "failed");
    assert!(state["error"]["message"].as_str().unwrap().contains("read"));
    jobs.close().unwrap();
    drop(jobs);
    let db = rusqlite::Connection::open(&path).unwrap();
    let persisted: String = db
        .query_row("SELECT state FROM jobs WHERE id='old'", [], |row| {
            row.get(0)
        })
        .unwrap();
    assert_eq!(persisted, raw);
    drop(db);
    std::fs::remove_file(path).unwrap();
}

#[tokio::test]
async fn accepted_nested_model_results_survive_database_reopen() {
    let mut accepted = 0;
    let mut rejected = 0;
    for depth in 116..128 {
        let nested = format!(
            "{{\"text\":\"saved\",\"structured\":{}42{}}}",
            "[".repeat(depth),
            "]".repeat(depth)
        );
        let Ok(output) = zero_web_tools::research::parse_model_json(&nested) else {
            rejected += 1;
            continue;
        };
        accepted += 1;
        let path = fixture("");
        let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
        let id = jobs
            .start("alice", Duration::from_secs(2), async move { Ok(output) })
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
        let state = reopened.get("alice", &id).unwrap();
        assert_eq!(state["status"], "completed", "depth {depth}: {state}");
        reopened.close().unwrap();
        drop(reopened);
        std::fs::remove_file(path).unwrap();
    }
    assert!(
        accepted > 0 && rejected > 0,
        "boundary must exercise acceptance and rejection"
    );
}

#[tokio::test]
async fn overdeep_job_output_fails_before_it_can_be_persisted_as_completed() {
    let mut value = json!(42);
    for _ in 0..126 {
        value = json!([value]);
    }
    let path = fixture("");
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    let id = jobs
        .start("alice", Duration::from_secs(2), async move {
            Ok(json!({"structured":value}))
        })
        .unwrap();
    let state = jobs
        .wait("alice", &id, Duration::from_secs(1))
        .await
        .unwrap();
    assert_eq!(state["status"], "failed");
    assert!(
        state["error"]["message"]
            .as_str()
            .unwrap()
            .contains("depth")
    );
    jobs.close().unwrap();
    drop(jobs);
    let reopened = Jobs::open(path.to_str().unwrap()).unwrap();
    assert_eq!(reopened.get("alice", &id).unwrap(), state);
    reopened.close().unwrap();
    drop(reopened);
    std::fs::remove_file(path).unwrap();
}

fn fixture(sql: &str) -> std::path::PathBuf {
    let path =
        std::env::temp_dir().join(format!("zero-web-failure-{}.sqlite3", uuid::Uuid::new_v4()));
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute_batch(
        "CREATE TABLE jobs(id TEXT PRIMARY KEY, owner TEXT, expires INTEGER, state TEXT);",
    )
    .unwrap();
    db.execute_batch(sql).unwrap();
    path
}

#[tokio::test]
async fn skipped_or_failed_insert_rolls_back_retention_eviction() {
    for action in ["IGNORE", "ABORT, 'insert failed'"] {
        let sql = format!(
            "WITH RECURSIVE n(i) AS (VALUES(1) UNION ALL SELECT i+1 FROM n WHERE i<96) INSERT INTO jobs SELECT 'saved-' || i, 'alice', 9223372036854775807, json_object('id','saved-' || i,'status','completed','output',json_object('text','saved')) FROM n; CREATE TRIGGER skip_insert BEFORE INSERT ON jobs BEGIN SELECT RAISE({action}); END;"
        );
        let path = fixture(&sql);
        let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
        let created = jobs.start("alice", Duration::from_secs(2), async {
            Ok(json!({"text":"done"}))
        });
        let oldest = jobs.get("alice", "saved-1");
        let newest = jobs.get("alice", "saved-96");
        jobs.close().unwrap();
        drop(jobs);
        std::fs::remove_file(path).unwrap();
        assert!(created.is_err(), "{action}: created {created:?}");
        assert!(oldest.is_ok(), "{action}: oldest saved job was evicted");
        assert!(newest.is_ok());
    }
}

#[tokio::test]
async fn failed_or_skipped_completion_settles_waiters_without_a_stuck_run() {
    for action in ["IGNORE", "FAIL, 'update failed'"] {
        let path = fixture(&format!(
            "CREATE TRIGGER skip_update BEFORE UPDATE ON jobs BEGIN SELECT RAISE({action}); END;"
        ));
        let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
        let id = jobs
            .start("alice", Duration::from_secs(2), async {
                Ok(json!({"text":"done"}))
            })
            .unwrap();
        let state = jobs
            .wait("alice", &id, Duration::from_secs(1))
            .await
            .unwrap();
        assert_eq!(state["status"], "failed", "{action}");
        assert_eq!(state["outputReady"], false);
        assert!(state["error"]["message"].as_str().unwrap().contains("save"));
        assert_eq!(jobs.get("alice", &id).unwrap(), state);
        jobs.close().unwrap();
        drop(jobs);
        std::fs::remove_file(path).unwrap();
    }
}

#[tokio::test]
async fn deadline_settles_waiters_and_late_results_do_not_overwrite_failure() {
    let jobs = Jobs::open(":memory:").unwrap();
    let (release, delayed) = tokio::sync::oneshot::channel::<()>();
    let id = jobs
        .start("alice", Duration::from_millis(10), async move {
            let _ = delayed.await;
            Ok(json!({"text":"late"}))
        })
        .unwrap();
    let state = jobs
        .wait("alice", &id, Duration::from_secs(1))
        .await
        .unwrap();
    assert_eq!(state["status"], "failed");
    assert!(
        state["error"]["message"]
            .as_str()
            .unwrap()
            .contains("timed out")
    );
    assert!(release.send(()).is_err());
    tokio::task::yield_now().await;
    assert_eq!(jobs.get("alice", &id).unwrap(), state);
}

#[tokio::test]
async fn cancelling_one_waiter_leaves_the_job_and_other_waiter_running() {
    let jobs = Jobs::open(":memory:").unwrap();
    let (release, delayed) = tokio::sync::oneshot::channel::<()>();
    let id = jobs
        .start("alice", Duration::from_secs(2), async move {
            delayed.await.map_err(|_| "release dropped".to_owned())?;
            Ok(json!({"text":"done"}))
        })
        .unwrap();
    let first = tokio::spawn({
        let jobs = jobs.clone();
        let id = id.clone();
        async move { jobs.wait("alice", &id, Duration::from_secs(1)).await }
    });
    let second = tokio::spawn({
        let jobs = jobs.clone();
        let id = id.clone();
        async move { jobs.wait("alice", &id, Duration::from_secs(1)).await }
    });
    tokio::task::yield_now().await;
    first.abort();
    assert!(first.await.unwrap_err().is_cancelled());
    assert_eq!(jobs.get("alice", &id).unwrap()["status"], "running");
    release.send(()).unwrap();
    assert_eq!(second.await.unwrap().unwrap()["output"]["text"], "done");
    assert_eq!(jobs.get("alice", &id).unwrap()["status"], "completed");
}

#[test]
fn corrupt_or_expired_rows_do_not_prevent_recovery_of_other_jobs() {
    let path = fixture(
        "INSERT INTO jobs VALUES ('broken','alice',9223372036854775807,'secret malformed'); INSERT INTO jobs VALUES ('expired','alice',0,'{}'); INSERT INTO jobs VALUES ('orphan','alice',9223372036854775807,'{\"id\":\"orphan\",\"status\":\"running\",\"success\":true,\"outputReady\":false}'); INSERT INTO jobs VALUES ('saved','alice',9223372036854775807,'{\"id\":\"saved\",\"status\":\"completed\",\"output\":{\"text\":\"kept\"}}');",
    );
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    let corrupt = jobs.get("alice", "broken").unwrap();
    assert_eq!(corrupt["status"], "failed");
    assert!(!corrupt.to_string().contains("secret"));
    assert!(jobs.get("alice", "expired").is_err());
    assert_eq!(jobs.get("alice", "orphan").unwrap()["status"], "cancelled");
    assert_eq!(
        jobs.get("alice", "saved").unwrap()["output"]["text"],
        "kept"
    );
    jobs.close().unwrap();
    drop(jobs);
    std::fs::remove_file(path).unwrap();
}

#[tokio::test]
async fn retention_evicts_oldest_when_expiration_times_match() {
    let path = fixture(
        "WITH RECURSIVE n(i) AS (VALUES(1) UNION ALL SELECT i+1 FROM n WHERE i<96) INSERT INTO jobs SELECT 'saved-' || i, 'alice', 9223372036854775807, json_object('id','saved-' || i,'status','completed','output',json_object('text','saved')) FROM n;",
    );
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    let id = jobs
        .start("alice", Duration::from_secs(2), async {
            Ok(json!({"text":"new"}))
        })
        .unwrap();
    jobs.wait("alice", &id, Duration::from_secs(1))
        .await
        .unwrap();
    assert!(jobs.get("alice", "saved-1").is_err());
    assert!(jobs.get("alice", "saved-96").is_ok());
    jobs.close().unwrap();
    drop(jobs);
    std::fs::remove_file(path).unwrap();
}

#[tokio::test(flavor = "current_thread")]
async fn shutdown_settles_waiters_without_polling_queued_work() {
    use std::sync::{
        Arc,
        atomic::{AtomicBool, Ordering},
    };
    let jobs = Jobs::open(":memory:").unwrap();
    let polled = Arc::new(AtomicBool::new(false));
    let flag = polled.clone();
    let id = jobs
        .start("alice", Duration::from_secs(2), async move {
            flag.store(true, Ordering::SeqCst);
            Ok(json!({"text":"too late"}))
        })
        .unwrap();
    let wait = tokio::spawn({
        let jobs = jobs.clone();
        let id = id.clone();
        async move { jobs.wait("alice", &id, Duration::from_secs(1)).await }
    });
    jobs.close().unwrap();
    assert_eq!(wait.await.unwrap().unwrap()["status"], "cancelled");
    assert!(!polled.load(Ordering::SeqCst));
}
