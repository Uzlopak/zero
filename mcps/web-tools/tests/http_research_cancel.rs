#![cfg(feature = "http")]
use futures_util::StreamExt;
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
fn progress_events(sse: &str) -> Vec<serde_json::Value> {
    sse.lines()
        .filter_map(|line| line.strip_prefix("data: "))
        .filter_map(|data| serde_json::from_str::<serde_json::Value>(data).ok())
        .filter(|value| value["method"] == "notifications/progress")
        .collect()
}
#[tokio::test]
async fn cancelled_create_can_be_resumed_by_progress_id_without_restarting_research() {
    research_handoffs(true).await;
}
#[tokio::test]
async fn initial_create_hands_off_at_call_window_and_the_same_job_can_resume() {
    research_handoffs(false).await;
}
async fn research_handoffs(cancel_initial: bool) {
    static SERVER_TEST_LOCK: tokio::sync::Mutex<()> = tokio::sync::Mutex::const_new(());
    let _guard = SERVER_TEST_LOCK.lock().await;
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let backend = listener.local_addr().unwrap();
    let release = Arc::new(Notify::new());
    let gate = release.clone();
    let search_release = Arc::new(Notify::new());
    let search_gate = search_release.clone();
    let (started_tx, mut started) = mpsc::unbounded_channel();
    let (search_started_tx, mut search_started) = mpsc::unbounded_channel();
    let provider = tokio::spawn(async move {
        for step in 0..3 {
            let (mut socket, _) = tokio::time::timeout(Duration::from_secs(5), listener.accept())
                .await
                .unwrap()
                .unwrap();
            let mut input = [0; 8192];
            let count = socket.read(&mut input).await.unwrap();
            let request = String::from_utf8_lossy(&input[..count]);
            let body = match step {
                0 => {
                    assert!(request.starts_with("POST /model"));
                    started_tx.send(()).unwrap();
                    gate.notified().await;
                    json!({"choices":[{"message":{"content":"{\"queries\":[\"topic\"]}"}}]})
                        .to_string()
                }
                1 => {
                    assert!(request.starts_with("GET /search?"));
                    search_started_tx.send(()).unwrap();
                    search_gate.notified().await;
                    json!({"results":[{"url":"https://example.invalid/evidence","title":"Evidence","content":"Fixture evidence"}]}).to_string()
                }
                _ => {
                    assert!(request.starts_with("POST /model"));
                    json!({"choices":[{"message":{"content":"{\"text\":\"A finding [1].\",\"sourceIds\":[1]}"}}]}).to_string()
                }
            };
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
        assert!(
            tokio::time::timeout(Duration::from_millis(100), listener.accept())
                .await
                .is_err(),
            "research was restarted"
        );
    });
    let reserved = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let port = reserved.local_addr().unwrap().port();
    drop(reserved);
    let _server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_PORT", port.to_string())
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_ENABLED", "agent_tools")
            .env("MODEL_URL", format!("http://{backend}/model"))
            .env("SEARXNG_URL", format!("http://{backend}/search"))
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(14))
        .build()
        .unwrap();
    let url = format!("http://127.0.0.1:{port}/mcp?tools=agent_tools");
    let mut ready = false;
    for _ in 0..250 {
        if client.get(&url).send().await.is_ok() {
            ready = true;
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    assert!(ready, "HTTP fixture failed to start at {url}");
    let init = json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}});
    let response = post(&client, &url, None, init).send().await.unwrap();
    let session = response.headers()["mcp-session-id"]
        .to_str()
        .unwrap()
        .to_owned();
    drop(response);
    assert!(
        post(
            &client,
            &url,
            Some(&session),
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        )
        .send()
        .await
        .unwrap()
        .status()
        .is_success()
    );
    let request = json!({"jsonrpc":"2.0","id":42,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"private objective"},"_meta":{"progressToken":"start"}}});
    let initial_start = tokio::time::Instant::now();
    let response = post(&client, &url, Some(&session), request)
        .send()
        .await
        .unwrap();
    let mut stream = response.bytes_stream();
    let mut messages = String::new();
    let id = loop {
        let chunk = tokio::time::timeout(Duration::from_secs(3), stream.next())
            .await
            .unwrap()
            .unwrap()
            .unwrap();
        messages.push_str(&String::from_utf8_lossy(&chunk));
        if let Some(start) = messages.find("agent_run_") {
            let rest = &messages[start..];
            let end = rest
                .find(|c: char| !(c.is_ascii_alphanumeric() || c == '_' || c == '-'))
                .unwrap_or(rest.len());
            if end > 10 {
                break rest[..end].to_owned();
            }
        }
    };
    assert!(!messages.contains("private objective"));
    tokio::time::timeout(Duration::from_secs(3), started.recv())
        .await
        .unwrap()
        .unwrap();
    while !messages.contains("Still working") {
        let chunk = tokio::time::timeout(Duration::from_secs(5), stream.next())
            .await
            .unwrap()
            .unwrap()
            .unwrap();
        messages.push_str(&String::from_utf8_lossy(&chunk));
    }
    assert!(messages.contains("\"progressToken\":\"start\""));
    let events = progress_events(&messages);
    assert!(events.len() >= 2);
    assert!(
        events[0]["params"]["message"]
            .as_str()
            .unwrap()
            .contains(&id)
    );
    assert!(
        events
            .iter()
            .all(|event| event["params"]["message"].as_str().unwrap().chars().count() <= 200)
    );
    let progress = events
        .iter()
        .map(|event| event["params"]["progress"].as_f64().unwrap())
        .collect::<Vec<_>>();
    assert!(
        progress.windows(2).all(|pair| pair[0] < pair[1]),
        "{progress:?}"
    );
    assert!(!messages.contains("private objective"));
    if cancel_initial {
        let cancel =
            json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":42}});
        assert!(
            post(&client, &url, Some(&session), cancel)
                .send()
                .await
                .unwrap()
                .status()
                .is_success()
        );
    } else {
        let rest = tokio::time::timeout(Duration::from_secs(12), async {
            let mut rest = String::new();
            while let Some(chunk) = stream.next().await {
                rest.push_str(&String::from_utf8_lossy(&chunk.unwrap()));
            }
            rest
        })
        .await
        .unwrap();
        assert!(
            initial_start.elapsed() >= Duration::from_secs(7),
            "initial handoff returned before the call window"
        );
        assert!(rest.contains(&id), "{rest}");
        assert!(rest.contains("\"status\":\"running\""), "{rest}");
        assert!(rest.contains("\"outputReady\":false"), "{rest}");
    }
    let status = json!({"jsonrpc":"2.0","id":43,"method":"tools/call","params":{"name":"agent_run_status","arguments":{"runId":id}}});
    let status = post(&client, &url, Some(&session), status)
        .send()
        .await
        .unwrap()
        .text()
        .await
        .unwrap();
    assert!(status.contains("running"), "{status}");
    // Origin is part of the HTTP owner identity, even within one server.
    let foreign_origin = "http://127.0.0.1:8080";
    let foreign_init = json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"foreign","version":"1"}}});
    let foreign = post(&client, &url, None, foreign_init)
        .header("origin", foreign_origin)
        .send()
        .await
        .unwrap();
    let foreign_session = foreign.headers()["mcp-session-id"]
        .to_str()
        .unwrap()
        .to_owned();
    drop(foreign);
    assert!(
        post(
            &client,
            &url,
            Some(&foreign_session),
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        )
        .header("origin", foreign_origin)
        .send()
        .await
        .unwrap()
        .status()
        .is_success()
    );
    let foreign_wait = post(&client, &url, Some(&foreign_session), json!({"jsonrpc":"2.0","id":51,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"foreign"}}}))
        .header("origin", foreign_origin).send().await.unwrap().text().await.unwrap();
    assert!(
        foreign_wait.contains("Unknown") || foreign_wait.contains("unknown"),
        "{foreign_wait}"
    );
    assert!(
        !foreign_wait.contains("notifications/progress"),
        "{foreign_wait}"
    );
    let window_resume = json!({"jsonrpc":"2.0","id":49,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"window"}}});
    let window_start = tokio::time::Instant::now();
    let window_response = post(&client, &url, Some(&session), window_resume)
        .send()
        .await
        .unwrap();
    let handoff = tokio::time::timeout(Duration::from_secs(12), window_response.text())
        .await
        .unwrap()
        .unwrap();
    assert!(
        window_start.elapsed() >= Duration::from_secs(7),
        "handoff returned before the call window"
    );
    assert!(handoff.contains(&id), "{handoff}");
    assert!(handoff.contains("\"status\":\"running\""), "{handoff}");
    assert!(handoff.contains("\"outputReady\":false"), "{handoff}");
    let assert_handoff_progress = |text: &str, token: &str| {
        let events = progress_events(text);
        let numbers = events
            .iter()
            .map(|event| event["params"]["progress"].as_f64().unwrap())
            .collect::<Vec<_>>();
        assert_eq!(numbers, vec![0.0, 1.0, 2.0], "{text}");
        assert!(
            events
                .iter()
                .all(|event| event["params"]["progressToken"] == token)
        );
        let first = events[0]["params"]["message"].as_str().unwrap();
        assert!(first.contains("resumed") && first.contains(&id), "{first}");
        for event in &events[1..] {
            let message = event["params"]["message"].as_str().unwrap();
            assert!(
                message.contains("Still working") && message.contains("elapsed"),
                "{message}"
            );
        }
    };
    assert_handoff_progress(&handoff, "window");
    if cancel_initial {
        let second = json!({"jsonrpc":"2.0","id":52,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"window-two"}}});
        let started = tokio::time::Instant::now();
        let second = tokio::time::timeout(Duration::from_secs(12), async {
            post(&client, &url, Some(&session), second)
                .send()
                .await
                .unwrap()
                .text()
                .await
                .unwrap()
        })
        .await
        .unwrap();
        assert!(started.elapsed() >= Duration::from_secs(7));
        assert!(
            second.contains(&id)
                && second.contains("\"status\":\"running\"")
                && second.contains("\"outputReady\":false"),
            "{second}"
        );
        assert_handoff_progress(&second, "window-two");
        let first_heartbeat_elapsed = |text: &str| {
            let events = progress_events(text);
            let message = events[1]["params"]["message"].as_str().unwrap();
            message
                .split("elapsed ")
                .nth(1)
                .unwrap()
                .split('s')
                .next()
                .unwrap()
                .parse::<u64>()
                .unwrap()
        };
        let first_elapsed = first_heartbeat_elapsed(&handoff);
        let second_elapsed = first_heartbeat_elapsed(&second);
        assert!(
            second_elapsed >= first_elapsed + 7,
            "heartbeat elapsed must include the first wait: first={first_elapsed}s second={second_elapsed}s"
        );
    }
    let resume = json!({"jsonrpc":"2.0","id":44,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"resume"}}});
    let resumed = post(&client, &url, Some(&session), resume)
        .send()
        .await
        .unwrap();
    let mut resume_stream = resumed.bytes_stream();
    let mut resume_messages = String::new();
    while !resume_messages.contains("agent_run_") {
        let chunk = tokio::time::timeout(Duration::from_secs(3), resume_stream.next())
            .await
            .unwrap()
            .unwrap()
            .unwrap();
        resume_messages.push_str(&String::from_utf8_lossy(&chunk));
    }
    assert!(resume_messages.contains(&id), "{resume_messages}");
    assert!(!resume_messages.contains("private objective"));
    let cancel_resume =
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":44}});
    assert!(
        post(&client, &url, Some(&session), cancel_resume)
            .send()
            .await
            .unwrap()
            .status()
            .is_success()
    );
    let status = post(&client, &url, Some(&session), json!({"jsonrpc":"2.0","id":46,"method":"tools/call","params":{"name":"agent_run_status","arguments":{"runId":id}}}))
        .send().await.unwrap().text().await.unwrap();
    assert!(status.contains("running"), "{status}");
    let resume_again = json!({"jsonrpc":"2.0","id":45,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"resume-again"}}});
    let resumed = post(&client, &url, Some(&session), resume_again)
        .send()
        .await
        .unwrap();
    let mut disconnected = resumed.bytes_stream();
    let mut disconnected_messages = String::new();
    while !disconnected_messages.contains(&id) {
        let chunk = tokio::time::timeout(Duration::from_secs(3), disconnected.next())
            .await
            .unwrap()
            .unwrap()
            .unwrap();
        disconnected_messages.push_str(&String::from_utf8_lossy(&chunk));
    }
    drop(disconnected);
    let status = post(&client, &url, Some(&session), json!({"jsonrpc":"2.0","id":47,"method":"tools/call","params":{"name":"agent_run_status","arguments":{"runId":id}}}))
        .send().await.unwrap().text().await.unwrap();
    assert!(status.contains("running"), "{status}");
    let final_resume = json!({"jsonrpc":"2.0","id":48,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"resume-final"}}});
    let resumed = post(&client, &url, Some(&session), final_resume)
        .send()
        .await
        .unwrap();
    release.notify_one();
    tokio::time::timeout(Duration::from_secs(3), search_started.recv())
        .await
        .unwrap()
        .unwrap();
    // Both waits observe one job; cancelling one must not interrupt the other.
    let concurrent_resume = json!({"jsonrpc":"2.0","id":50,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"concurrent"}}});
    let response = post(&client, &url, Some(&session), concurrent_resume)
        .send()
        .await
        .unwrap();
    let mut concurrent = response.bytes_stream();
    let mut concurrent_messages = String::new();
    while !concurrent_messages.contains(&id) {
        let chunk = tokio::time::timeout(Duration::from_secs(3), concurrent.next())
            .await
            .unwrap()
            .unwrap()
            .unwrap();
        concurrent_messages.push_str(&String::from_utf8_lossy(&chunk));
    }
    assert!(concurrent_messages.contains("\"progressToken\":\"concurrent\""));
    assert!(
        post(
            &client,
            &url,
            Some(&session),
            json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":50}})
        )
        .send()
        .await
        .unwrap()
        .status()
        .is_success()
    );
    let after_cancel = tokio::time::timeout(Duration::from_secs(2), async {
        let mut rest = String::new();
        while let Some(chunk) = concurrent.next().await {
            rest.push_str(&String::from_utf8_lossy(&chunk.unwrap()));
        }
        rest
    })
    .await
    .unwrap();
    assert!(
        !after_cancel.contains("notifications/progress"),
        "{after_cancel}"
    );
    let mut resumed_stream = resumed.bytes_stream();
    let mut result = String::new();
    while !result.contains("Searching the web") || !result.contains("Still working") {
        let chunk = tokio::time::timeout(Duration::from_secs(6), resumed_stream.next())
            .await
            .unwrap()
            .unwrap()
            .unwrap();
        result.push_str(&String::from_utf8_lossy(&chunk));
    }
    let events = progress_events(&result);
    let progress = events
        .iter()
        .map(|event| event["params"]["progress"].as_f64().unwrap())
        .collect::<Vec<_>>();
    assert!(
        progress.windows(2).all(|pair| pair[0] < pair[1]),
        "{progress:?}"
    );
    assert!(
        events
            .iter()
            .all(|event| event["params"]["message"].as_str().unwrap().chars().count() <= 200)
    );
    search_release.notify_one();
    while let Some(chunk) = tokio::time::timeout(Duration::from_secs(4), resumed_stream.next())
        .await
        .unwrap()
    {
        result.push_str(&String::from_utf8_lossy(&chunk.unwrap()));
    }
    assert!(
        result.contains("completed") && result.contains("A finding [1]"),
        "{result}"
    );
    provider.await.unwrap();
}
