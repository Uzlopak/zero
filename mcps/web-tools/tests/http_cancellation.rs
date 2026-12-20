#![cfg(feature = "http")]
use serde_json::json;
use std::{
    process::{Child, Command, Stdio},
    sync::Arc,
    time::Duration,
};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
    sync::{Notify, mpsc},
};

struct Server(Child);
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

async fn setup() -> (
    Server,
    reqwest::Client,
    String,
    mpsc::UnboundedReceiver<String>,
    mpsc::UnboundedReceiver<String>,
    Arc<Notify>,
) {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let backend = listener.local_addr().unwrap();
    let (started_tx, started_rx) = mpsc::unbounded_channel();
    let (closed_tx, closed_rx) = mpsc::unbounded_channel();
    let release = Arc::new(Notify::new());
    let released = release.clone();
    tokio::spawn(async move {
        loop {
            let Ok((mut socket, _)) = listener.accept().await else {
                break;
            };
            let started = started_tx.clone();
            let closed = closed_tx.clone();
            let released = released.clone();
            tokio::spawn(async move {
                let mut input = [0; 4096];
                let Ok(count) = socket.read(&mut input).await else {
                    return;
                };
                let request = String::from_utf8_lossy(&input[..count]);
                let name = if request.contains("q=first") {
                    "first"
                } else if request.contains("q=second") {
                    "second"
                } else {
                    "sessionless"
                };
                let _ = started.send(name.to_owned());
                let mut next = [0; 1];
                tokio::select! {
                    result = socket.read(&mut next) => {
                        if result.is_ok_and(|n| n == 0) {
                            let _ = closed.send(name.to_owned());
                            let body = json!({"results":[{"url":"https://example.invalid/","title":"Late forbidden result"}]}).to_string();
                            let _ = socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await;
                        }
                    }
                    _ = released.notified() => {
                        let body = json!({"results":[{"url":"https://example.invalid/","title":"Still available","content":"excerpt"}]}).to_string();
                        let _ = socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await;
                    }
                }
            });
        }
    });
    let reserved = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let port = reserved.local_addr().unwrap().port();
    drop(reserved);
    let server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_PORT", port.to_string())
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_ENABLED", "web_search")
            .env("SEARXNG_URL", format!("http://{backend}/search"))
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(4))
        .build()
        .unwrap();
    let url = format!("http://127.0.0.1:{port}/mcp?tools=web_search");
    for _ in 0..100 {
        if client.get(&url).send().await.is_ok() {
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    (server, client, url, started_rx, closed_rx, release)
}

fn post(
    client: &reqwest::Client,
    url: &str,
    session: Option<&str>,
    body: serde_json::Value,
) -> reqwest::RequestBuilder {
    let mut request = client
        .post(url)
        .header("accept", "application/json, text/event-stream")
        .json(&body);
    if let Some(session) = session {
        request = request.header("mcp-session-id", session);
    }
    request
}
async fn initialize(client: &reqwest::Client, url: &str, batch: bool) -> String {
    let init = json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}});
    let response = post(client, url, None, if batch { json!([init]) } else { init })
        .send()
        .await
        .unwrap();
    assert!(response.status().is_success());
    let session = response.headers()["mcp-session-id"]
        .to_str()
        .unwrap()
        .to_owned();
    drop(response);
    let response = post(
        client,
        url,
        Some(&session),
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
    )
    .send()
    .await
    .unwrap();
    assert!(response.status().is_success());
    session
}

#[tokio::test]
async fn cancellation_with_the_same_id_is_scoped_to_each_http_session() {
    let (_server, client, url, mut started, mut closed, release) = setup().await;
    let first = initialize(&client, &url, false).await;
    let second = initialize(&client, &url, true).await;
    assert_ne!(first, second);
    let call = |session: String, query: &'static str| {
        let client = client.clone();
        let url = url.clone();
        tokio::spawn(async move {
            post(&client, &url, Some(&session), json!({"jsonrpc":"2.0","id":42,"method":"tools/call","params":{"name":"web_search","arguments":{"query":query}}})).send().await.unwrap().text().await
        })
    };
    let first_call = call(first.clone(), "first");
    let second_call = call(second.clone(), "second");
    let mut names = vec![
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
    ];
    names.sort();
    assert_eq!(names, ["first", "second"]);
    let cancel = |id| {
        post(
            &client,
            &url,
            Some(&first),
            json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":id}}),
        )
    };
    assert!(
        cancel(json!("42"))
            .send()
            .await
            .unwrap()
            .status()
            .is_success()
    );
    assert!(
        tokio::time::timeout(Duration::from_millis(100), closed.recv())
            .await
            .is_err()
    );
    assert!(
        cancel(json!(42))
            .send()
            .await
            .unwrap()
            .status()
            .is_success()
    );
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), closed.recv())
            .await
            .unwrap()
            .unwrap(),
        "first"
    );
    assert!(
        tokio::time::timeout(Duration::from_millis(100), closed.recv())
            .await
            .is_err()
    );
    release.notify_waiters();
    let response = second_call.await.unwrap().unwrap();
    assert!(response.contains("Still available"), "{response}");
    let response = tokio::time::timeout(Duration::from_secs(2), first_call)
        .await
        .unwrap()
        .unwrap();
    if let Ok(response) = response {
        assert!(!response.contains("Late forbidden result"));
        assert!(!response.contains("Still available"));
    }
}

