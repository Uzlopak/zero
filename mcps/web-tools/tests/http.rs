#![cfg(feature = "http")]
use serde_json::json;
use std::{
    process::{Command, Stdio},
    time::Duration,
};

#[tokio::test]
async fn http_requires_auth_and_rejects_bad_origin_host_and_selection() {
    let socket = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let port = socket.local_addr().unwrap().port();
    drop(socket);
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_PORT", port.to_string())
        .env("WEB_TOOLS_TOKEN", "secret")
        .env("WEB_TOOLS_ORIGIN", "http://127.0.0.1:8080")
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(2))
        .build()
        .unwrap();
    let url = format!("http://127.0.0.1:{port}/mcp");
    for _ in 0..50 {
        if client.get(&url).send().await.is_ok() {
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    let call = || {
        client.post(&url).header("accept","application/json, text/event-stream").json(&json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}))
    };
    assert_eq!(call().send().await.unwrap().status(), 401);
    assert_eq!(
        call()
            .bearer_auth("secret")
            .header("origin", "https://evil.example")
            .send()
            .await
            .unwrap()
            .status(),
        403
    );
    assert_eq!(
        call()
            .bearer_auth("secret")
            .header("host", "evil.example")
            .send()
            .await
            .unwrap()
            .status(),
        403
    );
    let response = client
        .post(format!("{url}?tools=web_fetch&tools=web_search"))
        .bearer_auth("secret")
        .send()
        .await
        .unwrap();
    assert_eq!(response.status(), 400);
    let response = client
        .post(&url)
        .bearer_auth("secret")
        .header("x-zero-user-agent", "x".repeat(1025))
        .send()
        .await
        .unwrap();
    assert_eq!(response.status(), 400);
    let response = client
        .post(&url)
        .bearer_auth("secret")
        .header("content-type", "application/json")
        .header("accept", "application/json, text/event-stream")
        .body("x".repeat(256 * 1024 + 1))
        .send()
        .await
        .unwrap();
    assert_eq!(response.status(), 413);
    let response = call().bearer_auth("secret").send().await.unwrap();
    assert_eq!(response.status(), 200);
    assert!(response.headers().contains_key("mcp-session-id"));
    let legacy = client
        .post(format!("{url}?tools=web_fetch"))
        .bearer_auth("secret")
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":41,"method":"tools/list"}))
        .send()
        .await
        .unwrap();
    assert_eq!(legacy.status(), 200);
    assert!(legacy.text().await.unwrap().contains("web_fetch"));
    let legacy_batch = client
        .post(format!("{url}?tools=web_fetch"))
        .bearer_auth("secret")
        .header("accept", "application/json, text/event-stream")
        .json(&json!([{"jsonrpc":"2.0","id":42,"method":"tools/list"}]))
        .send()
        .await
        .unwrap();
    assert_eq!(legacy_batch.status(), 200);
    assert!(legacy_batch.text().await.unwrap().contains("web_fetch"));
    let response=client.post(format!("{url}?tools=web_fetch")).bearer_auth("secret").header("accept","application/json, text/event-stream").json(&json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).send().await.unwrap();
    let session = response.headers()["mcp-session-id"]
        .to_str()
        .unwrap()
        .to_owned();
    let list = client
        .post(format!("{url}?tools=agent_tools"))
        .bearer_auth("secret")
        .header("mcp-session-id", &session)
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}))
        .send()
        .await
        .unwrap()
        .text()
        .await
        .unwrap();
    assert!(list.contains("web_fetch"), "{list}");
    assert!(!list.contains("agent_run"), "{list}");
    let changed = client
        .post(&url)
        .bearer_auth("secret")
        .header("origin", "http://127.0.0.1:8080")
        .header("mcp-session-id", &session)
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":3,"method":"tools/list","params":{}}))
        .send()
        .await
        .unwrap()
        .text()
        .await
        .unwrap();
    assert!(changed.contains("Session origin changed"), "{changed}");
    child.kill().unwrap();
    child.wait().unwrap();
}

#[tokio::test]
async fn http_interrupt_cancels_jobs_and_releases_the_database() {
    use std::{io::Read, net::TcpListener, sync::mpsc, time::Instant};
    let provider = TcpListener::bind("127.0.0.1:0").unwrap();
    let provider_addr = provider.local_addr().unwrap();
    let (connected, received) = mpsc::channel();
    let peer = std::thread::spawn(move || {
        let (mut socket, _) = provider.accept().unwrap();
        connected.send(()).unwrap();
        socket
            .set_read_timeout(Some(Duration::from_secs(5)))
            .unwrap();
        let mut b = [0; 4096];
        while socket.read(&mut b).is_ok_and(|n| n > 0) {}
    });
    let reserved = TcpListener::bind("127.0.0.1:0").unwrap();
    let port = reserved.local_addr().unwrap().port();
    drop(reserved);
    let path = std::env::temp_dir().join(format!(
        "zero-web-http-shutdown-{}.sqlite3",
        uuid::Uuid::new_v4()
    ));
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_PORT", port.to_string())
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", &path)
        .env("MODEL_URL", format!("http://{provider_addr}/model"))
        .env("SEARXNG_URL", format!("http://{provider_addr}/search"))
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(3))
        .build()
        .unwrap();
    let url = format!("http://127.0.0.1:{port}/mcp?tools=agent_tools");
    for _ in 0..50 {
        if client.get(&url).send().await.is_ok() {
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    let response=client.post(&url).header("accept","application/json, text/event-stream").json(&json!({"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"topic"},"_meta":{"progressToken":"run"}}})).send().await.unwrap();
    assert_eq!(response.status(), 200);
    received.recv_timeout(Duration::from_secs(2)).unwrap();
    assert!(
        Command::new("kill")
            .args(["-INT", &child.id().to_string()])
            .status()
            .unwrap()
            .success()
    );
    drop(response);
    let deadline = Instant::now() + Duration::from_secs(2);
    let mut exited = false;
    while Instant::now() < deadline {
        if child.try_wait().unwrap().is_some() {
            exited = true;
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    if !exited {
        child.kill().unwrap();
        child.wait().unwrap();
    }
    peer.join().unwrap();
    assert!(exited, "HTTP server did not stop after SIGINT");
    let db = rusqlite::Connection::open(&path).unwrap();
    let state: String = db
        .query_row("SELECT state FROM jobs", [], |r| r.get(0))
        .unwrap();
    let state: serde_json::Value = serde_json::from_str(&state).unwrap();
    assert_eq!(state["status"], "cancelled");
    assert_eq!(state["error"]["message"], "Service closed");
    drop(db);
    std::fs::remove_file(path).unwrap();
}
