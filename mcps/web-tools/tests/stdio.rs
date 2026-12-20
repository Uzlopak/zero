use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Write},
    process::{Command, Stdio},
};

#[test]
fn stdio_discovers_selected_tools_and_validates_arguments() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=web_fetch")
        .env("WEB_TOOLS_DB", ":memory:")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let mut output = BufReader::new(child.stdout.take().unwrap());
    let send = |input: &mut std::process::ChildStdin, value: Value| {
        writeln!(input, "{value}").unwrap();
        input.flush().unwrap();
    };
    let read = |output: &mut BufReader<std::process::ChildStdout>| {
        let mut line = String::new();
        output.read_line(&mut line).unwrap();
        serde_json::from_str::<Value>(&line).unwrap()
    };
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}),
    );
    assert!(read(&mut output).get("result").is_some());
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}),
    );
    let result = read(&mut output);
    let tools = result["result"]["tools"].as_array().unwrap();
    assert_eq!(tools.len(), 1);
    assert_eq!(tools[0]["name"], "web_fetch");
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":4,"method":"resources/list","params":{}}),
    );
    let resources = read(&mut output);
    assert!(
        resources["result"]["resources"]
            .as_array()
            .unwrap()
            .iter()
            .any(|r| r["uri"] == "zero://tools/list")
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":5,"method":"resources/read","params":{"uri":"zero://tools/list"}}),
    );
    let catalog = read(&mut output);
    assert!(
        catalog["result"]["contents"][0]["text"]
            .as_str()
            .unwrap()
            .contains("web_fetch")
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":6,"method":"prompts/get","params":{"name":"web_search_help"}}),
    );
    let prompt = read(&mut output);
    assert!(
        prompt["result"]["messages"][0]["content"]["text"]
            .as_str()
            .unwrap()
            .contains("web_fetch")
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"web_fetch","arguments":{"urls":"bad"}}}),
    );
    assert_eq!(read(&mut output)["result"]["isError"], true);
    drop(input);
    child.wait().unwrap();
}

#[test]
fn research_tools_expose_structured_schema_and_reject_missing_backend() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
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
        json!({"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}),
    );
    let listed = read(&mut output);
    assert!(listed["result"]["tools"][0]["outputSchema"].is_object());
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":4,"method":"resources/list","params":{}}),
    );
    let resources = read(&mut output);
    assert!(
        resources["result"]["resources"]
            .as_array()
            .unwrap()
            .iter()
            .any(|r| r["uri"] == "zero://agent/skill")
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":5,"method":"prompts/get","params":{"name":"agent_research_help","arguments":{"task":"Evaluate sources"}}}),
    );
    let prompt = read(&mut output);
    assert!(
        prompt["result"]["messages"][0]["content"]["text"]
            .as_str()
            .unwrap()
            .contains("Evaluate sources")
    );
    assert_eq!(
        prompt["result"]["messages"][1]["content"]["type"],
        "resource"
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"a topic"}}}),
    );
    let answer = read(&mut output);
    assert_eq!(answer["result"]["isError"], true);
    assert!(answer["result"].get("structuredContent").is_none());
    drop(input);
    child.wait().unwrap();
}

#[test]
fn new_research_run_sends_the_id_in_progress_before_its_result() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("MODEL_URL", "http://127.0.0.1:9/model")
        .env("SEARXNG_URL", "http://127.0.0.1:9/search")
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
        json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"topic"},"_meta":{"progressToken":"progress-1"}}}),
    );
    let first = read(&mut output);
    assert_eq!(first["method"], "notifications/progress");
    assert_eq!(first["params"]["progressToken"], "progress-1");
    assert!(
        first["params"]["message"]
            .as_str()
            .unwrap()
            .contains("agent_run_")
    );
    let response = read(&mut output);
    assert_eq!(response["id"], 2);
    let failed = &response["result"]["structuredContent"];
    assert_eq!(response["result"]["isError"], true);
    assert_eq!(failed["status"], "failed");
    assert!(zero_web_tools::validation::valid_job_state(failed));
    assert_eq!(response["result"]["content"][0]["text"], failed.to_string());
    drop(input);
    child.wait().unwrap();
}

