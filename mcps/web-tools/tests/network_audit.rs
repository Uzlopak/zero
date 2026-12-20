use serde_json::json;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use zero_web_tools::{
    research::{Model, complete},
    search::query,
};

#[tokio::test]
async fn model_rejects_conflicting_provider_fields_without_exposing_content() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let cases = [
            r#"{"choices":[{"finish_reason":"length","finish_reason":"stop","message":{"role":"assistant","content":"{\"text\":\"usable-looking answer\"}"}}]}"#,
            r#"{"choices":[{"message":{"refusal":"private","refus\u0061l":null,"content":"{\"text\":\"usable-looking answer\"}"}}]}"#,
            r#"{"choices":[{"message":{"content":"private","content":"{\"text\":\"usable-looking answer\"}"}}]}"#,
            r#"{"usage":{"cost":0.100000000000000001},"choices":[{"message":{"role":"assistant","content":"{\"text\":\"usable-looking answer\"}"}}]}"#,
        ];
        for body in cases {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/api?key=private"),
        name: "fixture".into(),
        key: Some("private".into()),
    };
    for _ in 0..3 {
        let error = complete(&model, "report", &json!({})).await.unwrap_err();
        assert!(
            error.to_lowercase().contains("duplicate")
                || error.to_lowercase().contains("invalid json"),
            "{error}"
        );
        assert!(
            !error.contains("private") && !error.contains("usable-looking"),
            "{error}"
        );
    }
    assert_eq!(
        complete(&model, "report", &json!({})).await.unwrap(),
        json!({"text":"usable-looking answer"})
    );
    provider.await.unwrap();
}

#[tokio::test]
async fn model_requires_assistant_answer_without_pending_tool_calls_or_provider_errors() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let content = json!({"text":"usable-looking answer"}).to_string();
        let cases = [
            json!({"choices":[{"message":{"role":"user","content":content}}]}),
            json!({"choices":[{"message":{"role":"tool","content":content}}]}),
            json!({"choices":[{"message":{"role":"assistant","content":content,"tool_calls":{"name":"private"}}}]}),
            json!({"error":{"message":"private billing details"},"choices":[{"message":{"role":"assistant","content":content,"tool_calls":[]}}]}),
            json!({"error":null,"choices":[{"message":{"role":"assistant","content":content,"tool_calls":[]}}]}),
        ];
        for case in cases {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            let body = case.to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/api?key=private"),
        name: "fixture".into(),
        key: Some("private".into()),
    };
    for step in 0..4 {
        let error = complete(&model, "report", &json!({})).await.unwrap_err();
        if step < 3 {
            assert!(error.contains("incomplete"), "{error}");
        } else {
            assert!(
                error.contains("Model") && error.contains("error"),
                "{error}"
            );
        }
        assert!(!error.contains("private"), "{error}");
    }
    assert_eq!(
        complete(&model, "report", &json!({})).await.unwrap(),
        json!({"text":"usable-looking answer"})
    );
    provider.await.unwrap();
}

#[tokio::test]
async fn connection_and_incomplete_body_diagnostics_hide_provider_url_and_private_data() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    drop(listener);
    let model = Model {
        url: format!("http://{address}/api?key=private"),
        name: "fixture".into(),
        key: Some("private".into()),
    };
    let error = complete(&model, "report", &json!({})).await.unwrap_err();
    assert!(error.contains("Model"), "{error}");
    assert!(
        !error.contains("private") && !error.contains(&address.to_string()),
        "{error}"
    );

    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        let _ = socket.read(&mut input).await.unwrap();
        socket.write_all(b"HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: 100\r\nConnection: close\r\n\r\nprivate data").await.unwrap();
    });
    let model = Model {
        url: format!("http://{address}/api?key=private"),
        name: "fixture".into(),
        key: Some("private".into()),
    };
    let error = complete(&model, "report", &json!({})).await.unwrap_err();
    assert!(error.contains("Model"), "{error}");
    assert!(
        !error.contains("private") && !error.contains(&address.to_string()),
        "{error}"
    );
    provider.await.unwrap();
}

#[tokio::test]
async fn malformed_search_json_never_exposes_body() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        let _ = socket.read(&mut input).await.unwrap();
        let body = "sensitive backend response";
        socket
            .write_all(
                format!(
                    "HTTP/1.1 200 OK\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
                    body.len()
                )
                .as_bytes(),
            )
            .await
            .unwrap();
    });
    let error = query(
        &format!("http://{address}/search?key=private"),
        "fixture",
        1,
    )
    .await
    .unwrap_err();
    assert!(error.contains("Invalid JSON response"), "{error}");
    assert!(
        !error.contains("sensitive") && !error.contains("private"),
        "{error}"
    );
    provider.await.unwrap();
}

#[tokio::test]
async fn cancelling_backend_requests_closes_pending_headers_and_partial_bodies() {
    use std::time::Duration;
    use tokio::sync::oneshot;
    for model_request in [false, true] {
        for partial_body in [false, true] {
            let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
            let address = listener.local_addr().unwrap();
            let (started, ready) = oneshot::channel();
            let provider = tokio::spawn(async move {
                let (mut socket, _) = listener.accept().await.unwrap();
                let mut bytes = [0; 8192];
                let _ = socket.read(&mut bytes).await.unwrap();
                if partial_body {
                    socket.write_all(b"HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: 100\r\nConnection: close\r\n\r\n{\"private\":").await.unwrap();
                }
                started.send(()).unwrap();
                // Drain the request body if it arrived separately, then require
                // the dropped request to close the upstream connection.
                let closed = tokio::time::timeout(Duration::from_secs(2), async {
                    loop {
                        match socket.read(&mut bytes).await {
                            Ok(0) | Err(_) => break,
                            Ok(_) => {}
                        }
                    }
                })
                .await;
                assert!(closed.is_ok(), "cancelled provider connection stayed open");
            });
            let endpoint = format!("http://{address}/api");
            let task = tokio::spawn(async move {
                if model_request {
                    let model = Model {
                        url: endpoint,
                        name: "fixture".into(),
                        key: None,
                    };
                    complete(&model, "task", &json!({})).await.map(|_| ())
                } else {
                    query(&endpoint, "fixture", 1).await.map(|_| ())
                }
            });
            tokio::time::timeout(Duration::from_secs(2), ready)
                .await
                .unwrap()
                .unwrap();
            task.abort();
            assert!(task.await.unwrap_err().is_cancelled());
            provider.await.unwrap();
        }
    }
}

#[tokio::test]
async fn aborting_before_the_request_future_is_polled_makes_no_connection() {
    use std::time::Duration;
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let task =
        tokio::spawn(async move { query(&format!("http://{address}/search"), "fixture", 1).await });
    task.abort();
    assert!(task.await.unwrap_err().is_cancelled());
    assert!(
        tokio::time::timeout(Duration::from_millis(100), listener.accept())
            .await
            .is_err()
    );
}
