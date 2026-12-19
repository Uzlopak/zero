use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Write},
    process::{Child, Command, Stdio},
};
struct Process(Child);
impl Drop for Process {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}
fn call(input: &mut impl Write, output: &mut impl BufRead, value: Value) -> Value {
    writeln!(input, "{value}").unwrap();
    input.flush().unwrap();
    let mut line = String::new();
    output.read_line(&mut line).unwrap();
    serde_json::from_str(&line).unwrap()
}
#[test]
fn stdio_discovery_and_tool_calls() {
    let mut child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-logic"))
            .env("LOGIC_PORT", "invalid")
            .env("PATH", "/nonexistent")
            .env_remove("LOGIC_Z3")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap(),
    );
    let mut input = child.0.stdin.take().unwrap();
    let mut output = BufReader::new(child.0.stdout.take().unwrap());
    let init = call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}),
    );
    assert!(init["result"]["capabilities"]["tools"].is_object());
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    let list = call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":2,"method":"tools/list"}),
    );
    assert_eq!(list["result"]["tools"].as_array().unwrap().len(), 3);
    let result = call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"check_logic","arguments":{"rules":["p -> q","p"],"claim":"q"}}}),
    );
    assert_eq!(result["result"]["structuredContent"]["verdict"], "valid");
    let invalid = call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"check_logic","arguments":{"rules":["p"],"claim":null}}}),
    );
    assert_eq!(invalid["result"]["isError"], true);
    let after = call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"solve_smtlib","arguments":{"smtlib":"(assert true)"}}}),
    );
    assert_eq!(after["result"]["structuredContent"]["status"], "sat");
}
#[cfg(not(feature = "http"))]
#[test]
fn http_flag_requires_feature() {
    let out = Command::new(env!("CARGO_BIN_EXE_zero-logic"))
        .arg("--http")
        .output()
        .unwrap();
    assert!(!out.status.success());
    assert!(String::from_utf8_lossy(&out.stderr).contains("HTTP support is disabled"));
}

#[cfg(feature = "http")]
#[test]
fn http_restricts_host_origin_token_and_body_size() {
    use std::{
        io::Read,
        net::{TcpListener, TcpStream},
        thread,
        time::Duration,
    };
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let port = listener.local_addr().unwrap().port();
    drop(listener);
    let _child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-logic"))
            .arg("--http")
            .env("LOGIC_PORT", port.to_string())
            .env("LOGIC_TOKEN", "test-token")
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    for _ in 0..100 {
        if TcpStream::connect(("127.0.0.1", port)).is_ok() {
            break;
        }
        thread::sleep(Duration::from_millis(20));
    }
    let call = |request: &str| {
        let mut socket = TcpStream::connect(("127.0.0.1", port)).unwrap();
        socket
            .set_read_timeout(Some(Duration::from_secs(3)))
            .unwrap();
        socket.write_all(request.as_bytes()).unwrap();
        let mut result = String::new();
        socket.read_to_string(&mut result).unwrap();
        result
    };
    assert!(
        call("GET /mcp HTTP/1.1\r\nHost: evil.example\r\nConnection: close\r\n\r\n")
            .starts_with("HTTP/1.1 403")
    );
    assert!(call("GET /mcp HTTP/1.1\r\nHost: localhost\r\nOrigin: https://other.example\r\nConnection: close\r\n\r\n").starts_with("HTTP/1.1 403"));
    assert!(
        call("GET /mcp HTTP/1.1\r\nHost: localhost\r\nConnection: close\r\n\r\n")
            .starts_with("HTTP/1.1 401")
    );
    let preflight = call(
        "OPTIONS /mcp HTTP/1.1\r\nHost: localhost\r\nOrigin: http://127.0.0.1:8080\r\nConnection: close\r\n\r\n",
    );
    assert!(preflight.starts_with("HTTP/1.1 204"));
    assert!(
        preflight
            .to_lowercase()
            .contains("access-control-allow-origin: http://127.0.0.1:8080")
    );
    let post = |message: Value, session: Option<&str>| {
        let body = message.to_string();
        let session_header = session.map_or(String::new(), |s| format!("Mcp-Session-Id: {s}\r\n"));
        call(&format!(
            "POST /mcp HTTP/1.1\r\nHost: localhost\r\nAuthorization: Bearer test-token\r\nOrigin: http://127.0.0.1:8080\r\nAccept: application/json, text/event-stream\r\nContent-Type: application/json\r\nMcp-Protocol-Version: 2025-03-26\r\n{session_header}Content-Length: {}\r\nConnection: close\r\n\r\n{body}",
            body.len()
        ))
    };
    let init = post(
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"http-test","version":"1"}}}),
        None,
    );
    assert!(init.starts_with("HTTP/1.1 200"), "{init}");
    let session = init
        .lines()
        .find_map(|line| {
            line.split_once(':')
                .filter(|(name, _)| name.eq_ignore_ascii_case("mcp-session-id"))
                .map(|(_, value)| value.trim().to_owned())
        })
        .expect("session header");
    let notification = post(
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
        Some(&session),
    );
    assert!(notification.starts_with("HTTP/1.1 202"), "{notification}");
    let result = post(
        json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"check_logic","arguments":{"claim":"p or not p"}}}),
        Some(&session),
    );
    assert!(
        result.starts_with("HTTP/1.1 200") && result.contains("\"verdict\":\"valid\""),
        "{result}"
    );
    let body = "x".repeat(70000);
    let large = call(&format!(
        "POST /mcp HTTP/1.1\r\nHost: localhost\r\nAuthorization: Bearer test-token\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
        body.len()
    ));
    assert!(large.starts_with("HTTP/1.1 413"));
}

