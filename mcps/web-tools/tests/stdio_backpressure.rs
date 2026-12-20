use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Write},
    process::{Command, Stdio},
    sync::mpsc,
    thread,
    time::Duration,
};

#[test]
fn invalid_response_is_not_answered_and_unknown_method_has_correct_error() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let output = child.stdout.take().unwrap();
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        for line in BufReader::new(output).lines() {
            if tx.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    assert_eq!(
        serde_json::from_str::<Value>(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap()["id"],
        1
    );
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":9,"result":42})).unwrap();
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","id":2,"method":"unknown/method"})
    )
    .unwrap();
    input.flush().unwrap();
    let reply: Value =
        serde_json::from_str(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    assert_eq!(reply["id"], 2, "{reply}");
    assert_eq!(reply["error"]["code"], -32601, "{reply}");
    assert!(rx.recv_timeout(Duration::from_millis(200)).is_err());
    drop(input);
    let _ = child.wait();
}

#[test]
fn oversized_notification_does_not_receive_a_reply() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let output = child.stdout.take().unwrap();
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        for line in BufReader::new(output).lines() {
            if tx.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    rx.recv_timeout(Duration::from_secs(5)).unwrap();
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    let _ = writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"x","progress":1},"padding":"x".repeat(1024*1024)})
    );
    drop(input);
    assert!(rx.recv_timeout(Duration::from_secs(5)).is_err());
    assert!(child.wait().unwrap().success());
}

#[test]
fn malformed_json_reply_includes_explicit_null_id() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let output = child.stdout.take().unwrap();
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        for line in BufReader::new(output).lines() {
            if tx.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    rx.recv_timeout(Duration::from_secs(5)).unwrap();
    writeln!(input, "{{\"broken\":").unwrap();
    input.flush().unwrap();
    let reply: Value =
        serde_json::from_str(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    assert!(reply.get("id").is_some_and(Value::is_null), "{reply}");
    assert_eq!(reply["error"]["code"], -32700);
    drop(input);
    let _ = child.wait();
}

#[test]
fn saturated_output_causes_bounded_shutdown() {
    use std::time::Instant;
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let mut output = BufReader::new(child.stdout.take().unwrap());
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    input.flush().unwrap();
    let mut line = String::new();
    output.read_line(&mut line).unwrap();
    let writer = thread::spawn(move || {
        let _ = writeln!(
            input,
            "{}",
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        );
        for id in 2..20000 {
            if writeln!(
                input,
                "{}",
                json!({"jsonrpc":"2.0","id":id,"method":"ping"})
            )
            .is_err()
            {
                break;
            }
        }
    });
    let deadline = Instant::now() + Duration::from_secs(40);
    let exited = loop {
        if child.try_wait().unwrap().is_some() {
            break true;
        }
        if Instant::now() >= deadline {
            break false;
        }
        thread::sleep(Duration::from_millis(10));
    };
    if !exited {
        child.kill().unwrap();
        child.wait().unwrap();
    }
    drop(output);
    writer.join().unwrap();
    assert!(
        exited,
        "server failed to terminate when stdout stalled and responses exceeded capacity"
    );
}

#[test]
fn eof_with_stalled_diagnostic_write_exits() {
    use std::time::Instant;
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let mut output = BufReader::new(child.stdout.take().unwrap());
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    input.flush().unwrap();
    let mut line = String::new();
    output.read_line(&mut line).unwrap();
    let id = "x".repeat(128 * 1024);
    let bad = json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":"x","arguments":{"n":"MARKER"}}}).to_string().replace("\"MARKER\"", "1e400");
    writeln!(input, "{bad}").unwrap();
    drop(input);
    let deadline = Instant::now() + Duration::from_secs(40);
    let exited = loop {
        if child.try_wait().unwrap().is_some() {
            break true;
        }
        if Instant::now() >= deadline {
            break false;
        }
        thread::sleep(Duration::from_millis(10));
    };
    if !exited {
        child.kill().unwrap();
        child.wait().unwrap();
    }
    drop(output);
    assert!(exited, "stalled diagnostic prevented EOF shutdown");
}

#[test]
fn malformed_responses_and_unrepresentable_notifications_do_not_generate_replies() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let output = child.stdout.take().unwrap();
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        for line in BufReader::new(output).lines() {
            if tx.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    rx.recv_timeout(Duration::from_secs(5)).unwrap();
    for frame in [
        r#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#,
        r#"{"jsonrpc":"2.0","id":4,"error":"bad"}"#,
        r#"{"jsonrpc":"2.0","id":5,"error":{"code":1e400,"message":"bad"}}"#,
        r#"{"jsonrpc":"2.0","id":6,"result":{"value":"\ud800"}}"#,
        r#"{"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"x","progress":1e400}}"#,
        r#"{"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"\ud800","progress":1}}"#,
        r#"{"jsonrpc":"2.0","id":2,"method":"ping"}"#,
    ] {
        writeln!(input, "{frame}").unwrap();
    }
    input.flush().unwrap();
    let reply: Value =
        serde_json::from_str(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    assert_eq!(reply["id"], 2, "{reply}");
    assert!(reply.get("result").is_some(), "{reply}");
    assert!(rx.recv_timeout(Duration::from_millis(200)).is_err());
    drop(input);
    let _ = child.wait();
}

#[test]
fn preinitialization_notifications_do_not_consume_admission_slots() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("MODEL_URL")
        .env_remove("SEARXNG_URL")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let output = child.stdout.take().unwrap();
    let (tx, rx) = mpsc::channel();
    thread::spawn(move || {
        for line in BufReader::new(output).lines() {
            if tx.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    for _ in 0..40 {
        writeln!(
            input,
            "{}",
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        )
        .unwrap();
    }
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"ping"})).unwrap();
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","id":3,"method":"tools/list"})
    )
    .unwrap();
    for _ in 0..40 {
        writeln!(
            input,
            "{}",
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        )
        .unwrap();
    }
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":2,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    for _ in 0..40 {
        writeln!(input, "{}", json!({"jsonrpc":"2.0","method":"notifications/progress","params":{"progressToken":"test","progress":1}})).unwrap();
    }
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":4,"method":"ping"})).unwrap();
    input.flush().unwrap();
    for id in [1, 3, 2, 4] {
        let reply: Value =
            serde_json::from_str(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
        assert_eq!(reply["id"], id, "{reply}");
        if id == 3 {
            assert!(reply.get("error").is_some());
        } else {
            assert!(reply.get("result").is_some());
        }
    }
    drop(input);
    let _ = child.wait();
}
