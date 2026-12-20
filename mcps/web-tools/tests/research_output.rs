use serde_json::json;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use zero_web_tools::{
    research::{Model, synthesize},
    search::Source,
};
#[tokio::test]
async fn structured_research_is_validated_against_the_requested_schema() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        for structured in [Some(json!({"value":42})), Some(json!({"value":"42"})), None] {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut b = [0; 8192];
            let _ = socket.read(&mut b).await.unwrap();
            let mut content = json!({"text":"Supported [1].","sourceIds":[1]});
            if let Some(value) = structured {
                content["structured"] = value;
            }
            let body = json!({"choices":[{"message":{"content":content.to_string()}}]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let sources = [Source {
        url: "https://example.org/".into(),
        title: "Evidence".into(),
        text: "Source text".into(),
        author: String::new(),
        published: String::new(),
        notice: None,
        pdf_url: None,
        pdf_alternative: false,
    }];
    let schema =
        json!({"type":"object","properties":{"value":{"type":"integer"}},"required":["value"]});
    let result = synthesize(&model, &sources, &json!({"query":"topic"}), Some(&schema))
        .await
        .unwrap();
    assert_eq!(result["structured"]["value"], 42);
    assert_eq!(result["grounding"][0]["id"], 1);
    for _ in 0..2 {
        assert!(
            synthesize(&model, &sources, &json!({"query":"topic"}), Some(&schema))
                .await
                .unwrap_err()
                .contains("outputSchema")
        );
    }
    provider.await.unwrap();
}

#[tokio::test]
async fn structured_output_uses_default_object_or_explicit_schema_in_complete_workflow() {
    use zero_web_tools::{fetch::PublicClient, research::conduct};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        for attempt in 0..3 {
            for is_model in [false, true] {
                let (mut socket, _) = listener.accept().await.unwrap();
                let mut input = Vec::new();
                let mut b = [0; 4096];
                loop {
                    let n = socket.read(&mut b).await.unwrap();
                    assert!(n > 0);
                    input.extend_from_slice(&b[..n]);
                    if let Some(end) = input.windows(4).position(|w| w == b"\r\n\r\n") {
                        let headers = String::from_utf8_lossy(&input[..end]);
                        let len = headers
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
                let body = if !is_model {
                    assert!(request.starts_with("GET /search?"));
                    json!({"results":[{"url":"https://example.invalid/page","title":"Evidence","content":"excerpt"}]}).to_string()
                } else {
                    assert!(request.starts_with("POST /model"));
                    let data: serde_json::Value =
                        serde_json::from_str(request.split_once("\r\n\r\n").unwrap().1).unwrap();
                    let input: serde_json::Value =
                        serde_json::from_str(data["messages"][1]["content"].as_str().unwrap())
                            .unwrap();
                    assert_eq!(input["request"]["outputSchema"]["type"], "object");
                    let mut answer = json!({"text":"Supported [1].","sourceIds":[1]});
                    if attempt == 0 {
                        answer["structured"] = json!({"answer":"ok"});
                    } else if attempt == 1 {
                        answer["structured"] = json!({"value":"wrong"});
                    }
                    json!({"choices":[{"message":{"content":answer.to_string()}}]}).to_string()
                };
                socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
            }
        }
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let client = PublicClient::new(None).unwrap();
    let endpoint = format!("http://{address}/search");
    let output = conduct(
        &model,
        &endpoint,
        &client,
        "topic",
        &json!({"search_queries":["topic"],"structuredOutput":true}),
    )
    .await
    .unwrap();
    assert_eq!(output["structured"]["answer"], "ok");
    let schema =
        json!({"type":"object","properties":{"value":{"type":"integer"}},"required":["value"]});
    assert!(
        conduct(
            &model,
            &endpoint,
            &client,
            "topic",
            &json!({"search_queries":["topic"],"outputSchema":schema})
        )
        .await
        .unwrap_err()
        .contains("outputSchema")
    );
    assert!(
        conduct(
            &model,
            &endpoint,
            &client,
            "topic",
            &json!({"search_queries":["topic"],"structuredOutput":true})
        )
        .await
        .unwrap_err()
        .contains("outputSchema")
    );
    provider.await.unwrap();
}
