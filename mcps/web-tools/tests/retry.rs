use std::time::Duration;
use zero_web_tools::fetch::retry_delay;

#[test]
fn retryable_statuses_use_bounded_exponential_backoff() {
    assert_eq!(retry_delay(503, 0, None), Some(Duration::from_millis(200)));
    assert_eq!(retry_delay(429, 1, Some("1")), Some(Duration::from_secs(1)));
    assert_eq!(retry_delay(429, 1, Some("99")), None);
    assert_eq!(retry_delay(500, 2, None), None);
    assert_eq!(retry_delay(404, 0, None), None);
    let soon = httpdate::fmt_http_date(std::time::SystemTime::now() + Duration::from_secs(2));
    let delay = retry_delay(429, 0, Some(&soon)).expect("short HTTP-date should be accepted");
    assert!((Duration::from_millis(200)..=Duration::from_secs(2)).contains(&delay));
}

#[tokio::test]
async fn provider_errors_include_only_valid_retry_guidance() {
    use serde_json::json;
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{
        research::{Model, complete},
        search::query,
    };
    for (status, header, expected) in [
        (429, "5", Some("5 seconds")),
        (
            503,
            "Wed, 21 Oct 2037 07:28:00 GMT",
            Some("Wed, 21 Oct 2037 07:28:00 GMT"),
        ),
        (429, "private secret", None),
    ] {
        let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let address = listener.local_addr().unwrap();
        let server = tokio::spawn(async move {
            for _ in 0..2 {
                let (mut socket, _) = listener.accept().await.unwrap();
                let mut b = [0; 4096];
                let _ = socket.read(&mut b).await.unwrap();
                let body = "private body";
                socket.write_all(format!("HTTP/1.1 {status} Error\r\nRetry-After: {header}\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
            }
        });
        let url = format!("http://{address}/api");
        let error = query(&url, "topic", 1).await.unwrap_err();
        let model = Model {
            url,
            name: "fixture".into(),
            key: None,
        };
        let model_error = complete(&model, "task", &json!({})).await.unwrap_err();
        for error in [error, model_error] {
            assert!(error.contains(&status.to_string()), "{error}");
            assert!(!error.contains("private"), "{error}");
            if let Some(expected) = expected {
                assert!(error.contains(expected), "{error}");
            } else {
                assert!(!error.contains("Retry after"), "{error}");
            }
        }
        server.await.unwrap();
    }
}

#[tokio::test]
async fn search_discards_failed_responses_before_each_retry() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for attempt in 0..3 {
            let (mut socket, _) = tokio::time::timeout(Duration::from_secs(3), listener.accept())
                .await
                .unwrap()
                .unwrap();
            let mut input = [0; 4096];
            assert!(socket.read(&mut input).await.unwrap() > 0);
            if attempt < 2 {
                socket
                    .write_all(b"HTTP/1.1 503 Service Unavailable\r\nContent-Length: 10000\r\n\r\n")
                    .await
                    .unwrap();
                let mut byte = [0; 1];
                assert_eq!(
                    tokio::time::timeout(Duration::from_secs(1), socket.read(&mut byte))
                        .await
                        .unwrap()
                        .unwrap(),
                    0,
                    "response {attempt} was not discarded"
                );
            } else {
                let body = r#"{"results":[]}"#;
                socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
            }
        }
        assert!(
            tokio::time::timeout(Duration::from_millis(150), listener.accept())
                .await
                .is_err(),
            "unexpected fourth call"
        );
    });
    let results = zero_web_tools::search::query(&format!("http://{address}/search"), "topic", 1)
        .await
        .unwrap();
    assert!(results.is_empty());
    server.await.unwrap();
}

