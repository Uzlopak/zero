use std::{
    io::Write,
    process::{Command, Stdio},
};

fn worker(body: &[u8]) -> std::process::Output {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--extraction-worker")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .spawn()
        .unwrap();
    let header =
        br#"{"url":"https://example.com/","content_type":"text/plain","collect_links":false}"#;
    let mut stdin = child.stdin.take().unwrap();
    stdin
        .write_all(&(header.len() as u32).to_be_bytes())
        .unwrap();
    stdin.write_all(header).unwrap();
    let _ = stdin.write_all(body);
    drop(stdin);
    child.wait_with_output().unwrap()
}

#[test]
fn worker_extracts_and_rejects_oversized_input() {
    let output = worker(b"hi");
    assert!(output.status.success());
    let response: serde_json::Value = serde_json::from_slice(&output.stdout).unwrap();
    assert_eq!(response["Ok"]["text"], "hi");
    assert!(!worker(&vec![b'a'; 2 * 1024 * 1024 + 1]).status.success());
    assert!(worker(&[0, 0x80, 0xff]).status.success());
    let body = "é".repeat(1024 * 1024);
    let output = worker(body.as_bytes());
    assert!(output.status.success());
    let response: serde_json::Value = serde_json::from_slice(&output.stdout).unwrap();
    assert_eq!(response["Ok"]["text"], body);
}
