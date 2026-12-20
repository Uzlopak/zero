//! Verify a retained job survives a progress transport that never completes.
use rmcp::{
    RoleServer, ServerHandler,
    model::{CallToolRequestParams, CallToolResponse, ProgressToken, RequestId, RequestMetaObject},
    service::{RequestContext, RxJsonRpcMessage, TxJsonRpcMessage, serve_directly},
    transport::Transport,
};
use serde_json::{Value, json};
use std::{io, sync::Arc, time::Duration};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
    sync::{mpsc, oneshot},
};
use zero_web_tools::{
    fetch::PublicClient, jobs::Jobs, progress::Activity, research::Model, service::WebServer,
};

struct StalledProgress {
    incoming: mpsc::Receiver<RxJsonRpcMessage<RoleServer>>,
    outgoing: mpsc::Sender<Value>,
    progress: mpsc::UnboundedSender<Value>,
    fail_progress: bool,
}

impl Transport<RoleServer> for StalledProgress {
    type Error = io::Error;

    fn send(
        &mut self,
        message: TxJsonRpcMessage<RoleServer>,
    ) -> impl Future<Output = Result<(), io::Error>> + Send + 'static {
        let output = self.outgoing.clone();
        let progress = self.progress.clone();
        let fail = self.fail_progress;
        async move {
            let value = serde_json::to_value(message).map_err(io::Error::other)?;
            if value["method"] == "notifications/progress" {
                progress.send(value).map_err(io::Error::other)?;
                if fail {
                    return Err(io::Error::other("disconnected"));
                }
                return std::future::pending().await;
            }
            output.send(value).await.map_err(io::Error::other)
        }
    }

    async fn receive(&mut self) -> Option<RxJsonRpcMessage<RoleServer>> {
        self.incoming.recv().await
    }

    async fn close(&mut self) -> Result<(), io::Error> {
        Ok(())
    }
}

struct ObservedProgress {
    incoming: mpsc::Receiver<RxJsonRpcMessage<RoleServer>>,
    outgoing: mpsc::Sender<Value>,
    progress: mpsc::UnboundedSender<Value>,
}
impl Transport<RoleServer> for ObservedProgress {
    type Error = io::Error;
    fn send(
        &mut self,
        message: TxJsonRpcMessage<RoleServer>,
    ) -> impl Future<Output = Result<(), io::Error>> + Send + 'static {
        let output = self.outgoing.clone();
        let progress = self.progress.clone();
        async move {
            let value = serde_json::to_value(message).map_err(io::Error::other)?;
            if value["method"] == "notifications/progress" {
                progress.send(value).map_err(io::Error::other)
            } else {
                output.send(value).await.map_err(io::Error::other)
            }
        }
    }
    async fn receive(&mut self) -> Option<RxJsonRpcMessage<RoleServer>> {
        self.incoming.recv().await
    }
    async fn close(&mut self) -> Result<(), io::Error> {
        Ok(())
    }
}

