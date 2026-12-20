use super::{Coordinator, RatePolicy};
use std::{path::PathBuf, time::Duration};

struct Fixture(PathBuf);
impl Fixture {
    fn new() -> Self {
        let home = std::env::var_os("HOME").expect("HOME for private test directory");
        let dir =
            PathBuf::from(home).join(format!(".zero-coordination-test-{}", uuid::Uuid::new_v4()));
        Self(dir)
    }
    fn path(&self) -> PathBuf {
        self.0.join("rates.sqlite")
    }
}
impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}
fn policy(capacity: u32, interval_ms: u64, max_wait_ms: u64) -> RatePolicy {
    RatePolicy {
        capacity,
        refill_interval: Duration::from_millis(interval_ms),
        max_wait: Duration::from_millis(max_wait_ms),
    }
}

#[tokio::test]
async fn distinguishes_exhausted_buckets_from_operational_failures() {
    let dir = Fixture::new();
    let coordinator = Coordinator::open(dir.path(), "team".into()).unwrap();
    let immediate = policy(1, 60_000, 0);
    coordinator
        .reserve("provider:account", &immediate)
        .await
        .unwrap();
    let denied = coordinator
        .reserve("provider:account", &immediate)
        .await
        .unwrap_err();
    assert!(denied.is_rate_denied());
    assert!(denied.to_string().contains("immediately"));

    let bounded = policy(1, 60_000, 50);
    let denied = coordinator
        .reserve("provider:account", &bounded)
        .await
        .unwrap_err();
    assert!(denied.is_rate_denied());
    assert!(denied.to_string().contains("Timed out"));

    let conflict = coordinator
        .reserve("provider:account", &policy(2, 60_000, 0))
        .await
        .unwrap_err();
    assert!(!conflict.is_rate_denied());
    assert!(conflict.to_string().contains("policy"));
    let invalid = coordinator
        .reserve("invalid scope", &immediate)
        .await
        .unwrap_err();
    assert!(!invalid.is_rate_denied());

    let db = rusqlite::Connection::open(dir.path()).unwrap();
    db.execute_batch("BEGIN EXCLUSIVE").unwrap();
    let busy = coordinator
        .reserve("provider:another", &immediate)
        .await
        .unwrap_err();
    assert!(!busy.is_rate_denied());
    assert!(busy.to_string().contains("immediately"));
    db.execute_batch("ROLLBACK").unwrap();

    std::fs::remove_file(dir.path()).unwrap();
    let storage = coordinator
        .reserve("provider:another", &immediate)
        .await
        .unwrap_err();
    assert!(!storage.is_rate_denied());
}

#[tokio::test]
async fn buckets_are_shared_by_scope_but_groups_and_scopes_are_independent() {
    let dir = Fixture::new();
    let first = Coordinator::open(dir.path(), "team".into()).unwrap();
    let same = Coordinator::open(dir.path(), "team".into()).unwrap();
    let other = Coordinator::open(dir.path(), "other".into()).unwrap();
    let bounded = policy(1, 2000, 40);
    first.reserve("provider:account-a", &bounded).await.unwrap();
    assert!(same.reserve("provider:account-a", &bounded).await.is_err());
    same.reserve("provider:account-b", &bounded).await.unwrap();
    other.reserve("provider:account-a", &bounded).await.unwrap();
    same.reserve("page:https://example.org", &bounded)
        .await
        .unwrap();
}

#[tokio::test]
async fn policy_mismatch_and_untrusted_scope_fail_closed() {
    let dir = Fixture::new();
    let coordinator = Coordinator::open(dir.path(), "team".into()).unwrap();
    coordinator
        .reserve("provider:account", &policy(1, 2000, 40))
        .await
        .unwrap();
    assert!(
        coordinator
            .reserve("provider:account", &policy(2, 2000, 40))
            .await
            .unwrap_err()
            .to_string()
            .contains("policy")
    );
    assert!(
        coordinator
            .reserve("provider:account", &policy(1, 1000, 40))
            .await
            .unwrap_err()
            .to_string()
            .contains("policy")
    );
    for scope in [
        "provider:",
        "provider:has space",
        "provider:secret?query",
        "page:https://example.org/path",
        "page:https://user:pass@example.org",
        "page:https://example.org?token=secret",
        "page:http://127.0.0.1",
        "page:https://localhost",
    ] {
        assert!(
            coordinator
                .reserve(scope, &policy(1, 100, 40))
                .await
                .is_err(),
            "{scope}"
        );
    }
}

