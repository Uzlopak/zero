//! Retained, owner-scoped jobs. SQLite owns the durable state; waiters observe
//! an independent channel and cannot cancel the underlying work.
use rusqlite::{Connection, OptionalExtension, params};
use serde_json::{Value, json};
use std::{
    collections::HashMap,
    future::Future,
    sync::{Arc, Mutex},
    time::{Duration, SystemTime, UNIX_EPOCH},
};
use tokio::sync::watch;

#[path = "jobs_async.rs"]
mod jobs_async;

struct Active {
    sender: watch::Sender<Value>,
    abort: Option<tokio::task::AbortHandle>,
    progress: crate::progress::Progress,
}
struct Inner {
    db: Connection,
    active: HashMap<String, Active>,
    closed: bool,
}
#[derive(Clone)]
pub struct Jobs {
    inner: Arc<Mutex<Inner>>,
    worker: Arc<jobs_async::Worker>,
}

fn now() -> i64 {
    SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap_or_default()
        .as_millis()
        .min(i64::MAX as u128) as i64
}
fn failure(id: &str, operation: &str) -> Value {
    json!({"id":id,"status":"failed","success":false,"outputReady":false,"error":{"message":format!("Could not {operation} research result")}})
}
fn stored(id: &str, raw: &str) -> Value {
    let Ok(mut state) = serde_json::from_str::<Value>(raw) else {
        return failure(id, "read");
    };
    if state.get("id").and_then(Value::as_str) != Some(id) {
        return failure(id, "read");
    }
    let Some(status) = state.get("status").and_then(Value::as_str) else {
        return failure(id, "read");
    };
    if !matches!(status, "running" | "completed" | "failed" | "cancelled") {
        return failure(id, "read");
    }
    let ready = status == "completed";
    let success = ready || status == "running";
    let Some(object) = state.as_object_mut() else {
        return failure(id, "read");
    };
    if object
        .get("success")
        .is_some_and(|x| x.as_bool() != Some(success))
        || object
            .get("outputReady")
            .is_some_and(|x| x.as_bool() != Some(ready))
    {
        return failure(id, "read");
    }
    object.entry("success").or_insert(json!(success));
    object.entry("outputReady").or_insert(json!(ready));
    if state
        .get("output")
        .is_some_and(|output| !crate::model_json::safe_depth(output))
        || !crate::validation::valid_job_state(&state)
    {
        return failure(id, "read");
    }
    state
}

impl Jobs {
    pub fn open(path: &str) -> Result<Self, String> {
        let db = Connection::open(path).map_err(|e| e.to_string())?;
        db.busy_timeout(Duration::ZERO).map_err(|e| e.to_string())?;
        db.execute_batch("PRAGMA temp_store=FILE; PRAGMA cache_size=-512; PRAGMA locking_mode=EXCLUSIVE; BEGIN EXCLUSIVE; CREATE TABLE IF NOT EXISTS jobs(id TEXT PRIMARY KEY, owner TEXT, expires INTEGER, state TEXT);").map_err(|e| e.to_string())?;
        let init = (|| -> rusqlite::Result<()> {
            db.execute("DELETE FROM jobs WHERE expires <= ?1", [now()])?;
            let rows: Vec<(String, String)> = db
                .prepare("SELECT id,state FROM jobs")?
                .query_map([], |r| Ok((r.get(0)?, r.get(1)?)))?
                .collect::<Result<_, _>>()?;
            for (id, raw) in rows {
                if stored(&id, &raw)["status"] == "running" {
                    let state = json!({"id":id,"success":false,"status":"cancelled","outputReady":false,"error":{"message":"Server restarted"}});
                    db.execute(
                        "UPDATE jobs SET state=?1 WHERE id=?2",
                        params![state.to_string(), id],
                    )?;
                }
            }
            db.execute_batch("COMMIT")
        })();
        init.map_err(|e| e.to_string())?;
        Ok(Self {
            inner: Arc::new(Mutex::new(Inner {
                db,
                active: HashMap::new(),
                closed: false,
            })),
            worker: Arc::new(jobs_async::Worker::new()),
        })
    }

