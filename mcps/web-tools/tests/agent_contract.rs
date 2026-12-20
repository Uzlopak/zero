use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Write},
    process::{Command, Stdio},
};

#[test]
fn agent_input_schema_accepts_new_runs_resumes_and_effort_presets() {
    for args in [
        json!({"query":"research this"}),
        json!({"runId":"agent_run_123"}),
        json!({"query":"enrich this","dataSources":[{"provider":"searxng"}],"previousRunId":"agent_run_previous","effort":"minimal"}),
        json!({"query":"x","effort":"ultra","budget":{"maxDurationSeconds":600}}),
    ] {
        zero_web_tools::validation::validate_input("agent_run", &args).unwrap();
    }
}
#[test]
fn stdio_preserves_valid_terminal_states_and_redacts_corrupt_or_pre_id_errors() {
    let path = std::env::temp_dir().join(format!(
        "zero-agent-contract-{}.sqlite3",
        uuid::Uuid::new_v4()
    ));
    let db = rusqlite::Connection::open(&path).unwrap();
    db.execute_batch(
        "CREATE TABLE jobs(id TEXT PRIMARY KEY, owner TEXT, expires INTEGER, state TEXT)",
    )
    .unwrap();
    let states = [
        json!({"id":"agent_run_saved","status":"completed","success":true,"outputReady":true,"output":{"text":null,"structured":{"value":42},"files":[{"name":"results.csv"}]},"stopReason":null}),
        json!({"id":"agent_run_null","status":"completed","success":true,"outputReady":true,"output":null}),
        json!({"id":"agent_run_cancelled","status":"cancelled","success":false,"outputReady":false,"error":{"message":"Service closed"}}),
        json!({"id":"agent_run_broken","status":"completed","success":true,"outputReady":true,"output":{"text":["private data"]}}),
    ];
    for state in &states {
        db.execute(
            "INSERT INTO jobs VALUES (?1,'stdio',?2,?3)",
            (state["id"].as_str().unwrap(), i64::MAX, state.to_string()),
        )
        .unwrap();
    }
    db.execute(
        "INSERT INTO jobs VALUES (?1,'other',?2,?3)",
        ("agent_run_private", i64::MAX, json!({"id":"agent_run_private","status":"completed","success":true,"outputReady":true,"output":{"text":"private [1]"}}).to_string()),
    ).unwrap();
    drop(db);
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", &path)
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let mut output = BufReader::new(child.stdout.take().unwrap());
    let send = |i: &mut std::process::ChildStdin, v: Value| {
        writeln!(i, "{v}").unwrap();
        i.flush().unwrap();
    };
    let read = |o: &mut BufReader<std::process::ChildStdout>| {
        let mut line = String::new();
        o.read_line(&mut line).unwrap();
        serde_json::from_str::<Value>(&line).unwrap()
    };
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}),
    );
    read(&mut output);
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":100,"method":"tools/list","params":{}}),
    );
    let listing = read(&mut output);
    let tools = listing["result"]["tools"].as_array().unwrap();
    let run = tools
        .iter()
        .find(|tool| tool["name"] == "agent_run")
        .unwrap();
    assert_eq!(
        run["annotations"],
        json!({"readOnlyHint":false,"destructiveHint":false,"idempotentHint":false,"openWorldHint":true})
    );
    let description = run["description"].as_str().unwrap();
    assert!(description.contains("resume") && description.contains("runId"));
    assert!(!description.contains("web_search") && !description.contains("web_fetch"));
    assert!(run["outputSchema"].is_object());
    let mut request_id = 2;
    for name in ["agent_run", "agent_run_status"] {
        for expected in &states {
            send(
                &mut input,
                json!({"jsonrpc":"2.0","id":request_id,"method":"tools/call","params":{"name":name,"arguments":{"runId":expected["id"]}}}),
            );
            request_id += 1;
            let reply = read(&mut output);
            let result = &reply["result"];
            let state = &result["structuredContent"];
            if expected["id"] == "agent_run_broken" {
                assert_eq!(result["isError"], true);
                assert_eq!(state["status"], "failed");
                assert!(!reply.to_string().contains("private data"));
            } else {
                assert_ne!(result["isError"], true, "{reply}");
                assert_eq!(state, expected);
            }
            assert_eq!(result["content"][0]["text"], state.to_string());
            assert!(zero_web_tools::validation::valid_job_state(state));
        }
    }
    for args in [
        json!({"query":"No backend configured"}),
        json!({"runId":"unknown"}),
        json!({"runId":"agent_run_saved","query":"Do not restart"}),
        json!({}),
        json!({"runId":"agent_run_saved","effort":"low"}),
        json!({"runId":"agent_run_saved","budget":{"maxCostDollars":5}}),
        json!({"query":"x","dataSources":[{"provider":""}]}),
        json!({"query":"x","dataSources":[{}]}),
        json!({"query":"x","effort":"turbo"}),
        json!({"query":"x","budget":{"maxDurationSeconds":600.5}}),
        json!({"query":"x","budget":{"maxCostDollars":"5"}}),
        json!({"query":"x","dataSources":[{"provider":"fiber"}]}),
        json!({"query":"x","budget":{"maxCostDollars":5}}),
    ] {
        send(
            &mut input,
            json!({"jsonrpc":"2.0","id":request_id,"method":"tools/call","params":{"name":"agent_run","arguments":args}}),
        );
        request_id += 1;
        let reply = read(&mut output);
        assert_eq!(reply["result"]["isError"], true);
        assert!(reply["result"].get("structuredContent").is_none());
        assert!(!reply.to_string().contains("private [1]"));
    }
    for (prior, expected) in [
        ("agent_run_null", "previousRunId"),
        ("agent_run_private", "Unknown"),
    ] {
        send(
            &mut input,
            json!({"jsonrpc":"2.0","id":request_id,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"Follow up", "previousRunId":prior}}}),
        );
        request_id += 1;
        let reply = read(&mut output);
        assert_eq!(reply["result"]["isError"], true);
        assert!(reply.to_string().contains(expected), "{reply}");
        assert!(!reply.to_string().contains("private [1]"));
        assert!(reply["result"].get("structuredContent").is_none());
    }
    drop(input);
    child.wait().unwrap();
    let db = rusqlite::Connection::open(&path).unwrap();
    let count: i64 = db
        .query_row("SELECT COUNT(*) FROM jobs", [], |row| row.get(0))
        .unwrap();
    assert_eq!(count, 5, "invalid follow-ups must not start a job");
    drop(db);
    std::fs::remove_file(path).unwrap();
}