#[tokio::test]
async fn zero_wait_admits_available_permits_but_never_waits_for_refill() {
    let dir = Fixture::new();
    let coordinator = Coordinator::open(dir.path(), "team".into()).unwrap();
    let p = policy(1, 2000, 0);
    coordinator.reserve("provider:account", &p).await.unwrap();
    let error = coordinator
        .reserve("provider:account", &p)
        .await
        .unwrap_err();
    assert!(error.to_string().contains("immediately"), "{error}");
}

#[tokio::test]
async fn a_cancelled_wait_does_not_spend_a_later_permit() {
    let dir = Fixture::new();
    let coordinator = Coordinator::open(dir.path(), "team".into()).unwrap();
    let p = policy(1, 200, 1500);
    coordinator.reserve("provider:account", &p).await.unwrap();
    let waiting = tokio::spawn({
        let coordinator = coordinator.clone();
        let p = p.clone();
        async move { coordinator.reserve("provider:account", &p).await }
    });
    tokio::time::sleep(Duration::from_millis(30)).await;
    waiting.abort();
    assert!(waiting.await.unwrap_err().is_cancelled());
    coordinator.reserve("provider:account", &p).await.unwrap();
    assert!(
        coordinator
            .reserve("provider:account", &policy(1, 200, 30))
            .await
            .is_err()
    );
}

#[tokio::test]
async fn boot_changes_start_empty_and_time_namespace_mismatches_fail_closed() {
    let dir = Fixture::new();
    let coordinator = Coordinator::open(dir.path(), "team".into()).unwrap();
    let p = policy(1, 2000, 0);
    coordinator.reserve("provider:account", &p).await.unwrap();
    let db = rusqlite::Connection::open(dir.path()).unwrap();
    db.execute("UPDATE budgets SET boot='different-boot', credits=interval_ms WHERE group_name='team' AND scope='provider:account'", []).unwrap();
    let error = coordinator
        .reserve("provider:account", &p)
        .await
        .unwrap_err();
    assert!(error.to_string().contains("immediately"), "{error}");
    let credits: i64 = db
        .query_row("SELECT credits FROM budgets", [], |row| row.get(0))
        .unwrap();
    assert_eq!(credits, 0);
    db.execute("UPDATE budgets SET time_ns='time:[different]'", [])
        .unwrap();
    let error = coordinator
        .reserve("provider:account", &p)
        .await
        .unwrap_err();
    assert!(error.to_string().contains("namespace"), "{error}");
    db.execute(
        "UPDATE groups SET time_ns='time:[different]' WHERE group_name='team'",
        [],
    )
    .unwrap();
    let error = coordinator
        .reserve("provider:new-scope", &p)
        .await
        .unwrap_err();
    assert!(error.to_string().contains("namespace"), "{error}");
    let other = Coordinator::open(dir.path(), "other".into()).unwrap();
    other.reserve("provider:new-scope", &p).await.unwrap();
}

#[test]
fn incompatible_or_insecure_storage_is_rejected() {
    use std::os::unix::fs::{PermissionsExt, symlink};
    let dir = Fixture::new();
    let db = dir.path();
    let coordinator = Coordinator::open(db.clone(), "team".into()).unwrap();
    drop(coordinator);
    std::fs::set_permissions(&db, std::fs::Permissions::from_mode(0o644)).unwrap();
    assert!(Coordinator::open(db.clone(), "team".into()).is_err());
    std::fs::set_permissions(&db, std::fs::Permissions::from_mode(0o600)).unwrap();
    let link = dir.0.join("linked.sqlite");
    symlink(&db, &link).unwrap();
    assert!(Coordinator::open(link, "team".into()).is_err());
    assert!(Coordinator::open(db, "invalid group".into()).is_err());
}

#[test]
fn existing_job_database_corruption_and_journal_symlinks_are_never_replaced() {
    use std::os::unix::fs::symlink;
    let dir = Fixture::new();
    let path = dir.path();
    drop(Coordinator::open(path.clone(), "team".into()).unwrap());
    let journal = dir.0.join("rates.sqlite-journal");
    let target = dir.0.join("private-target");
    std::fs::write(&target, b"unchanged").unwrap();
    symlink(&target, &journal).unwrap();
    assert!(Coordinator::open(path.clone(), "team".into()).is_err());
    assert_eq!(std::fs::read(&target).unwrap(), b"unchanged");
    std::fs::remove_file(journal).unwrap();

    std::fs::write(&path, b"not a sqlite database").unwrap();
    assert!(Coordinator::open(path.clone(), "team".into()).is_err());
    assert_eq!(std::fs::read(&path).unwrap(), b"not a sqlite database");

    // A nonempty user_version=0 database may be the exclusive job store.
    std::fs::write(&path, b"").unwrap();
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute("CREATE TABLE jobs(id TEXT)", []).unwrap();
    drop(db);
    assert!(Coordinator::open(path.clone(), "team".into()).is_err());
    let db = rusqlite::Connection::open(&path).unwrap();
    let name: String = db
        .query_row(
            "SELECT name FROM sqlite_master WHERE name='jobs'",
            [],
            |row| row.get(0),
        )
        .unwrap();
    assert_eq!(name, "jobs");
}