#[cfg(target_os = "linux")]
#[test]
fn queue_is_bounded_and_cancelled_solver_processes_are_terminated() {
    use std::{
        fs,
        os::unix::fs::PermissionsExt,
        sync::mpsc,
        thread,
        time::{Duration, Instant, SystemTime, UNIX_EPOCH},
    };
    let suffix = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let script = std::env::temp_dir().join(format!(
        "zero-logic-fake-z3-{}-{suffix}",
        std::process::id()
    ));
    let pids = script.with_extension("pids");
    fs::write(
        &script,
        format!(
            "#!/bin/sh\nprintf '%s\\n' \"$$\" >> '{}'\nexec sleep 10\n",
            pids.display()
        ),
    )
    .unwrap();
    fs::set_permissions(&script, fs::Permissions::from_mode(0o700)).unwrap();
    let mut child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-logic"))
            .env("_ZERO_LOGIC_WORKER_FOR_TESTS", &script)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap(),
    );
    let mut input = child.0.stdin.take().unwrap();
    let stdout = child.0.stdout.take().unwrap();
    let (sender, receiver) = mpsc::channel();
    thread::spawn(move || {
        for line in BufReader::new(stdout).lines() {
            let Ok(line) = line else { break };
            if sender
                .send(serde_json::from_str::<Value>(&line).unwrap())
                .is_err()
            {
                break;
            }
        }
    });
    let send = |input: &mut std::process::ChildStdin, v: Value| {
        writeln!(input, "{v}").unwrap();
        input.flush().unwrap();
    };
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"queue-test","version":"1"}}}),
    );
    assert!(receiver.recv_timeout(Duration::from_secs(3)).unwrap()["result"].is_object());
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
    );
    for id in 10..20 {
        send(
            &mut input,
            json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":"check_logic","arguments":{"claim":"p","timeout_ms":250}}}),
        );
    }
    let busy = receiver.recv_timeout(Duration::from_secs(3)).unwrap();
    assert_eq!(busy["result"]["structuredContent"]["code"], "busy");
    thread::sleep(Duration::from_millis(30));
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":11,"reason":"test queued cancellation"}}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":10,"reason":"test"}}),
    );
    let limit = Instant::now() + Duration::from_secs(5);
    let mut finished = 0;
    while finished < 7 && Instant::now() < limit {
        let r = receiver.recv_timeout(Duration::from_secs(3)).unwrap();
        if let Some(id) = r["id"].as_i64() {
            if (12..19).contains(&id) {
                assert_eq!(r["result"]["structuredContent"]["reason"], "timeout");
                finished += 1;
            }
        }
    }
    assert_eq!(finished, 7);
    let ids = fs::read_to_string(&pids).unwrap();
    assert_eq!(
        ids.lines().count(),
        8,
        "the cancelled queued job must not start a solver"
    );
    for id in ids.lines() {
        let path = format!("/proc/{id}");
        for _ in 0..50 {
            if !std::path::Path::new(&path).exists() {
                break;
            }
            thread::sleep(Duration::from_millis(10));
        }
        assert!(
            !std::path::Path::new(&path).exists(),
            "solver process {id} survived cancellation or timeout"
        );
    }
    fs::remove_file(script).unwrap();
    fs::remove_file(pids).unwrap();
}

