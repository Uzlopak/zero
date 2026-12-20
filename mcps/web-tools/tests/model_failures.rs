use serde_json::json;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use zero_web_tools::research::{Model, complete};

#[tokio::test]
async fn provider_errors_are_sanitized_and_do_not_retry_model_requests() {
    for status in [402, 503] {
        let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
        let address = listener.local_addr().unwrap();
        let provider = tokio::spawn(async move {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 8192];
            let count = socket.read(&mut input).await.unwrap();
            let request = String::from_utf8_lossy(&input[..count]);
            assert!(request.contains("authorization: Bearer fixture-secret"));
            let body = "private account details";
            socket.write_all(format!("HTTP/1.1 {status} Error\r\nContent-Type: text/plain\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
            assert!(
                tokio::time::timeout(std::time::Duration::from_millis(100), listener.accept())
                    .await
                    .is_err(),
                "model request was retried"
            );
        });
        let model = Model {
            url: format!("http://{address}/model"),
            name: "fixture".into(),
            key: Some("fixture-secret".into()),
        };
        let error = complete(&model, "task", &json!({"query":"private objective"}))
            .await
            .unwrap_err();
        assert!(error.contains(&status.to_string()), "{error}");
        for secret in [
            "fixture-secret",
            "private account details",
            "private objective",
            &address.to_string(),
        ] {
            assert!(!error.contains(secret), "{error}");
        }
        provider.await.unwrap();
    }
}

#[tokio::test]
async fn refused_incomplete_or_conflicting_model_responses_are_rejected() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let answer = json!({"text":"ok"}).to_string();
        let cases = [
            json!({"error":{"message":"private"},"choices":[{"message":{"content":answer}}]}),
            json!({"choices":[{"finish_reason":"length","message":{"content":answer}}]}),
            json!({"choices":[{"message":{"refusal":"private refusal","content":answer}}]}),
            json!({"choices":[{"message":{"role":"user","content":answer}}]}),
            json!({"choices":[{"message":{"tool_calls":[{"id":"tool"}],"content":answer}}]}),
            json!({"choices":[{"message":{"function_call":{"name":"x"},"content":answer}}]}),
        ];
        for case in cases {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut b = [0; 8192];
            let _ = socket.read(&mut b).await.unwrap();
            let body = case.to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    for _ in 0..6 {
        let error = complete(&model, "task", &json!({})).await.unwrap_err();
        assert!(!error.contains("private"), "{error}");
    }
    provider.await.unwrap();
}