#[test]
fn journal_mode_changes_are_rejected_without_converting_live_storage() {
    let dir = Fixture::new();
    let path = dir.path();
    drop(Coordinator::open(path.clone(), "team".into()).unwrap());
    let db = rusqlite::Connection::open(&path).unwrap();
    let mode: String = db
        .pragma_update_and_check(None, "journal_mode", "WAL", |row| row.get(0))
        .unwrap();
    assert_eq!(mode.to_ascii_lowercase(), "wal");
    assert!(Coordinator::open(path.clone(), "team".into()).is_err());
    let mode: String = db
        .pragma_query_value(None, "journal_mode", |row| row.get(0))
        .unwrap();
    assert_eq!(mode.to_ascii_lowercase(), "wal");
}

#[tokio::test]
async fn skipped_updates_and_unexpected_schema_cannot_grant_a_permit() {
    let dir = Fixture::new();
    let path = dir.path();
    let coordinator = Coordinator::open(path.clone(), "team".into()).unwrap();
    let p = policy(1, 2000, 100);
    coordinator.reserve("provider:first", &p).await.unwrap();
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute_batch(
        "CREATE TRIGGER skip_budget BEFORE UPDATE ON budgets BEGIN SELECT RAISE(IGNORE); END;",
    )
    .unwrap();
    assert!(coordinator.reserve("provider:second", &p).await.is_err());
    let count: i64 = db
        .query_row(
            "SELECT count(*) FROM budgets WHERE scope='provider:second'",
            [],
            |row| row.get(0),
        )
        .unwrap();
    assert_eq!(
        count, 0,
        "failed reservation must roll back its inserted row"
    );
    assert!(
        Coordinator::open(path, "team".into()).is_err(),
        "unexpected triggers must fail schema validation"
    );
}

#[tokio::test]
async fn reaching_the_scope_cap_does_not_evict_or_reset_existing_budgets() {
    let dir = Fixture::new();
    let path = dir.path();
    let coordinator = Coordinator::open(path.clone(), "team".into()).unwrap();
    let p = policy(2, 2000, 0);
    coordinator.reserve("provider:first", &p).await.unwrap();
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute(
        "UPDATE groups SET scope_count=100000 WHERE group_name='team'",
        [],
    )
    .unwrap();
    let error = coordinator.reserve("provider:new", &p).await.unwrap_err();
    assert!(error.to_string().contains("scope limit"), "{error}");
    assert!(error.to_string().contains("refill"), "{error}");
    let count: i64 = db
        .query_row(
            "SELECT count(*) FROM budgets WHERE scope='provider:new'",
            [],
            |row| row.get(0),
        )
        .unwrap();
    assert_eq!(count, 0);
    // The existing bucket retains its one remaining token and is not reset.
    coordinator.reserve("provider:first", &p).await.unwrap();
    assert!(coordinator.reserve("provider:first", &p).await.is_err());
}

#[tokio::test]
async fn reaching_the_group_cap_fails_without_removing_existing_groups() {
    let dir = Fixture::new();
    let path = dir.path();
    let first = Coordinator::open(path.clone(), "team".into()).unwrap();
    let p = policy(2, 2000, 0);
    first.reserve("provider:first", &p).await.unwrap();
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute_batch("WITH RECURSIVE n(i) AS (VALUES(1) UNION ALL SELECT i+1 FROM n WHERE i<9999) INSERT INTO groups SELECT 'fixture-' || n.i, g.boot, g.time_ns, 0 FROM n CROSS JOIN groups AS g WHERE g.group_name='team';").unwrap();
    let other = Coordinator::open(path.clone(), "overflow".into()).unwrap();
    let error = other.reserve("provider:first", &p).await.unwrap_err();
    assert!(error.to_string().contains("group limit"), "{error}");
    let count: i64 = db
        .query_row(
            "SELECT count(*) FROM groups WHERE group_name='overflow'",
            [],
            |row| row.get(0),
        )
        .unwrap();
    assert_eq!(count, 0);
    first.reserve("provider:first", &p).await.unwrap();
    assert!(first.reserve("provider:first", &p).await.is_err());
}