#[tokio::test]
async fn permanent_statuses_and_invalid_retry_hints_never_replay_searches() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    for (status, hint) in [(403, "1"), (503, "3"), (429, "private header")] {
        let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let address = listener.local_addr().unwrap();
        let server = tokio::spawn(async move {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            socket.read(&mut input).await.unwrap();
            let body = "private body";
            socket.write_all(format!("HTTP/1.1 {status} Error\r\nRetry-After: {hint}\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
            assert!(
                tokio::time::timeout(Duration::from_millis(600), listener.accept())
                    .await
                    .is_err(),
                "unexpected retry for {status}"
            );
        });
        let error = zero_web_tools::search::query(&format!("http://{address}/search"), "topic", 1)
            .await
            .err()
            .unwrap();
        assert!(error.contains(&format!("HTTP {status}")), "{error}");
        assert!(!error.contains("private"), "{error}");
        server.await.unwrap();
    }
}

#[tokio::test]
async fn cancelling_during_retry_backoff_prevents_future_searches() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let (responded, response) = tokio::sync::oneshot::channel();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        socket.read(&mut input).await.unwrap();
        socket.write_all(b"HTTP/1.1 429 Too Many Requests\r\nRetry-After: 1\r\nContent-Length: 0\r\nConnection: close\r\n\r\n").await.unwrap();
        responded.send(()).unwrap();
        assert!(
            tokio::time::timeout(Duration::from_millis(1300), listener.accept())
                .await
                .is_err(),
            "cancelled search retried"
        );
    });
    let task = tokio::spawn(async move {
        zero_web_tools::search::query(&format!("http://{address}/search"), "topic", 1).await
    });
    response.await.unwrap();
    tokio::time::sleep(Duration::from_millis(100)).await;
    task.abort();
    assert!(task.await.unwrap_err().is_cancelled());
    server.await.unwrap();
}

#[tokio::test]
async fn http_date_retry_after_then_cancellation_stops_further_attempts() {
    use std::time::SystemTime;
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let (second_tx, second_rx) = tokio::sync::oneshot::channel();
    let server = tokio::spawn(async move {
        let (mut first, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        first.read(&mut input).await.unwrap();
        let deadline = SystemTime::now() + Duration::from_secs(2);
        let hint = httpdate::fmt_http_date(deadline);
        let expected = httpdate::parse_http_date(&hint)
            .unwrap()
            .duration_since(SystemTime::now())
            .unwrap_or_default();
        first.write_all(format!("HTTP/1.1 429 Too Many Requests\r\nRetry-After: {hint}\r\nContent-Length: 0\r\nConnection: close\r\n\r\n").as_bytes()).await.unwrap();
        drop(first);
        assert!(
            tokio::time::timeout(
                expected.saturating_sub(Duration::from_millis(100)),
                listener.accept()
            )
            .await
            .is_err(),
            "server was retried before its HTTP-date hint"
        );
        let (mut second, _) = tokio::time::timeout(Duration::from_secs(1), listener.accept())
            .await
            .expect("retry did not occur")
            .unwrap();
        second.read(&mut input).await.unwrap();
        second.write_all(b"HTTP/1.1 429 Too Many Requests\r\nRetry-After: 1\r\nContent-Length: 0\r\nConnection: close\r\n\r\n").await.unwrap();
        second_tx.send(()).unwrap();
        assert!(
            tokio::time::timeout(Duration::from_millis(1300), listener.accept())
                .await
                .is_err(),
            "cancelled search sent a third request"
        );
    });
    let task = tokio::spawn(async move {
        zero_web_tools::search::query(&format!("http://{address}/search"), "topic", 1).await
    });
    tokio::time::timeout(Duration::from_secs(3), second_rx)
        .await
        .unwrap()
        .unwrap();
    task.abort();
    assert!(task.await.unwrap_err().is_cancelled());
    server.await.unwrap();
}

#[tokio::test]
async fn persistent_search_errors_stop_after_three_attempts_and_model_is_never_replayed() {
    use serde_json::json;
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for _ in 0..4 {
            let (mut socket, _) = tokio::time::timeout(Duration::from_secs(3), listener.accept())
                .await
                .unwrap()
                .unwrap();
            let mut input = [0; 4096];
            socket.read(&mut input).await.unwrap();
            let body = "private";
            socket.write_all(format!("HTTP/1.1 502 Bad Gateway\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
        assert!(
            tokio::time::timeout(Duration::from_millis(600), listener.accept())
                .await
                .is_err(),
            "model request was replayed"
        );
    });
    let url = format!("http://{address}/api");
    let error = zero_web_tools::search::query(&url, "topic", 1)
        .await
        .err()
        .unwrap();
    assert_eq!(error, "SearXNG returned HTTP 502.");
    let model = zero_web_tools::research::Model {
        url,
        name: "fixture".into(),
        key: None,
    };
    let error = zero_web_tools::research::complete(&model, "task", &json!({}))
        .await
        .unwrap_err();
    assert_eq!(error, "Model returned HTTP 502.");
    server.await.unwrap();
}
