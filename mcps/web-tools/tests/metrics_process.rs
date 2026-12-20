use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Read, Write},
    net::TcpListener,
    process::{Command, Stdio},
    sync::mpsc,
    time::{Duration, Instant},
};
use zero_web_tools::metrics::{Counter, DurationMetric};

fn run(enabled: bool) -> (Vec<Value>, String) {
    let provider = TcpListener::bind("127.0.0.1:0").unwrap();
    provider.set_nonblocking(true).unwrap();
    let endpoint = format!("http://{}/search", provider.local_addr().unwrap());
    let worker = std::thread::spawn(move || {
        let deadline = Instant::now() + Duration::from_secs(5);
        loop {
            match provider.accept() {
                Ok((mut stream, _)) => {
                    let mut request = [0; 4096];
                    stream
                        .set_read_timeout(Some(Duration::from_secs(1)))
                        .unwrap();
                    let _ = stream.read(&mut request);
                    stream.write_all(b"HTTP/1.1 503 Service Unavailable\r\nRetry-After: 10\r\nContent-Length: 0\r\nConnection: close\r\n\r\n").unwrap();
                    break;
                }
                Err(error)
                    if error.kind() == std::io::ErrorKind::WouldBlock
                        && Instant::now() < deadline =>
                {
                    std::thread::sleep(Duration::from_millis(10))
                }
                Err(error) => panic!("provider: {error}"),
            }
        }
    });
    let mut command = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"));
    command
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_ENABLED", "web_fetch,web_search")
        .env("SEARXNG_URL", endpoint)
        .env_remove("WEB_TOOLS_COORD_DB")
        .env_remove("WEB_TOOLS_COORD_GROUP")
        .env_remove("WEB_TOOLS_RATE_LIMITS")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped());
    if enabled {
        command.env("WEB_TOOLS_METRICS", "stderr");
    } else {
        command.env_remove("WEB_TOOLS_METRICS");
    }
    let mut child = command.spawn().unwrap();
    let mut input = child.stdin.take().unwrap();
    let stdout = child.stdout.take().unwrap();
    let (sender, receiver) = mpsc::channel();
    std::thread::spawn(move || {
        for line in BufReader::new(stdout).lines() {
            if sender.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    let first = receiver.recv_timeout(Duration::from_secs(5)).unwrap();
    let first: Value = serde_json::from_str(&first).unwrap();
    assert!(first["result"].is_object());
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"web_fetch","arguments":{"urls":["http://127.0.0.1/private-diagnostic-secret"]}}})).unwrap();
    let second = receiver.recv_timeout(Duration::from_secs(5)).unwrap();
    let second: Value = serde_json::from_str(&second).unwrap();
    assert_eq!(second["id"], 2);
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"private-search-secret"}}})).unwrap();
    let third = receiver.recv_timeout(Duration::from_secs(5)).unwrap();
    let third: Value = serde_json::from_str(&third).unwrap();
    assert_eq!(third["id"], 3);
    assert_eq!(third["result"]["isError"], true);
    worker.join().unwrap();
    drop(input);
    let deadline = Instant::now() + Duration::from_secs(5);
    let status = loop {
        if let Some(status) = child.try_wait().unwrap() {
            break status;
        }
        if Instant::now() >= deadline {
            let _ = child.kill();
            let _ = child.wait();
            panic!("server did not stop");
        }
        std::thread::sleep(Duration::from_millis(10));
    };
    assert!(status.success());
    let mut stderr = String::new();
    child
        .stderr
        .take()
        .unwrap()
        .read_to_string(&mut stderr)
        .unwrap();
    (vec![first, second, third], stderr)
}