#[test]
fn default_job_database_is_private_in_the_user_cache_and_removed() {
    let root = std::env::temp_dir().join(format!("zero-web-process-{}", uuid::Uuid::new_v4()));
    std::fs::create_dir(&root).unwrap();
    let home = root.join("home");
    std::fs::create_dir(&home).unwrap();
    for (xdg, cache) in [
        (Some(root.join("xdg")), root.join("xdg")),
        (None, home.join(".cache")),
        (Some("".into()), home.join(".cache")),
        (Some("relative-cache".into()), home.join(".cache")),
    ] {
        let mut command = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"));
        command
            .env_remove("WEB_TOOLS_DB")
            .env("HOME", &home)
            .env("TMPDIR", &root);
        if let Some(xdg) = xdg {
            command.env("XDG_CACHE_HOME", xdg);
        } else {
            command.env_remove("XDG_CACHE_HOME");
        }
        let mut child = command
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap();
        let mut input = child.stdin.take().unwrap();
        let mut output = BufReader::new(child.stdout.take().unwrap());
        writeln!(input,"{}",json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
        input.flush().unwrap();
        let mut line = String::new();
        output.read_line(&mut line).unwrap();
        assert!(
            serde_json::from_str::<Value>(&line)
                .unwrap()
                .get("result")
                .is_some()
        );
        let directory = cache.join("zero/web-tools");
        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            assert_eq!(
                std::fs::metadata(&directory).unwrap().permissions().mode() & 0o777,
                0o700
            );
        }
        let paths = std::fs::read_dir(&directory)
            .unwrap()
            .map(|e| e.unwrap().path())
            .collect::<Vec<_>>();
        assert!(
            paths
                .iter()
                .any(|path| { path.extension().is_some_and(|ext| ext == "sqlite3") })
        );
        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            let database = paths
                .iter()
                .find(|p| p.extension().is_some_and(|x| x == "sqlite3"))
                .unwrap();
            assert_eq!(
                std::fs::metadata(database).unwrap().permissions().mode() & 0o777,
                0o600
            );
        }
        drop(input);
        child.wait().unwrap();
        assert_eq!(std::fs::read_dir(&directory).unwrap().count(), 0);
    }
    std::fs::remove_dir_all(root).unwrap();
}

#[cfg(unix)]
#[test]
fn default_job_database_rejects_insecure_or_symlinked_cache_directory() {
    use std::os::unix::fs::{PermissionsExt, symlink};
    let root = std::env::temp_dir().join(format!("zero-web-cache-{}", uuid::Uuid::new_v4()));
    let parent = root.join("cache/zero");
    let directory = parent.join("web-tools");
    let target = root.join("target");
    std::fs::create_dir_all(&parent).unwrap();
    std::fs::create_dir(&target).unwrap();
    symlink(&target, &directory).unwrap();
    let run = || {
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .env_remove("WEB_TOOLS_DB")
            .env("XDG_CACHE_HOME", root.join("cache"))
            .stdin(Stdio::null())
            .stdout(Stdio::piped())
            .stderr(Stdio::piped())
            .output()
            .unwrap()
    };
    let result = run();
    assert!(!result.status.success());
    assert!(String::from_utf8_lossy(&result.stderr).contains("not a symlink"));
    assert_eq!(std::fs::read_dir(&target).unwrap().count(), 0);
    std::fs::remove_file(&directory).unwrap();
    std::fs::create_dir(&directory).unwrap();
    std::fs::set_permissions(&directory, std::fs::Permissions::from_mode(0o755)).unwrap();
    let result = run();
    assert!(!result.status.success());
    assert!(String::from_utf8_lossy(&result.stderr).contains("must be private"));
    assert_eq!(std::fs::read_dir(&directory).unwrap().count(), 0);
    std::fs::remove_dir_all(root).unwrap();
}

#[test]
fn default_database_requires_an_absolute_cache_or_home() {
    let result = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env_remove("WEB_TOOLS_DB")
        .env("HOME", "relative-home")
        .env("XDG_CACHE_HOME", "relative-cache")
        .stdin(Stdio::null())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .output()
        .unwrap();
    assert!(!result.status.success());
    assert!(
        String::from_utf8_lossy(&result.stderr).contains("Set an absolute XDG_CACHE_HOME or HOME")
    );
}

