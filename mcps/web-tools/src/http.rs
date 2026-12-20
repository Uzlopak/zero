use axum::{
    Router,
    body::Body,
    extract::{Request, State},
    http::{HeaderValue, Method, StatusCode, header},
    middleware::{self, Next},
    response::{IntoResponse, Response},
};
use rmcp::transport::streamable_http_server::{
    StreamableHttpServerConfig, StreamableHttpService, session::local::LocalSessionManager,
};
use sha2::{Digest, Sha256};
use std::{env, error::Error, future::IntoFuture, sync::Arc, time::Duration};
use subtle::ConstantTimeEq;
use tower::ServiceExt;
use tower_http::limit::RequestBodyLimitLayer;
use zero_web_tools::{
    selection::selected,
    service::{HttpState, WebServer},
};

#[derive(Clone)]
struct Config {
    origin: String,
    token: Option<[u8; 32]>,
    enabled: String,
}

async fn protect(
    State(config): State<Arc<Config>>,
    request: Request<Body>,
    next: Next,
) -> Response {
    let headers = request.headers();
    let host_ok = headers.get_all(header::HOST).iter().count() == 1
        && headers
            .get(header::HOST)
            .and_then(|h| h.to_str().ok())
            .and_then(|s| s.parse::<axum::http::uri::Authority>().ok())
            .is_some_and(|host| matches!(host.host(), "127.0.0.1" | "localhost" | "[::1]"));
    if !host_ok {
        return StatusCode::FORBIDDEN.into_response();
    }
    let origin = match headers.get(header::ORIGIN) {
        Some(value)
            if value.as_bytes() == config.origin.as_bytes()
                && headers.get_all(header::ORIGIN).iter().count() == 1 =>
        {
            Some(value.clone())
        }
        Some(_) => return StatusCode::FORBIDDEN.into_response(),
        None => None,
    };
    let preflight = request.method() == Method::OPTIONS;
    let requested_headers = headers.get(header::ACCESS_CONTROL_REQUEST_HEADERS).cloned();
    let authorized = config.token.is_none_or(|expected| {
        let provided = headers
            .get(header::AUTHORIZATION)
            .map_or(&b""[..], |v| v.as_bytes());
        let hash: [u8; 32] = Sha256::digest(provided).into();
        headers.get_all(header::AUTHORIZATION).iter().count() <= 1
            && bool::from(expected.ct_eq(&hash))
    });
    let mut response = if preflight {
        StatusCode::NO_CONTENT.into_response()
    } else if !authorized {
        (
            StatusCode::UNAUTHORIZED,
            [(header::WWW_AUTHENTICATE, "Bearer")],
        )
            .into_response()
    } else {
        let agent = headers.get("x-zero-user-agent");
        let valid_agent = headers.get_all("x-zero-user-agent").iter().count() <= 1
            && agent.is_none_or(|v| {
                v.as_bytes().len() <= 1024 && v.as_bytes().iter().all(|b| (b' '..=b'~').contains(b))
            });
        let selections: Vec<String> = request
            .uri()
            .query()
            .map(|q| {
                url::form_urlencoded::parse(q.as_bytes())
                    .filter(|(k, _)| k == "tools")
                    .map(|(_, v)| v.into_owned())
                    .collect()
            })
            .unwrap_or_default();
        if !valid_agent {
            (StatusCode::BAD_REQUEST, "Invalid X-Zero-User-Agent").into_response()
        } else if selections.len() > 1
            || selected(selections.first().map(String::as_str), &config.enabled).is_err()
        {
            (StatusCode::BAD_REQUEST, "Invalid tool selection").into_response()
        } else {
            next.run(request).await
        }
    };
    if let Some(origin) = origin {
        let h = response.headers_mut();
        h.insert(header::ACCESS_CONTROL_ALLOW_ORIGIN, origin);
        h.insert(header::VARY, HeaderValue::from_static("Origin"));
        h.insert(
            header::ACCESS_CONTROL_ALLOW_METHODS,
            HeaderValue::from_static("POST, GET, OPTIONS, DELETE"),
        );
        h.insert(
            header::ACCESS_CONTROL_ALLOW_HEADERS,
            requested_headers.unwrap_or(HeaderValue::from_static(
                "content-type, authorization, mcp-protocol-version, x-zero-user-agent",
            )),
        );
        h.insert(
            header::ACCESS_CONTROL_EXPOSE_HEADERS,
            HeaderValue::from_static("mcp-protocol-version, mcp-session-id"),
        );
    }
    response
}