#[tokio::test]
async fn repeated_handoffs_and_dropped_waiters_keep_one_owner_scoped_job() {
    use std::{
        sync::{
            Arc,
            atomic::{AtomicUsize, Ordering},
        },
        time::Duration,
    };
    use tokio::sync::oneshot;
    use zero_web_tools::{jobs::Jobs, progress::Activity};
    let jobs = Jobs::open(":memory:").unwrap();
    let (release, ready) = oneshot::channel();
    let calls = Arc::new(AtomicUsize::new(0));
    let count = calls.clone();
    let id = jobs
        .start_with_progress(
            "owner",
            Duration::from_secs(10),
            move |progress| async move {
                count.fetch_add(1, Ordering::SeqCst);
                progress.update(Activity::Searching);
                progress.update(Activity::Query);
                progress.update(Activity::Reading);
                ready.await.map_err(|_| "release dropped".to_string())?;
                Ok(json!({"text":"Finished"}))
            },
        )
        .unwrap();
    for _ in 0..2 {
        let state = jobs
            .wait("owner", &id, Duration::from_millis(5))
            .await
            .unwrap();
        assert_eq!(state["id"], id);
        assert_eq!(state["status"], "running");
        assert_eq!(state["outputReady"], false);
        let guidance = state["message"].as_str().unwrap();
        assert!(guidance.contains("runId"), "{guidance}");
        assert!(!guidance.contains("agent_run"), "{guidance}");
    }
    assert!(
        jobs.wait("other", &id, Duration::from_millis(5))
            .await
            .is_err()
    );
    assert!(jobs.progress("other", &id).is_err());
    let tracker = jobs.progress("owner", &id).unwrap().unwrap();
    let summary = tracker.summary();
    assert!(
        summary.contains("Reading pages") && summary.contains("1 search"),
        "{summary}"
    );
    assert!(
        tokio::time::timeout(
            Duration::from_millis(5),
            jobs.wait("owner", &id, Duration::from_secs(5))
        )
        .await
        .is_err()
    );
    assert_eq!(jobs.get("owner", &id).unwrap()["status"], "running");
    assert_eq!(calls.load(Ordering::SeqCst), 1);
    release.send(()).unwrap();
    let done = jobs
        .wait("owner", &id, Duration::from_secs(1))
        .await
        .unwrap();
    assert_eq!(done["status"], "completed");
    assert_eq!(done["outputReady"], true);
    assert_eq!(done["output"]["text"], "Finished");
    assert_eq!(calls.load(Ordering::SeqCst), 1);
    jobs.close().unwrap();
}

