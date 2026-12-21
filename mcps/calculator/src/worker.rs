use std::sync::Arc;
use tokio::sync::{OwnedSemaphorePermit, Semaphore};

pub struct Worker {
    admission: Arc<Semaphore>,
    execution: Arc<Semaphore>,
}

pub struct Admission {
    slot: OwnedSemaphorePermit,
    execution: Arc<Semaphore>,
}

impl Worker {
    pub fn new(capacity: usize) -> Self {
        Self {
            admission: Arc::new(Semaphore::new(capacity)),
            execution: Arc::new(Semaphore::new(1)),
        }
    }

    pub fn admit(&self) -> Result<Admission, &'static str> {
        let slot = self
            .admission
            .clone()
            .try_acquire_owned()
            .map_err(|_| "Calculator is busy")?;
        Ok(Admission {
            slot,
            execution: self.execution.clone(),
        })
    }
}

impl Admission {
    pub async fn run<T: Send + 'static>(
        self,
        work: impl FnOnce() -> T + Send + 'static,
    ) -> Result<T, &'static str> {
        let execution = self
            .execution
            .acquire_owned()
            .await
            .map_err(|_| "Calculator worker unavailable")?;
        tokio::task::spawn_blocking(move || {
            let _slot = self.slot;
            let _execution = execution;
            work()
        })
        .await
        .map_err(|_| "Calculation task failed")
    }
}