#[test]
fn explicit_database_does_not_require_a_home_or_cache_directory() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("HOME")
        .env_remove("XDG_CACHE_HOME")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let mut output = BufReader::new(child.stdout.take().unwrap());
    writeln!(input,"{}",json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    input.flush().unwrap();
    let mut line = String::new();
    output.read_line(&mut line).unwrap();
    assert!(
        serde_json::from_str::<Value>(&line)
            .unwrap()
            .get("result")
            .is_some()
    );
    drop(input);
    assert!(child.wait().unwrap().success());
}

#[test]
fn foreground_research_emits_progress_when_requested() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=deep_search")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("MODEL_URL", "http://127.0.0.1:9/model")
        .env("SEARXNG_URL", "http://127.0.0.1:9/search")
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
        json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"deep_search","arguments":{"objective":"topic"},"_meta":{"progressToken":"foreground"}}}),
    );
    let first = read(&mut output);
    assert_eq!(first["method"], "notifications/progress");
    assert_eq!(first["params"]["progressToken"], "foreground");
    let response = read(&mut output);
    assert_eq!(response["id"], 2);
    drop(input);
    child.wait().unwrap();
}

#[test]
fn stdio_disconnect_cancels_active_jobs_and_exits_promptly() {
    use std::{
        net::TcpListener,
        sync::mpsc,
        time::{Duration, Instant},
    };
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = listener.local_addr().unwrap();
    let (connected, received) = mpsc::channel();
    let server = std::thread::spawn(move || {
        let (mut socket, _) = listener.accept().unwrap();
        connected.send(()).unwrap();
        socket
            .set_read_timeout(Some(Duration::from_secs(5)))
            .unwrap();
        let mut b = [0; 4096];
        while std::io::Read::read(&mut socket, &mut b).is_ok_and(|n| n > 0) {}
    });
    let path = std::env::temp_dir().join(format!(
        "zero-web-shutdown-{}.sqlite3",
        uuid::Uuid::new_v4()
    ));
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_DB", &path)
        .env("MODEL_URL", format!("http://{address}/model"))
        .env("SEARXNG_URL", format!("http://{address}/search"))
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
        json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"topic"},"_meta":{"progressToken":"run"}}}),
    );
    let notification = read(&mut output);
    let message = notification["params"]["message"].as_str().unwrap();
    let id = message
        .split_whitespace()
        .find(|s| s.starts_with("agent_run_"))
        .unwrap()
        .trim_end_matches('.')
        .to_owned();
    received.recv_timeout(Duration::from_secs(2)).unwrap();
    drop(input);
    let deadline = Instant::now() + Duration::from_secs(2);
    let mut exited = false;
    while Instant::now() < deadline {
        if child.try_wait().unwrap().is_some() {
            exited = true;
            break;
        }
        std::thread::sleep(Duration::from_millis(20));
    }
    if !exited {
        child.kill().unwrap();
        child.wait().unwrap();
    }
    server.join().unwrap();
    assert!(exited, "server did not stop after stdin closed");
    let jobs = zero_web_tools::jobs::Jobs::open(path.to_str().unwrap()).unwrap();
    let state = jobs.get("stdio", &id).unwrap();
    assert_eq!(state["status"], "cancelled");
    assert_eq!(state["error"]["message"], "Service closed");
    drop(jobs);
    std::fs::remove_file(path).unwrap();
}

#[test]
fn rejects_conflicting_transport_flags() {
    let status = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .args(["--stdio", "--http"])
        .env("WEB_TOOLS_DB", ":memory:")
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .status()
        .unwrap();
    assert!(!status.success());
}

