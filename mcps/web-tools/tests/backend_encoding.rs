use serde_json::json;
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use zero_web_tools::{
    research::{Model, complete},
    search::query,
};
#[tokio::test]
async fn backend_json_rejects_malformed_utf8_and_accepts_a_bom() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let bad = b"{\"text\":\"private\xff\"}".to_vec();
        let mut search = b"\xef\xbb\xbf".to_vec();
        search.extend_from_slice(
            b"{\"results\":[{\"url\":\"https://example.org/\",\"title\":\"Caf\xc3\xa9\"}]}",
        );
        let mut model = b"\xef\xbb\xbf".to_vec();
        model.extend_from_slice(br#"{"choices":[{"message":{"content":"{\"text\":\"ok\"}"}}]}"#);
        for body in [bad.clone(), bad, search, model] {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut b = [0; 4096];
            let _ = socket.read(&mut b).await.unwrap();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",body.len()).as_bytes()).await.unwrap();
            socket.write_all(&body).await.unwrap();
        }
    });
    let endpoint = format!("http://{address}/api");
    let model = Model {
        url: endpoint.clone(),
        name: "fixture".into(),
        key: None,
    };
    for error in [
        query(&endpoint, "topic", 1).await.unwrap_err(),
        complete(&model, "task", &json!({})).await.unwrap_err(),
    ] {
        assert!(error.contains("UTF-8"), "{error}");
        assert!(!error.contains("private"), "{error}");
    }
    assert_eq!(query(&endpoint, "topic", 1).await.unwrap()[0].title, "Café");
    assert_eq!(
        complete(&model, "task", &json!({})).await.unwrap()["text"],
        "ok"
    );
    provider.await.unwrap();
}
