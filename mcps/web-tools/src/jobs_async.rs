//! Bounded isolation for synchronous job-store operations.
use super::{Jobs, failure};
use serde_json::{Value, json};
use std::{
    future::Future,
    sync::{Arc, Mutex},
    time::Duration,
};
use tokio::sync::Semaphore;

pub(super) struct Worker {
    serial: Arc<Semaphore>,
    slots: Arc<Semaphore>,
}
impl Worker {
    pub(super) fn new() -> Self {
        Self {
            serial: Arc::new(Semaphore::new(1)),
            slots: Arc::new(Semaphore::new(32)),
        }
    }
}

impl Jobs {
    pub(super) async fn run<T, F>(&self, work: F) -> Result<T, String>
    where
        T: Send + 'static,
        F: FnOnce(Jobs) -> Result<T, String> + Send + 'static,
    {
        let slot = self
            .worker
            .slots
            .clone()
            .try_acquire_owned()
            .map_err(|_| "Job store busy")?;
        let serial = self
            .worker
            .serial
            .clone()
            .acquire_owned()
            .await
            .map_err(|_| "Job store unavailable")?;
        let jobs = self.clone();
        tokio::task::spawn_blocking(move || {
            let (_slot, _serial) = (slot, serial);
            work(jobs)
        })
        .await
        .map_err(|_| "Job store unavailable")?
    }

    // Completion and shutdown must not be rejected by external queue saturation.
    pub(super) async fn run_internal<T, F>(&self, work: F) -> Result<T, String>
    where
        T: Send + 'static,
        F: FnOnce(Jobs) -> T + Send + 'static,
    {
        self.clone().run_internal_owned(work).await
    }

    pub(super) async fn run_internal_owned<T, F>(self, work: F) -> Result<T, String>
    where
        T: Send + 'static,
        F: FnOnce(Jobs) -> T + Send + 'static,
    {
        let serial = self
            .worker
            .serial
            .clone()
            .acquire_owned()
            .await
            .map_err(|_| "Job store unavailable")?;
        tokio::task::spawn_blocking(move || {
            let _serial = serial;
            work(self)
        })
        .await
        .map_err(|_| "Job store unavailable".into())
    }

    pub async fn get_async(&self, owner: &str, id: &str) -> Result<Value, String> {
        let (owner, id) = (owner.to_owned(), id.to_owned());
        self.run(move |jobs| jobs.get(&owner, &id)).await
    }

    pub async fn progress_async(
        &self,
        owner: &str,
        id: &str,
    ) -> Result<Option<crate::progress::Progress>, String> {
        let (owner, id) = (owner.to_owned(), id.to_owned());
        self.run(move |jobs| jobs.progress(&owner, &id)).await
    }

    pub async fn close_async(&self) -> Result<(), String> {
        self.run_internal(|jobs| jobs.close()).await?
    }

    pub async fn start_with_progress_async<C, F>(
        &self,
        owner: &str,
        duration: Duration,
        create: C,
    ) -> Result<String, String>
    where
        C: FnOnce(crate::progress::Progress) -> F + Send + 'static,
        F: Future<Output = Result<Value, String>> + Send + 'static,
    {
        let state = Arc::new(Mutex::new(StartState::Pending));
        let mut guard = StartGuard {
            jobs: self.clone(),
            state: state.clone(),
            delivered: false,
        };
        let owner = owner.to_owned();
        let result = self
            .run(move |jobs| {
                let id = jobs.start_with_progress(&owner, duration, create)?;
                let cancelled = {
                    let mut state = state.lock().map_err(|_| "Job store unavailable")?;
                    match &*state {
                        StartState::Cancelled => true,
                        _ => {
                            *state = StartState::Started(id.clone());
                            false
                        }
                    }
                };
                if cancelled {
                    jobs.cancel_abandoned(&id);
                }
                Ok(id)
            })
            .await;
        guard.delivered = true;
        result
    }

    fn cancel_abandoned(&self, id: &str) {
        let Ok(mut inner) = self.inner.lock() else {
            return;
        };
        let Some(active) = inner.active.remove(id) else {
            return;
        };
        if let Some(abort) = active.abort {
            abort.abort();
        }
        let state = json!({"id":id,"success":false,"status":"cancelled","outputReady":false,"error":{"message":"Request cancelled"}});
        let saved = inner
            .db
            .execute(
                "UPDATE jobs SET state=?1 WHERE id=?2",
                rusqlite::params![state.to_string(), id],
            )
            .ok()
            == Some(1);
        active
            .sender
            .send_replace(if saved { state } else { failure(id, "save") });
        crate::metrics::global().increment(crate::metrics::Counter::JobCancelled);
    }
}

enum StartState {
    Pending,
    Started(String),
    Cancelled,
}
struct StartGuard {
    jobs: Jobs,
    state: Arc<Mutex<StartState>>,
    delivered: bool,
}
impl Drop for StartGuard {
    fn drop(&mut self) {
        if self.delivered {
            return;
        }
        let id = match self.state.lock() {
            Ok(mut state) => match std::mem::replace(&mut *state, StartState::Cancelled) {
                StartState::Started(id) => Some(id),
                _ => None,
            },
            Err(_) => None,
        };
        if let Some(id) = id {
            let jobs = self.jobs.clone();
            tokio::spawn(async move {
                let _ = jobs
                    .run_internal(move |jobs| jobs.cancel_abandoned(&id))
                    .await;
            });
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test(flavor = "current_thread")]
    async fn store_queue_is_bounded_and_cancelled_waiters_release_slots() {
        let jobs = Jobs::open(":memory:").unwrap();
        let blocker = jobs.worker.serial.clone().acquire_owned().await.unwrap();
        let mut tasks = Vec::new();
        for _ in 0..32 {
            let jobs = jobs.clone();
            tasks.push(tokio::spawn(async move {
                jobs.get_async("owner", "missing").await
            }));
        }
        tokio::time::timeout(Duration::from_secs(2), async {
            while jobs.worker.slots.available_permits() != 0 {
                tokio::task::yield_now().await;
            }
        })
        .await
        .unwrap();
        assert_eq!(
            jobs.get_async("owner", "missing").await.unwrap_err(),
            "Job store busy"
        );
        for task in tasks {
            task.abort();
            let _ = task.await;
        }
        assert_eq!(jobs.worker.slots.available_permits(), 32);
        drop(blocker);
        assert_eq!(
            jobs.get_async("owner", "missing").await.unwrap_err(),
            "Unknown or expired run"
        );
    }
}
