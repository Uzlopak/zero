use serde_json::json;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use zero_web_tools::{
    fetch::PublicClient,
    research::{Model, conduct},
};

#[tokio::test]
async fn followup_uses_sparse_source_hints_without_private_text_in_planning_or_search() {
    use zero_web_tools::research::previous_context;
    let state = json!({"status":"completed","outputReady":true,"output":{
        "text":"Private client note about Bluebird [4] and Finch [1]",
        "structured":{"details":"private value"},
        "grounding":[
            {"id":4,"title":"Bluebird documentation","url":"https://docs.test/guide?tracking=private"},
            {"id":1,"title":"Finch documentation","url":"https://docs.test/finch"}
        ]
    }});
    let context = previous_context(&state).unwrap();
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        for step in 0..3 {
            let (mut socket, _) =
                tokio::time::timeout(std::time::Duration::from_secs(3), listener.accept())
                    .await
                    .unwrap()
                    .unwrap();
            let mut input = Vec::new();
            let mut b = [0; 4096];
            loop {
                let n = socket.read(&mut b).await.unwrap();
                assert!(n > 0);
                input.extend_from_slice(&b[..n]);
                if let Some(end) = input.windows(4).position(|w| w == b"\r\n\r\n") {
                    let headers = String::from_utf8_lossy(&input[..end]);
                    let length = headers
                        .lines()
                        .find_map(|line| {
                            line.to_ascii_lowercase()
                                .strip_prefix("content-length:")
                                .and_then(|v| v.trim().parse::<usize>().ok())
                        })
                        .unwrap_or(0);
                    if input.len() >= end + 4 + length {
                        break;
                    }
                }
            }
            let request = String::from_utf8_lossy(&input);
            let response = if step == 1 {
                assert!(request.starts_with("GET /search?"));
                let target = request.split_whitespace().nth(1).unwrap();
                let url = url::Url::parse(&format!("http://local{target}")).unwrap();
                assert_eq!(url.query_pairs().find(|(k,_)| k == "q").unwrap().1, "Bluebird license");
                assert!(!request.to_ascii_lowercase().contains("private"));
                json!({"results":[{"url":"https://example.invalid/license","title":"Guide","content":"License details"}]})
            } else {
                assert!(request.starts_with("POST /model"));
                let envelope: serde_json::Value = serde_json::from_str(request.split_once("\r\n\r\n").unwrap().1).unwrap();
                let payload: serde_json::Value = serde_json::from_str(envelope["messages"][1]["content"].as_str().unwrap()).unwrap();
                let hints = json!([{"id":4,"title":"Bluebird documentation","host":"docs.test"},{"id":1,"title":"Finch documentation","host":"docs.test"}]);
                let response = if step == 0 {
                    assert_eq!(payload["previousSources"], hints);
                    assert!(!payload.to_string().to_ascii_lowercase().contains("private"));
                    json!({"queries":["Bluebird license"]})
                } else {
                    assert_eq!(payload["request"]["previousSources"], hints);
                    assert_eq!(payload["request"]["previousReport"], "Private client note about Bluebird [4] and Finch [1]");
                    assert_eq!(payload["request"]["previousStructured"], json!({"details":"private value"}));
                    assert_eq!(payload["request"]["input"], json!({"data":[{"note":"private row"}]}));
                    json!({"text":"License found [1]","sourceIds":[1]})
                };
                json!({"choices":[{"message":{"content":response.to_string()}}]})
            }.to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{response}",response.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let mut args = context;
    args["input"] = json!({"data":[{"note":"private row"}]});
    let result = conduct(
        &model,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        "What license does [4] mention?",
        &args,
    )
    .await;
    if result.is_err() {
        provider.abort();
    }
    let result = result.unwrap();
    assert_eq!(
        result["grounding"][0]["url"],
        "https://example.invalid/license"
    );
    provider.await.unwrap();
}

#[tokio::test]
async fn structured_followup_with_partial_or_non_list_grounding_reaches_synthesis() {
    use zero_web_tools::research::previous_context;
    for mixed in [true, false] {
        let grounding = if mixed {
            json!([null,{"field":"private field"},{"id":1,"url":"http://127.0.0.1/"},{"id":2,"url":"/local"},{"id":3,"url":"https://docs.test/guide?token=private"},{"id":3,"title":"private duplicate","url":"https://other.test/"},{"id":"private id","url":"https://docs.test/"}])
        } else {
            json!({"field":"private field"})
        };
        let state = json!({"status":"completed","outputReady":true,"output":{"text":null,"structured":{"details":"private value"},"grounding":grounding}});
        let args = previous_context(&state).unwrap();
        let hints = if mixed {
            json!([{"id":3,"title":"docs.test","host":"docs.test"}])
        } else {
            json!(null)
        };
        let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let address = listener.local_addr().unwrap();
        let provider = tokio::spawn(async move {
            for step in 0..3 {
                let (mut socket, _) =
                    tokio::time::timeout(std::time::Duration::from_secs(3), listener.accept())
                        .await
                        .unwrap()
                        .unwrap();
                let mut bytes = Vec::new();
                let mut b = [0; 4096];
                loop {
                    let n = socket.read(&mut b).await.unwrap();
                    assert!(n > 0);
                    bytes.extend_from_slice(&b[..n]);
                    if let Some(end) = bytes.windows(4).position(|w| w == b"\r\n\r\n") {
                        let headers = String::from_utf8_lossy(&bytes[..end]);
                        let length = headers
                            .lines()
                            .find_map(|line| {
                                line.to_ascii_lowercase()
                                    .strip_prefix("content-length:")
                                    .and_then(|v| v.trim().parse::<usize>().ok())
                            })
                            .unwrap_or(0);
                        if bytes.len() >= end + 4 + length {
                            break;
                        }
                    }
                }
                let request = String::from_utf8_lossy(&bytes);
                let response = if step == 1 {
                    assert!(request.starts_with("GET /search?"));
                    json!({"results":[{"url":"https://example.invalid/","title":"Guide","content":"New evidence"}]})
                } else {
                    let envelope: serde_json::Value = serde_json::from_str(request.split_once("\r\n\r\n").unwrap().1).unwrap();
                    let payload: serde_json::Value = serde_json::from_str(envelope["messages"][1]["content"].as_str().unwrap()).unwrap();
                    let result = if step == 0 {
                        assert_eq!(payload["previousSources"], hints);
                        assert!(!payload.to_string().contains("private"));
                        json!({"queries":["update"]})
                    } else {
                        assert_eq!(payload["request"]["previousSources"], hints);
                        assert_eq!(payload["request"]["previousStructured"], json!({"details":"private value"}));
                        json!({"text":"New evidence [1]","sourceIds":[1]})
                    };
                    json!({"choices":[{"message":{"content":result.to_string()}}]})
                }.to_string();
                socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{response}",response.len()).as_bytes()).await.unwrap();
            }
        });
        let model = Model {
            url: format!("http://{address}/model"),
            name: "fixture".into(),
            key: None,
        };
        let result = conduct(
            &model,
            &format!("http://{address}/search"),
            &PublicClient::new(None).unwrap(),
            "Update the report",
            &args,
        )
        .await;
        if result.is_err() {
            provider.abort();
        }
        let result = result.unwrap();
        assert_eq!(
            result["grounding"],
            json!([{"id":1,"title":"Guide","url":"https://example.invalid/"}])
        );
        assert_eq!(state["output"]["grounding"], grounding);
        provider.await.unwrap();
    }
}

#[tokio::test]
async fn duplicate_planned_queries_do_not_consume_the_effort_allowance() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let mut queries = Vec::new();
        let mut model_calls = 0;
        loop {
            let (mut socket, _) =
                tokio::time::timeout(std::time::Duration::from_secs(3), listener.accept())
                    .await
                    .unwrap()
                    .unwrap();
            let mut input = [0; 8192];
            let count = socket.read(&mut input).await.unwrap();
            let request = String::from_utf8_lossy(&input[..count]);
            let body = if request.starts_with("GET /search?") {
                let target = request.split_whitespace().nth(1).unwrap();
                let url = url::Url::parse(&format!("http://local{target}")).unwrap();
                queries.push(
                    url.query_pairs()
                        .find(|(k, _)| k == "q")
                        .unwrap()
                        .1
                        .into_owned(),
                );
                json!({"results":[{"url":"https://example.invalid/evidence","title":"Evidence","content":"excerpt"}]}).to_string()
            } else {
                assert!(request.starts_with("POST /model"));
                model_calls += 1;
                let content = if model_calls == 1 {
                    json!({"queries":["terms"," terms ","license","terms","patents","outside budget"]})
                } else {
                    json!({"text":"Result [1]","sourceIds":[1]})
                };
                json!({"choices":[{"message":{"content":content.to_string()}}]}).to_string()
            };
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
            if model_calls == 2 {
                break;
            }
        }
        queries
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let result = conduct(
        &model,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        "usage rights",
        &json!({"effort":"medium"}),
    )
    .await
    .unwrap();
    assert_eq!(result["text"], "Result [1]");
    assert_eq!(provider.await.unwrap(), ["terms", "license", "patents"]);
}

