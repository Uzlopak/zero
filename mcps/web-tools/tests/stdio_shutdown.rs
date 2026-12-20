#![cfg(target_os = "linux")]
use serde_json::{Value, json};
use std::{
    io::{BufRead, BufReader, Write},
    path::PathBuf,
    process::{Child, Command, Stdio},
    thread,
    time::{Duration, Instant},
};

struct Fixture(PathBuf);
impl Drop for Fixture {
    fn drop(&mut self) {
        let _ = std::fs::remove_dir_all(&self.0);
    }
}
struct Server(Child);
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

#[test]
fn eof_exits_when_a_job_database_sync_is_stalled() {
    let root = PathBuf::from(std::env::var_os("HOME").unwrap())
        .join(format!(".zero-job-load-{}", uuid::Uuid::new_v4()));
    std::fs::create_dir(&root).unwrap();
    let fixture = Fixture(root);
    let so = fixture.0.join("slow.so");
    let compiled = Command::new("cc")
        .args(["-shared", "-fPIC", "-O2", "-o"])
        .arg(&so)
        .arg(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/tests/slow-storage-sync.c"
        ))
        .status()
        .unwrap();
    assert!(compiled.success());
    let database = fixture.0.join("jobs.sqlite3");
    let marker = fixture.0.join("stall");
    let log = fixture.0.join("sync-count");
    let child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", &database)
        .env("MODEL_URL", "http://127.0.0.1:9/model")
        .env("SEARXNG_URL", "http://127.0.0.1:9/search")
        .env_remove("WEB_TOOLS_COORD_DB")
        .env_remove("WEB_TOOLS_COORD_GROUP")
        .env_remove("WEB_TOOLS_RATE_LIMITS")
        .env("LD_PRELOAD", &so)
        .env("ZERO_READINESS_STALL_MARKER", &marker)
        .env("ZERO_READINESS_SYNC_LOG", &log)
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut server = Server(child);
    let mut input = server.0.stdin.take().unwrap();
    let mut output = BufReader::new(server.0.stdout.take().unwrap());
    writeln!(input,"{}",json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"shutdown-test","version":"1"}}})).unwrap();
    input.flush().unwrap();
    let mut line = String::new();
    output.read_line(&mut line).unwrap();
    assert!(serde_json::from_str::<Value>(&line).unwrap()["result"].is_object());
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    std::fs::write(&marker, "stall").unwrap();
    writeln!(input,"{}",json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"local shutdown fixture","effort":"minimal"}}})).unwrap();
    input.flush().unwrap();
    let started = Instant::now();
    while !log.exists() {
        assert!(
            started.elapsed() < Duration::from_secs(8),
            "job did not reach a SQLite sync"
        );
        assert!(
            server.0.try_wait().unwrap().is_none(),
            "server exited before sync"
        );
        thread::sleep(Duration::from_millis(10));
    }
    let shutdown = Instant::now();
    drop(input);
    loop {
        if server.0.try_wait().unwrap().is_some() {
            break;
        }
        assert!(
            shutdown.elapsed() < Duration::from_secs(7),
            "stdio did not exit under stalled storage"
        );
        thread::sleep(Duration::from_millis(10));
    }
    let db = rusqlite::Connection::open(&database).unwrap();
    let integrity: String = db
        .query_row("PRAGMA integrity_check", [], |row| row.get(0))
        .unwrap();
    assert_eq!(integrity, "ok");
}

#[test]
fn eof_exits_even_when_database_open_stalls_before_transport_startup() {
    let root = PathBuf::from(std::env::var_os("HOME").unwrap())
        .join(format!(".zero-job-load-{}", uuid::Uuid::new_v4()));
    std::fs::create_dir(&root).unwrap();
    let fixture = Fixture(root);
    let so = fixture.0.join("slow.so");
    assert!(
        Command::new("cc")
            .args(["-shared", "-fPIC", "-O2", "-o"])
            .arg(&so)
            .arg(concat!(
                env!("CARGO_MANIFEST_DIR"),
                "/tests/slow-storage-sync.c"
            ))
            .status()
            .unwrap()
            .success()
    );
    let marker = fixture.0.join("stall");
    let log = fixture.0.join("sync-count");
    std::fs::write(&marker, "stall").unwrap();
    let child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--tools=agent_tools")
        .env("WEB_TOOLS_ENABLED", "agent_tools")
        .env("WEB_TOOLS_DB", fixture.0.join("jobs.sqlite3"))
        .env_remove("WEB_TOOLS_COORD_DB")
        .env_remove("WEB_TOOLS_COORD_GROUP")
        .env_remove("WEB_TOOLS_RATE_LIMITS")
        .env("LD_PRELOAD", &so)
        .env("ZERO_READINESS_STALL_MARKER", &marker)
        .env("ZERO_READINESS_SYNC_LOG", &log)
        .stdin(Stdio::piped())
        .stdout(Stdio::null())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let mut server = Server(child);
    let started = Instant::now();
    while !log.exists() {
        assert!(
            started.elapsed() < Duration::from_secs(8),
            "startup did not reach a SQLite sync"
        );
        assert!(
            server.0.try_wait().unwrap().is_none(),
            "server exited before sync"
        );
        thread::sleep(Duration::from_millis(10));
    }
    let shutdown = Instant::now();
    drop(server.0.stdin.take());
    let status = loop {
        if let Some(status) = server.0.try_wait().unwrap() {
            break status;
        }
        assert!(
            shutdown.elapsed() < Duration::from_secs(8),
            "startup prevented shutdown"
        );
        thread::sleep(Duration::from_millis(10));
    };
    assert_eq!(status.code(), Some(124));
}
