#![cfg(feature = "http")]
use serde_json::json;
use std::{
    process::{Child, Command, Stdio},
    time::Duration,
};

struct Server(Child);
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

async fn setup() -> (Server, reqwest::Client, String) {
    let socket = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let port = socket.local_addr().unwrap().port();
    drop(socket);
    let server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_PORT", port.to_string())
            .env("WEB_TOOLS_TOKEN", "secret")
            .env("WEB_TOOLS_ORIGIN", "http://127.0.0.1:8080")
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(3))
        .build()
        .unwrap();
    let url = format!("http://127.0.0.1:{port}/mcp");
    for _ in 0..100 {
        if client.get(&url).send().await.is_ok() {
            return (server, client, url);
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    panic!("HTTP fixture failed to start");
}

#[tokio::test]
async fn cors_preflight_and_responses_allow_only_configured_origin() {
    let (_server, client, url) = setup().await;
    let origin = "http://127.0.0.1:8080";
    let preflight = client
        .request(reqwest::Method::OPTIONS, &url)
        .header("origin", origin)
        .header("access-control-request-method", "POST")
        .header(
            "access-control-request-headers",
            "content-type, authorization, mcp-session-id",
        )
        .send()
        .await
        .unwrap();
    assert_eq!(preflight.status(), 204);
    assert_eq!(preflight.headers()["access-control-allow-origin"], origin);
    assert!(
        preflight.headers()["access-control-allow-methods"]
            .to_str()
            .unwrap()
            .contains("POST")
    );
    assert_eq!(
        preflight.headers()["access-control-allow-headers"],
        "content-type, authorization, mcp-session-id"
    );
    assert_eq!(preflight.headers()["vary"], "Origin");
    let unauthorized = client
        .post(&url)
        .header("origin", origin)
        .send()
        .await
        .unwrap();
    assert_eq!(unauthorized.status(), 401);
    assert_eq!(
        unauthorized.headers()["access-control-allow-origin"],
        origin
    );
    let ok = client
        .post(&url)
        .header("origin", origin)
        .bearer_auth("secret")
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":1,"method":"tools/list"}))
        .send()
        .await
        .unwrap();
    assert_eq!(ok.status(), 200);
    assert_eq!(ok.headers()["access-control-allow-origin"], origin);
    assert!(!ok.headers().contains_key("mcp-session-id"));
    let denied = client
        .request(reqwest::Method::OPTIONS, &url)
        .header("origin", "https://bad.example")
        .send()
        .await
        .unwrap();
    assert_eq!(denied.status(), 403);
    assert!(!denied.headers().contains_key("access-control-allow-origin"));
}

#[tokio::test]
async fn malformed_json_is_rejected_before_provider_dispatch() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let provider = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let endpoint = provider.local_addr().unwrap();
    let socket = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let port = socket.local_addr().unwrap().port();
    drop(socket);
    let _server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_PORT", port.to_string())
            .env("WEB_TOOLS_TOKEN", "secret")
            .env("WEB_TOOLS_ORIGIN", "http://127.0.0.1:8080")
            .env("SEARXNG_URL", format!("http://{endpoint}/search"))
            .env("MODEL_URL", format!("http://{endpoint}/model"))
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(3))
        .build()
        .unwrap();
    let url = format!("http://127.0.0.1:{port}/mcp?tools=all");
    let mut ready = false;
    for _ in 0..100 {
        if client.get(&url).send().await.is_ok() {
            ready = true;
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    assert!(ready, "HTTP fixture failed to start");
    let malformed = r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"topic"}}"#;
    let response = client
        .post(&url)
        .bearer_auth("secret")
        .header("origin", "http://127.0.0.1:8080")
        .header("content-type", "application/json")
        .header("accept", "application/json, text/event-stream")
        .body(malformed)
        .send()
        .await
        .unwrap();
    assert_eq!(response.status(), 400);
    assert_eq!(
        response.headers()["access-control-allow-origin"],
        "http://127.0.0.1:8080"
    );
    assert!(!response.headers().contains_key("mcp-session-id"));
    let body: serde_json::Value = response.json().await.unwrap();
    assert_eq!(body["error"]["code"], -32700);
    assert!(!body.to_string().contains("topic"), "{body}");
    assert!(
        tokio::time::timeout(Duration::from_millis(100), provider.accept())
            .await
            .is_err(),
        "malformed input reached a provider"
    );
    for argument in [
        r#"{"query":"\ud800"}"#,
        r#"{"urls":["https://example.test/\udc00"]}"#,
        r#"{"nested":{"\ud800":"private"}}"#,
        r#"{"schema":{"const":["\udc00"]}}"#,
    ] {
        let body = format!(
            r#"{{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{{"name":"web_search","arguments":{argument}}}}}"#
        );
        let response = client
            .post(&url)
            .bearer_auth("secret")
            .header("origin", "http://127.0.0.1:8080")
            .header("content-type", "application/json")
            .header("accept", "application/json, text/event-stream")
            .body(body)
            .send()
            .await
            .unwrap();
        assert_eq!(response.status(), 400);
        let body: serde_json::Value = response.json().await.unwrap();
        assert_eq!(body["error"]["code"], -32700);
        assert!(!body.to_string().contains("private"));
    }
    assert!(
        tokio::time::timeout(Duration::from_millis(100), provider.accept())
            .await
            .is_err(),
        "invalid Unicode reached a provider"
    );
    let backend = tokio::spawn(async move {
        let (mut socket, _) = tokio::time::timeout(Duration::from_secs(3), provider.accept())
            .await
            .unwrap()
            .unwrap();
        let mut bytes = [0; 4096];
        let size = socket.read(&mut bytes).await.unwrap();
        assert!(String::from_utf8_lossy(&bytes[..size]).starts_with("GET /search?"));
        let body = r#"{"results":[]}"#;
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
    });
    let valid = client.post(&url).bearer_auth("secret").header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"topic"}}}))
        .send().await.unwrap();
    assert!(valid.status().is_success());
    assert!(
        valid
            .text()
            .await
            .unwrap()
            .contains("No search results found.")
    );
    backend.await.unwrap();
}