#[cfg(feature = "http")]
#[tokio::test]
async fn pre_cancelled_http_creation_never_dispatches_or_creates_a_job() {
    use std::{net::TcpListener, time::Duration};
    let provider = TcpListener::bind("127.0.0.1:0").unwrap();
    provider.set_nonblocking(true).unwrap();
    let endpoint = format!("http://{}/", provider.local_addr().unwrap());
    let port = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = port.local_addr().unwrap();
    drop(port);
    let path =
        std::env::temp_dir().join(format!("zero-pre-cancel-{}.sqlite3", uuid::Uuid::new_v4()));
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", &path)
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
    let request=client.post(&url).header("accept","application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":100,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"cancelled"}}}));
    // Aborting before the current-thread runtime polls the request models a
    // caller cancelling before it can dispatch any MCP bytes.
    let task = tokio::spawn(async move { request.send().await });
    task.abort();
    assert!(task.await.unwrap_err().is_cancelled());
    let listed = client
        .post(&url)
        .header("accept", "application/json, text/event-stream")
        .json(&json!({"jsonrpc":"2.0","id":101,"method":"tools/list"}))
        .send()
        .await
        .unwrap();
    assert_eq!(listed.status(), 200);
    assert!(listed.text().await.unwrap().contains("agent_run"));
    assert_eq!(
        provider.accept().unwrap_err().kind(),
        std::io::ErrorKind::WouldBlock
    );
    child.kill().unwrap();
    child.wait().unwrap();
    let db = rusqlite::Connection::open(&path).unwrap();
    let count: i64 = db
        .query_row("SELECT COUNT(*) FROM jobs", [], |row| row.get(0))
        .unwrap();
    assert_eq!(count, 0, "cancelled call must create no job or run ID");
    drop(db);
    std::fs::remove_file(path).unwrap();
}

#[test]
fn agent_description_does_not_name_unregistered_alternative_tools() {
    fn list(selection: &str) -> (String, Vec<String>) {
        let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg(format!("--tools={selection}"))
            .env("WEB_TOOLS_ENABLED", "all")
            .env("WEB_TOOLS_DB", ":memory:")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let mut input = child.stdin.take().unwrap();
        let mut output = BufReader::new(child.stdout.take().unwrap());
        writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
        input.flush().unwrap();
        let mut line = String::new();
        output.read_line(&mut line).unwrap();
        writeln!(
            input,
            "{}",
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        )
        .unwrap();
        writeln!(
            input,
            "{}",
            json!({"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}})
        )
        .unwrap();
        input.flush().unwrap();
        line.clear();
        output.read_line(&mut line).unwrap();
        let listing: Value = serde_json::from_str(&line).unwrap();
        let tools = listing["result"]["tools"].as_array().unwrap();
        let description = tools.iter().find(|t| t["name"] == "agent_run").unwrap()["description"]
            .as_str()
            .unwrap()
            .to_owned();
        let names = tools
            .iter()
            .map(|t| t["name"].as_str().unwrap().to_owned())
            .collect();
        drop(input);
        assert!(child.wait().unwrap().success());
        (description, names)
    }
    let (agent_only, names) = list("agent_tools");
    assert!(!names.contains(&"web_search".to_owned()));
    assert!(!names.contains(&"web_fetch".to_owned()));
    for selection in [
        "agent_tools",
        "agent_tools,web_search",
        "agent_tools,web_fetch",
    ] {
        let (description, names) = list(selection);
        for name in ["web_search", "web_fetch", "web_search_advanced"] {
            assert!(
                !description.contains(name) || names.iter().any(|registered| registered == name)
            );
        }
        assert_eq!(
            description, agent_only,
            "local agent description does not currently vary with registered alternatives"
        );
    }
}