#[tokio::test]
async fn overlapping_queries_recover_a_later_excerpt_for_the_same_article() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        for step in 0..3 {
            let (mut socket, _) =
                tokio::time::timeout(std::time::Duration::from_secs(3), listener.accept())
                    .await
                    .unwrap()
                    .unwrap();
            let mut input = [0; 8192];
            let count = socket.read(&mut input).await.unwrap();
            let request = String::from_utf8_lossy(&input[..count]);
            let body = match step {
                0 => {
                    assert!(request.starts_with("GET /search?"));
                    json!({"results":[{"url":"https://example.invalid/paper","title":"Paper","content":"N/A"}]}).to_string()
                }
                1 => {
                    assert!(request.starts_with("GET /search?"));
                    json!({"results":[{"url":"https://example.invalid/paper#intro","title":"Alternate","content":"Abstract evidence"}]}).to_string()
                }
                _ => {
                    assert!(request.starts_with("POST /model"));
                    assert!(request.contains("Abstract evidence"));
                    json!({"choices":[{"message":{"content":"{\"text\":\"Abstract [1]\",\"sourceIds\":[1]}"}}]}).to_string()
                }
            };
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let result = conduct(
        &model,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        "Paper",
        &json!({"search_queries":["primary","backup"],"numResults":1}),
    )
    .await;
    if result.is_err() {
        provider.abort();
    }
    let result = result.unwrap();
    assert_eq!(result["text"], "Abstract [1]");
    assert_eq!(result["grounding"][0]["title"], "Paper");
    provider.await.unwrap();
}

