use serde_json::{Value, json};
use std::{
    collections::HashSet,
    io::{BufRead, BufReader, Write},
    process::{Child, ChildStdin, Command, Stdio},
    sync::mpsc::{self, Receiver, Sender},
    thread,
    time::{Duration, Instant},
};

struct Server(Child);
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

fn start() -> (Server, ChildStdin, Receiver<String>, Sender<()>) {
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
    let (lines_tx, lines_rx) = mpsc::channel();
    let (resume_tx, resume_rx) = mpsc::channel();
    thread::spawn(move || {
        let mut output = BufReader::new(output);
        let mut first = String::new();
        if output.read_line(&mut first).unwrap_or(0) == 0 || lines_tx.send(first).is_err() {
            return;
        }
        if resume_rx.recv().is_err() {
            return;
        }
        for line in output.lines() {
            match line {
                Ok(line) => {
                    if lines_tx.send(line).is_err() {
                        break;
                    }
                }
                Err(_) => break,
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    input.flush().unwrap();
    let response: Value =
        serde_json::from_str(&lines_rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    assert_eq!(response["id"], 1, "{response}");
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    input.flush().unwrap();
    (Server(child), input, lines_rx, resume_tx)
}

fn wait_for_exit(server: &mut Server) {
    let until = Instant::now() + Duration::from_secs(10);
    loop {
        if let Some(status) = server.0.try_wait().unwrap() {
            assert!(status.success(), "{status}");
            return;
        }
        assert!(
            Instant::now() < until,
            "server did not stop after stdin EOF"
        );
        thread::sleep(Duration::from_millis(10));
    }
}

#[test]
fn eof_after_invalid_frame_delivers_the_diagnostic() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    writeln!(input, "{}", r#"{"jsonrpc":"2.0","id":100,"method":"tools/call","params":{"name":"agent_run","arguments":{"input":{"secret":"private","score":1e400}}}}"#).unwrap();
    input.flush().unwrap();
    drop(input);
    let raw = lines.recv_timeout(Duration::from_secs(5)).unwrap();
    let response: Value = serde_json::from_str(&raw).unwrap();
    assert_eq!(response["id"], 100, "{response}");
    assert_eq!(response["error"]["code"], -32602, "{response}");
    assert!(
        response["error"]["message"]
            .as_str()
            .unwrap()
            .contains("finite"),
        "{response}"
    );
    assert!(!raw.contains("private"), "{raw}");
    wait_for_exit(&mut server);
}

#[test]
fn unicode_invalid_call_followed_by_eof_receives_diagnostic() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    writeln!(input, "{}", r#"{"jsonrpc":"2.0","id":100,"method":"tools/call","params":{"name":"agent_run","arguments":{"secret":"private","value":"\ud800"}}}"#).unwrap();
    drop(input);
    let raw = lines.recv_timeout(Duration::from_secs(5)).unwrap();
    let response: Value = serde_json::from_str(&raw).unwrap();
    assert_eq!(response["id"], 100);
    assert_eq!(response["error"]["code"], -32602);
    assert!(
        response["error"]["message"]
            .as_str()
            .unwrap()
            .contains("Unicode")
    );
    assert!(!raw.contains("private"));
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn unicode_invalid_call_then_ping_has_one_correlated_error() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    writeln!(input, "{}", r#"{"jsonrpc":"2.0","id":"bad","method":"tools/call","params":{"name":"agent_run","arguments":{"secret":"private","value":"\udc00"}}}"#).unwrap();
    writeln!(
        input,
        "{}",
        r#"{"jsonrpc":"2.0","id":101,"method":"ping","extra":"\ud83d\ude00"}"#
    )
    .unwrap();
    drop(input);
    let mut ids = HashSet::new();
    for _ in 0..2 {
        let raw = lines.recv_timeout(Duration::from_secs(5)).unwrap();
        assert!(!raw.contains("private"));
        let response: Value = serde_json::from_str(&raw).unwrap();
        if response["id"] == "bad" {
            assert!(ids.insert("bad"));
            assert_eq!(response["error"]["code"], -32602);
            assert!(
                response["error"]["message"]
                    .as_str()
                    .unwrap()
                    .contains("Unicode")
            );
        } else {
            assert_eq!(response["id"], 101);
            assert!(ids.insert("ping"));
            assert!(response.get("result").is_some());
        }
    }
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn unicode_argument_positions_and_ambiguous_envelopes() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    for (id, arguments) in [
        (201, r#"{"query":"\ud800"}"#),
        (202, r#"{"url":"https://example.test/\udc00"}"#),
        (203, r#"{"nested":{"\ud800":true}}"#),
        (204, r#"{"schema":["\udfff"]}"#),
        (205, r#"{"query":"\ud800","number":1e400}"#),
    ] {
        writeln!(input, r#"{{"jsonrpc":"2.0","id":{id},"method":"tools/call","params":{{"name":"agent_run","arguments":{arguments}}}}}"#).unwrap();
    }
    writeln!(input, "{}", r#"{"jsonrpc":"2.0","method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800"}}}"#).unwrap();
    writeln!(
        input,
        "{}",
        r#"{"jsonrpc":"2.0","id":206,"method":"ping","extra":"\\ud800"}"#
    )
    .unwrap();
    drop(input);
    let mut ids = HashSet::new();
    for _ in 0..6 {
        let response: Value =
            serde_json::from_str(&lines.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
        let id = response["id"].as_u64().unwrap();
        assert!(ids.insert(id), "duplicate response: {response}");
        if id == 206 {
            assert!(response.get("result").is_some(), "{response}");
        } else {
            assert!((201..=205).contains(&id), "{response}");
            assert_eq!(response["error"]["code"], -32602, "{response}");
        }
    }
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn blocked_stdout_drains_all_diagnostics_and_subsequent_valid_ping() {
    let (mut server, mut input, lines, resume) = start();
    let (done_tx, done_rx) = mpsc::channel();
    const COUNT: usize = 400;
    let writer = thread::spawn(move || {
        for i in 0..COUNT {
            let id = format!("{i}:{}", "x".repeat(1500));
            let frame = json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":"agent_run","arguments":{"secret":"private","score":"OVERFLOW_MARKER"}}}).to_string().replace("\"OVERFLOW_MARKER\"", "1e400");
            writeln!(input, "{frame}").unwrap();
            if i % 8 == 0 {
                writeln!(
                    input,
                    "{}",
                    json!({"jsonrpc":"2.0","id":20000+i,"method":"ping"})
                )
                .unwrap();
            }
        }
        writeln!(
            input,
            "{}",
            json!({"jsonrpc":"2.0","id":9999,"method":"ping"})
        )
        .unwrap();
        input.flush().unwrap();
        drop(input);
        let _ = done_tx.send(());
    });
    assert!(
        done_rx.recv_timeout(Duration::from_millis(250)).is_err(),
        "writer did not encounter stdout backpressure"
    );
    resume.send(()).unwrap();
    let mut seen = HashSet::new();
    let mut pings = HashSet::new();
    for _ in 0..(COUNT + COUNT / 8 + 1) {
        let raw = lines.recv_timeout(Duration::from_secs(20)).unwrap();
        assert!(!raw.contains("private"));
        let response: Value =
            serde_json::from_str(&raw).unwrap_or_else(|e| panic!("invalid frame {e}: {raw:?}"));
        if let Some(id) = response["id"].as_u64() {
            assert!(response.get("result").is_some(), "{response}");
            assert!(pings.insert(id), "duplicate ping response {id}");
        } else {
            let id = response["id"].as_str().expect("diagnostic ID");
            assert!(seen.insert(id.to_owned()), "duplicate diagnostic ID");
            assert_eq!(response["error"]["code"], -32602, "{response}");
        }
    }
    let expected_ids: HashSet<_> = (0..COUNT)
        .map(|i| format!("{i}:{}", "x".repeat(1500)))
        .collect();
    assert_eq!(seen, expected_ids);
    let mut expected_pings: HashSet<_> = (0..COUNT).step_by(8).map(|i| 20000 + i as u64).collect();
    expected_pings.insert(9999);
    assert_eq!(pings, expected_pings);
    done_rx.recv_timeout(Duration::from_secs(5)).unwrap();
    writer.join().unwrap();
    wait_for_exit(&mut server);
}

#[test]
fn malformed_frame_then_ping_has_one_parse_error_and_one_result() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    writeln!(input, "{{\"jsonrpc\":").unwrap();
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","id":321,"method":"ping"})
    )
    .unwrap();
    drop(input);
    let mut replies = Vec::new();
    for _ in 0..2 {
        replies.push(
            serde_json::from_str::<Value>(&lines.recv_timeout(Duration::from_secs(5)).unwrap())
                .unwrap(),
        );
    }
    assert!(
        replies
            .iter()
            .any(|r| r["id"].is_null() && r["error"]["code"] == -32700),
        "{replies:?}"
    );
    assert!(
        replies
            .iter()
            .any(|r| r["id"] == 321 && r.get("result").is_some()),
        "{replies:?}"
    );
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn invalid_envelopes_and_partial_eof_are_bounded_and_correlated() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    input.write_all(b"\xff\n").unwrap();
    writeln!(
        input,
        "{}",
        r#"{"jsonrpc":"2.0","id":true,"method":"ping"}"#
    )
    .unwrap();
    writeln!(
        input,
        "{}",
        r#"{"jsonrpc":"2.0","id":42,"method":"tools/call","params":42}"#
    )
    .unwrap();
    writeln!(
        input,
        "{}",
        r#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#
    )
    .unwrap();
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","id":43,"method":"ping"})
    )
    .unwrap();
    write!(input, "{{\"jsonrpc\":").unwrap();
    drop(input);
    let mut replies = Vec::new();
    for _ in 0..5 {
        replies.push(
            serde_json::from_str::<Value>(&lines.recv_timeout(Duration::from_secs(5)).unwrap())
                .unwrap(),
        );
    }
    assert_eq!(
        replies
            .iter()
            .filter(|r| r["id"].is_null() && r["error"]["code"] == -32700)
            .count(),
        2,
        "{replies:?}"
    );
    assert_eq!(
        replies
            .iter()
            .filter(|r| r["id"].is_null() && r["error"]["code"] == -32600)
            .count(),
        1,
        "{replies:?}"
    );
    assert!(
        replies
            .iter()
            .any(|r| r["id"] == 42 && r["error"]["code"] == -32602)
    );
    assert!(
        replies
            .iter()
            .any(|r| r["id"] == 43 && r.get("result").is_some())
    );
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn oversized_request_fails_closed_without_a_response() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    let frame = format!(
        "{{\"jsonrpc\":\"2.0\",\"id\":88,\"method\":\"ping\",\"padding\":\"{}\"}}",
        "x".repeat(1024 * 1024)
    );
    let _ = writeln!(input, "{frame}");
    drop(input);
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn duplicate_notification_and_response_do_not_generate_replies() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    for frame in [
        r#"{"jsonrpc":"2.0","method":"notifications/progress","params":{"x":1,"x":2}}"#,
        r#"{"jsonrpc":"2.0","id":50,"result":{"x":1,"x":2}}"#,
        r#"{"jsonrpc":"2.0","id":51,"error":{"code":1,"message":"x","data":{"x":1,"x":2}}}"#,
        r#"{"jsonrpc":"2.0","id":52,"method":"tools/call","params":{"name":"x","arguments":{"x":1,"x":2}}}"#,
        r#"{"jsonrpc":"2.0","id":53,"method":"ping"}"#,
    ] {
        writeln!(input, "{frame}").unwrap();
    }
    drop(input);
    let replies: Vec<Value> = (0..2)
        .map(|_| {
            serde_json::from_str(&lines.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap()
        })
        .collect();
    assert!(
        replies
            .iter()
            .any(|r| r["id"] == 52 && r["error"]["code"] == -32600),
        "{replies:?}"
    );
    assert!(
        replies
            .iter()
            .any(|r| r["id"] == 53 && r.get("result").is_some()),
        "{replies:?}"
    );
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn ambiguous_duplicate_envelope_fails_closed_even_with_invalid_unicode() {
    let (mut server, mut input, lines, resume) = start();
    resume.send(()).unwrap();
    writeln!(input, "{}", r#"{"jsonrpc":"2.0","id":999,"id":999,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800"}}}"#).unwrap();
    drop(input);
    wait_for_exit(&mut server);
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn oversized_response_and_unterminated_frame_fail_closed() {
    for prefix in [
        r#"{"jsonrpc":"2.0","id":3,"result":"#,
        r#"{"jsonrpc":"2.0","id":4,"method":"ping","padding":"#,
    ] {
        let (mut server, mut input, lines, resume) = start();
        resume.send(()).unwrap();
        let _ = write!(input, "{prefix}{}", "x".repeat(1024 * 1024));
        drop(input);
        wait_for_exit(&mut server);
        assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
    }
}

#[test]
fn mixed_invalid_tokens_and_nested_duplicates_fail_closed() {
    for frame in [
        r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"bad":1e400,"x":1,"x":2}}}"#,
        r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"x":1,"x":2,"bad":1e400}}}"#,
        r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"bad":"\ud800","x":1,"x":2}}}"#,
        r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"x":1,"x":2,"bad":"\ud800"}}}"#,
        r#"{"jsonrpc":"2.0","id":1,"result":{"bad":1e400,"x":1,"x":2}}"#,
        r#"{"jsonrpc":"2.0","method":"notifications/progress","params":{"bad":"\ud800","x":1,"x":2}}"#,
    ] {
        let (mut server, mut input, lines, resume) = start();
        resume.send(()).unwrap();
        writeln!(input, "{frame}").unwrap();
        drop(input);
        wait_for_exit(&mut server);
        assert!(
            lines.recv_timeout(Duration::from_secs(1)).is_err(),
            "{frame}"
        );
    }
}
