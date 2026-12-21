use std::process::Command;

#[test]
#[cfg(not(feature = "http"))]
fn http_requires_the_optional_feature() {
    let output = Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
        .arg("--http")
        .output()
        .unwrap();
    assert!(!output.status.success());
    assert!(String::from_utf8_lossy(&output.stderr).contains("HTTP support is disabled"));
}

#[test]
#[cfg(feature = "http")]
fn http_rejects_invalid_configuration() {
    for (name, value) in [
        ("CALCULATOR_PORT", "0"),
        ("CALCULATOR_PORT", "65536"),
        ("CALCULATOR_ORIGIN", "https://example.com/path"),
        ("CALCULATOR_TOKEN", "two words"),
    ] {
        let output = Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
            .arg("--http")
            .env_remove("CALCULATOR_PORT")
            .env_remove("CALCULATOR_ORIGIN")
            .env_remove("CALCULATOR_TOKEN")
            .env(name, value)
            .output()
            .unwrap();
        assert!(!output.status.success(), "{name}={value}");
    }
}

#[test]
#[cfg(feature = "http")]
fn http_enforces_host_origin_token_and_request_limit() {
    use std::{
        io::{Read, Write},
        net::{TcpListener, TcpStream},
        process::Stdio,
        thread,
        time::Duration,
    };
    struct Process(std::process::Child);
    impl Drop for Process {
        fn drop(&mut self) {
            let _ = self.0.kill();
            let _ = self.0.wait();
        }
    }
    let port = TcpListener::bind("127.0.0.1:0")
        .unwrap()
        .local_addr()
        .unwrap()
        .port();
    let _child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
            .arg("--http")
            .env("CALCULATOR_PORT", port.to_string())
            .env("CALCULATOR_TOKEN", "test-token")
            .stdout(Stdio::null())
            .stderr(Stdio::null())
            .spawn()
            .unwrap(),
    );
    for _ in 0..100 {
        if TcpStream::connect(("127.0.0.1", port)).is_ok() {
            break;
        }
        thread::sleep(Duration::from_millis(20));
    }
    fn request(port: u16, text: &str) -> String {
        let mut socket = TcpStream::connect(("127.0.0.1", port)).unwrap();
        socket
            .set_read_timeout(Some(Duration::from_secs(3)))
            .unwrap();
        socket.write_all(text.as_bytes()).unwrap();
        let mut response = String::new();
        socket.read_to_string(&mut response).unwrap();
        response
    }
    let get = |headers: &str| {
        request(
            port,
            &format!("GET /mcp HTTP/1.1\r\n{headers}\r\nConnection: close\r\n\r\n"),
        )
    };
    assert!(get("Host: evil.example").starts_with("HTTP/1.1 403"));
    assert!(get("Host: localhost\r\nOrigin: https://other.example").starts_with("HTTP/1.1 403"));
    assert!(get("Host: localhost").starts_with("HTTP/1.1 401"));
    assert!(get("Host: localhost\r\nAuthorization: Bearer wrong").starts_with("HTTP/1.1 401"));
    let preflight = request(
        port,
        "OPTIONS /mcp HTTP/1.1\r\nHost: localhost\r\nOrigin: http://127.0.0.1:8080\r\nConnection: close\r\n\r\n",
    );
    assert!(preflight.starts_with("HTTP/1.1 204"));
    assert!(
        preflight
            .to_lowercase()
            .contains("access-control-allow-origin: http://127.0.0.1:8080")
    );
    let body = "x".repeat(70000);
    let large = request(
        port,
        &format!(
            "POST /mcp HTTP/1.1\r\nHost: localhost\r\nAuthorization: Bearer test-token\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
            body.len()
        ),
    );
    assert!(large.starts_with("HTTP/1.1 413"));
    let body = r#"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}"#;
    let initialize = request(
        port,
        &format!(
            "POST /mcp HTTP/1.1\r\nHost: localhost\r\nAuthorization: Bearer test-token\r\nContent-Type: application/json\r\nAccept: application/json, text/event-stream\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
            body.len()
        ),
    );
    assert!(initialize.starts_with("HTTP/1.1 200"), "{initialize}");
    assert!(initialize.contains("zero-calculator"), "{initialize}");
    let session = initialize
        .lines()
        .find_map(|line| {
            let (key, value) = line.split_once(':')?;
            key.eq_ignore_ascii_case("mcp-session-id")
                .then_some(value.trim().to_owned())
        })
        .expect("MCP initialization must provide a session ID");
    let post = |body: &str| {
        request(
            port,
            &format!(
                "POST /mcp HTTP/1.1\r\nHost: localhost\r\nAuthorization: Bearer test-token\r\nMcp-Session-Id: {session}\r\nMcp-Protocol-Version: 2025-03-26\r\nContent-Type: application/json\r\nAccept: application/json, text/event-stream\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
                body.len()
            ),
        )
    };
    let ready = post(r#"{"jsonrpc":"2.0","method":"notifications/initialized"}"#);
    assert!(ready.starts_with("HTTP/1.1 202"), "{ready}");
    let result = post(
        r#"{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"0.1+0.2"}}}"#,
    );
    assert!(result.starts_with("HTTP/1.1 200"), "{result}");
    assert!(result.contains("3/10"), "{result}");
    let approximate = post(
        r#"{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"sqrt(2)","operation":"approximate","precision":12}}}"#,
    );
    assert!(approximate.starts_with("HTTP/1.1 200"), "{approximate}");
    assert!(approximate.contains("1.41421356237"), "{approximate}");
    let conversion = post(
        r#"{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"72","operation":"convert","fromUnit":"km/h","toUnit":"m/s"}}}"#,
    );
    assert!(conversion.starts_with("HTTP/1.1 200"), "{conversion}");
    assert!(conversion.contains("20 m/s"), "{conversion}");
}
