use std::process::{Command, Stdio};
fn run_http(key: &str, value: &str) -> std::process::Output {
    Command::new(env!("CARGO_BIN_EXE_zero-web-tools"))
        .arg("--http")
        .env("WEB_TOOLS_DB", ":memory:")
        .env("WEB_TOOLS_PORT", "3100")
        .env("WEB_TOOLS_ORIGIN", "http://127.0.0.1:8080")
        .env("WEB_TOOLS_TOKEN", "")
        .env("MODEL_URL", "https://model.test/")
        .env("MODEL_KEY", "")
        .env_remove("SEARXNG_URL")
        .env(key, value)
        .stdin(Stdio::null())
        .output()
        .unwrap()
}
#[cfg(feature = "http")]
#[test]
fn invalid_http_ports_are_rejected_without_binding() {
    for value in ["", "0", "65536", "disabled", "0x50", "3.1e3", "3100.0"] {
        let output = run_http("WEB_TOOLS_PORT", value);
        assert!(!output.status.success(), "{value:?}");
        assert!(String::from_utf8_lossy(&output.stderr).contains("WEB_TOOLS_PORT"));
    }
}
#[test]
fn invalid_provider_credentials_and_urls_are_redacted() {
    for key in ["MODEL_KEY", "MODEL_URL", "SEARXNG_URL"] {
        let value = if key == "MODEL_KEY" {
            "fixture-secret\nextra"
        } else {
            "https://user:fixture-secret@provider.test/"
        };
        let output = run_http(key, value);
        let error = String::from_utf8_lossy(&output.stderr);
        assert!(!output.status.success());
        assert!(error.contains(key), "{error}");
        assert!(!error.contains("fixture-secret"), "{error}");
    }
}
#[cfg(feature = "http")]
#[test]
fn invalid_http_token_and_origin_are_redacted() {
    for (key, value) in [
        ("WEB_TOOLS_TOKEN", "fixture-secret with space"),
        (
            "WEB_TOOLS_ORIGIN",
            "https://user:fixture-secret@provider.test/",
        ),
    ] {
        let output = run_http(key, value);
        let error = String::from_utf8_lossy(&output.stderr);
        assert!(!output.status.success());
        assert!(error.contains(key), "{error}");
        assert!(!error.contains("fixture-secret"), "{error}");
    }
}
