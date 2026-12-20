#![cfg(target_os = "linux")]
use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Read, Write},
    net::TcpListener,
    path::PathBuf,
    process::{Child, ChildStdin, Command, Stdio},
    sync::{
        Arc,
        atomic::{AtomicBool, AtomicUsize, Ordering},
        mpsc,
    },
    time::Duration,
};

struct Fixture(PathBuf);
impl Fixture {
    fn new() -> Self {
        Self(
            PathBuf::from(std::env::var_os("HOME").unwrap())
                .join(format!(".zero-rate-e2e-{}", uuid::Uuid::new_v4())),
        )
    }
    fn db(&self) -> PathBuf {
        self.0.join("rates.sqlite")
    }
}
impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}
struct Server {
    child: Child,
    input: ChildStdin,
    lines: mpsc::Receiver<String>,
}
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.child.kill();
        let _ = self.child.wait();
    }
}
impl Server {
    fn start(db: &std::path::Path, endpoint: &str, capacity: u32) -> Self {
        let limits = json!({"search":{"scope":"shared-account","capacity":capacity,"refill_ms":60000,"max_wait_ms":0}}).to_string();
        let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--tools=web_search")
            .env("WEB_TOOLS_ENABLED", "web_search")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("WEB_TOOLS_COORD_DB", db)
            .env("WEB_TOOLS_COORD_GROUP", "integration")
            .env("WEB_TOOLS_RATE_LIMITS", limits)
            .env("SEARXNG_URL", endpoint)
            .env_remove("MODEL_URL")
            .env_remove("MODEL_KEY")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .spawn()
            .unwrap();
        let input = child.stdin.take().unwrap();
        let stdout = child.stdout.take().unwrap();
        let (sender, lines) = mpsc::channel();
        std::thread::spawn(move || {
            for line in BufReader::new(stdout).lines() {
                if sender.send(line.unwrap()).is_err() {
                    break;
                }
            }
        });
        let mut server = Self {
            child,
            input,
            lines,
        };
        server.send(json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}));
        assert!(server.read()["result"].is_object());
        server.send(json!({"jsonrpc":"2.0","method":"notifications/initialized"}));
        server
    }
    fn send(&mut self, value: Value) {
        writeln!(self.input, "{value}").unwrap();
        self.input.flush().unwrap();
    }
    fn read(&self) -> Value {
        serde_json::from_str(
            &self
                .lines
                .recv_timeout(Duration::from_secs(8))
                .expect("MCP response"),
        )
        .unwrap()
    }
    fn search(&mut self, id: u64) {
        self.send(json!({"jsonrpc":"2.0","id":id,"method":"tools/call","params":{"name":"web_search","arguments":{"query":"private test objective"}}}));
    }

    fn start_launcher(db: &std::path::Path, rules: &std::path::Path, endpoint: &str) -> Self {
        let mut child = Command::new(concat!(env!("CARGO_MANIFEST_DIR"), "/bin/web-tools-shared"))
            .arg("--tools=web_search")
            .env(
                "WEB_TOOLS_SERVER_BINARY",
                env!("CARGO_BIN_EXE_zero-web-tools"),
            )
            .env("WEB_TOOLS_RATES_FILE", rules)
            .env("WEB_TOOLS_COORD_DB", db)
            .env_remove("WEB_TOOLS_COORD_GROUP")
            .env_remove("WEB_TOOLS_RATE_LIMITS")
            .env("WEB_TOOLS_ENABLED", "web_search")
            .env("WEB_TOOLS_DB", ":memory:")
            .env("SEARXNG_URL", endpoint)
            .env_remove("MODEL_URL")
            .env_remove("MODEL_KEY")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .stderr(Stdio::null())
            .spawn()
            .unwrap();
        let input = child.stdin.take().unwrap();
        let stdout = child.stdout.take().unwrap();
        let (sender, lines) = mpsc::channel();
        std::thread::spawn(move || {
            for line in BufReader::new(stdout).lines() {
                if sender.send(line.unwrap()).is_err() {
                    break;
                }
            }
        });
        let mut server = Self {
            child,
            input,
            lines,
        };
        server.send(json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"launcher-test","version":"1"}}}));
        assert!(server.read()["result"].is_object());
        server.send(json!({"jsonrpc":"2.0","method":"notifications/initialized"}));
        server
    }
}
fn provider(
    status: &str,
) -> (
    String,
    Arc<AtomicUsize>,
    Arc<AtomicBool>,
    std::thread::JoinHandle<()>,
) {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    listener.set_nonblocking(true).unwrap();
    let endpoint = format!("http://{}/search", listener.local_addr().unwrap());
    let calls = Arc::new(AtomicUsize::new(0));
    let stop = Arc::new(AtomicBool::new(false));
    let observed = calls.clone();
    let finished = stop.clone();
    let status = status.to_owned();
    let thread = std::thread::spawn(move || {
        while !finished.load(Ordering::Acquire) {
            match listener.accept() {
                Ok((mut stream, _)) => {
                    observed.fetch_add(1, Ordering::AcqRel);
                    let mut request = [0; 4096];
                    stream
                        .set_read_timeout(Some(Duration::from_secs(2)))
                        .unwrap();
                    let _ = stream.read(&mut request);
                    let body = if status == "200 OK" {
                        r#"{"results":[{"url":"https://example.org/","title":"Local fixture"}]}"#
                    } else {
                        "unavailable"
                    };
                    let _ = stream.write_all(format!("HTTP/1.1 {status}\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes());
                }
                Err(error) if error.kind() == std::io::ErrorKind::WouldBlock => {
                    std::thread::sleep(Duration::from_millis(5))
                }
                Err(error) => panic!("provider: {error}"),
            }
        }
    });
    (endpoint, calls, stop, thread)
}

#[test]
fn independent_stdio_processes_share_search_budget_and_detect_conflicts() {
    let fixture = Fixture::new();
    let (endpoint, calls, stop, thread) = provider("200 OK");
    let mut first = Server::start(&fixture.db(), &endpoint, 1);
    let mut second = Server::start(&fixture.db(), &endpoint, 1);
    first.search(10);
    second.search(11);
    let results = [first.read(), second.read()];
    let success = results
        .iter()
        .filter(|value| value["result"]["isError"] != true)
        .count();
    assert_eq!(success, 1, "{results:?}");
    assert_eq!(calls.load(Ordering::Acquire), 1);
    assert!(
        results.iter().any(
            |value| value.to_string().to_ascii_lowercase().contains("rate")
                || value
                    .to_string()
                    .to_ascii_lowercase()
                    .contains("coordination")
        ),
        "{results:?}"
    );
    let mut conflict = Server::start(&fixture.db(), &endpoint, 2);
    conflict.search(12);
    let failure = conflict.read();
    assert!(
        failure.to_string().to_ascii_lowercase().contains("policy"),
        "{failure}"
    );
    assert_eq!(calls.load(Ordering::Acquire), 1);
    let db = rusqlite::Connection::open(fixture.db()).unwrap();
    let rows: Vec<String> = db
        .prepare("SELECT group_name || ':' || scope FROM budgets")
        .unwrap()
        .query_map([], |row| row.get(0))
        .unwrap()
        .map(Result::unwrap)
        .collect();
    assert_eq!(rows, ["integration:provider:shared-account"]);
    assert!(!rows.join(" ").contains("private"));
    drop(db);
    drop(conflict);
    drop(second);
    drop(first);
    stop.store(true, Ordering::Release);
    thread.join().unwrap();
}

#[test]
fn committed_search_permit_survives_stdio_process_death() {
    struct ProviderGuard(Arc<AtomicBool>, Option<std::thread::JoinHandle<()>>);
    impl Drop for ProviderGuard {
        fn drop(&mut self) {
            self.0.store(true, Ordering::Release);
            if let Some(thread) = self.1.take() {
                let _ = thread.join();
            }
        }
    }
    let fixture = Fixture::new();
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    listener.set_nonblocking(true).unwrap();
    let endpoint = format!("http://{}/search", listener.local_addr().unwrap());
    let calls = Arc::new(AtomicUsize::new(0));
    let stop = Arc::new(AtomicBool::new(false));
    let observed = calls.clone();
    let finished = stop.clone();
    let (admitted, admitted_rx) = mpsc::channel();
    let (release, release_rx) = mpsc::channel();
    let (released, released_rx) = mpsc::channel();
    let thread = std::thread::spawn(move || {
        while !finished.load(Ordering::Acquire) {
            match listener.accept() {
                Ok((mut stream, _)) => {
                    let count = observed.fetch_add(1, Ordering::AcqRel);
                    stream
                        .set_read_timeout(Some(Duration::from_secs(2)))
                        .unwrap();
                    let mut request = [0; 4096];
                    let _ = stream.read(&mut request);
                    if count == 0 {
                        if admitted.send(()).is_err() {
                            return;
                        }
                        let _ = release_rx.recv_timeout(Duration::from_secs(8));
                        drop(stream);
                        let _ = released.send(());
                    }
                }
                Err(error) if error.kind() == std::io::ErrorKind::WouldBlock => {
                    std::thread::sleep(Duration::from_millis(5));
                }
                Err(error) => panic!("provider: {error}"),
            }
        }
    });
    let guard = ProviderGuard(stop, Some(thread));
    let mut first = Server::start(&fixture.db(), &endpoint, 1);
    first.search(30);
    admitted_rx
        .recv_timeout(Duration::from_secs(8))
        .expect("first request reached provider");
    assert_eq!(calls.load(Ordering::Acquire), 1);
    drop(first);
    release.send(()).unwrap();
    released_rx
        .recv_timeout(Duration::from_secs(8))
        .expect("provider released first request");

    let mut replacement = Server::start(&fixture.db(), &endpoint, 1);
    replacement.search(31);
    let result = replacement.read();
    assert_eq!(result["result"]["isError"], true, "{result}");
    assert_eq!(calls.load(Ordering::Acquire), 1);
    drop(replacement);
    drop(guard);
}

#[test]
fn shared_launcher_uses_the_same_configured_budget_across_processes() {
    use std::os::unix::fs::PermissionsExt;
    let fixture = Fixture::new();
    std::fs::create_dir(&fixture.0).unwrap();
    std::fs::set_permissions(&fixture.0, std::fs::Permissions::from_mode(0o700)).unwrap();
    let rules = fixture.0.join("rules.json");
    std::fs::write(
        &rules,
        r#"{"search":{"scope":"local-search","capacity":1,"refill_ms":60000,"max_wait_ms":0}}"#,
    )
    .unwrap();
    let (endpoint, calls, stop, thread) = provider("200 OK");
    let mut first = Server::start_launcher(&fixture.db(), &rules, &endpoint);
    let mut second = Server::start_launcher(&fixture.db(), &rules, &endpoint);
    first.search(20);
    assert_ne!(first.read()["result"]["isError"], true);
    second.search(21);
    assert_eq!(second.read()["result"]["isError"], true);
    assert_eq!(calls.load(Ordering::Acquire), 1);
    drop(first);
    drop(second);
    stop.store(true, Ordering::Release);
    thread.join().unwrap();
}

#[test]
fn retries_reserve_a_fresh_shared_permit_before_each_attempt() {
    let fixture = Fixture::new();
    let (endpoint, calls, stop, thread) = provider("503 Service Unavailable");
    let mut server = Server::start(&fixture.db(), &endpoint, 1);
    server.search(20);
    let result = server.read();
    assert_eq!(result["result"]["isError"], true, "{result}");
    assert!(
        result.to_string().to_ascii_lowercase().contains("rate")
            || result
                .to_string()
                .to_ascii_lowercase()
                .contains("coordination"),
        "{result}"
    );
    assert_eq!(
        calls.load(Ordering::Acquire),
        1,
        "a retry must acquire another permit"
    );
    drop(server);
    stop.store(true, Ordering::Release);
    thread.join().unwrap();
}

#[test]
fn rejects_using_the_research_database_for_coordination_before_creating_it() {
    let fixture = Fixture::new();
    let path = fixture.db();
    let status = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .env("WEB_TOOLS_DB", &path)
        .env("WEB_TOOLS_COORD_DB", &path)
        .env("WEB_TOOLS_COORD_GROUP", "integration")
        .env(
            "WEB_TOOLS_RATE_LIMITS",
            r#"{"page":{"capacity":1,"refill_ms":1000,"max_wait_ms":0}}"#,
        )
        .stdin(Stdio::null())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .status()
        .unwrap();
    assert!(!status.success());
    assert!(
        !path.exists(),
        "invalid configuration must not create either database"
    );
}