pub async fn serve(server: WebServer, enabled: String) -> Result<(), Box<dyn Error>> {
    let port = env::var("WEB_TOOLS_PORT").unwrap_or_else(|_| "3100".into());
    if port.is_empty() || !port.bytes().all(|b| b.is_ascii_digit()) {
        return Err("Invalid WEB_TOOLS_PORT".into());
    }
    let port: u16 = port.parse().map_err(|_| "Invalid WEB_TOOLS_PORT")?;
    if port == 0 {
        return Err("Invalid WEB_TOOLS_PORT".into());
    }
    let origin = env::var("WEB_TOOLS_ORIGIN").unwrap_or_else(|_| "http://127.0.0.1:8080".into());
    let parsed = url::Url::parse(&origin).map_err(|_| "Invalid WEB_TOOLS_ORIGIN")?;
    if !matches!(parsed.scheme(), "http" | "https")
        || parsed.origin().ascii_serialization() != origin
    {
        return Err("Invalid WEB_TOOLS_ORIGIN".into());
    }
    let token = env::var("WEB_TOOLS_TOKEN").unwrap_or_default();
    if !token.bytes().all(|b| (b'!'..=b'~').contains(&b)) {
        return Err("Invalid WEB_TOOLS_TOKEN".into());
    }
    let hash = if token.is_empty() {
        None
    } else {
        Some(Sha256::digest(format!("Bearer {token}")).into())
    };
    let config = Arc::new(Config {
        origin: origin.clone(),
        token: hash,
        enabled: enabled.clone(),
    });
    let jobs = server.jobs.clone();
    let standard_server = server.clone();
    let standard_enabled = enabled.clone();
    let standard_token = token.clone();
    let standard_config =
        StreamableHttpServerConfig::default().with_allowed_origins([origin.clone()]);
    let cancellation = standard_config.cancellation_token.clone();
    let service = StreamableHttpService::new(
        move || {
            let mut server = standard_server.clone();
            server.http = Some(Arc::new(HttpState::new(
                standard_enabled.clone(),
                standard_token.clone(),
                false,
            )));
            Ok(server)
        },
        LocalSessionManager::default().into(),
        standard_config,
    );
    let mut legacy_config = StreamableHttpServerConfig::default().with_allowed_origins([origin]);
    legacy_config.legacy_session_mode = false;
    legacy_config.json_response = true;
    legacy_config.cancellation_token = cancellation.clone();
    let legacy = StreamableHttpService::new(
        move || {
            let mut server = server.clone();
            server.http = Some(Arc::new(HttpState::new(
                enabled.clone(),
                token.clone(),
                true,
            )));
            Ok(server)
        },
        LocalSessionManager::default().into(),
        legacy_config,
    );
    let active_calls = crate::http_calls::ActiveCalls::default();
    let handler = move |request: Request<Body>| {
        let service = service.clone();
        let legacy = legacy.clone();
        let active_calls = active_calls.clone();
        async move {
            let json = request
                .headers()
                .get(header::CONTENT_TYPE)
                .and_then(|value| value.to_str().ok())
                .and_then(|value| value.split(';').next())
                .is_some_and(|value| value.trim().eq_ignore_ascii_case("application/json"));
            if request.method() != Method::POST
                || request.headers().contains_key("mcp-session-id")
                || !json
            {
                let (request, reservation) = match active_calls.reserve(request).await {
                    Ok(value) => value,
                    Err(response) => return response,
                };
                let response = service
                    .oneshot(request)
                    .await
                    .expect("infallible service")
                    .map(Body::new);
                return crate::http_calls::hold(response, reservation);
            }
            let (mut parts, body) = request.into_parts();
            let bytes = match axum::body::to_bytes(body, 256 * 1024).await {
                Ok(bytes) => bytes,
                Err(_) => return StatusCode::PAYLOAD_TOO_LARGE.into_response(),
            };
            let value: Option<serde_json::Value> = serde_json::from_slice(&bytes).ok();
            let message = value.as_ref().and_then(|v| {
                if let Some(a) = v.as_array() {
                    if a.len() == 1 { a.first() } else { None }
                } else {
                    Some(v)
                }
            });
            let initialize = message
                .and_then(|m| m.get("method"))
                .and_then(serde_json::Value::as_str)
                == Some("initialize");
            let bytes = if value
                .as_ref()
                .and_then(serde_json::Value::as_array)
                .is_some_and(|a| a.len() == 1)
            {
                parts.headers.remove(header::CONTENT_LENGTH);
                axum::body::Bytes::from(
                    serde_json::to_vec(message.expect("single message")).expect("valid JSON value"),
                )
            } else {
                bytes
            };
            let request = Request::from_parts(parts, Body::from(bytes));
            if initialize {
                service
                    .oneshot(request)
                    .await
                    .expect("infallible service")
                    .map(Body::new)
            } else {
                legacy
                    .oneshot(request)
                    .await
                    .expect("infallible service")
                    .map(Body::new)
            }
        }
    };
    let app = Router::new()
        .route("/mcp", axum::routing::any(handler))
        .layer(RequestBodyLimitLayer::new(256 * 1024))
        .layer(middleware::from_fn_with_state(config, protect));
    let listener = tokio::net::TcpListener::bind(("127.0.0.1", port)).await?;
    eprintln!("Zero Web Tools listening at http://127.0.0.1:{port}/mcp");
    let (shutdown, shutdown_received) = tokio::sync::oneshot::channel::<()>();
    let serving = axum::serve(listener, app)
        .with_graceful_shutdown(async {
            let _ = shutdown_received.await;
        })
        .into_future();
    tokio::pin!(serving);
    let result = tokio::select! {
        result = &mut serving => Some(result),
        signal = tokio::signal::ctrl_c() => {
            signal?;
            cancellation.cancel();
            let _ = shutdown.send(());
            tokio::time::timeout(Duration::from_secs(2), &mut serving).await.ok()
        }
    };
    cancellation.cancel();
    tokio::time::timeout(Duration::from_secs(2), jobs.close_async())
        .await
        .map_err(|_| "Job shutdown timed out")??;
    if let Some(result) = result {
        result?;
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn malformed_json_never_constructs_an_mcp_session_handler() {
        use std::sync::atomic::{AtomicUsize, Ordering};
        use zero_web_tools::{fetch::PublicClient, jobs::Jobs};

        let constructions = Arc::new(AtomicUsize::new(0));
        let observed = constructions.clone();
        let server = WebServer {
            tools: Vec::new(),
            owner: "test".into(),
            jobs: Jobs::open(":memory:").unwrap(),
            endpoint: None,
            client: Arc::new(PublicClient::new(None).unwrap()),
            model: None,
            http: None,
        };
        let service = StreamableHttpService::new(
            move || {
                observed.fetch_add(1, Ordering::SeqCst);
                Ok(server.clone())
            },
            LocalSessionManager::default().into(),
            StreamableHttpServerConfig::default(),
        );
        let request = Request::builder()
            .method(Method::POST)
            .uri("/mcp")
            .header(header::HOST, "127.0.0.1")
            .header(header::CONTENT_TYPE, "application/json")
            .header(header::ACCEPT, "application/json, text/event-stream")
            .body(Body::from("{jsonrpc:2.0,id:1,method:initialize}"))
            .unwrap();
        let response = service.clone().oneshot(request).await.unwrap();
        assert_eq!(response.status(), StatusCode::BAD_REQUEST);
        assert_eq!(constructions.load(Ordering::SeqCst), 0);
        let valid = Request::builder()
            .method(Method::POST)
            .uri("/mcp")
            .header(header::HOST, "127.0.0.1")
            .header(header::CONTENT_TYPE, "application/json")
            .header(header::ACCEPT, "application/json, text/event-stream")
            .body(Body::from(r#"{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}"#))
            .unwrap();
        let response = service.oneshot(valid).await.unwrap();
        let status = response.status();
        let body = axum::body::to_bytes(Body::new(response.into_body()), 4096)
            .await
            .unwrap();
        assert!(
            status.is_success(),
            "valid initialization: {status} {}",
            String::from_utf8_lossy(&body)
        );
        assert_eq!(constructions.load(Ordering::SeqCst), 1);
    }

    #[tokio::test]
    async fn internal_error_responses_keep_the_configured_origin_cors() {
        let config = Arc::new(Config {
            origin: "http://127.0.0.1:8080".into(),
            token: None,
            enabled: "all".into(),
        });
        let app = Router::new()
            .route(
                "/mcp",
                axum::routing::get(|| async { StatusCode::INTERNAL_SERVER_ERROR }),
            )
            .layer(middleware::from_fn_with_state(config, protect));
        let request = Request::builder()
            .uri("/mcp")
            .header(header::HOST, "127.0.0.1")
            .header(header::ORIGIN, "http://127.0.0.1:8080")
            .body(Body::empty())
            .unwrap();
        let response = app.oneshot(request).await.unwrap();
        assert_eq!(response.status(), StatusCode::INTERNAL_SERVER_ERROR);
        assert_eq!(
            response.headers()[header::ACCESS_CONTROL_ALLOW_ORIGIN],
            "http://127.0.0.1:8080"
        );
        assert_eq!(response.headers()[header::VARY], "Origin");
    }
}