#[tokio::test]
async fn closing_a_sessionless_http_call_cancels_the_provider_request() {
    let (_server, client, url, mut started, mut closed, _release) = setup().await;
    let call = tokio::spawn(async move {
        post(&client, &url, None, json!({"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"sessionless"}}})).send().await.unwrap().text().await
    });
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
        "sessionless"
    );
    call.abort();
    let _ = call.await;
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), closed.recv())
            .await
            .unwrap()
            .unwrap(),
        "sessionless"
    );
}

#[tokio::test]
async fn normal_and_batched_initialization_cancel_only_the_matching_numeric_id() {
    for batch in [false, true] {
        let (_server, client, url, mut started, mut closed, _release) = setup().await;
        let notification = json!({"jsonrpc":"2.0","method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}});
        let response = post(
            &client,
            &url,
            None,
            if batch {
                json!([notification])
            } else {
                notification
            },
        )
        .send()
        .await
        .unwrap();
        assert!(response.headers().get("mcp-session-id").is_none());
        drop(response);
        let session = initialize(&client, &url, batch).await;
        let call = tokio::spawn({
            let client = client.clone();
            let url = url.clone();
            let session = session.clone();
            async move {
                post(&client, &url, Some(&session), json!({"jsonrpc":"2.0","id":0,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"first"}}})).send().await.unwrap().text().await
            }
        });
        assert_eq!(
            tokio::time::timeout(Duration::from_secs(2), started.recv())
                .await
                .unwrap()
                .unwrap(),
            "first"
        );
        let cancel = |id| {
            post(
                &client,
                &url,
                Some(&session),
                json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":id}}),
            )
        };
        assert_eq!(cancel(json!("0")).send().await.unwrap().status(), 202);
        assert!(
            tokio::time::timeout(Duration::from_millis(100), closed.recv())
                .await
                .is_err()
        );
        assert_eq!(cancel(json!(0)).send().await.unwrap().status(), 202);
        assert_eq!(
            tokio::time::timeout(Duration::from_secs(2), closed.recv())
                .await
                .unwrap()
                .unwrap(),
            "first"
        );
        if let Ok(body) = tokio::time::timeout(Duration::from_secs(2), call)
            .await
            .unwrap()
            .unwrap()
        {
            assert!(!body.contains("Late forbidden result"), "{body}");
        }
    }
}

#[tokio::test]
async fn non_json_requests_are_rejected_without_waiting_for_the_body() {
    let (_server, _client, url, _started, _closed, _release) = setup().await;
    let authority = reqwest::Url::parse(&url).unwrap();
    let mut socket = tokio::net::TcpStream::connect(("127.0.0.1", authority.port().unwrap()))
        .await
        .unwrap();
    socket.write_all(format!("POST /mcp HTTP/1.1\r\nHost: 127.0.0.1:{}\r\nContent-Type: text/plain\r\nAccept: application/json, text/event-stream\r\nContent-Length: 1000\r\nConnection: close\r\n\r\n", authority.port().unwrap()).as_bytes()).await.unwrap();
    let mut output = [0; 1024];
    let count = tokio::time::timeout(Duration::from_millis(500), socket.read(&mut output))
        .await
        .expect("non-JSON request waited for its unfinished body")
        .unwrap();
    let response = String::from_utf8_lossy(&output[..count]);
    assert!(response.starts_with("HTTP/1.1 415"), "{response}");
    assert!(
        !response.to_ascii_lowercase().contains("mcp-session-id:"),
        "{response}"
    );
}

#[tokio::test]
async fn json_media_type_parameters_and_case_still_enable_sessions() {
    let (_server, client, url, _started, _closed, _release) = setup().await;
    for content_type in ["application/json; charset=utf-8", "Application/JSON"] {
        let body = json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}});
        let response = client
            .post(&url)
            .header("accept", "application/json, text/event-stream")
            .header("content-type", content_type)
            .body(body.to_string())
            .send()
            .await
            .unwrap();
        assert!(
            response.status().is_success(),
            "{content_type}: {}",
            response.status()
        );
        assert!(
            response.headers().contains_key("mcp-session-id"),
            "{content_type}"
        );
    }
}