    pub fn get(&self, owner: &str, id: &str) -> Result<Value, String> {
        let inner = self.inner.lock().map_err(|_| "Job store unavailable")?;
        inner
            .db
            .execute("DELETE FROM jobs WHERE expires <= ?1", [now()])
            .map_err(|_| "Could not read research result")?;
        let raw: Option<String> = inner
            .db
            .query_row(
                "SELECT state FROM jobs WHERE id=?1 AND owner=?2",
                params![id, owner],
                |r| r.get(0),
            )
            .optional()
            .map_err(|_| "Could not read research result")?;
        let state = stored(id, &raw.ok_or("Unknown or expired run")?);
        if state["status"] == "running" && !inner.active.contains_key(id) {
            return Ok(failure(id, "save"));
        }
        Ok(state)
    }

    pub fn start<F>(&self, owner: &str, duration: Duration, work: F) -> Result<String, String>
    where
        F: Future<Output = Result<Value, String>> + Send + 'static,
    {
        self.start_with_progress(owner, duration, |_| work)
    }
    pub fn start_with_progress<C, F>(
        &self,
        owner: &str,
        duration: Duration,
        create: C,
    ) -> Result<String, String>
    where
        C: FnOnce(crate::progress::Progress) -> F,
        F: Future<Output = Result<Value, String>> + Send + 'static,
    {
        let id = format!("agent_run_{}", uuid::Uuid::new_v4());
        let state = json!({"id":id,"success":true,"status":"running","outputReady":false,"message":"Research is running. Use the returned id as runId to check again later."});
        let mut inner = self.inner.lock().map_err(|_| "Job store unavailable")?;
        if inner.closed {
            return Err("Service closed".into());
        }
        if inner.active.len() >= 4 {
            return Err("At most four concurrent runs".into());
        }
        let active = serde_json::to_string(&inner.active.keys().collect::<Vec<_>>())
            .map_err(|_| "Could not create research job")?;
        let retained_completed = 95 - inner.active.len();
        let tx = inner
            .db
            .transaction()
            .map_err(|_| "Could not create research job")?;
        tx.execute("DELETE FROM jobs WHERE expires <= ?1", [now()])
            .map_err(|_| "Could not create research job")?;
        tx.execute("DELETE FROM jobs WHERE id IN (SELECT id FROM jobs WHERE id NOT IN (SELECT value FROM json_each(?1)) ORDER BY expires DESC, rowid DESC LIMIT -1 OFFSET ?2)", params![active, retained_completed]).map_err(|_| "Could not create research job")?;
        let inserted = tx
            .execute(
                "INSERT INTO jobs VALUES (?1,?2,?3,?4)",
                params![
                    id,
                    owner,
                    now().saturating_add(86_400_000),
                    state.to_string()
                ],
            )
            .map_err(|_| "Could not create research job")?;
        if inserted != 1 {
            return Err("Could not create research job".into());
        }
        tx.commit().map_err(|_| "Could not create research job")?;
        crate::metrics::global().increment(crate::metrics::Counter::JobStarted);
        let (sender, _) = watch::channel(state);
        let progress = crate::progress::Progress::new();
        let work = create(progress.clone());
        inner.active.insert(
            id.clone(),
            Active {
                sender,
                abort: None,
                progress,
            },
        );
        let jobs = self.clone();
        let job_id = id.clone();
        let task = tokio::spawn(async move {
            let result = tokio::time::timeout(duration, work).await;
            let state = match result {
                Ok(Ok(output)) if crate::model_json::safe_depth(&output) => {
                    json!({"id":job_id,"success":true,"status":"completed","outputReady":true,"output":output})
                }
                Ok(Ok(_)) => {
                    json!({"id":job_id,"success":false,"status":"failed","outputReady":false,"error":{"message":"Research result nesting exceeds the supported depth"}})
                }
                Ok(Err(message)) => {
                    json!({"id":job_id,"success":false,"status":"failed","outputReady":false,"error":{"message":message}})
                }
                Err(_) => {
                    json!({"id":job_id,"success":false,"status":"failed","outputReady":false,"error":{"message":"Research timed out"}})
                }
            };
            let completed = jobs
                .run_internal_owned(move |jobs| {
                    if let Ok(mut inner) = jobs.inner.lock() {
                        if !inner.active.contains_key(&job_id) {
                            return None;
                        }
                        let saved = inner
                            .db
                            .execute(
                                "UPDATE jobs SET state=?1 WHERE id=?2",
                                params![state.to_string(), job_id],
                            )
                            .ok()
                            == Some(1);
                        if !saved || state["status"] == "failed" {
                            crate::metrics::global().increment(crate::metrics::Counter::JobFailed);
                        }
                        if let Some(active) = inner.active.remove(&job_id) {
                            return Some((
                                active.sender,
                                if saved {
                                    state
                                } else {
                                    failure(&job_id, "save")
                                },
                            ));
                        }
                    }
                    None
                })
                .await;
            if let Ok(Some((sender, state))) = completed {
                sender.send_replace(state);
            }
        });
        if let Some(active) = inner.active.get_mut(&id) {
            active.abort = Some(task.abort_handle());
        }
        drop(inner);
        Ok(id)
    }