#[test]
fn retained_research_succeeds_end_to_end_and_can_be_polled() {
    use std::{io::Read, net::TcpListener};
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = listener.local_addr().unwrap();
    let provider = std::thread::spawn(move || {
        for step in 0..3 {
            let (mut socket, _) = listener.accept().unwrap();
            let mut input = [0; 8192];
            let read = socket.read(&mut input).unwrap();
            let request = String::from_utf8_lossy(&input[..read]);
            let body = match step {
                0 => {
                    assert!(request.starts_with("POST /model"));
                    json!({"choices":[{"message":{"content":"{\"queries\":[\"topic\"]}"}}]})
                        .to_string()
                }
                1 => {
                    assert!(request.starts_with("GET /search?"));
                    json!({"results":[{"url":"https://example.invalid/doc","title":"Evidence","content":"A useful source"}]}).to_string()
                }
                _ => {
                    assert!(request.starts_with("POST /model"));
                    json!({"choices":[{"message":{"content":"{\"text\":\"A finding [1].\",\"sourceIds\":[1]}"}}]}).to_string()
                }
            };
            write!(socket,"HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).unwrap();
        }
    });
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("MODEL_URL", format!("http://{address}/model"))
        .env("SEARXNG_URL", format!("http://{address}/search"))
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
        json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"topic"}}}),
    );
    let response = read(&mut output);
    let state = &response["result"]["structuredContent"];
    assert_eq!(state["status"], "completed", "{response}");
    assert_eq!(state["output"]["text"], "A finding [1].");
    assert!(zero_web_tools::validation::valid_job_state(state));
    assert_eq!(response["result"]["content"][0]["text"], state.to_string());
    let id = state["id"].as_str().unwrap();
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"agent_run_status","arguments":{"runId":id}}}),
    );
    let status = read(&mut output);
    assert_eq!(
        status["result"]["structuredContent"]["output"]["grounding"][0]["url"],
        "https://example.invalid/doc"
    );
    drop(input);
    child.wait().unwrap();
    provider.join().unwrap();
}

#[test]
fn every_discovered_tool_exposes_its_original_input_contract() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=all")
        .env("WEB_TOOLS_ENABLED", "all")
        .env("WEB_TOOLS_DB", ":memory:")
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
        json!({"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}),
    );
    let response = read(&mut output);
    let tools = response["result"]["tools"].as_array().unwrap();
    assert_eq!(tools.len(), 13);
    for tool in tools {
        let name = tool["name"].as_str().unwrap();
        let expected: Value =
            serde_json::from_str(zero_web_tools::validation::schema_text(name).unwrap()).unwrap();
        assert_eq!(tool["inputSchema"], expected, "{name}");
        assert!(tool["annotations"].is_object(), "{name}");
    }
    drop(input);
    child.wait().unwrap();
}

#[test]
fn cancelled_string_id_can_be_reused_while_old_handler_is_pending() {
    use std::{net::TcpListener, sync::mpsc, time::Duration};
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = listener.local_addr().unwrap();
    let (connected, received) = mpsc::channel();
    let backend = std::thread::spawn(move || {
        let (mut socket, _) = listener.accept().unwrap();
        socket
            .set_read_timeout(Some(Duration::from_secs(5)))
            .unwrap();
        connected.send(()).unwrap();
        let mut bytes = [0; 4096];
        while std::io::Read::read(&mut socket, &mut bytes).is_ok_and(|n| n > 0) {}
    });
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("MODEL_URL", format!("http://{address}/model"))
        .env("SEARXNG_URL", format!("http://{address}/search"))
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let output = child.stdout.take().unwrap();
    let (tx, rx) = mpsc::channel();
    let reader = std::thread::spawn(move || {
        for line in BufReader::new(output).lines() {
            if tx.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    let send = |input: &mut std::process::ChildStdin, value: Value| {
        writeln!(input, "{value}").unwrap();
        input.flush().unwrap();
    };
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}),
    );
    let _: Value = serde_json::from_str(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":"reused","method":"tools/call","params":{"name":"agent_run","arguments":{"query":"topic"}}}),
    );
    received.recv_timeout(Duration::from_secs(5)).unwrap();
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":"reused"}}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":"reused","method":"ping"}),
    );
    let response: Value =
        serde_json::from_str(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    assert_eq!(response["id"], "reused");
    assert_eq!(response["result"], json!({}));
    drop(input);
    child.wait().unwrap();
    reader.join().unwrap();
    backend.join().unwrap();
}
