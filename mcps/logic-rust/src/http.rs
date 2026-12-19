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
use std::{env, error::Error, sync::Arc};
use subtle::ConstantTimeEq;
use tower_http::limit::RequestBodyLimitLayer;
use zero_logic::service::LogicServer;

#[derive(Clone)]
struct Config {
    origin: String,
    token: Option<[u8; 32]>,
}

async fn protect(
    State(config): State<Arc<Config>>,
    request: Request<Body>,
    next: Next,
) -> Response {
    let host_ok = request
        .headers()
        .get(header::HOST)
        .and_then(|h| h.to_str().ok())
        .and_then(|s| s.parse::<axum::http::uri::Authority>().ok())
        .is_some_and(|host| matches!(host.host(), "127.0.0.1" | "localhost" | "[::1]"));
    if !host_ok {
        return StatusCode::FORBIDDEN.into_response();
    }
    let origin = match request.headers().get(header::ORIGIN) {
        Some(value) if value.as_bytes() == config.origin.as_bytes() => Some(value.clone()),
        Some(_) => return StatusCode::FORBIDDEN.into_response(),
        None => None,
    };
    let preflight = request.method() == Method::OPTIONS;
    let requested_headers = request
        .headers()
        .get(header::ACCESS_CONTROL_REQUEST_HEADERS)
        .cloned();
    let authorized = config.token.is_none_or(|expected| {
        let provided = request
            .headers()
            .get(header::AUTHORIZATION)
            .map_or(&b""[..], |v| v.as_bytes());
        let hash: [u8; 32] = Sha256::digest(provided).into();
        bool::from(expected.ct_eq(&hash))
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
        next.run(request).await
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
                "content-type, authorization, mcp-protocol-version",
            )),
        );
        h.insert(
            header::ACCESS_CONTROL_EXPOSE_HEADERS,
            HeaderValue::from_static("mcp-protocol-version, mcp-session-id"),
        );
    }
    response
}

fn config() -> Result<(u16, Arc<Config>), Box<dyn Error>> {
    let port = env::var("LOGIC_PORT").unwrap_or_else(|_| "3102".into());
    if port.is_empty() || !port.bytes().all(|b| b.is_ascii_digit()) {
        return Err("Invalid LOGIC_PORT".into());
    }
    let port: u16 = port.parse().map_err(|_| "Invalid LOGIC_PORT")?;
    if port == 0 {
        return Err("Invalid LOGIC_PORT".into());
    }
    let origin = env::var("LOGIC_ORIGIN").unwrap_or_else(|_| "http://127.0.0.1:8080".into());
    let parsed = url::Url::parse(&origin).map_err(|_| "Invalid LOGIC_ORIGIN")?;
    if !matches!(parsed.scheme(), "http" | "https")
        || parsed.origin().ascii_serialization() != origin
    {
        return Err("Invalid LOGIC_ORIGIN".into());
    }
    let token = env::var("LOGIC_TOKEN").unwrap_or_default();
    if !token.bytes().all(|b| (b'!'..=b'~').contains(&b)) {
        return Err("Invalid LOGIC_TOKEN".into());
    }
    let token = if token.is_empty() {
        None
    } else {
        Some(Sha256::digest(format!("Bearer {token}")).into())
    };
    Ok((port, Arc::new(Config { origin, token })))
}

pub async fn serve_http(server: LogicServer) -> Result<(), Box<dyn Error>> {
    let (port, config) = config()?;
    let shutdown = server.shutdown_token();
    let service = StreamableHttpService::new(
        move || Ok(server.clone()),
        LocalSessionManager::default().into(),
        StreamableHttpServerConfig::default().with_allowed_origins([config.origin.clone()]),
    );
    let app = Router::new()
        .route_service("/mcp", service)
        .layer(RequestBodyLimitLayer::new(64 * 1024))
        .layer(middleware::from_fn_with_state(config, protect));
    let listener = tokio::net::TcpListener::bind(("127.0.0.1", port)).await?;
    eprintln!("Zero Logic listening at http://127.0.0.1:{port}/mcp");
    axum::serve(listener, app)
        .with_graceful_shutdown(async move {
            let _ = tokio::signal::ctrl_c().await;
            shutdown.cancel();
        })
        .await?;
    Ok(())
}
