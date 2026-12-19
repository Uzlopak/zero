use serde_json::{Value, json};
#[cfg(feature = "http")]
use std::{
    io::Read,
    net::{TcpListener, TcpStream},
    thread,
    time::Duration,
};
use std::{
    io::{BufRead, BufReader, Write},
    process::{Child, Command, Stdio},
};

struct Process(Child);
impl Drop for Process {
    fn drop(&mut self) {
        let _ = self.0.kill();
        let _ = self.0.wait();
    }
}

#[test]
fn stdio_mcp_discovery_and_calls() {
    check_stdio(&[]);
    check_stdio(&["--stdio"]);
}

fn check_stdio(args: &[&str]) {
    let mut child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-urandom"))
            .args(args)
            .env("URANDOM_PORT", "invalid")
            .stdin(Stdio::piped())
            .stdout(Stdio::piped())
            .spawn()
            .unwrap(),
    );
    let mut input = child.0.stdin.take().unwrap();
    let mut output = BufReader::new(child.0.stdout.take().unwrap());
    fn request(input: &mut impl Write, output: &mut impl BufRead, value: Value) -> Value {
        writeln!(input, "{value}").unwrap();
        input.flush().unwrap();
        let mut line = String::new();
        output.read_line(&mut line).unwrap();
        serde_json::from_str(&line).unwrap()
    }
    let initialize = request(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}),
    );
    assert!(initialize["result"]["capabilities"]["tools"].is_object());
    writeln!(
        input,
        "{}",
        json!({"jsonrpc":"2.0","method":"notifications/initialized"})
    )
    .unwrap();
    let tools = request(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":2,"method":"tools/list"}),
    );
    let tool = &tools["result"]["tools"][0];
    assert_eq!(tool["name"], "random_int");
    assert_eq!(tool["inputSchema"]["additionalProperties"], false);
    assert_eq!(tool["annotations"]["idempotentHint"], false);
    assert!(tool["outputSchema"].is_object());
    let bad = request(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"random_int","arguments":{"max":0}}}),
    );
    assert_eq!(bad["result"]["isError"], true);
    let good = request(
        &mut input,
        &mut output,
        json!({"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"random_int","arguments":{"min":-7,"max":-6}}}),
    );
    assert_eq!(good["result"]["structuredContent"], json!({"result":-7}));
    assert_eq!(good["result"]["content"][0]["text"], "-7");
}

#[cfg(feature = "http")]
fn http(port: u16, request: &str) -> String {
    let mut socket = TcpStream::connect(("127.0.0.1", port)).unwrap();
    socket
        .set_read_timeout(Some(Duration::from_secs(3)))
        .unwrap();
    socket.write_all(request.as_bytes()).unwrap();
    let mut response = String::new();
    socket.read_to_string(&mut response).unwrap();
    response
}

#[test]
#[cfg(feature = "http")]
fn http_restricts_host_origin_token_and_body_size() {
    let listener = TcpListener::bind("127.0.0.1:0").unwrap();
    let port = listener.local_addr().unwrap().port();
    drop(listener);
    let _child = Process(
        Command::new(env!("CARGO_BIN_EXE_zero-urandom"))
            .arg("--http")
            .env("URANDOM_PORT", port.to_string())
            .env("URANDOM_TOKEN", "test-token")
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
    let call = |headers: &str| {
        http(
            port,
            &format!("GET /mcp HTTP/1.1\r\n{headers}\r\nConnection: close\r\n\r\n"),
        )
    };
    assert!(call("Host: evil.example").starts_with("HTTP/1.1 403"));
    assert!(call("Host: localhost\r\nOrigin: https://other.example").starts_with("HTTP/1.1 403"));
    assert!(call("Host: localhost").starts_with("HTTP/1.1 401"));
    let preflight = http(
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
    let large = http(
        port,
        &format!(
            "POST /mcp HTTP/1.1\r\nHost: localhost\r\nAuthorization: Bearer test-token\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",
            body.len()
        ),
    );
    assert!(large.starts_with("HTTP/1.1 413"));
}

#[test]
#[cfg(not(feature = "http"))]
fn http_flag_reports_disabled_feature() {
    let result = Command::new(env!("CARGO_BIN_EXE_zero-urandom"))
        .arg("--http")
        .output()
        .unwrap();
    assert!(!result.status.success());
    assert!(String::from_utf8_lossy(&result.stderr).contains("HTTP support is disabled"));
}