#[tokio::test]
async fn unreadable_placeholder_excerpt_cannot_ground_a_report() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        let count = socket.read(&mut input).await.unwrap();
        assert!(String::from_utf8_lossy(&input[..count]).starts_with("GET /search?"));
        let body = json!({"results":[{"url":"https://example.invalid/paper","content":" N/A "}]})
            .to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        assert!(
            tokio::time::timeout(std::time::Duration::from_millis(100), listener.accept())
                .await
                .is_err(),
            "model should not be called without evidence"
        );
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let result = conduct(
        &model,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        "Paper",
        &json!({"search_queries":["paper"]}),
    )
    .await;
    assert!(result.unwrap_err().contains("No sources"));
    provider.await.unwrap();
}

#[tokio::test]
async fn research_preserves_byline_date_and_source_ids_for_the_model() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut b = [0; 4096];
        let _ = socket.read(&mut b).await.unwrap();
        let body=json!({"results":[{"url":"https://first.invalid/","title":"First","content":"first evidence","author":"Ada","publishedDate":"2025-03-01"},{"url":"https://second.invalid/","title":"Second","content":"second evidence","authors":["Lin","Sam"],"publishedDate":"2025-03-02"}]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = Vec::new();
        let mut b = [0; 4096];
        loop {
            let n = socket.read(&mut b).await.unwrap();
            assert!(n > 0);
            input.extend_from_slice(&b[..n]);
            if let Some(end) = input.windows(4).position(|w| w == b"\r\n\r\n") {
                let h = String::from_utf8_lossy(&input[..end]);
                let len = h
                    .lines()
                    .find_map(|line| {
                        line.to_ascii_lowercase()
                            .strip_prefix("content-length:")
                            .and_then(|v| v.trim().parse::<usize>().ok())
                    })
                    .unwrap_or(0);
                if input.len() >= end + 4 + len {
                    break;
                }
            }
        }
        let request = String::from_utf8_lossy(&input);
        let envelope: serde_json::Value =
            serde_json::from_str(request.split_once("\r\n\r\n").unwrap().1).unwrap();
        let payload: serde_json::Value =
            serde_json::from_str(envelope["messages"][1]["content"].as_str().unwrap()).unwrap();
        assert_eq!(payload["evidence"][0]["id"], 1);
        assert_eq!(payload["evidence"][0]["author"], "Ada");
        assert_eq!(payload["evidence"][0]["published"], "2025-03-01");
        assert_eq!(payload["evidence"][1]["id"], 2);
        assert_eq!(payload["evidence"][1]["author"], "Lin, Sam");
        assert_eq!(payload["evidence"][1]["published"], "2025-03-02");
        let body=json!({"choices":[{"message":{"content":"{\"text\":\"A finding [2].\",\"sourceIds\":[2]}"}}]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let output = conduct(
        &model,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        "topic",
        &json!({"search_queries":["topic"],"numResults":2}),
    )
    .await
    .unwrap();
    assert_eq!(output["grounding"][0]["url"], "https://second.invalid/");
    provider.await.unwrap();
}
