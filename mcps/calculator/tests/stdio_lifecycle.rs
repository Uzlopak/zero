use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Write},
    process::{Command, Stdio},
    sync::mpsc,
    time::Duration,
};

#[test]
fn malformed_requests_are_correlated_and_notifications_are_not_answered() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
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
    let read = || -> Value {
        serde_json::from_str(&rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap()
    };
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}),
    );
    assert_eq!(read()["id"], 1);
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":"bad","method":"tools/call","params":{"name":123}}),
    );
    let error = read();
    assert_eq!(error["id"], "bad");
    assert!(error["error"].is_object());
    writeln!(input, "{{\"jsonrpc\":\"2.0\",\"id\":\"duplicate\",\"method\":\"tools/call\",\"params\":{{\"name\":\"calculate\",\"arguments\":{{\"expression\":\"1\",\"expression\":\"2\"}}}}}}").unwrap();
    input.flush().unwrap();
    let duplicate = read();
    assert_eq!(duplicate["id"], "duplicate");
    assert!(duplicate["error"].is_object());
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":{}}}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":9,"result":{"unexpected":true}}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":"good","method":"ping"}),
    );
    let response = read();
    assert_eq!(response["id"], "good");
    assert_eq!(response["result"], json!({}));
    for _ in 0..300 {
        send(
            &mut input,
            json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":"repeat"}}),
        );
        send(
            &mut input,
            json!({"jsonrpc":"2.0","id":"repeat","method":"ping"}),
        );
        let response = read();
        assert_eq!(response["id"], "repeat");
        assert_eq!(response["result"], json!({}));
    }
    drop(input);
    assert!(child.wait().unwrap().success());
    reader.join().unwrap();
}

#[test]
fn stalled_stdout_closes_session_even_with_stdin_open() {
    use std::{thread, time::Instant};
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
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
    assert!(serde_json::from_str::<Value>(&line).unwrap()["result"].is_object());
    let (release, done) = mpsc::channel::<()>();
    let sender = thread::spawn(move || {
        let _ = writeln!(
            input,
            "{}",
            json!({"jsonrpc":"2.0","method":"notifications/initialized"})
        );
        for id in 2..2000 {
            if writeln!(
                input,
                "{}",
                json!({"jsonrpc":"2.0","id":id,"method":"tools/list","params":{}})
            )
            .is_err()
            {
                break;
            }
        }
        let _ = input.flush();
        let _ = done.recv();
    });
    let deadline = Instant::now() + Duration::from_secs(40);
    let exited = loop {
        if child.try_wait().unwrap().is_some() {
            break true;
        }
        if Instant::now() >= deadline {
            break false;
        }
        thread::sleep(Duration::from_millis(20));
    };
    if !exited {
        child.kill().unwrap();
        child.wait().unwrap();
    }
    drop(output);
    let _ = release.send(());
    sender.join().unwrap();
    assert!(exited, "stalled stdout prevented session shutdown");
}

#[test]
fn unrepresentable_notification_fails_closed_without_a_reply() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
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
    assert!(serde_json::from_str::<Value>(&line).unwrap()["result"].is_object());
    writeln!(input, "{{\"jsonrpc\":\"2.0\",\"method\":\"notifications/cancelled\",\"params\":{{\"requestId\":1e9999}}}}").unwrap();
    input.flush().unwrap();
    drop(input);
    line.clear();
    assert_eq!(output.read_line(&mut line).unwrap(), 0);
    assert!(child.wait().unwrap().success());
}
