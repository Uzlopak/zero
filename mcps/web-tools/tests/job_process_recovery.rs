//! End-to-end recovery from a process killed while a research job is running.
use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Read, Write},
    net::TcpListener,
    os::unix::fs::DirBuilderExt,
    path::{Path, PathBuf},
    process::{Child, ChildStdin, Command, Stdio},
    sync::mpsc::{self, Receiver},
    thread,
    time::Duration,
};

struct TempDir(PathBuf);
impl TempDir {
    fn new() -> Self {
        let path = std::env::temp_dir().join(format!("zero-job-recovery-{}", uuid::Uuid::new_v4()));
        std::fs::DirBuilder::new()
            .mode(0o700)
            .create(&path)
            .unwrap();
        Self(path)
    }
}
impl Drop for TempDir {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}
struct Server {
    child: Child,
    input: ChildStdin,
    output: Receiver<Value>,
}
impl Server {
    fn start(db: &Path, address: std::net::SocketAddr) -> Self {
        let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--tools=agent_tools")
            .env("WEB_TOOLS_DB", db)
            .env("MODEL_URL", format!("http://{address}/model"))
            .env("SEARXNG_URL", format!("http://{address}/search"))
            .env("MODEL_KEY", "private-model-key")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .spawn()
            .unwrap();
        let input = child.stdin.take().unwrap();
        let stdout = child.stdout.take().unwrap();
        let (tx, output) = mpsc::channel();
        thread::spawn(move || {
            for line in BufReader::new(stdout).lines() {
                let Ok(line) = line else { break };
                let value = serde_json::from_str(&line).expect("JSON-RPC response");
                if tx.send(value).is_err() {
                    break;
                }
            }
        });
        let mut server = Self {
            child,
            input,
            output,
        };
        server.send(json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}));
        assert_eq!(server.read()["id"], 1);
        server.send(json!({"jsonrpc":"2.0","method":"notifications/initialized"}));
        server
    }
    fn send(&mut self, value: Value) {
        writeln!(self.input, "{value}").unwrap();
        self.input.flush().unwrap();
    }
    fn read(&self) -> Value {
        self.output
            .recv_timeout(Duration::from_secs(10))
            .expect("server response")
    }
    fn call(&mut self, id: u32, name: &str, args: Value) -> Value {
        self.send(json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":name,"arguments":args}}));
        let response = self.read();
        assert_eq!(response["id"], id, "{response}");
        response
    }
}
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}

#[test]
fn killed_process_releases_store_and_recovers_completed_and_running_jobs() {
    let dir = TempDir::new();
    let db = dir.0.join("jobs.sqlite3");
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let address = listener.local_addr().unwrap();
    let (blocked_tx, blocked_rx) = mpsc::channel();
    let provider = thread::spawn(move || {
        for step in 0..4 {
            let (mut socket, _) = listener.accept().unwrap();
            socket
                .set_read_timeout(Some(Duration::from_secs(10)))
                .unwrap();
            let mut input = [0; 8192];
            let n = socket.read(&mut input).unwrap();
            let request = String::from_utf8_lossy(&input[..n]);
            if step == 3 {
                assert!(request.starts_with("POST /model"));
                blocked_tx.send(()).unwrap();
                while socket.read(&mut input).is_ok_and(|n| n > 0) {}
                break;
            }
            let body = match step {
                0 => { assert!(request.starts_with("POST /model")); json!({"choices":[{"message":{"content":"{\"queries\":[\"topic\"]}"}}]}) }
                1 => { assert!(request.starts_with("GET /search?")); json!({"results":[{"url":"https://example.invalid/doc","title":"Evidence","content":"A useful source"}]}) }
                _ => { assert!(request.starts_with("POST /model")); json!({"choices":[{"message":{"content":"{\"text\":\"A finding [1].\",\"sourceIds\":[1]}"}}]}) }
            }.to_string();
            write!(socket, "HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).unwrap();
        }
    });
    let mut server = Server::start(&db, address);
    let completed = server.call(2, "agent_run", json!({"query":"topic"}));
    let completed = &completed["result"]["structuredContent"];
    assert_eq!(completed["status"], "completed", "{completed}");
    assert_eq!(completed["output"]["text"], "A finding [1].");
    let completed_id = completed["id"].as_str().unwrap().to_owned();
    server.send(json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"private-objective"},"_meta":{"progressToken":"run"}}}));
    let progress = server.read();
    let running_id = progress["params"]["message"]
        .as_str()
        .unwrap()
        .split_whitespace()
        .find(|s| s.starts_with("agent_run_"))
        .unwrap()
        .trim_end_matches('.')
        .to_owned();
    blocked_rx.recv_timeout(Duration::from_secs(10)).unwrap();
    let running = server.call(7, "agent_run_status", json!({"runId":running_id}));
    assert_eq!(
        running["result"]["structuredContent"]["status"], "running",
        "{running}"
    );
    server.child.kill().unwrap();
    server.child.wait().unwrap();
    drop(server);
    provider.join().unwrap();

    // Opening the same database in a new process verifies the exclusive lock
    // was released by process death, as well as running-job recovery.
    let mut restarted = Server::start(&db, address);
    let recovered = restarted.call(4, "agent_run_status", json!({"runId":running_id}));
    let state = &recovered["result"]["structuredContent"];
    assert_eq!(state["status"], "cancelled", "{recovered}");
    assert!(!recovered.to_string().contains("private-objective"));
    assert!(!recovered.to_string().contains("private-model-key"));
    let saved = restarted.call(5, "agent_run_status", json!({"runId":completed_id}));
    assert_eq!(saved["result"]["structuredContent"], *completed, "{saved}");
}