    pub fn progress(
        &self,
        owner: &str,
        id: &str,
    ) -> Result<Option<crate::progress::Progress>, String> {
        self.get(owner, id)?;
        let inner = self.inner.lock().map_err(|_| "Job store unavailable")?;
        Ok(inner.active.get(id).map(|job| job.progress.clone()))
    }

    pub fn close(&self) -> Result<(), String> {
        let mut inner = self.inner.lock().map_err(|_| "Job store unavailable")?;
        if inner.closed {
            return Ok(());
        }
        inner.closed = true;
        let active = std::mem::take(&mut inner.active);
        for (id, task) in active {
            crate::metrics::global().increment(crate::metrics::Counter::JobCancelled);
            if let Some(handle) = task.abort {
                handle.abort();
            }
            let state = json!({"id":id,"success":false,"status":"cancelled","outputReady":false,"error":{"message":"Service closed"}});
            let saved = inner
                .db
                .execute(
                    "UPDATE jobs SET state=?1 WHERE id=?2",
                    params![state.to_string(), id],
                )
                .ok()
                == Some(1);
            task.sender
                .send_replace(if saved { state } else { failure(&id, "save") });
        }
        Ok(())
    }

    pub async fn wait(&self, owner: &str, id: &str, duration: Duration) -> Result<Value, String> {
        // Subscribe before reading the durable state to avoid missing completion.
        let owner = owner.to_owned();
        let id = id.to_owned();
        let owner2 = owner.clone();
        let id2 = id.clone();
        let (receiver, state) = self
            .run(move |jobs| {
                let receiver = jobs
                    .inner
                    .lock()
                    .map_err(|_| "Job store unavailable")?
                    .active
                    .get(&id2)
                    .map(|s| s.sender.subscribe());
                Ok((receiver, jobs.get(&owner2, &id2)?))
            })
            .await?;
        if state["status"] != "running" {
            return Ok(state);
        }
        let Some(mut receiver) = receiver else {
            return self.get_async(&owner, &id).await;
        };
        let _ = tokio::time::timeout(duration, receiver.changed()).await;
        let current = receiver.borrow().clone();
        if current["status"] == "running" {
            self.get_async(&owner, &id).await
        } else {
            Ok(current)
        }
    }
}

#[cfg(test)]
mod responsiveness_tests {
    use super::*;

    #[tokio::test(flavor = "current_thread")]
    async fn blocked_store_does_not_block_runtime() {
        let jobs = Jobs::open(":memory:").unwrap();
        let inner = jobs.inner.clone();
        let (locked_tx, locked_rx) = std::sync::mpsc::channel();
        let thread = std::thread::spawn(move || {
            let _guard = inner.lock().unwrap();
            locked_tx.send(()).unwrap();
            std::thread::sleep(Duration::from_millis(500));
        });
        locked_rx.recv().unwrap();
        let query = tokio::spawn({
            let jobs = jobs.clone();
            async move { jobs.get_async("owner", "missing").await }
        });
        let started = std::time::Instant::now();
        tokio::time::sleep(Duration::from_millis(10)).await;
        let elapsed = started.elapsed();
        thread.join().unwrap();
        assert!(
            elapsed < Duration::from_millis(250),
            "a blocked store stalled the runtime for {elapsed:?}"
        );
        assert!(query.await.unwrap().is_err());
    }

