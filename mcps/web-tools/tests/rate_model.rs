#![cfg(target_os = "linux")]
use serde_json::json;
use std::{
    path::PathBuf,
    process::{Command, Stdio},
    time::Duration,
};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use zero_web_tools::{
    coordination_config,
    research::{Model, complete},
};

struct Fixture(PathBuf);
impl Fixture {
    fn new() -> Self {
        Self(
            PathBuf::from(std::env::var_os("HOME").unwrap())
                .join(format!(".zero-rate-model-{}", uuid::Uuid::new_v4())),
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

// A separate test process is necessary because coordination is initialized
// once per process; it also exercises the real model send path in each process.
#[tokio::test]
async fn model_rate_worker() {
    if std::env::var_os("ZERO_TEST_RATE_MODEL_CHILD").is_none() {
        return;
    }
    coordination_config::init_from_env().await.unwrap();
    let model = Model {
        url: std::env::var("ZERO_TEST_MODEL_ENDPOINT").unwrap(),
        name: "fixture".into(),
        key: Some("private-model-token".into()),
    };
    match complete(&model, "test", &json!({"query":"private objective"})).await {
        Ok(value) => {
            assert_eq!(value["text"], "ok");
            println!("RATE_MODEL_RESULT:ok");
        }
        Err(error) => {
            assert!(!error.contains("private"), "{error}");
            println!("RATE_MODEL_RESULT:error:{error}");
        }
    }
}

#[tokio::test]
async fn independent_processes_share_actual_model_request_budget() {
    if std::env::var_os("ZERO_TEST_RATE_MODEL_CHILD").is_some() {
        return;
    }
    let fixture = Fixture::new();
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let endpoint = format!(
        "http://{}/model?private-query",
        listener.local_addr().unwrap()
    );
    let server = tokio::spawn(async move {
        let (mut socket, _) = tokio::time::timeout(Duration::from_secs(8), listener.accept())
            .await
            .unwrap()
            .unwrap();
        let mut input = [0; 8192];
        let count = socket.read(&mut input).await.unwrap();
        assert!(String::from_utf8_lossy(&input[..count]).starts_with("POST /model?private-query "));
        let content = json!({"text":"ok"}).to_string();
        let body = json!({"choices":[{"message":{"content":content}}]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        assert!(
            tokio::time::timeout(Duration::from_millis(300), listener.accept())
                .await
                .is_err(),
            "rate-limited model call reached provider"
        );
    });
    let spawn = || {
        Command::new(std::env::current_exe().unwrap())
        .args(["--exact", "model_rate_worker", "--nocapture"])
        .env("ZERO_TEST_RATE_MODEL_CHILD", "1")
        .env("ZERO_TEST_MODEL_ENDPOINT", &endpoint)
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_COORD_DB", fixture.db())
        .env("WEB_TOOLS_COORD_GROUP", "model-integration")
        .env("WEB_TOOLS_RATE_LIMITS", r#"{"model":{"scope":"model-account","capacity":1,"refill_ms":60000,"max_wait_ms":0}}"#)
        .stdout(Stdio::piped()).stderr(Stdio::piped()).spawn().unwrap()
    };
    let first = spawn();
    let second = spawn();
    let output = tokio::time::timeout(Duration::from_secs(10), async {
        let first = tokio::task::spawn_blocking(move || first.wait_with_output());
        let second = tokio::task::spawn_blocking(move || second.wait_with_output());
        [
            first.await.unwrap().unwrap(),
            second.await.unwrap().unwrap(),
        ]
    })
    .await
    .unwrap();
    let mut responses = Vec::new();
    for output in output {
        assert!(
            output.status.success(),
            "{}\n{}",
            String::from_utf8_lossy(&output.stdout),
            String::from_utf8_lossy(&output.stderr)
        );
        let stdout = String::from_utf8(output.stdout).unwrap();
        assert!(
            !stdout.contains("private-model-token") && !stdout.contains("private objective"),
            "{stdout}"
        );
        responses.push(stdout);
    }
    assert_eq!(
        responses
            .iter()
            .filter(|s| s.contains("RATE_MODEL_RESULT:ok"))
            .count(),
        1,
        "{responses:?}"
    );
    assert_eq!(
        responses
            .iter()
            .filter(|s| s.contains("RATE_MODEL_RESULT:error:"))
            .count(),
        1,
        "{responses:?}"
    );
    assert!(
        responses.iter().any(|s| s.contains("Shared request-rate")),
        "{responses:?}"
    );
    server.await.unwrap();
    let db = rusqlite::Connection::open(fixture.db()).unwrap();
    let scope: String = db
        .query_row("SELECT scope FROM budgets", [], |row| row.get(0))
        .unwrap();
    assert_eq!(scope, "provider:model-account");
    assert!(!scope.contains("private"));
}
