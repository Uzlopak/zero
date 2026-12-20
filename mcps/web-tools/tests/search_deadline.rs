use std::time::{Duration, Instant};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};

async fn listener() -> (TcpListener, String) {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let url = format!(
        "http://{}/search?secret=private",
        listener.local_addr().unwrap()
    );
    (listener, url)
}

#[tokio::test]
async fn deadline_includes_retry_wait_and_response_read() {
    let (listener, endpoint) = listener().await;
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut buf = [0; 4096];
        socket.read(&mut buf).await.unwrap();
        tokio::time::sleep(Duration::from_secs(13)).await;
        socket.write_all(b"HTTP/1.1 503 Service Unavailable\r\nRetry-After: 2\r\nContent-Length: 0\r\nConnection: close\r\n\r\n").await.unwrap();
        if let Ok(Ok((mut socket, _))) =
            tokio::time::timeout(Duration::from_secs(3), listener.accept()).await
        {
            let _ = socket.read(&mut buf).await;
            let _ = socket
                .write_all(b"HTTP/1.1 200 OK\r\nContent-Length: 100\r\n\r\n{")
                .await;
            tokio::time::sleep(Duration::from_secs(3)).await;
        }
    });
    let start = Instant::now();
    let error = zero_web_tools::search::query(&endpoint, "private query", 1)
        .await
        .unwrap_err();
    assert_eq!(error, "SearXNG search timed out. Try again later.");
    assert!(start.elapsed() < Duration::from_secs(17));
    server.abort();
}

#[tokio::test]
async fn deadline_bounds_stalled_response_body() {
    let (listener, endpoint) = listener().await;
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut buf = [0; 4096];
        socket.read(&mut buf).await.unwrap();
        socket
            .write_all(b"HTTP/1.1 200 OK\r\nContent-Length: 100\r\n\r\n{")
            .await
            .unwrap();
        tokio::time::sleep(Duration::from_secs(20)).await;
    });
    let start = Instant::now();
    let error = zero_web_tools::search::query(&endpoint, "private query", 1)
        .await
        .unwrap_err();
    assert_eq!(error, "SearXNG search timed out. Try again later.");
    assert!(start.elapsed() < Duration::from_secs(17));
    server.abort();
}

#[tokio::test]
async fn cancellation_during_backoff_stops_retries() {
    let (listener, endpoint) = listener().await;
    let (sent, received) = tokio::sync::oneshot::channel();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut buf = [0; 4096];
        socket.read(&mut buf).await.unwrap();
        socket.write_all(b"HTTP/1.1 429 Too Many Requests\r\nRetry-After: 2\r\nContent-Length: 0\r\nConnection: close\r\n\r\n").await.unwrap();
        let _ = sent.send(());
        tokio::time::timeout(Duration::from_millis(2400), listener.accept())
            .await
            .is_err()
    });
    let search =
        tokio::spawn(async move { zero_web_tools::search::query(&endpoint, "private", 1).await });
    received.await.unwrap();
    tokio::time::sleep(Duration::from_millis(100)).await;
    search.abort();
    assert!(server.await.unwrap());
}