    #[tokio::test(flavor = "current_thread")]
    async fn cancelling_a_start_during_a_blocked_write_does_not_leave_an_active_job() {
        let jobs = Jobs::open(":memory:").unwrap();
        let inner = jobs.inner.clone();
        let (locked_tx, locked_rx) = std::sync::mpsc::channel();
        let (release_tx, release_rx) = std::sync::mpsc::channel();
        let thread = std::thread::spawn(move || {
            let _guard = inner.lock().unwrap();
            locked_tx.send(()).unwrap();
            release_rx.recv().unwrap();
        });
        locked_rx.recv().unwrap();
        let start = tokio::spawn({
            let jobs = jobs.clone();
            async move {
                jobs.start_with_progress_async("owner", Duration::from_secs(30), |_| async {
                    std::future::pending::<Result<Value, String>>().await
                })
                .await
            }
        });
        tokio::time::sleep(Duration::from_millis(30)).await;
        start.abort();
        let _ = start.await;
        release_tx.send(()).unwrap();
        thread.join().unwrap();
        let (active, statuses) = jobs
            .run_internal(|jobs| {
                let inner = jobs.inner.lock().unwrap();
                let statuses = inner
                    .db
                    .prepare("SELECT state FROM jobs")
                    .unwrap()
                    .query_map([], |row| row.get::<_, String>(0))
                    .unwrap()
                    .map(|row| row.unwrap())
                    .collect::<Vec<_>>();
                (inner.active.len(), statuses)
            })
            .await
            .unwrap();
        assert_eq!(active, 0);
        assert_eq!(
            statuses.len(),
            1,
            "the start must have reached the store worker"
        );
        assert!(
            statuses
                .iter()
                .all(|raw| serde_json::from_str::<Value>(raw).unwrap()["status"] == "cancelled")
        );
    }

    #[tokio::test(flavor = "current_thread")]
    async fn blocked_completion_write_does_not_block_runtime() {
        let jobs = Jobs::open(":memory:").unwrap();
        let (finish_tx, finish_rx) = tokio::sync::oneshot::channel();
        let id = jobs
            .start("owner", Duration::from_secs(5), async move {
                let _ = finish_rx.await;
                Ok(json!({"text":"done"}))
            })
            .unwrap();
        let inner = jobs.inner.clone();
        let (locked_tx, locked_rx) = std::sync::mpsc::channel();
        let thread = std::thread::spawn(move || {
            let _guard = inner.lock().unwrap();
            locked_tx.send(()).unwrap();
            std::thread::sleep(Duration::from_millis(500));
        });
        locked_rx.recv().unwrap();
        finish_tx.send(()).unwrap();
        let started = std::time::Instant::now();
        tokio::time::sleep(Duration::from_millis(10)).await;
        let elapsed = started.elapsed();
        thread.join().unwrap();
        assert!(
            elapsed < Duration::from_millis(250),
            "completion stalled the runtime for {elapsed:?}"
        );
        assert_eq!(
            jobs.wait("owner", &id, Duration::from_secs(1))
                .await
                .unwrap()["status"],
            "completed"
        );
    }

    #[tokio::test(flavor = "current_thread")]
    async fn blocked_shutdown_does_not_block_runtime() {
        let jobs = Jobs::open(":memory:").unwrap();
        let inner = jobs.inner.clone();
        let (locked_tx, locked_rx) = std::sync::mpsc::channel();
        let thread = std::thread::spawn(move || {
            let _guard = inner.lock().unwrap();
            locked_tx.send(()).unwrap();
            std::thread::sleep(Duration::from_millis(500));
        });
        locked_rx.recv().unwrap();
        let close = tokio::spawn({
            let jobs = jobs.clone();
            async move { jobs.close_async().await }
        });
        let started = std::time::Instant::now();
        tokio::time::sleep(Duration::from_millis(10)).await;
        let elapsed = started.elapsed();
        thread.join().unwrap();
        assert!(
            elapsed < Duration::from_millis(250),
            "shutdown stalled the runtime for {elapsed:?}"
        );
        close.await.unwrap().unwrap();
    }
}
