use serde_json::{Value, json};
use std::{
    collections::HashSet,
    io::{BufRead, BufReader, Write},
    process::{Child, ChildStdin, Command, ExitStatus, Stdio},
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
        .env("WEB_TOOLS_ENABLED", "web_search")
        .env("WEB_TOOLS_DB", ":memory:")
        .env_remove("WEB_TOOLS_COORD_DB")
        .env_remove("WEB_TOOLS_COORD_GROUP")
        .env_remove("WEB_TOOLS_RATE_LIMITS")
        .env_remove("WEB_TOOLS_METRICS")
        .env_remove("SEARXNG_URL")
        .env_remove("MODEL_URL")
        .env_remove("MODEL_KEY")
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
        loop {
            let mut line = String::new();
            if output.read_line(&mut line).unwrap_or(0) == 0 || lines_tx.send(line).is_err() {
                break;
            }
        }
    });
    writeln!(input, "{}", json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"burst-test","version":"1"}}})).unwrap();
    let response: Value =
        serde_json::from_str(&lines_rx.recv_timeout(Duration::from_secs(5)).unwrap()).unwrap();
    assert!(response["result"].is_object(), "{response}");
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    (Server(child), input, lines_rx, resume_tx)
}

fn burst(mut input: ChildStdin, count: u64) -> (Receiver<bool>, Sender<()>) {
    let (done_tx, done_rx) = mpsc::channel();
    let (close_tx, close_rx) = mpsc::channel();
    thread::spawn(move || {
        let mut ok = true;
        for id in 2..count + 2 {
            if writeln!(
                input,
                "{}",
                json!({"jsonrpc":"2.0","id":id,"method":"ping"})
            )
            .is_err()
            {
                ok = false;
                break;
            }
        }
        let _ = done_tx.send(ok);
        if ok {
            let _ = close_rx.recv();
        }
    });
    (done_rx, close_tx)
}

fn collect(lines: &Receiver<String>, count: u64, deadline: Instant) -> (HashSet<u64>, bool) {
    let mut ids = HashSet::new();
    loop {
        if ids.len() == count as usize {
            return (ids, false);
        }
        let remaining = deadline.saturating_duration_since(Instant::now());
        match lines.recv_timeout(remaining) {
            Ok(raw) => {
                assert!(raw.ends_with('\n'), "unterminated response frame");
                let response: Value =
                    serde_json::from_str(&raw).expect("complete JSON-RPC response frame");
                assert_eq!(response["jsonrpc"], "2.0");
                let id = response["id"].as_u64().expect("response ID");
                assert!((2..count + 2).contains(&id), "unexpected response ID {id}");
                assert!(ids.insert(id), "duplicate response ID {id}");
                assert!(
                    response["result"].is_object(),
                    "unexpected response: {response}"
                );
            }
            Err(mpsc::RecvTimeoutError::Disconnected) => return (ids, true),
            Err(mpsc::RecvTimeoutError::Timeout) => {
                panic!("timed out after {} of {count} responses", ids.len())
            }
        }
    }
}

fn wait_exit(server: &mut Server) -> ExitStatus {
    let deadline = Instant::now() + Duration::from_secs(10);
    loop {
        if let Some(status) = server.0.try_wait().unwrap() {
            return status;
        }
        assert!(Instant::now() < deadline, "server failed to exit");
        thread::sleep(Duration::from_millis(10));
    }
}

#[test]
fn continuously_drained_client_receives_every_pipelined_ping() {
    const COUNT: u64 = 1000;
    let (mut server, input, lines, resume) = start();
    resume.send(()).unwrap();
    let (written, close) = burst(input, COUNT);
    let (ids, disconnected) = collect(&lines, COUNT, Instant::now() + Duration::from_secs(20));
    assert!(
        !disconnected && ids.len() == COUNT as usize,
        "session closed after {} of {COUNT} responses",
        ids.len()
    );
    assert!(written.recv_timeout(Duration::from_secs(5)).unwrap());
    close.send(()).unwrap();
    assert!(wait_exit(&mut server).success());
    assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
}

#[test]
fn temporarily_stalled_stdout_recovers_or_closes_the_session() {
    const COUNT: u64 = 4000;
    let (mut server, input, lines, resume) = start();
    let (written, close) = burst(input, COUNT);
    thread::sleep(Duration::from_millis(500));
    resume.send(()).unwrap();
    let (ids, disconnected) = collect(&lines, COUNT, Instant::now() + Duration::from_secs(20));
    if disconnected {
        // A fail-stop must end the session; a live session with missing replies is not recovery.
        let _ = wait_exit(&mut server);
        let _ = written.recv_timeout(Duration::from_secs(5)).unwrap();
    } else {
        assert_eq!(ids.len(), COUNT as usize);
        assert!(written.recv_timeout(Duration::from_secs(5)).unwrap());
        close.send(()).unwrap();
        assert!(wait_exit(&mut server).success());
        assert!(lines.recv_timeout(Duration::from_secs(1)).is_err());
    }
}