#[test]
fn metrics_are_opt_in_numeric_and_never_enter_stdout() {
    let (_, disabled) = run(false);
    assert!(!disabled.contains("web_tools_metrics"));
    let (responses, enabled) = run(true);
    assert!(!format!("{responses:?}").contains("web_tools_metrics"));
    assert!(!enabled.contains("private-diagnostic-secret"));
    assert!(!enabled.contains("private-search-secret"));
    let line = enabled
        .lines()
        .find_map(|line| line.strip_prefix("web_tools_metrics "))
        .expect("final snapshot");
    let snapshot: Value = serde_json::from_str(line).unwrap();
    assert!(
        snapshot["counters"]
            .as_array()
            .unwrap()
            .iter()
            .all(Value::is_u64)
    );
    assert_eq!(snapshot["counters"][Counter::SearchAttempt as usize], 1);
    assert_eq!(snapshot["counters"][Counter::SearchOperation as usize], 1);
    assert_eq!(snapshot["counters"][Counter::SearchFailure as usize], 1);
    assert_eq!(snapshot["counters"][Counter::PageOperation as usize], 1);
    assert_eq!(snapshot["counters"][Counter::PageFailure as usize], 1);
    let page = snapshot["durations"][DurationMetric::Page as usize]
        .as_array()
        .unwrap();
    assert!(
        page.iter()
            .map(|value| value.as_u64().unwrap())
            .sum::<u64>()
            > 0
    );
}

#[test]
fn cancelled_search_is_counted_separately_and_closes_provider_connection() {
    let provider = TcpListener::bind("127.0.0.1:0").unwrap();
    let endpoint = format!("http://{}/search", provider.local_addr().unwrap());
    let (started_tx, started_rx) = mpsc::channel();
    let (closed_tx, closed_rx) = mpsc::channel();
    std::thread::spawn(move || {
        let (mut stream, _) = provider.accept().unwrap();
        stream
            .set_read_timeout(Some(Duration::from_secs(5)))
            .unwrap();
        let mut data = [0; 4096];
        let count = stream.read(&mut data).unwrap();
        assert!(count > 0);
        started_tx.send(()).unwrap();
        let closed = matches!(stream.read(&mut data), Ok(0));
        let _ = closed_tx.send(closed);
    });
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_ENABLED", "web_search")
        .env("WEB_TOOLS_METRICS", "stderr")
        .env("SEARXNG_URL", endpoint)
        .env_remove("WEB_TOOLS_COORD_DB")
        .env_remove("WEB_TOOLS_COORD_GROUP")
        .env_remove("WEB_TOOLS_RATE_LIMITS")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let stdout = child.stdout.take().unwrap();
    let (sender, receiver) = mpsc::channel();
    std::thread::spawn(move || {
        for line in BufReader::new(stdout).lines() {
            if sender.send(line.unwrap()).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}})).unwrap();
    assert!(
        serde_json::from_str::<Value>(&receiver.recv_timeout(Duration::from_secs(5)).unwrap())
            .unwrap()["result"]
            .is_object()
    );
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"private-cancel-secret"}}})).unwrap();
    started_rx.recv_timeout(Duration::from_secs(5)).unwrap();
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":2}})
    )
    .unwrap();
    assert!(
        closed_rx.recv_timeout(Duration::from_secs(5)).unwrap(),
        "cancelled request must close its provider connection"
    );
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":3,"method":"ping"})).unwrap();
    let ping: Value =
        serde_json::from_str(&receiver.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    assert_eq!(ping["id"], 3);
    drop(input);
    let deadline = Instant::now() + Duration::from_secs(5);
    loop {
        if let Some(status) = child.try_wait().unwrap() {
            assert!(status.success());
            break;
        }
        if Instant::now() >= deadline {
            let _ = child.kill();
            let _ = child.wait();
            panic!("server did not stop");
        }
        std::thread::sleep(Duration::from_millis(10));
    }
    let mut stderr = String::new();
    child
        .stderr
        .take()
        .unwrap()
        .read_to_string(&mut stderr)
        .unwrap();
    assert!(!stderr.contains("private-cancel-secret"));
    let line = stderr
        .lines()
        .find_map(|line| line.strip_prefix("web_tools_metrics "))
        .expect("final snapshot");
    let snapshot: Value = serde_json::from_str(line).unwrap();
    assert_eq!(snapshot["counters"][Counter::SearchOperation as usize], 1);
    assert_eq!(snapshot["counters"][Counter::SearchAttempt as usize], 1);
    assert_eq!(snapshot["counters"][Counter::SearchCancelled as usize], 1);
    assert_eq!(snapshot["counters"][Counter::SearchFailure as usize], 0);
    let buckets = snapshot["durations"][DurationMetric::Search as usize]
        .as_array()
        .unwrap();
    assert_eq!(
        buckets
            .iter()
            .map(|value| value.as_u64().unwrap())
            .sum::<u64>(),
        1
    );
}
