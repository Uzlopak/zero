use super::worker::Worker;
use std::sync::mpsc;

#[tokio::test]
async fn bounds_admission_and_releases_cancelled_waiters() {
    let worker = Worker::new(1);
    let first = worker.admit().unwrap();
    assert!(worker.admit().is_err());
    drop(first);
    assert!(worker.admit().is_ok());
}

#[tokio::test]
async fn running_work_keeps_its_slot_after_caller_is_cancelled() {
    let worker = Worker::new(1);
    let admission = worker.admit().unwrap();
    let (started_tx, started_rx) = tokio::sync::oneshot::channel();
    let (release_tx, release_rx) = mpsc::channel();
    let task = tokio::spawn(async move {
        admission
            .run(move || {
                let _ = started_tx.send(());
                release_rx.recv().unwrap();
            })
            .await
    });
    started_rx.await.unwrap();
    task.abort();
    assert!(worker.admit().is_err());
    release_tx.send(()).unwrap();
    for _ in 0..1000 {
        if worker.admit().is_ok() {
            return;
        }
        std::thread::sleep(std::time::Duration::from_millis(1));
    }
    panic!("completed work did not release its slot");
}

#[tokio::test]
async fn cancelling_a_queued_request_frees_capacity() {
    let worker = Worker::new(2);
    let first = worker.admit().unwrap();
    let queued = worker.admit().unwrap();
    let (started_tx, started_rx) = tokio::sync::oneshot::channel();
    let (release_tx, release_rx) = mpsc::channel();
    let running = tokio::spawn(async move {
        first
            .run(move || {
                let _ = started_tx.send(());
                release_rx.recv().unwrap();
            })
            .await
    });
    started_rx.await.unwrap();
    let waiter = tokio::spawn(async move { queued.run(|| 42).await });
    tokio::task::yield_now().await;
    assert!(worker.admit().is_err());
    waiter.abort();
    let _ = waiter.await;
    assert!(worker.admit().is_ok());
    release_tx.send(()).unwrap();
    running.await.unwrap().unwrap();
}