#[cfg(unix)]
#[test]
fn solver_crash_is_reported_and_the_next_request_recovers() {
    use std::{
        fs,
        os::unix::fs::PermissionsExt,
        time::{SystemTime, UNIX_EPOCH},
    };
    let suffix = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let script = std::env::temp_dir().join(format!(
        "zero-logic-crash-z3-{}-{suffix}",
        std::process::id()
    ));
    let marker = script.with_extension("marker");
    fs::write(&script,"#!/bin/sh\nif [ ! -e \"$TEST_Z3_MARKER\" ]; then touch \"$TEST_Z3_MARKER\"; exit 42; fi\nexec \"$TEST_REAL_Z3\" \"$@\"\n").unwrap();
    fs::set_permissions(&script, fs::Permissions::from_mode(0o700)).unwrap();
    let real = env!("CARGO_BIN_EXE_zero-logic-worker");
    let mut child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-logic"))
            .env("_ZERO_LOGIC_WORKER_FOR_TESTS", &script)
            .env("TEST_Z3_MARKER", &marker)
            .env("TEST_REAL_Z3", real)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap(),
    );
    let mut input = child.0.stdin.take().unwrap();
    let mut output = BufReader::new(child.0.stdout.take().unwrap());
    call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"crash-test","version":"1"}}}),
    );
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    let request = |id| json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":"check_logic","arguments":{"claim":"p or not p"}}});
    let first = call(&mut input, &mut output, request(2));
    assert_eq!(first["result"]["structuredContent"]["code"], "engine");
    let second = call(&mut input, &mut output, request(3));
    assert_eq!(second["result"]["structuredContent"]["verdict"], "valid");
    fs::remove_file(script).unwrap();
    fs::remove_file(marker).unwrap();
}

#[cfg(target_os = "linux")]
#[test]
fn stdio_shutdown_terminates_active_solver() {
    use std::{
        fs,
        os::unix::fs::PermissionsExt,
        thread,
        time::{Duration, SystemTime, UNIX_EPOCH},
    };
    let suffix = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .unwrap()
        .as_nanos();
    let script = std::env::temp_dir().join(format!(
        "zero-logic-shutdown-z3-{}-{suffix}",
        std::process::id()
    ));
    let pidfile = script.with_extension("pid");
    fs::write(
        &script,
        format!(
            "#!/bin/sh\nprintf '%s' \"$$\" > '{}'\nexec sleep 10\n",
            pidfile.display()
        ),
    )
    .unwrap();
    fs::set_permissions(&script, fs::Permissions::from_mode(0o700)).unwrap();
    let mut child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-logic"))
            .env("_ZERO_LOGIC_WORKER_FOR_TESTS", &script)
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap(),
    );
    let mut input = child.0.stdin.take().unwrap();
    let mut output = BufReader::new(child.0.stdout.take().unwrap());
    call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"shutdown-test","version":"1"}}}),
    );
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    writeln!(input,"{}",json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"check_logic","arguments":{"claim":"p","timeout_ms":5000}}})).unwrap();
    input.flush().unwrap();
    for _ in 0..100 {
        if pidfile.exists() {
            break;
        }
        thread::sleep(Duration::from_millis(10));
    }
    let pid = fs::read_to_string(&pidfile).unwrap();
    drop(input);
    for _ in 0..100 {
        if child.0.try_wait().unwrap().is_some() {
            break;
        }
        thread::sleep(Duration::from_millis(10));
    }
    assert!(
        child.0.try_wait().unwrap().is_some(),
        "server did not stop after stdio closed"
    );
    let path = format!("/proc/{}", pid.trim());
    for _ in 0..100 {
        if !std::path::Path::new(&path).exists() {
            break;
        }
        thread::sleep(Duration::from_millis(10));
    }
    assert!(
        !std::path::Path::new(&path).exists(),
        "solver survived stdio shutdown"
    );
    fs::remove_file(script).unwrap();
    fs::remove_file(pidfile).unwrap();
}

#[test]
fn missing_bundled_worker_returns_an_engine_error() {
    let mut child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-logic"))
            .env(
                "_ZERO_LOGIC_WORKER_FOR_TESTS",
                "/nonexistent/zero-logic-worker",
            )
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap(),
    );
    let mut input = child.0.stdin.take().unwrap();
    let mut output = BufReader::new(child.0.stdout.take().unwrap());
    call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"missing-worker-test","version":"1"}}}),
    );
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    let result = call(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"check_logic","arguments":{"claim":"p"}}}),
    );
    assert_eq!(result["result"]["isError"], true);
    assert_eq!(result["result"]["structuredContent"]["code"], "engine");
}