#[tokio::test]
async fn progress_reports_aggregates_heartbeat_and_stops_after_completion() {
    let jobs = Jobs::open(":memory:").unwrap();
    let (events, mut updates) = mpsc::unbounded_channel::<Activity>();
    let id = jobs
        .start_with_progress(
            "owner",
            Duration::from_secs(12),
            move |progress| async move {
                while let Some(event) = updates.recv().await {
                    progress.update(event);
                }
                Ok(json!({"text":"Finished"}))
            },
        )
        .unwrap();
    let server = WebServer {
        tools: vec!["agent_run", "agent_run_status"],
        owner: "owner".into(),
        jobs: jobs.clone(),
        endpoint: None,
        client: Arc::new(PublicClient::new(None).unwrap()),
        model: None,
        #[cfg(feature = "http")]
        http: None,
    };
    let (input, incoming) = mpsc::channel(4);
    let (outgoing, mut responses) = mpsc::channel(4);
    let (progress, mut observed) = mpsc::unbounded_channel();
    let running = serve_directly::<RoleServer, _, _, _, _>(
        server,
        ObservedProgress {
            incoming,
            outgoing,
            progress,
        },
        None,
    );
    let request = json!({"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"watch"}}});
    input
        .send(serde_json::from_value(request).unwrap())
        .await
        .unwrap();
    let initial = tokio::time::timeout(Duration::from_secs(2), observed.recv())
        .await
        .unwrap()
        .unwrap();
    let message = initial["params"]["message"].as_str().unwrap();
    assert!(
        message.contains("resumed") && message.contains(&id) && message.contains("Planning"),
        "{message}"
    );
    let mut previous = initial["params"]["progress"].as_f64().unwrap();
    for event in [
        Activity::Searching,
        Activity::Query,
        Activity::Query,
        Activity::Reading,
        Activity::Page,
        Activity::Page,
        Activity::Source,
        Activity::Writing,
    ] {
        events.send(event).unwrap();
    }
    let writing = tokio::time::timeout(Duration::from_secs(3), observed.recv())
        .await
        .unwrap()
        .unwrap();
    let message = writing["params"]["message"].as_str().unwrap();
    for expected in ["Writing", "2 searches", "2 pages", "1 source"] {
        assert!(message.contains(expected), "{message}");
    }
    assert!(message.chars().count() <= 200);
    let current = writing["params"]["progress"].as_f64().unwrap();
    assert!(current > previous);
    previous = current;
    events.send(Activity::Reading).unwrap();
    for _ in 0..26 {
        events.send(Activity::Source).unwrap();
    }
    let counts = tokio::time::timeout(Duration::from_secs(3), observed.recv())
        .await
        .unwrap()
        .unwrap();
    let message = counts["params"]["message"].as_str().unwrap();
    assert!(
        message.contains("Reading pages") && message.contains("27 sources"),
        "{message}"
    );
    assert!(message.chars().count() <= 200);
    let current = counts["params"]["progress"].as_f64().unwrap();
    assert!(current > previous);
    previous = current;
    let heartbeat = tokio::time::timeout(Duration::from_secs(5), observed.recv())
        .await
        .unwrap()
        .unwrap();
    let message = heartbeat["params"]["message"].as_str().unwrap();
    assert!(
        message.contains("Still working")
            && message.contains("elapsed")
            && message.contains("Reading pages")
            && message.contains("27 sources"),
        "{message}"
    );
    assert!(message.chars().count() <= 200);
    assert!(heartbeat["params"]["progress"].as_f64().unwrap() > previous);
    drop(events);
    let result = tokio::time::timeout(Duration::from_secs(2), responses.recv())
        .await
        .unwrap()
        .unwrap();
    assert_eq!(result["result"]["structuredContent"]["id"], id);
    assert_eq!(result["result"]["structuredContent"]["status"], "completed");
    assert!(
        tokio::time::timeout(Duration::from_millis(200), observed.recv())
            .await
            .is_err()
    );
    drop(input);
    running.cancel().await.unwrap();
    jobs.close().unwrap();
}

#[tokio::test]
async fn stalled_progress_write_does_not_lose_the_job_or_prevent_completion() {
    let jobs = Jobs::open(":memory:").unwrap();
    let (release, ready) = oneshot::channel();
    let id = jobs
        .start("owner", Duration::from_secs(5), async move {
            ready.await.map_err(|_| "release dropped".to_owned())?;
            Ok(json!({"text":"Finished"}))
        })
        .unwrap();
    let server = WebServer {
        tools: vec!["agent_run", "agent_run_status"],
        owner: "owner".into(),
        jobs: jobs.clone(),
        endpoint: None,
        client: Arc::new(PublicClient::new(None).unwrap()),
        model: None,
        #[cfg(feature = "http")]
        http: None,
    };
    let (input, incoming) = mpsc::channel(4);
    let (outgoing, mut responses) = mpsc::channel(4);
    let (progress, mut observed) = mpsc::unbounded_channel();
    let running = serve_directly::<RoleServer, _, _, _, _>(
        server,
        StalledProgress {
            incoming,
            outgoing,
            progress,
            fail_progress: false,
        },
        None,
    );
    let request = json!({"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"blocked"}}});
    input
        .send(serde_json::from_value(request).unwrap())
        .await
        .unwrap();
    let blocked = tokio::time::timeout(Duration::from_secs(2), observed.recv())
        .await
        .unwrap()
        .unwrap();
    assert!(blocked["params"]["message"].as_str().unwrap().contains(&id));
    release.send(()).unwrap();
    let result = tokio::time::timeout(Duration::from_secs(2), responses.recv())
        .await
        .unwrap()
        .unwrap();
    assert_eq!(result["id"], 1);
    assert_eq!(result["result"]["structuredContent"]["id"], id);
    assert_eq!(result["result"]["structuredContent"]["status"], "completed");
    assert_eq!(
        jobs.get("owner", &id).unwrap()["output"]["text"],
        "Finished"
    );
    drop(input);
    running.cancel().await.unwrap();
    jobs.close().unwrap();
}

#[tokio::test]
async fn failed_progress_write_does_not_cancel_retained_job() {
    let jobs = Jobs::open(":memory:").unwrap();
    let (release, ready) = oneshot::channel();
    let id = jobs
        .start("owner", Duration::from_secs(5), async move {
            ready.await.map_err(|_| "release dropped".to_owned())?;
            Ok(json!({"text":"Finished"}))
        })
        .unwrap();
    let server = WebServer {
        tools: vec!["agent_run", "agent_run_status"],
        owner: "owner".into(),
        jobs: jobs.clone(),
        endpoint: None,
        client: Arc::new(PublicClient::new(None).unwrap()),
        model: None,
        #[cfg(feature = "http")]
        http: None,
    };
    let (input, incoming) = mpsc::channel(4);
    let (outgoing, mut responses) = mpsc::channel(4);
    let (progress, mut observed) = mpsc::unbounded_channel();
    let running = serve_directly::<RoleServer, _, _, _, _>(
        server,
        StalledProgress {
            incoming,
            outgoing,
            progress,
            fail_progress: true,
        },
        None,
    );
    let request = json!({"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id},"_meta":{"progressToken":"broken"}}});
    input
        .send(serde_json::from_value(request).unwrap())
        .await
        .unwrap();
    let failed = tokio::time::timeout(Duration::from_secs(2), observed.recv())
        .await
        .unwrap()
        .unwrap();
    assert!(failed["params"]["message"].as_str().unwrap().contains(&id));
    release.send(()).unwrap();
    let result = jobs
        .wait("owner", &id, Duration::from_secs(2))
        .await
        .unwrap();
    assert_eq!(result["status"], "completed");
    assert_eq!(result["output"]["text"], "Finished");
    let response = tokio::time::timeout(Duration::from_secs(2), responses.recv())
        .await
        .unwrap()
        .unwrap();
    assert_eq!(response["result"]["structuredContent"]["id"], id);
    assert_eq!(
        response["result"]["structuredContent"]["status"],
        "completed"
    );
    drop(input);
    running.cancel().await.unwrap();
    jobs.close().unwrap();
}

#[tokio::test]
async fn new_job_survives_stalled_and_failed_progress_and_can_be_resumed() {
    for fail_progress in [false, true] {
        let provider = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let addr = provider.local_addr().unwrap();
        let (release, ready) = oneshot::channel::<()>();
        let fixture = tokio::spawn(async move {
            let mut ready = Some(ready);
            for step in 0..3 {
                let (mut socket, _) =
                    tokio::time::timeout(Duration::from_secs(8), provider.accept())
                        .await
                        .unwrap()
                        .unwrap();
                let mut bytes = [0; 8192];
                let count = socket.read(&mut bytes).await.unwrap();
                let request = String::from_utf8_lossy(&bytes[..count]);
                let body = match step {
                    0 => {
                        assert!(request.starts_with("POST /model"), "{request}");
                        ready.take().unwrap().await.unwrap();
                        json!({"choices":[{"message":{"content":"{\"queries\":[\"topic\"]}"}}]})
                            .to_string()
                    }
                    1 => {
                        assert!(request.starts_with("GET /search?"), "{request}");
                        json!({"results":[{"url":"https://example.invalid/evidence","title":"Evidence","content":"Fixture evidence"}]}).to_string()
                    }
                    _ => {
                        assert!(request.starts_with("POST /model"), "{request}");
                        json!({"choices":[{"message":{"content":"{\"text\":\"A finding [1].\",\"sourceIds\":[1]}"}}]}).to_string()
                    }
                };
                socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
            }
        });
        let jobs = Jobs::open(":memory:").unwrap();
        let server = WebServer {
            tools: vec!["agent_run", "agent_run_status"],
            owner: "owner".into(),
            jobs: jobs.clone(),
            endpoint: Some(format!("http://{addr}/search")),
            client: Arc::new(PublicClient::new(None).unwrap()),
            model: Some(Model {
                url: format!("http://{addr}/model"),
                name: "fixture".into(),
                key: None,
            }),
            #[cfg(feature = "http")]
            http: None,
        };
        let (input, incoming) = mpsc::channel(4);
        let (outgoing, mut responses) = mpsc::channel(4);
        let (progress, mut observed) = mpsc::unbounded_channel();
        let running = serve_directly::<RoleServer, _, _, _, _>(
            server,
            StalledProgress {
                incoming,
                outgoing,
                progress,
                fail_progress,
            },
            None,
        );
        let request = json!({"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"agent_run","arguments":{"query":"topic"},"_meta":{"progressToken":"new-job"}}});
        input
            .send(serde_json::from_value(request).unwrap())
            .await
            .unwrap();
        let event = tokio::time::timeout(Duration::from_secs(2), observed.recv())
            .await
            .unwrap()
            .unwrap();
        let message = event["params"]["message"].as_str().unwrap();
        assert!(
            message.contains("started") && message.contains("Planning"),
            "{message}"
        );
        let id = message
            .split("runId ")
            .nth(1)
            .and_then(|part| part.split('.').next())
            .unwrap()
            .to_owned();
        assert!(id.starts_with("agent_run_"), "{message}");
        release.send(()).unwrap();
        let result = tokio::time::timeout(Duration::from_secs(10), responses.recv())
            .await
            .unwrap()
            .unwrap();
        assert_eq!(result["result"]["structuredContent"]["id"], id);
        assert_eq!(
            result["result"]["structuredContent"]["status"], "completed",
            "{result}"
        );
        assert_eq!(
            result["result"]["structuredContent"]["output"]["text"],
            "A finding [1]."
        );
        let resume = json!({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"agent_run","arguments":{"runId":id}}});
        input
            .send(serde_json::from_value(resume).unwrap())
            .await
            .unwrap();
        let resumed = tokio::time::timeout(Duration::from_secs(2), responses.recv())
            .await
            .unwrap()
            .unwrap();
        assert_eq!(resumed["id"], 2);
        assert_eq!(
            resumed["result"]["structuredContent"],
            result["result"]["structuredContent"]
        );
        assert_eq!(jobs.get("owner", &id).unwrap()["status"], "completed");
        fixture.await.unwrap();
        drop(input);
        running.cancel().await.unwrap();
        jobs.close().unwrap();
    }
}

#[tokio::test]
async fn pre_cancelled_server_call_does_not_create_a_job_or_contact_providers() {
    let path =
        std::env::temp_dir().join(format!("zero-pre-cancel-{}.sqlite3", uuid::Uuid::new_v4()));
    let provider = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let addr = provider.local_addr().unwrap();
    let jobs = Jobs::open(path.to_str().unwrap()).unwrap();
    let server = WebServer {
        tools: vec!["agent_run", "agent_run_status"],
        owner: "owner".into(),
        jobs: jobs.clone(),
        endpoint: Some(format!("http://{addr}/search")),
        client: Arc::new(PublicClient::new(None).unwrap()),
        model: Some(Model {
            url: format!("http://{addr}/model"),
            name: "fixture".into(),
            key: None,
        }),
        #[cfg(feature = "http")]
        http: None,
    };
    let (input, incoming) = mpsc::channel(4);
    let (outgoing, mut responses) = mpsc::channel(4);
    let (progress, mut observed) = mpsc::unbounded_channel();
    let running = serve_directly::<RoleServer, _, _, _, _>(
        server,
        StalledProgress {
            incoming,
            outgoing,
            progress,
            fail_progress: false,
        },
        None,
    );
    let mut ctx = RequestContext::new(RequestId::Number(1), running.peer().clone());
    ctx.meta = RequestMetaObject::with_progress_token(ProgressToken(RequestId::Number(2)));
    ctx.ct.cancel();
    let params: CallToolRequestParams =
        serde_json::from_value(json!({"name":"agent_run","arguments":{"query":"topic"}})).unwrap();
    let result = running.service().call_tool(params, ctx).await.unwrap();
    let CallToolResponse::Complete(result) = result else {
        panic!("a pre-cancelled call must return a completed error");
    };
    let result = serde_json::to_value(result).unwrap();
    assert_eq!(result["isError"], true, "{result}");
    assert!(result.to_string().contains("cancel"), "{result}");
    assert!(!result.to_string().contains("agent_run_"), "{result}");
    assert!(observed.try_recv().is_err());
    assert!(responses.try_recv().is_err());
    assert!(
        tokio::time::timeout(Duration::from_millis(100), provider.accept())
            .await
            .is_err()
    );
    drop(input);
    running.cancel().await.unwrap();
    jobs.close().unwrap();
    drop(jobs);
    let db = rusqlite::Connection::open(&path).unwrap();
    let count: i64 = db
        .query_row("SELECT count(*) FROM jobs", [], |row| row.get(0))
        .unwrap();
    assert_eq!(count, 0);
    drop(db);
    std::fs::remove_file(path).unwrap();
}