#[tokio::test]
async fn http_search_workflow_keeps_modes_filters_and_provider_parameters() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let provider = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let endpoint = provider.local_addr().unwrap();
    let backend = tokio::spawn(async move {
        let mut requests = Vec::new();
        for _ in 0..7 {
            let (mut socket, _) = tokio::time::timeout(Duration::from_secs(3), provider.accept())
                .await
                .unwrap()
                .unwrap();
            let mut input = [0; 4096];
            let size = socket.read(&mut input).await.unwrap();
            let request = String::from_utf8_lossy(&input[..size]);
            let line = request.lines().next().unwrap();
            let target = line.split_whitespace().nth(1).unwrap();
            requests.push(url::Url::parse(&format!("http://fixture{target}")).unwrap());
            assert!(!request.to_ascii_lowercase().contains("authorization:"));
            let body = json!({"results":[
                {"url":"https://docs.test/page#anchor","title":"Reference","content":"Reference excerpt","publishedDate":"2025-10-10"},
                {"url":"https://docs.test/page","title":"Duplicate","content":"duplicate excerpt"},
                {"url":"https://github.com/org/project","title":"Code","content":"Code excerpt"},
                {"url":"https://www.linkedin.com/in/user","title":"Profile","content":"Person"},
                {"url":"http://127.0.0.1/secret","title":"Local","content":"unsafe"}
            ]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
        requests
    });
    let reservation = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let port = reservation.local_addr().unwrap().port();
    drop(reservation);
    let _server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_PORT", port.to_string())
            .env("WEB_TOOLS_TOKEN", "secret")
            .env("WEB_TOOLS_ENABLED", "all")
            .env("SEARXNG_URL", format!("http://{endpoint}/search"))
            .env_remove("MODEL_URL")
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(5))
        .build()
        .unwrap();
    let url = format!("http://127.0.0.1:{port}/mcp?tools=all");
    let mut ready = false;
    for _ in 0..100 {
        if client.get(&url).send().await.is_ok() {
            ready = true;
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    assert!(ready, "HTTP fixture failed to start");
    let cases = [
        ("web_search", json!({"query":"Node"})),
        (
            "web_search_advanced",
            json!({"query":"Node","type":"fast","numResults":1}),
        ),
        (
            "web_search_advanced",
            json!({"query":"Node","type":"instant","numResults":1}),
        ),
        (
            "web_search_advanced",
            json!({"query":"Node","type":"lite","numResults":1}),
        ),
        ("web_search", json!({"query":"category:news Node releases"})),
        (
            "web_search_advanced",
            json!({"query":"Node","type":"lite","includeDomains":["docs.test"],"excludeDomains":["other.test"],"startPublishedDate":"2025-01-01","additionalQueries":["JS"],"moderation":true,"userLocation":"DE"}),
        ),
    ];
    for (index, (name, args)) in cases.into_iter().enumerate() {
        let response = client.post(&url).bearer_auth("secret").header("accept", "application/json, text/event-stream")
            .json(&json!({"jsonrpc":"2.0","id":index + 1,"method":"tools/call","params":{"name":name,"arguments":args}}))
            .send().await.unwrap();
        assert!(response.status().is_success());
        let reply: serde_json::Value = response.json().await.unwrap();
        assert_ne!(reply["result"]["isError"], true, "{reply}");
        let text = reply["result"]["content"][0]["text"].as_str().unwrap();
        assert!(text.contains("Reference excerpt"), "{text}");
        assert!(
            !text.contains("Duplicate") && !text.contains("127.0.0.1"),
            "{text}"
        );
        if (1..=3).contains(&index) || index == 5 {
            assert!(
                !text.contains("Code excerpt") && !text.contains("Profile"),
                "{text}"
            );
        }
    }
    let requests = backend.await.unwrap();
    let pairs = |i: usize| {
        requests[i]
            .query_pairs()
            .map(|(k, v)| (k.into_owned(), v.into_owned()))
            .collect::<std::collections::HashMap<_, _>>()
    };
    assert_eq!(pairs(4).get("q").map(String::as_str), Some("Node releases"));
    assert_eq!(pairs(4).get("categories").map(String::as_str), Some("news"));
    assert_eq!(pairs(5).get("q").map(String::as_str), Some("Node"));
    assert_eq!(pairs(6).get("q").map(String::as_str), Some("JS"));
    for index in [5, 6] {
        assert_eq!(
            pairs(index).get("safesearch").map(String::as_str),
            Some("2")
        );
        assert_eq!(
            pairs(index).get("language").map(String::as_str),
            Some("de-DE")
        );
        assert_eq!(pairs(index).get("format").map(String::as_str), Some("json"));
    }
}

#[tokio::test]
async fn initialization_notifications_never_issue_sessions_and_non_json_cannot_initialize() {
    let (_server, client, url) = setup().await;
    for batch in [false, true] {
        let msg = json!({"jsonrpc":"2.0","method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}});
        let body = if batch { json!([msg]) } else { msg };
        let response = client
            .post(&url)
            .bearer_auth("secret")
            .header("accept", "application/json, text/event-stream")
            .json(&body)
            .send()
            .await
            .unwrap();
        assert!(
            !response.headers().contains_key("mcp-session-id"),
            "session issued for initialization notification"
        );
    }
    for body in ["not json", "{\"method\":\"initialize\"}"] {
        let response = client
            .post(&url)
            .bearer_auth("secret")
            .header("accept", "application/json, text/event-stream")
            .header("content-type", "text/plain")
            .body(body)
            .send()
            .await
            .unwrap();
        assert_eq!(response.status(), 415);
        assert!(!response.headers().contains_key("mcp-session-id"));
    }
    let malformed = client
        .post(&url)
        .bearer_auth("secret")
        .header("origin", "http://127.0.0.1:8080")
        .header("accept", "application/json, text/event-stream")
        .header("content-type", "application/json")
        .body("{bad json")
        .send()
        .await
        .unwrap();
    assert_eq!(malformed.status(), 400);
    assert!(!malformed.headers().contains_key("mcp-session-id"));
    assert_eq!(
        malformed.headers()["access-control-allow-origin"],
        "http://127.0.0.1:8080"
    );
    let body: serde_json::Value = malformed.json().await.unwrap();
    assert_eq!(body["error"]["code"], -32700);
    assert!(
        body["error"]["message"]
            .as_str()
            .unwrap()
            .starts_with("Parse error")
    );
}

#[tokio::test]
async fn agent_tool_alias_is_expanded_in_sessionless_mcp_listing() {
    let (_server, client, url) = setup().await;
    let list = client
        .post(format!("{url}?tools=agent_tools"))
        .bearer_auth("secret")
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":1,"method":"tools/list","params":{}}))
        .send()
        .await
        .unwrap();
    assert_eq!(list.status(), 200);
    assert!(!list.headers().contains_key("mcp-session-id"));
    let body: serde_json::Value = list.json().await.unwrap();
    let names: Vec<_> = body["result"]["tools"]
        .as_array()
        .unwrap()
        .iter()
        .map(|tool| tool["name"].as_str().unwrap())
        .collect();
    assert_eq!(names, ["agent_run", "agent_run_status"]);
}

#[tokio::test]
async fn session_requires_auth_and_rejects_reuse_after_deletion() {
    let (_server, client, url) = setup().await;
    let init = json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"fixture","version":"1"}}});
    let created = client
        .post(&url)
        .bearer_auth("secret")
        .header("accept", "application/json, text/event-stream")
        .json(&init)
        .send()
        .await
        .unwrap();
    assert_eq!(created.status(), 200);
    let session = created.headers()["mcp-session-id"]
        .to_str()
        .unwrap()
        .to_owned();
    drop(created);
    let list = json!({"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}});
    let unauthorized = client
        .post(&url)
        .header("mcp-session-id", &session)
        .header("accept", "application/json, text/event-stream")
        .json(&list)
        .send()
        .await
        .unwrap();
    assert_eq!(unauthorized.status(), 401);
    let invalid = client
        .post(&url)
        .bearer_auth("secret")
        .header("mcp-session-id", "unknown-session")
        .header("accept", "application/json, text/event-stream")
        .json(&list)
        .send()
        .await
        .unwrap();
    assert!(!invalid.status().is_success());
    let accepted = client
        .post(&url)
        .bearer_auth("secret")
        .header("mcp-session-id", &session)
        .header("accept", "application/json, text/event-stream")
        .json(&list)
        .send()
        .await
        .unwrap();
    assert_eq!(accepted.status(), 200);
    assert!(accepted.text().await.unwrap().contains("web_search"));
    let deleted = client
        .delete(&url)
        .bearer_auth("secret")
        .header("mcp-session-id", &session)
        .send()
        .await
        .unwrap();
    assert!(deleted.status().is_success(), "{}", deleted.status());
    let expired = client
        .post(&url)
        .bearer_auth("secret")
        .header("mcp-session-id", &session)
        .header("accept", "application/json, text/event-stream")
        .json(&list)
        .send()
        .await
        .unwrap();
    assert!(!expired.status().is_success());
}

#[tokio::test]
async fn initialize_rejects_malformed_client_info_without_issuing_a_session() {
    let (_server, client, url) = setup().await;
    let malformed = json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":"not-an-object"}});
    let response = client
        .post(&url)
        .bearer_auth("secret")
        .header("accept", "application/json, text/event-stream")
        .json(&malformed)
        .send()
        .await
        .unwrap();
    let status = response.status();
    assert!(!response.headers().contains_key("mcp-session-id"));
    let body = response.text().await.unwrap();
    assert!(
        !status.is_success() || body.contains("error"),
        "status {status}: {body}"
    );
}