#[tokio::test]
async fn cancelled_request_ids_can_be_reused_after_handler_finishes() {
    let (_server, client, url, mut started, mut closed, release) = setup().await;
    let session = initialize(&client, &url, false).await;
    let run = |query: &'static str| {
        let client = client.clone();
        let url = url.clone();
        let session = session.clone();
        tokio::spawn(async move {
            post(&client, &url, Some(&session), json!({"jsonrpc":"2.0","id":0,"method":"tools/call","params":{"name":"web_search","arguments":{"query":query}}})).send().await.unwrap().text().await
        })
    };
    let first = run("first");
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
        "first"
    );
    let cancel = post(
        &client,
        &url,
        Some(&session),
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":0}}),
    )
    .send()
    .await
    .unwrap();
    assert!(cancel.status().is_success());
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), closed.recv())
            .await
            .unwrap()
            .unwrap(),
        "first"
    );
    let _ = tokio::time::timeout(Duration::from_secs(2), first)
        .await
        .unwrap()
        .unwrap();

    let second = run("second");
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
        "second"
    );
    release.notify_waiters();
    let result = tokio::time::timeout(Duration::from_secs(2), second)
        .await
        .unwrap()
        .unwrap()
        .unwrap();
    assert!(result.contains("Still available"), "{result}");
}

#[tokio::test]
async fn duplicate_active_request_id_is_rejected_without_cancelling_the_first() {
    let (_server, client, url, mut started, mut closed, release) = setup().await;
    let session = initialize(&client, &url, false).await;
    let call_client = client.clone();
    let call_url = url.clone();
    let call_session = session.clone();
    let first = tokio::spawn(async move {
        post(&call_client, &call_url, Some(&call_session), json!({"jsonrpc":"2.0","id":0,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"first"}}})).send().await.unwrap().text().await
    });
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
        "first"
    );
    let duplicate = post(
        &client,
        &url,
        Some(&session),
        json!({"jsonrpc":"2.0","id":0,"method":"tools/list","params":{}}),
    )
    .send()
    .await
    .unwrap();
    let status = duplicate.status();
    let body = tokio::time::timeout(Duration::from_secs(2), duplicate.text())
        .await
        .unwrap()
        .unwrap();
    assert!(
        !status.is_success() || body.contains("error"),
        "status={status} body={body}"
    );
    assert!(
        tokio::time::timeout(Duration::from_millis(100), closed.recv())
            .await
            .is_err()
    );
    release.notify_waiters();
    let body = tokio::time::timeout(Duration::from_secs(2), first)
        .await
        .unwrap()
        .unwrap()
        .unwrap();
    assert!(body.contains("Still available"), "{body}");
}

#[tokio::test]
async fn numeric_and_string_request_ids_are_distinct_within_a_session() {
    let (_server, client, url, mut started, mut closed, release) = setup().await;
    let session = initialize(&client, &url, false).await;
    let run = |id: serde_json::Value, query: &'static str| {
        let client = client.clone();
        let url = url.clone();
        let session = session.clone();
        tokio::spawn(async move {
            post(&client, &url, Some(&session), json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":"web_search","arguments":{"query":query}}})).send().await.unwrap().text().await
        })
    };
    let numeric = run(json!(0), "first");
    let string = run(json!("0"), "second");
    let mut names = vec![
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
        tokio::time::timeout(Duration::from_secs(2), started.recv())
            .await
            .unwrap()
            .unwrap(),
    ];
    names.sort();
    assert_eq!(names, ["first", "second"]);
    let cancelled = post(
        &client,
        &url,
        Some(&session),
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":0}}),
    )
    .send()
    .await
    .unwrap();
    assert!(cancelled.status().is_success());
    assert_eq!(
        tokio::time::timeout(Duration::from_secs(2), closed.recv())
            .await
            .unwrap()
            .unwrap(),
        "first"
    );
    assert!(
        tokio::time::timeout(Duration::from_millis(100), closed.recv())
            .await
            .is_err()
    );
    release.notify_waiters();
    let result = tokio::time::timeout(Duration::from_secs(2), string)
        .await
        .unwrap()
        .unwrap()
        .unwrap();
    assert!(result.contains("Still available"), "{result}");
    let _ = tokio::time::timeout(Duration::from_secs(2), numeric)
        .await
        .unwrap()
        .unwrap();
}
