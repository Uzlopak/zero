//! A single deadline shared by the network and extraction phases of one page.
use crate::metrics::{self, Counter, DurationMetric};
use std::{
    future::Future,
    sync::atomic::{AtomicBool, Ordering},
    time::Duration,
};
use tokio::time::Instant;

pub(crate) struct PageBudget {
    deadline: Instant,
    started: Instant,
    finished: AtomicBool,
}

impl PageBudget {
    pub(crate) fn new(timeout: Duration) -> Self {
        let started = Instant::now();
        metrics::global().increment(Counter::PageOperation);
        Self {
            deadline: started + timeout,
            started,
            finished: AtomicBool::new(false),
        }
    }

    fn finish(&self, failed: bool) {
        if !self.finished.swap(true, Ordering::AcqRel) {
            metrics::global().observe(DurationMetric::Page, self.started.elapsed());
            if failed {
                metrics::global().increment(Counter::PageFailure);
            }
        }
    }

    pub(crate) fn fail(&self) {
        self.finish(true);
    }

    pub(crate) async fn run<F: Future>(&self, phase: F) -> Result<F::Output, String> {
        tokio::time::timeout_at(self.deadline, phase)
            .await
            .map_err(|_| "Page operation timed out".to_owned())
    }

    pub(crate) async fn read<F, T>(
        &self,
        phase: F,
    ) -> Result<T, Box<dyn std::error::Error + Send + Sync>>
    where
        F: Future<Output = Result<T, Box<dyn std::error::Error + Send + Sync>>>,
    {
        let result = match self.run(phase).await {
            Ok(result) => result,
            Err(message) => Err(std::io::Error::new(std::io::ErrorKind::TimedOut, message).into()),
        };
        if result.is_err() {
            self.finish(true);
        }
        result
    }

    pub(crate) async fn extract(
        &self,
        doc: crate::fetch::Document,
        collect_links: bool,
    ) -> Result<crate::extraction::Page, String> {
        match self
            .run(crate::extraction::extract_document_async_mode(
                doc,
                collect_links,
            ))
            .await
        {
            Ok(Ok(page)) => {
                self.finish(false);
                Ok(page)
            }
            Ok(Err(message)) => {
                self.finish(true);
                Err(message)
            }
            Err(message) => {
                metrics::global().increment(Counter::ExtractionTimeout);
                self.finish(true);
                Err(message)
            }
        }
    }
}

impl Drop for PageBudget {
    fn drop(&mut self) {
        if !self.finished.swap(true, Ordering::AcqRel) {
            metrics::global().observe(DurationMetric::Page, self.started.elapsed());
            metrics::global().increment(Counter::PageCancelled);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn sequential_phases_share_one_deadline_and_drop_pending_work() {
        let budget = PageBudget::new(Duration::from_millis(600));
        budget
            .run(tokio::time::sleep(Duration::from_millis(350)))
            .await
            .unwrap();
        let (sender, receiver) = tokio::sync::oneshot::channel::<()>();
        let pending = async move {
            let _sender = sender;
            std::future::pending::<()>().await
        };
        assert_eq!(
            budget.run(pending).await.unwrap_err(),
            "Page operation timed out"
        );
        assert!(receiver.await.is_err(), "timed-out work must be dropped");
    }
}
