use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Write},
    process::{Child, ChildStdin, ChildStdout, Command, Stdio},
};

struct Client {
    child: Child,
    input: ChildStdin,
    output: BufReader<ChildStdout>,
    next: usize,
}
impl Client {
    fn new(tools: &str) -> Self {
        Self::spawn(Some(tools), tools)
    }
    fn spawn(selection: Option<&str>, enabled: &str) -> Self {
        Self::spawn_with_backend(selection, enabled, None)
    }
    fn spawn_with_backend(selection: Option<&str>, enabled: &str, endpoint: Option<&str>) -> Self {
        let mut command = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"));
        if let Some(tools) = selection {
            command.arg(format!("--tools={tools}"));
        }
        if let Some(endpoint) = endpoint {
            command
                .env("MODEL_URL", endpoint)
                .env("SEARXNG_URL", endpoint);
        } else {
            command.env_remove("MODEL_URL").env_remove("SEARXNG_URL");
        }
        let mut child = command
            .env("WEB_TOOLS_ENABLED", enabled)
            .env("WEB_TOOLS_DB", ":memory:")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let input = child.stdin.take().unwrap();
        let output = BufReader::new(child.stdout.take().unwrap());
        let mut client = Self {
            child,
            input,
            output,
            next: 1,
        };
        let init=client.call("initialize",json!({"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"audit","version":"1"}}));
        assert!(init.get("result").is_some(), "{init}");
        writeln!(
            client.input,
            "{}",
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        )
        .unwrap();
        client.input.flush().unwrap();
        client
    }
    fn call(&mut self, method: &str, params: Value) -> Value {
        let id = self.next;
        self.next += 1;
        writeln!(
            self.input,
            "{}",
            json!({"jsonrpc":"2.0","id":id,"method":method,"params":params})
        )
        .unwrap();
        self.input.flush().unwrap();
        let mut line = String::new();
        self.output.read_line(&mut line).unwrap();
        let result: Value = serde_json::from_str(&line).unwrap();
        assert_eq!(result["id"], id);
        result
    }
}
impl Drop for Client {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

#[test]
fn limits_and_unsupported_filters_fail_before_search_dispatch() {
    use zero_web_tools::search_options::SearchOptions;
    for args in [
        json!({"query":" "}),
        json!({"query":"x","numResults":2.5}),
        json!({"query":"x","startPublishedDate":"2025-02-29"}),
        json!({"query":"x","subpages":11}),
        json!({"query":"x","startCrawlDate":"2025-01-01"}),
        json!({"query":"x","includeDomains":["org/../"]}),
        json!({"query":"x","type":"lite","subpages":1}),
        json!({"query":"x","highlightsPerUrl":1}),
        json!({"query":"x","summaryQuery":"no"}),
    ] {
        assert!(
            SearchOptions::parse("web_search_advanced", &args).is_err(),
            "{args}"
        );
    }
}

fn invalid_workflow_cases() -> Vec<(&'static str, Value)> {
    let mut cases = vec![
        (
            "agent_run",
            json!({"query":"x","budget":{"maxCostDollars":1}}),
        ),
        (
            "agent_run",
            json!({"query":"x","dataSources":[{"provider":"private"}]}),
        ),
        ("agent_run", json!({"runId":"wrong"})),
        ("agent_run", json!({"query":"x","previousRunId":"wrong"})),
        ("agent_run", json!({"query":"x","dataSources":[{}]})),
        (
            "agent_run",
            json!({"query":"x","dataSources":[{"provider":""}]}),
        ),
        ("agent_run", json!({"query":"x","effort":"turbo"})),
        (
            "agent_run",
            json!({"query":"x","budget":{"maxDurationSeconds":600.5}}),
        ),
        (
            "agent_run",
            json!({"query":"x","budget":{"maxCostDollars":"5"}}),
        ),
        (
            "deep_search",
            json!({"objective":"x","outputSchema":{"$ref":"https://untrusted.test"}}),
        ),
        ("web_search_advanced", json!({"query":"x","numResults":2.5})),
        ("web_search", json!({"query":"x","type":"lite"})),
        ("web_search", json!({"query":42})),
        ("web_search", json!({"query":true})),
        ("web_search", json!({"query":"x","numResults":"2"})),
        (
            "web_search_advanced",
            json!({"query":"x","enableSummary":"true"}),
        ),
        (
            "web_fetch",
            json!({"urls":["https://docs.test/page"],"maxCharacters":"3000"}),
        ),
    ];
    for kind in [
        Value::Null,
        json!(""),
        json!("FAST"),
        json!(" lite"),
        json!("neural"),
        json!("keyword"),
        json!("deep"),
        json!("deep-lite"),
    ] {
        cases.push(("web_search_advanced", json!({"query":"x","type":kind})));
    }
    for name in ["web_fetch", "crawling"] {
        for urls in [
            json!("https://docs.test/page"),
            json!("[\"https://docs.test/page\"]"),
            json!({"url":"https://docs.test/page"}),
            json!("{\"url\":\"https://docs.test/page\"}"),
        ] {
            cases.push((name, json!({"urls":urls})));
        }
    }
    cases
}

#[test]
fn workflow_rejects_invalid_tool_arguments_before_contacting_providers() {
    let provider = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    provider.set_nonblocking(true).unwrap();
    let endpoint = format!("http://{}/", provider.local_addr().unwrap());
    let mut client = Client::spawn_with_backend(Some("all"), "all", Some(&endpoint));
    for (name, args) in invalid_workflow_cases() {
        let response = client.call("tools/call", json!({"name":name,"arguments":args}));
        assert_eq!(response["result"]["isError"], true, "{name}: {response}");
        assert!(
            response["result"].get("structuredContent").is_none(),
            "{name}: {response}"
        );
    }
    assert_eq!(
        provider.accept().unwrap_err().kind(),
        std::io::ErrorKind::WouldBlock
    );
}

#[test]
fn standalone_crawling_does_not_advertise_disabled_fetch_tool() {
    let mut client = Client::new("crawling");
    let response = client.call("tools/list", json!({}));
    let tools = response["result"]["tools"].as_array().unwrap();
    assert_eq!(tools.len(), 1);
    assert_eq!(tools[0]["name"], "crawling");
    let description = tools[0]["description"].as_str().unwrap_or("");
    assert!(!description.contains("web_fetch"), "{description}");
    assert!(description.contains("Markdown"), "{description}");
}

#[test]
fn default_stdio_exposes_public_tools_prompt_and_selection_catalog() {
    let mut client = Client::spawn(None, "all");
    let listed = client.call("tools/list", json!({}));
    let tools: Vec<_> = listed["result"]["tools"]
        .as_array()
        .unwrap()
        .iter()
        .map(|t| t["name"].as_str().unwrap())
        .collect();
    assert_eq!(tools, ["web_search", "web_fetch"]);
    let prompts = client.call("prompts/list", json!({}));
    let names: Vec<_> = prompts["result"]["prompts"]
        .as_array()
        .unwrap()
        .iter()
        .map(|p| p["name"].as_str().unwrap())
        .collect();
    assert_eq!(names, ["web_search_help"]);
    let help = client.call("prompts/get", json!({"name":"web_search_help"}));
    assert!(
        help.to_string()
            .to_ascii_lowercase()
            .contains("search the web")
    );
    let resources = client.call("resources/list", json!({}));
    assert_eq!(
        resources["result"]["resources"].as_array().unwrap().len(),
        1
    );
    assert_eq!(resources["result"]["resources"][0]["name"], "tools_list");
    let catalog = client.call("resources/read", json!({"uri":"zero://tools/list"}));
    assert_eq!(
        catalog["result"]["contents"][0]["mimeType"],
        "application/json"
    );
    let entries: Value =
        serde_json::from_str(catalog["result"]["contents"][0]["text"].as_str().unwrap()).unwrap();
    let entries = entries.as_array().unwrap();
    let enabled: Vec<_> = entries
        .iter()
        .filter(|e| e["enabled"] == true)
        .map(|e| e["id"].as_str().unwrap())
        .collect();
    assert_eq!(enabled, ["web_search", "web_fetch"]);
    assert!(
        entries
            .iter()
            .any(|e| e["id"] == "web_search_advanced" && e["enabled"] == false)
    );
    assert!(
        entries
            .iter()
            .any(|e| e["id"] == "agent_run" && e["enabled"] == false)
    );
}

#[test]
fn stdio_agent_alias_expands_to_run_and_status_with_agent_resources() {
    let mut client = Client::spawn(Some("agent_tools"), "all");
    let listed = client.call("tools/list", json!({}));
    let names: Vec<_> = listed["result"]["tools"]
        .as_array()
        .unwrap()
        .iter()
        .map(|t| t["name"].as_str().unwrap())
        .collect();
    assert_eq!(names, ["agent_run", "agent_run_status"]);
    let prompts = client.call("prompts/list", json!({}));
    assert!(prompts.to_string().contains("agent_research_help"));
    let resources = client.call("resources/list", json!({}));
    assert!(resources.to_string().contains("agent_research_guide"));
    assert!(resources.to_string().contains("agent_schema_templates"));
    let selected = client.call(
        "tools/call",
        json!({"name":"web_search","arguments":{"query":"not selected"}}),
    );
    assert!(selected.get("error").is_some(), "{selected}");
}

#[test]
fn explicit_stdio_selection_registers_only_requested_tools() {
    let mut client = Client::spawn(Some("web_search_advanced,crawling"), "all");
    let listed = client.call("tools/list", json!({}));
    let names: Vec<_> = listed["result"]["tools"]
        .as_array()
        .unwrap()
        .iter()
        .map(|t| t["name"].as_str().unwrap())
        .collect();
    assert_eq!(names, ["web_search_advanced", "crawling"]);
}

#[test]
fn stdio_nonfinite_json_returns_correlated_error_and_later_ping_survives() {
    use std::{net::TcpListener, sync::mpsc, time::Duration};
    let provider = TcpListener::bind("127.0.0.1:0").unwrap();
    provider.set_nonblocking(true).unwrap();
    let endpoint = format!("http://{}/", provider.local_addr().unwrap());
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("MODEL_URL", &endpoint)
        .env("SEARXNG_URL", &endpoint)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let output = child.stdout.take().unwrap();
    let (sender, received) = mpsc::channel();
    let reader = std::thread::spawn(move || {
        for line in BufReader::new(output).lines() {
            if sender.send(line).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"audit","version":"1"}}})).unwrap();
    input.flush().unwrap();
    let init: Value = serde_json::from_str(
        &received
            .recv_timeout(Duration::from_secs(2))
            .unwrap()
            .unwrap(),
    )
    .unwrap();
    assert_eq!(init["id"], 1);
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    writeln!(input, "{}", r#"{"jsonrpc":"2.0","id":100,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"test","input":{"data":[{"score":1e400}]}}}}"#).unwrap();
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","id":101,"method":"ping"})
    )
    .unwrap();
    input.flush().unwrap();
    let responses: Vec<Value> = (0..2)
        .map(|_| {
            serde_json::from_str(
                &received
                    .recv_timeout(Duration::from_secs(2))
                    .unwrap()
                    .unwrap(),
            )
            .unwrap()
        })
        .collect();
    let invalid = responses
        .iter()
        .find(|response| response["id"] == 100)
        .unwrap();
    assert_eq!(invalid["error"]["code"], -32602, "{invalid}");
    assert!(
        invalid["error"]["message"]
            .as_str()
            .unwrap()
            .contains("finite"),
        "{invalid}"
    );
    assert!(!invalid.to_string().contains("1e400"));
    assert!(
        responses
            .iter()
            .any(|response| response["id"] == 101 && response.get("result").is_some())
    );
    assert!(
        received.recv_timeout(Duration::from_millis(150)).is_err(),
        "unexpected additional response"
    );
    assert_eq!(
        provider.accept().unwrap_err().kind(),
        std::io::ErrorKind::WouldBlock
    );
    assert!(child.try_wait().unwrap().is_none());
    drop(input);
    let _ = child.kill();
    child.wait().unwrap();
    reader.join().unwrap();
}

#[cfg(feature = "http")]
#[tokio::test]
async fn http_nonfinite_json_is_rejected_without_dispatch_and_server_survives() {
    use std::{net::TcpListener, time::Duration};
    let provider = TcpListener::bind("127.0.0.1:0").unwrap();
    provider.set_nonblocking(true).unwrap();
    let endpoint = format!("http://{}/", provider.local_addr().unwrap());
    let port = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = port.local_addr().unwrap();
    drop(port);
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_PORT", address.port().to_string())
        .env("MODEL_URL", &endpoint)
        .env("SEARXNG_URL", &endpoint)
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(2))
        .build()
        .unwrap();
    let url = format!("http://{address}/mcp?tools=agent_tools");
    for _ in 0..50 {
        if client.get(&url).send().await.is_ok() {
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    let request = r#"{"jsonrpc":"2.0","id":100,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"test","input":{"data":[{"score":1e400}]}}}}"#;
    let response = client
        .post(&url)
        .header("content-type", "application/json")
        .header("accept", "application/json, text/event-stream")
        .body(request)
        .send()
        .await
        .unwrap();
    let status = response.status();
    let body = response.text().await.unwrap();
    assert_eq!(status, 400, "{body}");
    let error: Value = serde_json::from_str(&body).unwrap();
    assert_eq!(error["error"]["code"], -32700);
    assert!(
        error["error"]["message"]
            .as_str()
            .unwrap()
            .contains("number out of range")
    );
    assert!(!body.contains("MODEL_URL"));
    let ping = client
        .post(&url)
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":101,"method":"tools/list"}))
        .send()
        .await
        .unwrap();
    assert_eq!(ping.status(), 200);
    assert!(ping.text().await.unwrap().contains("agent_run"));
    assert_eq!(
        provider.accept().unwrap_err().kind(),
        std::io::ErrorKind::WouldBlock
    );
    assert!(child.try_wait().unwrap().is_none());
    child.kill().unwrap();
    child.wait().unwrap();
}

#[cfg(feature = "http")]
#[tokio::test]
async fn failed_http_bind_releases_the_research_database() {
    use std::{net::TcpListener, time::Duration};
    let occupied = TcpListener::bind("127.0.0.1:0").unwrap();
    let port = occupied.local_addr().unwrap().port();
    let path =
        std::env::temp_dir().join(format!("zero-bind-audit-{}.sqlite3", uuid::Uuid::new_v4()));
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_ENABLED", "all")
        .env("WEB_TOOLS_DB", &path)
        .env("WEB_TOOLS_PORT", port.to_string())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let deadline = tokio::time::Instant::now() + Duration::from_secs(3);
    let status = loop {
        if let Some(status) = child.try_wait().unwrap() {
            break status;
        }
        if tokio::time::Instant::now() >= deadline {
            let _ = child.kill();
            let _ = child.wait();
            panic!("server did not stop after failing to bind");
        }
        tokio::time::sleep(Duration::from_millis(10)).await;
    };
    assert!(!status.success());
    let reopened = zero_web_tools::jobs::Jobs::open(path.to_str().unwrap()).unwrap();
    reopened.close().unwrap();
    drop(reopened);
    std::fs::remove_file(path).unwrap();
}

#[cfg(feature = "http")]
#[tokio::test]
async fn status_only_http_selection_can_follow_same_running_job() {
    use std::{net::TcpListener, time::Duration};
    use tokio::{io::AsyncReadExt, net::TcpListener as AsyncListener, sync::oneshot};
    let provider = AsyncListener::bind("127.0.0.1:0").await.unwrap();
    let backend = provider.local_addr().unwrap();
    let (observed, started) = oneshot::channel();
    let pending = tokio::spawn(async move {
        let (mut socket, _) = provider.accept().await.unwrap();
        let mut bytes = [0; 4096];
        let _ = socket.read(&mut bytes).await.unwrap();
        observed.send(()).unwrap();
        std::future::pending::<()>().await;
    });
    let reservation = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = reservation.local_addr().unwrap();
    drop(reservation);
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_ENABLED", "all")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_PORT", address.port().to_string())
        .env("MODEL_URL", format!("http://{backend}/model"))
        .env("SEARXNG_URL", format!("http://{backend}/search"))
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(2))
        .build()
        .unwrap();
    let base = format!("http://{address}/mcp");
    for _ in 0..50 {
        if client.get(&base).send().await.is_ok() {
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    let start=client.post(format!("{base}?tools=deep_researcher_start"))
        .header("accept","application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"deep_researcher_start","arguments":{"instructions":"research"}}}))
        .send().await.unwrap();
    let start: Value = start.json().await.unwrap();
    let state: Value =
        serde_json::from_str(start["result"]["content"][0]["text"].as_str().unwrap()).unwrap();
    let id = state["researchId"].as_str().unwrap();
    tokio::time::timeout(Duration::from_secs(2), started)
        .await
        .unwrap()
        .unwrap();
    let selected = format!("{base}?tools=agent_run_status");
    let listed = client
        .post(&selected)
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":2,"method":"tools/list"}))
        .send()
        .await
        .unwrap()
        .json::<Value>()
        .await
        .unwrap();
    let tools = listed["result"]["tools"].as_array().unwrap();
    assert_eq!(tools.len(), 1);
    assert_eq!(tools[0]["name"], "agent_run_status");
    let status=client.post(&selected).header("accept","application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"agent_run_status","arguments":{"runId":id}}}))
        .send().await.unwrap().json::<Value>().await.unwrap();
    let state = &status["result"]["structuredContent"];
    assert_eq!(state["id"], id);
    assert_eq!(state["status"], "running");
    let guidance = state["message"].as_str().unwrap();
    assert!(guidance.contains("runId"), "{guidance}");
    assert!(!guidance.contains("agent_run"), "{guidance}");
    pending.abort();
    child.kill().unwrap();
    child.wait().unwrap();
}

#[cfg(feature = "http")]
#[tokio::test]
async fn http_auth_origin_and_invalid_requests_fail_without_leaking_inputs() {
    use std::{net::TcpListener, time::Duration};
    let reservation = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = reservation.local_addr().unwrap();
    drop(reservation);
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_ENABLED", "all")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_PORT", address.port().to_string())
        .env("WEB_TOOLS_TOKEN", "secret")
        .env("WEB_TOOLS_ORIGIN", "http://localhost:8080")
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(2))
        .build()
        .unwrap();
    let url = format!("http://{address}/mcp?tools=all");
    for _ in 0..50 {
        if client.get(&url).send().await.is_ok() {
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    let challenge = client
        .post(&url)
        .header("origin", "http://localhost:8080")
        .send()
        .await
        .unwrap();
    assert_eq!(challenge.status(), 401);
    assert_eq!(
        challenge.headers().get("www-authenticate").unwrap(),
        "Bearer"
    );
    assert_eq!(
        challenge
            .headers()
            .get("access-control-allow-origin")
            .unwrap(),
        "http://localhost:8080"
    );
    for (token, status) in [("wrong", 401), ("secret", 415)] {
        let response = client
            .post(&url)
            .header("origin", "http://localhost:8080")
            .bearer_auth(token)
            .header("content-type", "text/plain")
            .header("accept", "application/json, text/event-stream")
            .body("not json")
            .send()
            .await
            .unwrap();
        assert_eq!(response.status(), status);
        assert_eq!(
            response
                .headers()
                .get("access-control-allow-origin")
                .unwrap(),
            "http://localhost:8080"
        );
        assert!(response.headers().get("mcp-session-id").is_none());
        let body = response.text().await.unwrap();
        for secret in ["wrong", "secret", "not json"] {
            assert!(!body.contains(secret), "{body}");
        }
    }
    let response = client
        .post(&url)
        .header("origin", "http://localhost:8080")
        .bearer_auth("secret")
        .header("content-type", "application/json")
        .header("accept", "application/json, text/event-stream")
        .body("{")
        .send()
        .await
        .unwrap();
    assert_eq!(response.status(), 400);
    assert_eq!(
        response
            .headers()
            .get("access-control-allow-origin")
            .unwrap(),
        "http://localhost:8080"
    );
    let denied = client
        .request(reqwest::Method::OPTIONS, &url)
        .header("origin", "https://other.org")
        .send()
        .await
        .unwrap();
    assert_eq!(denied.status(), 403);
    let allowed = client
        .request(reqwest::Method::OPTIONS, &url)
        .header("origin", "http://localhost:8080")
        .send()
        .await
        .unwrap();
    assert_eq!(allowed.status(), 204);
    assert!(
        allowed
            .headers()
            .get("access-control-expose-headers")
            .unwrap()
            .to_str()
            .unwrap()
            .to_ascii_lowercase()
            .contains("mcp-session-id")
    );
    for (selection, expected) in [("agent_tools", 200), ("invalid", 400)] {
        let response = client
            .post(format!("http://{address}/mcp?tools={selection}"))
            .header("origin", "http://localhost:8080")
            .bearer_auth("secret")
            .header("accept", "application/json, text/event-stream")
            .json(&json!({"jsonrpc":"2.0","id":2,"method":"tools/list"}))
            .send()
            .await
            .unwrap();
        assert_eq!(response.status(), expected);
        assert_eq!(
            response
                .headers()
                .get("access-control-allow-origin")
                .unwrap(),
            "http://localhost:8080"
        );
        assert!(response.headers().get("mcp-session-id").is_none());
    }
    child.kill().unwrap();
    child.wait().unwrap();
}

#[test]
fn all_tools_have_typed_input_fields_and_reject_empty_calls() {
    let mut client = Client::new("all");
    let listed = client.call("tools/list", json!({}));
    let tools = listed["result"]["tools"].as_array().unwrap();
    assert_eq!(tools.len(), 13);
    for tool in tools {
        let name = tool["name"].as_str().unwrap();
        let creates_job = ["agent_run", "deep_researcher_start"].contains(&name);
        let local_lookup = ["agent_run_status", "deep_researcher_check"].contains(&name);
        assert_eq!(
            tool["annotations"],
            json!({
                "readOnlyHint":!creates_job,"destructiveHint":false,
                "idempotentHint":!creates_job && name != "deep_search","openWorldHint":!local_lookup
            }),
            "{name}"
        );
        let properties = tool["inputSchema"]["properties"].as_object().unwrap();
        assert!(!properties.is_empty(), "{name}");
        for (field, definition) in properties {
            assert!(
                definition["type"].is_string(),
                "{name}.{field}: {definition}"
            );
        }
        let response = client.call("tools/call", json!({"name":name,"arguments":{}}));
        assert_eq!(response["result"]["isError"], true, "{name}: {response}");
    }
    let missing = client.call("tools/call", json!({"name":"missing","arguments":{}}));
    assert!(missing.get("error").is_some(), "{missing}");
    let bad = client.call(
        "tools/call",
        json!({"name":"web_fetch","arguments":{"urls":["http://127.1"]}}),
    );
    assert_eq!(bad["result"]["isError"], true, "{bad}");
    let unconfigured = client.call(
        "tools/call",
        json!({"name":"web_search","arguments":{"query":"node"}}),
    );
    assert!(
        unconfigured.to_string().contains("SEARXNG"),
        "{unconfigured}"
    );

    let prompts = client.call("prompts/list", json!({}));
    let mut names: Vec<_> = prompts["result"]["prompts"]
        .as_array()
        .unwrap()
        .iter()
        .map(|p| p["name"].as_str().unwrap())
        .collect();
    names.sort();
    assert_eq!(names, ["agent_research_help", "web_search_help"]);
    let help = client.call("prompts/get", json!({"name":"web_search_help"}));
    assert!(
        help.to_string()
            .to_ascii_lowercase()
            .contains("search the web"),
        "{help}"
    );
    let generic = client.call("prompts/get", json!({"name":"agent_research_help"}));
    assert!(
        generic
            .to_string()
            .to_ascii_lowercase()
            .contains("research objective"),
        "{generic}"
    );
    let specific = client.call(
        "prompts/get",
        json!({"name":"agent_research_help","arguments":{"task":"Compare languages"}}),
    );
    assert!(
        specific.to_string().contains("Compare languages"),
        "{specific}"
    );
    assert_eq!(
        specific["result"]["messages"][1]["content"]["type"],
        "resource"
    );

    let resources = client.call("resources/list", json!({}));
    let mut resource_names: Vec<_> = resources["result"]["resources"]
        .as_array()
        .unwrap()
        .iter()
        .map(|r| r["name"].as_str().unwrap())
        .collect();
    resource_names.sort();
    assert_eq!(
        resource_names,
        [
            "agent_research_guide",
            "agent_schema_templates",
            "tools_list"
        ]
    );
    let guide = client.call("resources/read", json!({"uri":"zero://agent/skill"}));
    assert_eq!(guide["result"]["contents"][0]["mimeType"], "text/markdown");
    assert!(guide.to_string().contains("agent_run_status"));
    let templates = client.call(
        "resources/read",
        json!({"uri":"zero://agent/schema-templates"}),
    );
    assert_eq!(
        templates["result"]["contents"][0]["mimeType"],
        "application/json"
    );
    let schemas: Value =
        serde_json::from_str(templates["result"]["contents"][0]["text"].as_str().unwrap()).unwrap();
    let schemas = schemas.as_object().unwrap();
    assert!(schemas.len() >= 2);
    for schema in schemas.values() {
        assert!(
            zero_web_tools::validation::validate_output_schema(schema).is_ok(),
            "{schema}"
        );
    }
}

#[cfg(feature = "http")]
#[tokio::test]
async fn http_session_discovery_matches_stdio_contract_and_rejects_bad_calls() {
    use std::{net::TcpListener, time::Duration};
    struct Server(Child);
    impl Drop for Server {
        fn drop(&mut self) {
            let _ = self.0.kill();
            let _ = self.0.wait();
        }
    }
    async fn call(
        client: &reqwest::Client,
        url: &str,
        session: &str,
        id: u64,
        method: &str,
        params: Value,
    ) -> Value {
        let response = client
            .post(url)
            .bearer_auth("secret")
            .header("mcp-session-id", session)
            .header("accept", "application/json, text/event-stream")
            .json(&json!({"jsonrpc":"2.0","id":id,"method":method,"params":params}))
            .send()
            .await
            .unwrap();
        assert!(
            response.status().is_success(),
            "{method}: {}",
            response.status()
        );
        let body = response.text().await.unwrap();
        let json = body
            .lines()
            .filter_map(|line| line.strip_prefix("data: "))
            .find(|line| !line.is_empty())
            .unwrap_or(&body);
        let value: Value =
            serde_json::from_str(json).unwrap_or_else(|e| panic!("{method}: {e}: {body}"));
        assert_eq!(value["id"], id);
        value
    }
    let reservation = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = reservation.local_addr().unwrap();
    drop(reservation);
    let _server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_ENABLED", "all")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_PORT", address.port().to_string())
            .env("WEB_TOOLS_TOKEN", "secret")
            .env_remove("MODEL_URL")
            .env_remove("SEARXNG_URL")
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
    let url = format!("http://{address}/mcp?tools=all");
    let mut ready = false;
    for _ in 0..100 {
        if client.get(&url).send().await.is_ok() {
            ready = true;
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    assert!(ready, "HTTP server did not start");
    let init = client.post(&url).bearer_auth("secret").header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"audit","version":"1"}}}))
        .send().await.unwrap();
    assert!(init.status().is_success());
    let session = init
        .headers()
        .get("mcp-session-id")
        .unwrap()
        .to_str()
        .unwrap()
        .to_owned();
    init.bytes().await.unwrap();
    let initialized = client
        .post(&url)
        .bearer_auth("secret")
        .header("mcp-session-id", &session)
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","method":"notifications/initialized"}))
        .send()
        .await
        .unwrap();
    assert!(initialized.status().is_success());

    let mut stdio = Client::new("all");
    let expected = stdio.call("tools/list", json!({}));
    let actual = call(&client, &url, &session, 2, "tools/list", json!({})).await;
    let mut expected = expected["result"]["tools"].as_array().unwrap().clone();
    let mut actual = actual["result"]["tools"].as_array().unwrap().clone();
    expected.sort_by(|a, b| a["name"].as_str().cmp(&b["name"].as_str()));
    actual.sort_by(|a, b| a["name"].as_str().cmp(&b["name"].as_str()));
    assert_eq!(
        actual, expected,
        "HTTP must expose identical schemas, annotations, descriptions and output schemas"
    );
    assert_eq!(actual.len(), 13);
    let agent = actual
        .iter()
        .find(|tool| tool["name"] == "agent_run")
        .unwrap();
    let description = agent["description"].as_str().unwrap().to_ascii_lowercase();
    let interrupted = description
        .find("interrupt")
        .expect("agent_run must explain interrupted waits");
    assert!(
        description[interrupted..].contains("continues"),
        "{description}"
    );
    for (index, tool) in actual.iter().enumerate() {
        let name = tool["name"].as_str().unwrap();
        let reply = call(
            &client,
            &url,
            &session,
            index as u64 + 10,
            "tools/call",
            json!({"name":name,"arguments":{}}),
        )
        .await;
        assert_eq!(reply["result"]["isError"], true, "{name}: {reply}");
    }
    for (index, (name, args)) in invalid_workflow_cases().into_iter().enumerate() {
        let reply = call(
            &client,
            &url,
            &session,
            100 + index as u64,
            "tools/call",
            json!({"name":name,"arguments":args}),
        )
        .await;
        assert_eq!(reply["result"]["isError"], true, "{name}: {reply}");
        assert!(
            reply["result"].get("structuredContent").is_none(),
            "{name}: {reply}"
        );
    }
    let mut prompt_resource = None;
    let mut guide_resource = None;
    for (index, (method, params)) in [
        ("prompts/list", json!({})),
        ("prompts/get", json!({"name":"web_search_help"})),
        ("prompts/get", json!({"name":"agent_research_help"})),
        (
            "prompts/get",
            json!({"name":"agent_research_help","arguments":{"task":"Compare languages"}}),
        ),
        ("resources/list", json!({})),
        ("resources/read", json!({"uri":"zero://agent/skill"})),
        (
            "resources/read",
            json!({"uri":"zero://agent/schema-templates"}),
        ),
    ]
    .into_iter()
    .enumerate()
    {
        let expected = stdio.call(method, params.clone());
        let actual = call(&client, &url, &session, 40 + index as u64, method, params).await;
        assert_eq!(actual["result"], expected["result"], "{method}");
        if index == 3 {
            prompt_resource = Some(actual["result"]["messages"][1]["content"]["resource"].clone());
        }
        if index == 5 {
            guide_resource = Some(actual["result"]["contents"][0].clone());
        }
    }
    assert_eq!(prompt_resource.unwrap(), guide_resource.unwrap());
    let missing = call(
        &client,
        &url,
        &session,
        60,
        "tools/call",
        json!({"name":"missing","arguments":{}}),
    )
    .await;
    assert!(missing.get("error").is_some(), "{missing}");
    let bad = call(
        &client,
        &url,
        &session,
        61,
        "tools/call",
        json!({"name":"web_fetch","arguments":{"urls":["http://127.1"]}}),
    )
    .await;
    assert_eq!(bad["result"]["isError"], true, "{bad}");
    let unconfigured = call(
        &client,
        &url,
        &session,
        62,
        "tools/call",
        json!({"name":"web_search","arguments":{"query":"node"}}),
    )
    .await;
    assert!(
        unconfigured.to_string().contains("SEARXNG"),
        "{unconfigured}"
    );
}

#[cfg(feature = "http")]
#[tokio::test]
async fn http_workflow_keeps_client_credentials_out_of_backend_requests() {
    use std::{net::TcpListener, time::Duration};
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener as AsyncListener,
    };
    struct Server(Child);
    impl Drop for Server {
        fn drop(&mut self) {
            let _ = self.0.kill();
            let _ = self.0.wait();
        }
    }
    let provider = AsyncListener::bind("127.0.0.1:0").await.unwrap();
    let backend = provider.local_addr().unwrap();
    let backend_task = tokio::spawn(async move {
        let mut observed = Vec::new();
        for _ in 0..4 {
            let (mut socket, _) = tokio::time::timeout(Duration::from_secs(10), provider.accept())
                .await
                .unwrap()
                .unwrap();
            let mut request = Vec::new();
            let mut buffer = [0; 4096];
            let (header_end, length) = loop {
                let count = socket.read(&mut buffer).await.unwrap();
                assert!(count > 0);
                request.extend_from_slice(&buffer[..count]);
                if let Some(position) = request.windows(4).position(|w| w == b"\r\n\r\n") {
                    let headers =
                        String::from_utf8_lossy(&request[..position]).to_ascii_lowercase();
                    let length = headers
                        .lines()
                        .find_map(|line| line.strip_prefix("content-length:"))
                        .and_then(|v| v.trim().parse::<usize>().ok())
                        .unwrap_or(0);
                    break (position + 4, length);
                }
            };
            while request.len() < header_end + length {
                let count = socket.read(&mut buffer).await.unwrap();
                assert!(count > 0);
                request.extend_from_slice(&buffer[..count]);
            }
            let headers = String::from_utf8_lossy(&request[..header_end]).to_ascii_lowercase();
            let first_line = headers.lines().next().unwrap();
            assert!(!headers.contains("cookie:"), "{headers}");
            assert!(!headers.contains("mcp-fixture"), "{headers}");
            let is_search = first_line.starts_with("get /search?");
            if is_search {
                assert!(!headers.contains("authorization:"), "{headers}");
            } else {
                assert!(first_line.starts_with("post /model"), "{headers}");
                assert!(
                    headers.contains("authorization: bearer model-fixture"),
                    "{headers}"
                );
            }
            observed.push(if is_search { "search" } else { "model" });
            let body = if is_search {
                json!({"results":[{"url":"https://example.invalid/evidence","title":"Evidence","content":"Local evidence"}]}).to_string()
            } else {
                let model_request: Value =
                    serde_json::from_slice(&request[header_end..header_end + length]).unwrap();
                let instruction = model_request["messages"][0]["content"].as_str().unwrap();
                let content = if instruction.contains("queries") {
                    json!({"queries":["topic"]})
                } else {
                    json!({"text":"Finding [1]","sourceIds":[1]})
                };
                json!({"choices":[{"message":{"content":content.to_string()}}]}).to_string()
            };
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
        observed
    });
    let reservation = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = reservation.local_addr().unwrap();
    drop(reservation);
    let _server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_ENABLED", "all")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_PORT", address.port().to_string())
            .env("WEB_TOOLS_TOKEN", "mcp-fixture")
            .env("MODEL_URL", format!("http://{backend}/model"))
            .env("MODEL_KEY", "model-fixture")
            .env("SEARXNG_URL", format!("http://{backend}/search"))
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(15))
        .build()
        .unwrap();
    let url = format!("http://{address}/mcp?tools=all");
    let mut ready = false;
    for _ in 0..100 {
        if client.get(&url).send().await.is_ok() {
            ready = true;
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    assert!(ready);
    for (id, name, args) in [
        (1, "web_search", json!({"query":"topic"})),
        (2, "agent_run", json!({"query":"topic"})),
    ] {
        let response = client.post(&url).bearer_auth("mcp-fixture").header("cookie", "local=fixture")
            .header("accept", "application/json, text/event-stream")
            .json(&json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":name,"arguments":args}}))
            .send().await.unwrap();
        assert!(
            response.status().is_success(),
            "{name}: {}",
            response.status()
        );
        let value: Value = response.json().await.unwrap();
        assert_ne!(value["result"]["isError"], true, "{name}: {value}");
        assert!(
            !value.to_string().contains("model-fixture")
                && !value.to_string().contains("mcp-fixture")
        );
        if name == "agent_run" {
            assert_eq!(
                value["result"]["structuredContent"]["status"], "completed",
                "{value}"
            );
            assert_eq!(
                value["result"]["structuredContent"]["output"]["text"],
                "Finding [1]"
            );
        } else {
            assert!(value.to_string().contains("Local evidence"), "{value}");
        }
    }
    let observed = backend_task.await.unwrap();
    assert_eq!(observed, ["search", "model", "search", "model"]);
}

#[cfg(feature = "http")]
#[tokio::test]
async fn http_workflow_keeps_provider_failures_safe_and_retained() {
    use std::{net::TcpListener, time::Duration};
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener as AsyncListener,
    };
    struct Server(Child);
    impl Drop for Server {
        fn drop(&mut self) {
            let _ = self.0.kill();
            let _ = self.0.wait();
        }
    }
    async fn call(client: &reqwest::Client, url: &str, id: u64, name: &str, args: Value) -> Value {
        client.post(url).header("accept", "application/json, text/event-stream")
            .json(&json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":name,"arguments":args}}))
            .send().await.unwrap().json().await.unwrap()
    }
    let provider = AsyncListener::bind("127.0.0.1:0").await.unwrap();
    let backend = provider.local_addr().unwrap();
    let backend_task = tokio::spawn(async move {
        for step in 0..6 {
            let (mut socket, _) = tokio::time::timeout(Duration::from_secs(8), provider.accept())
                .await
                .unwrap()
                .unwrap();
            let mut input = [0; 8192];
            let count = socket.read(&mut input).await.unwrap();
            let request = String::from_utf8_lossy(&input[..count]);
            let (status, extra, body) = match step {
                0 => {
                    assert!(request.starts_with("GET /search?q=empty"), "{request}");
                    ("200 OK", "", json!({"results":[]}).to_string())
                }
                1 => {
                    assert!(request.starts_with("GET /search?q=limited"), "{request}");
                    (
                        "429 Too Many Requests",
                        "Retry-After: 5\r\n",
                        "private provider body".into(),
                    )
                }
                2 => {
                    assert!(
                        request.starts_with("GET /search?q=unavailable"),
                        "{request}"
                    );
                    ("200 OK", "", json!({"results":[],"unresponsive_engines":[["private engine", "timeout"]]}).to_string())
                }
                3 => {
                    assert!(request.starts_with("GET /search?q=filtered"), "{request}");
                    ("200 OK", "", json!({"results":[{"url":"https://outside.test/"}],"unresponsive_engines":[["private engine", "timeout"]]}).to_string())
                }
                4 => {
                    assert!(request.starts_with("POST /model"), "{request}");
                    ("402 Payment Required", "", "private model account".into())
                }
                _ => {
                    assert!(request.starts_with("POST /model"), "{request}");
                    (
                        "503 Service Unavailable",
                        "",
                        "private model account".into(),
                    )
                }
            };
            socket.write_all(format!("HTTP/1.1 {status}\r\nContent-Type: application/json\r\n{extra}Content-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
        assert!(
            tokio::time::timeout(Duration::from_millis(100), provider.accept())
                .await
                .is_err(),
            "polling or model failure replayed a provider request"
        );
    });
    let reservation = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = reservation.local_addr().unwrap();
    drop(reservation);
    let _server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_ENABLED", "all")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_PORT", address.port().to_string())
            .env("MODEL_URL", format!("http://{backend}/model"))
            .env("MODEL_KEY", "model-fixture")
            .env("SEARXNG_URL", format!("http://{backend}/search"))
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let client = reqwest::Client::builder()
        .no_proxy()
        .timeout(Duration::from_secs(15))
        .build()
        .unwrap();
    let url = format!("http://{address}/mcp?tools=all");
    let mut ready = false;
    for _ in 0..100 {
        if client.get(&url).send().await.is_ok() {
            ready = true;
            break;
        }
        tokio::time::sleep(Duration::from_millis(20)).await;
    }
    assert!(ready);
    let empty = call(&client, &url, 1, "web_search", json!({"query":"empty"})).await;
    assert_eq!(
        empty["result"]["content"][0]["text"],
        "No search results found."
    );
    for (id, name, args, expected) in [
        (2, "web_search", json!({"query":"limited"}), "HTTP 429"),
        (
            3,
            "web_search",
            json!({"query":"unavailable"}),
            "engines were unavailable",
        ),
        (
            4,
            "web_search_advanced",
            json!({"query":"filtered","type":"lite","includeDomains":["docs.test"]}),
            "engines were unavailable",
        ),
    ] {
        let reply = call(&client, &url, id, name, args).await;
        assert_eq!(reply["result"]["isError"], true, "{reply}");
        let output = reply.to_string();
        assert!(output.contains(expected), "{output}");
        assert!(
            !output.contains("private") && !output.contains("outside.test"),
            "{output}"
        );
        if id == 2 {
            assert!(output.contains("5 seconds"), "{output}");
        }
    }
    for (id, code) in [(5, 402), (7, 503)] {
        let reply = call(
            &client,
            &url,
            id,
            "agent_run",
            json!({"query":"private objective"}),
        )
        .await;
        assert_eq!(reply["result"]["isError"], true, "{reply}");
        let state = reply["result"]["structuredContent"].clone();
        assert_eq!(state["status"], "failed", "{reply}");
        let id_text = state["id"].as_str().unwrap();
        assert!(
            state.to_string().contains(&format!("HTTP {code}")),
            "{state}"
        );
        assert!(
            !state.to_string().contains("private") && !state.to_string().contains("model-fixture"),
            "{state}"
        );
        let polled = call(&client, &url, id + 1, "agent_run", json!({"runId":id_text})).await;
        assert_eq!(polled["result"]["structuredContent"], state, "{polled}");
    }
    backend_task.await.unwrap();
}

mod retained_depth {
    use super::*;
    use std::{path::PathBuf, time::Duration};
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
        sync::mpsc,
    };

    fn database() -> PathBuf {
        std::env::temp_dir().join(format!("zero-depth-{}.sqlite3", uuid::Uuid::new_v4()))
    }
    fn remove_database(path: &std::path::Path) {
        let _ = std::fs::remove_file(path);
        let _ = std::fs::remove_file(format!("{}-journal", path.display()));
        let _ = std::fs::remove_file(format!("{}-wal", path.display()));
        let _ = std::fs::remove_file(format!("{}-shm", path.display()));
    }
    async fn provider() -> (String, tokio::task::JoinHandle<()>) {
        let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let endpoint = format!("http://{}", listener.local_addr().unwrap());
        let task = tokio::spawn(async move {
            for arrays in [119, 120] {
                for step in 0..3 {
                    let (mut socket, _) =
                        tokio::time::timeout(Duration::from_secs(10), listener.accept())
                            .await
                            .unwrap()
                            .unwrap();
                    let mut request = [0; 8192];
                    let count = socket.read(&mut request).await.unwrap();
                    let request = String::from_utf8_lossy(&request[..count]);
                    let body = if step == 1 {
                        assert!(request.starts_with("GET /search?"), "{request}");
                        json!({"results":[{"url":"https://example.invalid/evidence","title":"Evidence","content":"Local evidence"}]}).to_string()
                    } else {
                        assert!(request.starts_with("POST /model"), "{request}");
                        let content = if step == 0 {
                            json!({"queries":["topic"]}).to_string()
                        } else {
                            format!(
                                "{{\"text\":\"Finding [1]\",\"sourceIds\":[1],\"structured\":{}42{}}}",
                                "[".repeat(arrays),
                                "]".repeat(arrays)
                            )
                        };
                        json!({"choices":[{"message":{"content":content}}]}).to_string()
                    };
                    socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
                }
            }
        });
        (endpoint, task)
    }
    fn check_state(reply: &Value, accepted: bool) -> String {
        let result = &reply["result"];
        let state = &result["structuredContent"];
        let id = state["id"].as_str().expect("retained result has a run ID");
        let text = result["content"][0]["text"].as_str().unwrap();
        let text_state: Value =
            serde_json::from_str(text).expect("text response is valid JSON at the supported depth");
        assert_eq!(&text_state, state, "text and structured MCP outputs differ");
        if accepted {
            assert_ne!(result["isError"], true, "{reply}");
            assert_eq!(state["status"], "completed", "{reply}");
            let mut value = &state["output"]["structured"];
            for _ in 0..119 {
                value = &value.as_array().unwrap()[0];
            }
            assert_eq!(*value, json!(42));
        } else {
            assert_eq!(result["isError"], true, "{reply}");
            assert_eq!(state["status"], "failed", "{reply}");
            assert_eq!(state["outputReady"], false, "{reply}");
            assert!(
                state["error"]["message"]
                    .as_str()
                    .unwrap()
                    .contains("depth"),
                "{reply}"
            );
        }
        id.to_owned()
    }
    struct StdioClient {
        child: Child,
        input: ChildStdin,
        output: mpsc::UnboundedReceiver<String>,
        next: u64,
    }
    impl StdioClient {
        async fn spawn(path: &std::path::Path, endpoint: &str) -> Self {
            let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
                .arg("--tools=agent_tools")
                .env("WEB_TOOLS_ENABLED", "all")
                .env("WEB_TOOLS_DB", path)
                .env("MODEL_URL", format!("{endpoint}/model"))
                .env("SEARXNG_URL", format!("{endpoint}/search"))
                .stdin(Stdio::piped())
                .stdout(Stdio::piped())
                .stderr(Stdio::null())
                .spawn()
                .unwrap();
            let input = child.stdin.take().unwrap();
            let stdout = child.stdout.take().unwrap();
            let (send, output) = mpsc::unbounded_channel();
            std::thread::spawn(move || {
                for line in BufReader::new(stdout).lines() {
                    if send.send(line.unwrap()).is_err() {
                        break;
                    }
                }
            });
            let mut client = Self {
                child,
                input,
                output,
                next: 1,
            };
            let init = client.call("initialize", json!({"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"depth","version":"1"}})).await;
            assert!(init.get("result").is_some());
            writeln!(
                client.input,
                "{}",
                json!({"jsonrpc":"2.0","method":"notifications/initialized"})
            )
            .unwrap();
            client.input.flush().unwrap();
            client
        }
        async fn call(&mut self, method: &str, params: Value) -> Value {
            let id = self.next;
            self.next += 1;
            writeln!(
                self.input,
                "{}",
                json!({"jsonrpc":"2.0","id":id,"method":method,"params":params})
            )
            .unwrap();
            self.input.flush().unwrap();
            let line = tokio::time::timeout(Duration::from_secs(20), self.output.recv())
                .await
                .expect("MCP reply timed out")
                .expect("MCP stdout closed");
            let value: Value =
                serde_json::from_str(&line).expect("MCP response envelope is decodable");
            assert_eq!(value["id"], id);
            value
        }
    }
    impl Drop for StdioClient {
        fn drop(&mut self) {
            let _ = self.child.kill();
            let _ = self.child.wait();
        }
    }
    #[tokio::test]
    async fn stdio_retains_boundary_depth_and_safely_rejects_one_level_more() {
        let path = database();
        let (endpoint, backend) = provider().await;
        let mut client = StdioClient::spawn(&path, &endpoint).await;
        let mut ids = Vec::new();
        for accepted in [true, false] {
            let reply = client
                .call(
                    "tools/call",
                    json!({"name":"agent_run","arguments":{"query":"topic","outputSchema":{}}}),
                )
                .await;
            ids.push(check_state(&reply, accepted));
        }
        backend.await.unwrap();
        drop(client);
        let mut reopened = StdioClient::spawn(&path, &endpoint).await;
        for (index, id) in ids.iter().enumerate() {
            let reply = reopened
                .call(
                    "tools/call",
                    json!({"name":"agent_run_status","arguments":{"runId":id}}),
                )
                .await;
            assert_eq!(check_state(&reply, index == 0), *id);
        }
        drop(reopened);
        remove_database(&path);
    }
    #[cfg(feature = "http")]
    #[tokio::test]
    async fn http_retains_boundary_depth_and_safely_rejects_one_level_more() {
        struct Server(Child);
        impl Drop for Server {
            fn drop(&mut self) {
                let _ = self.0.kill();
                let _ = self.0.wait();
            }
        }
        async fn spawn(
            path: &std::path::Path,
            endpoint: &str,
        ) -> (Server, reqwest::Client, String) {
            let reservation = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
            let address = reservation.local_addr().unwrap();
            drop(reservation);
            let server = Server(
                Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
                    .arg("--http")
                    .env("WEB_TOOLS_ENABLED", "all")
                    .env("WEB_TOOLS_DB", path)
                    .env("WEB_TOOLS_PORT", address.port().to_string())
                    .env("MODEL_URL", format!("{endpoint}/model"))
                    .env("SEARXNG_URL", format!("{endpoint}/search"))
                    .stdout(Stdio::null())
                    .stderr(Stdio::null())
                    .spawn()
                    .unwrap(),
            );
            let client = reqwest::Client::builder()
                .no_proxy()
                .timeout(Duration::from_secs(20))
                .build()
                .unwrap();
            let url = format!("http://{address}/mcp?tools=agent_tools");
            let mut ready = false;
            for _ in 0..150 {
                if client.get(&url).send().await.is_ok() {
                    ready = true;
                    break;
                }
                tokio::time::sleep(Duration::from_millis(20)).await;
            }
            assert!(ready, "HTTP server did not start");
            (server, client, url)
        }
        async fn call(
            client: &reqwest::Client,
            url: &str,
            id: u64,
            name: &str,
            args: Value,
        ) -> Value {
            let response = client.post(url).header("accept", "application/json, text/event-stream")
                .json(&json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":name,"arguments":args}}))
                .send().await.unwrap();
            assert!(response.status().is_success(), "{}", response.status());
            let body = response.text().await.unwrap();
            let reply: Value =
                serde_json::from_str(&body).expect("MCP response envelope is decodable");
            assert_eq!(reply["id"], id);
            reply
        }
        let path = database();
        let (endpoint, backend) = provider().await;
        let (server, client, url) = spawn(&path, &endpoint).await;
        let mut ids = Vec::new();
        for (index, accepted) in [true, false].into_iter().enumerate() {
            let reply = call(
                &client,
                &url,
                index as u64 + 1,
                "agent_run",
                json!({"query":"topic","outputSchema":{}}),
            )
            .await;
            ids.push(check_state(&reply, accepted));
        }
        backend.await.unwrap();
        drop(server);
        let (server, client, url) = spawn(&path, &endpoint).await;
        for (index, id) in ids.iter().enumerate() {
            let reply = call(
                &client,
                &url,
                index as u64 + 10,
                "agent_run_status",
                json!({"runId":id}),
            )
            .await;
            assert_eq!(check_state(&reply, index == 0), *id);
        }
        drop(server);
        remove_database(&path);
    }
}
