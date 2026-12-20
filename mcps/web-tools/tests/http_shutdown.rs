#![cfg(all(feature = "http", unix))]

use std::{
    process::{Child, Command, Stdio},
    time::Duration,
};
use tokio::io::{AsyncReadExt, AsyncWriteExt};

struct Server(Child);
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

#[tokio::test]
async fn interrupted_server_bounds_drain_of_incomplete_request() {
    let reserved = std::net::TcpListener::bind("127.0.0.1:0").unwrap();
    let port = reserved.local_addr().unwrap().port();
    drop(reserved);
    let mut server = Server(
        Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
            .arg("--http")
            .env("WEB_TOOLS_PORT", port.to_string())
            .env("WEB_TOOLS_DB", ":memory:")
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    let mut stream = tokio::time::timeout(Duration::from_secs(5), async {
        loop {
            if let Ok(stream) = tokio::net::TcpStream::connect(("127.0.0.1", port)).await {
                break stream;
            }
            tokio::time::sleep(Duration::from_millis(20)).await;
        }
    })
    .await
    .expect("HTTP server started");
    stream.write_all(b"POST /mcp HTTP/1.1\r\nHost: 127.0.0.1\r\nContent-Type: application/json\r\nContent-Length: 100\r\nExpect: 100-continue\r\n\r\n{").await.unwrap();
    let mut response = [0; 128];
    let n = tokio::time::timeout(Duration::from_secs(3), stream.read(&mut response))
        .await
        .expect("server began reading request")
        .unwrap();
    assert!(
        std::str::from_utf8(&response[..n])
            .unwrap()
            .contains("100 Continue")
    );
    assert!(
        Command::new("kill")
            .args(["-INT", &server.0.id().to_string()])
            .status()
            .unwrap()
            .success()
    );
    let status = tokio::time::timeout(Duration::from_secs(7), async {
        loop {
            if let Some(status) = server.0.try_wait().unwrap() {
                break status;
            }
            tokio::time::sleep(Duration::from_millis(20)).await;
        }
    })
    .await
    .expect("HTTP shutdown exceeded bounded drain and close");
    assert!(status.success(), "server exited with {status}");
}
