#![cfg(all(feature = "http", unix))]

use std::{
    io::{Read, Write},
    net::{TcpListener, TcpStream},
    process::{Child, Command, Stdio},
    thread,
    time::{Duration, Instant},
};

struct Server(Child, u16);
impl Server {
    fn start() -> Self {
        let listener = TcpListener::bind("127.0.0.1:0").unwrap();
        let port = listener.local_addr().unwrap().port();
        drop(listener);
        let child = Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
            .arg("--http")
            .env("CALCULATOR_PORT", port.to_string())
            .env_remove("CALCULATOR_TOKEN")
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap();
        let server = Self(child, port);
        let deadline = Instant::now() + Duration::from_secs(5);
        while TcpStream::connect(("127.0.0.1", port)).is_err() {
            assert!(Instant::now() < deadline, "server failed to start");
            thread::sleep(Duration::from_millis(20));
        }
        server
    }
    fn socket(&self) -> TcpStream {
        let stream = TcpStream::connect(("127.0.0.1", self.1)).unwrap();
        stream
            .set_read_timeout(Some(Duration::from_secs(4)))
            .unwrap();
        stream
    }
    fn request(&self, request: &str) -> String {
        let mut stream = self.socket();
        stream.write_all(request.as_bytes()).unwrap();
        let mut response = String::new();
        stream.read_to_string(&mut response).unwrap();
        response
    }
    fn initialize(&self) -> String {
        let body = r#"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}"#;
        self.request(&format!("POST /mcp HTTP/1.1\r\nHost: localhost\r\nContent-Type: application/json\r\nAccept: application/json, text/event-stream\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()))
    }
    fn interrupt(&mut self) {
        assert!(
            Command::new("kill")
                .args(["-INT", &self.0.id().to_string()])
                .status()
                .unwrap()
                .success()
        );
        let deadline = Instant::now() + Duration::from_secs(5);
        loop {
            if let Some(status) = self.0.try_wait().unwrap() {
                assert!(status.success(), "server exited with {status}");
                return;
            }
            assert!(
                Instant::now() < deadline,
                "server did not stop after SIGINT"
            );
            thread::sleep(Duration::from_millis(20));
        }
    }
}
impl Drop for Server {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

#[test]
fn interrupt_bounds_incomplete_request_drain() {
    let mut server = Server::start();
    let mut stream = server.socket();
    stream.write_all(b"POST /mcp HTTP/1.1\r\nHost: localhost\r\nContent-Type: application/json\r\nAccept: application/json, text/event-stream\r\nContent-Length: 100\r\nExpect: 100-continue\r\n\r\n{").unwrap();
    let mut response = [0; 128];
    let n = stream.read(&mut response).unwrap();
    assert!(
        std::str::from_utf8(&response[..n])
            .unwrap()
            .contains("100 Continue")
    );
    server.interrupt();
}

#[test]
fn interrupt_closes_active_sse_session() {
    let mut server = Server::start();
    let response = server.initialize();
    let id = response
        .lines()
        .find_map(|line| {
            let (name, value) = line.split_once(':')?;
            name.eq_ignore_ascii_case("mcp-session-id")
                .then(|| value.trim().to_owned())
        })
        .expect("session id");
    let mut stream = server.socket();
    stream.write_all(format!("GET /mcp HTTP/1.1\r\nHost: localhost\r\nAccept: text/event-stream\r\nMcp-Session-Id: {id}\r\nMcp-Protocol-Version: 2025-03-26\r\n\r\n").as_bytes()).unwrap();
    let mut data = [0; 1024];
    let n = stream.read(&mut data).unwrap();
    assert!(
        std::str::from_utf8(&data[..n])
            .unwrap()
            .starts_with("HTTP/1.1 200")
    );
    server.interrupt();
}

fn incomplete_post(server: &Server, session: bool) -> TcpStream {
    let mut stream = server.socket();
    let session_header = if session {
        "Mcp-Session-Id: unknown\r\n"
    } else {
        ""
    };
    stream.write_all(format!("POST /mcp HTTP/1.1\r\nHost: localhost\r\nContent-Type: application/json\r\nAccept: application/json, text/event-stream\r\n{session_header}Content-Length: 100\r\nExpect: 100-continue\r\n\r\n{{").as_bytes()).unwrap();
    let mut response = [0; 128];
    let n = stream.read(&mut response).unwrap();
    assert!(
        std::str::from_utf8(&response[..n])
            .unwrap()
            .contains("100 Continue")
    );
    stream
}

#[test]
fn incomplete_session_request_times_out() {
    let server = Server::start();
    let mut stream = incomplete_post(&server, true);
    stream
        .set_read_timeout(Some(Duration::from_secs(8)))
        .unwrap();
    let mut response = [0; 512];
    let n = stream.read(&mut response).unwrap();
    assert!(
        std::str::from_utf8(&response[..n])
            .unwrap()
            .starts_with("HTTP/1.1 408")
    );
}

#[test]
fn post_admission_is_bounded_and_disconnect_releases_capacity() {
    let server = Server::start();
    let mut streams: Vec<_> = (0..32).map(|_| incomplete_post(&server, false)).collect();
    let rejected = server.initialize();
    assert!(rejected.starts_with("HTTP/1.1 503"), "{rejected}");
    drop(streams.pop());
    let deadline = Instant::now() + Duration::from_secs(3);
    loop {
        let response = server.initialize();
        if response.starts_with("HTTP/1.1 200") {
            break;
        }
        assert!(
            Instant::now() < deadline,
            "request slot not released: {response}"
        );
        thread::sleep(Duration::from_millis(20));
    }
}

#[test]
fn incomplete_first_headers_are_closed_after_deadline() {
    let server = Server::start();
    let mut stream = server.socket();
    stream
        .set_read_timeout(Some(Duration::from_secs(8)))
        .unwrap();
    stream.write_all(b"GET /mcp HTTP/1.1\r\nHost:").unwrap();
    let mut byte = [0; 1];
    let result = stream.read(&mut byte);
    assert!(
        matches!(result, Ok(0))
            || result.is_err_and(|e| e.kind() == std::io::ErrorKind::ConnectionReset)
    );
}

#[test]
fn idle_keepalive_connections_are_bounded_and_released() {
    let server = Server::start();
    let mut connections = Vec::new();
    for _ in 0..64 {
        let mut stream = server.socket();
        stream
            .write_all(b"OPTIONS /mcp HTTP/1.1\r\nHost: localhost\r\n\r\n")
            .unwrap();
        let mut response = [0; 1024];
        let n = stream.read(&mut response).unwrap();
        assert!(
            std::str::from_utf8(&response[..n])
                .unwrap()
                .starts_with("HTTP/1.1 204")
        );
        connections.push(stream);
    }
    let mut waiting = server.socket();
    waiting
        .set_read_timeout(Some(Duration::from_millis(300)))
        .unwrap();
    waiting
        .write_all(b"OPTIONS /mcp HTTP/1.1\r\nHost: localhost\r\n\r\n")
        .unwrap();
    let mut response = [0; 1024];
    assert!(waiting.read(&mut response).is_err_and(|e| matches!(
        e.kind(),
        std::io::ErrorKind::WouldBlock | std::io::ErrorKind::TimedOut
    )));
    drop(connections.pop());
    waiting
        .set_read_timeout(Some(Duration::from_secs(4)))
        .unwrap();
    let n = waiting.read(&mut response).unwrap();
    assert!(
        std::str::from_utf8(&response[..n])
            .unwrap()
            .starts_with("HTTP/1.1 204")
    );
}

#[test]
fn open_event_streams_are_bounded_and_disconnect_releases_capacity() {
    let server = Server::start();
    let mut ids = Vec::new();
    for _ in 0..33 {
        let response = server.initialize();
        let id = response
            .lines()
            .find_map(|line| {
                let (name, value) = line.split_once(':')?;
                name.eq_ignore_ascii_case("mcp-session-id")
                    .then(|| value.trim().to_owned())
            })
            .expect("session id");
        ids.push(id);
    }
    let open = |id: &str| {
        let mut stream = server.socket();
        stream.write_all(format!("GET /mcp HTTP/1.1\r\nHost: localhost\r\nAccept: text/event-stream\r\nMcp-Session-Id: {id}\r\nMcp-Protocol-Version: 2025-03-26\r\n\r\n").as_bytes()).unwrap();
        let mut response = [0; 1024];
        let n = stream.read(&mut response).unwrap();
        (stream, String::from_utf8_lossy(&response[..n]).into_owned())
    };
    let mut streams = Vec::new();
    for id in &ids[..32] {
        let (stream, response) = open(id);
        assert!(response.starts_with("HTTP/1.1 200"), "{response}");
        streams.push(stream);
    }
    let (_, rejected) = open(&ids[32]);
    assert!(rejected.starts_with("HTTP/1.1 503"), "{rejected}");
    drop(streams.pop());
    let deadline = Instant::now() + Duration::from_secs(3);
    loop {
        let (stream, response) = open(&ids[32]);
        if response.starts_with("HTTP/1.1 200") {
            drop(stream);
            break;
        }
        assert!(
            Instant::now() < deadline,
            "stream slot not released: {response}"
        );
        thread::sleep(Duration::from_millis(20));
    }
}

#[test]
fn session_admission_is_bounded_and_delete_releases_capacity() {
    let server = Server::start();
    let mut first_session = None;
    for _ in 0..64 {
        let response = server.initialize();
        assert!(response.starts_with("HTTP/1.1 200"), "{response}");
        if first_session.is_none() {
            first_session = response.lines().find_map(|line| {
                let (name, value) = line.split_once(':')?;
                name.eq_ignore_ascii_case("mcp-session-id")
                    .then(|| value.trim().to_owned())
            });
        }
    }
    let rejected = server.initialize();
    assert!(rejected.starts_with("HTTP/1.1 503"), "{rejected}");
    let id = first_session.expect("session id");
    let deleted = server.request(&format!("DELETE /mcp HTTP/1.1\r\nHost: localhost\r\nMcp-Session-Id: {id}\r\nMcp-Protocol-Version: 2025-03-26\r\nConnection: close\r\n\r\n"));
    assert!(deleted.starts_with("HTTP/1.1 202"), "{deleted}");
    let responses = thread::scope(|scope| {
        let first = scope.spawn(|| server.initialize());
        let second = scope.spawn(|| server.initialize());
        [first.join().unwrap(), second.join().unwrap()]
    });
    assert_eq!(
        responses
            .iter()
            .filter(|response| response.starts_with("HTTP/1.1 200"))
            .count(),
        1,
        "{responses:?}"
    );
    assert_eq!(
        responses
            .iter()
            .filter(|response| response.starts_with("HTTP/1.1 503"))
            .count(),
        1,
        "{responses:?}"
    );
}
