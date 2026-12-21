use axum::{
    Router,
    body::{Body, Bytes, HttpBody},
    extract::{Request, State},
    http::{HeaderValue, Method, StatusCode, header},
    middleware::{self, Next},
    response::{IntoResponse, Response},
};
use rmcp::transport::streamable_http_server::{
    StreamableHttpServerConfig, StreamableHttpService, session::local::LocalSessionManager,
};
use sha2::{Digest, Sha256};
use std::{
    env,
    error::Error,
    future::{Future, IntoFuture},
    net::SocketAddr,
    pin::Pin,
    sync::Arc,
    task::{Context, Poll},
    time::Duration,
};
use subtle::ConstantTimeEq;
use tokio::{
    io::{AsyncRead, AsyncWrite, ReadBuf},
    sync::{OwnedSemaphorePermit, Semaphore},
};
use tower_http::limit::RequestBodyLimitLayer;
use zero_calculator::CalculatorServer;

#[derive(Clone)]
struct Config {
    origin: String,
    token: Option<[u8; 32]>,
}

// rmcp 3.16 uses sessions for initialize-based MCP through 2025-11-25;
// 2026-07-28 discover requests are stateless and do not consume these slots.
const MAX_SESSIONS: usize = 64;
const MAX_ACTIVE_POSTS: usize = 32;
const MAX_CONNECTIONS: usize = 64;
const MAX_EVENT_STREAMS: usize = 32;

struct BoundedListener {
    listener: tokio::net::TcpListener,
    slots: Arc<Semaphore>,
}

struct BoundedConnection {
    socket: tokio::net::TcpStream,
    _slot: OwnedSemaphorePermit,
    header_deadline: Pin<Box<tokio::time::Sleep>>,
    header_match: u8,
}

impl axum::serve::Listener for BoundedListener {
    type Io = BoundedConnection;
    type Addr = SocketAddr;
    async fn accept(&mut self) -> (Self::Io, Self::Addr) {
        let slot = self
            .slots
            .clone()
            .acquire_owned()
            .await
            .expect("connection semaphore stays open");
        let (socket, addr) = axum::serve::Listener::accept(&mut self.listener).await;
        (
            BoundedConnection {
                socket,
                _slot: slot,
                header_deadline: Box::pin(tokio::time::sleep(Duration::from_secs(5))),
                header_match: 0,
            },
            addr,
        )
    }
    fn local_addr(&self) -> std::io::Result<Self::Addr> {
        self.listener.local_addr()
    }
}

impl AsyncRead for BoundedConnection {
    fn poll_read(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
        buf: &mut ReadBuf<'_>,
    ) -> Poll<std::io::Result<()>> {
        if self.header_match < 4 && self.header_deadline.as_mut().poll(cx).is_ready() {
            return Poll::Ready(Err(std::io::Error::new(
                std::io::ErrorKind::TimedOut,
                "HTTP header deadline",
            )));
        }
        let start = buf.filled().len();
        match Pin::new(&mut self.socket).poll_read(cx, buf) {
            Poll::Ready(Ok(())) => {
                if self.header_match < 4 {
                    for &byte in &buf.filled()[start..] {
                        self.header_match = match (self.header_match, byte) {
                            (0, b'\r') | (1, b'\r') | (3, b'\r') => 1,
                            (1, b'\n') => 2,
                            (2, b'\r') => 3,
                            (3, b'\n') => 4,
                            _ => 0,
                        };
                        if self.header_match == 4 {
                            break;
                        }
                    }
                }
                Poll::Ready(Ok(()))
            }
            other => other,
        }
    }
}

impl AsyncWrite for BoundedConnection {
    fn poll_write(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
        buf: &[u8],
    ) -> Poll<std::io::Result<usize>> {
        Pin::new(&mut self.socket).poll_write(cx, buf)
    }
    fn poll_flush(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<std::io::Result<()>> {
        Pin::new(&mut self.socket).poll_flush(cx)
    }
    fn poll_shutdown(mut self: Pin<&mut Self>, cx: &mut Context<'_>) -> Poll<std::io::Result<()>> {
        Pin::new(&mut self.socket).poll_shutdown(cx)
    }
}

struct LimitedStream {
    body: Body,
    permit: Option<OwnedSemaphorePermit>,
}

impl HttpBody for LimitedStream {
    type Data = Bytes;
    type Error = axum::Error;
    fn poll_frame(
        mut self: Pin<&mut Self>,
        cx: &mut Context<'_>,
    ) -> Poll<Option<Result<http_body::Frame<Bytes>, Self::Error>>> {
        let frame = Pin::new(&mut self.body).poll_frame(cx);
        if matches!(frame, Poll::Ready(None) | Poll::Ready(Some(Err(_)))) {
            self.permit.take();
        }
        frame
    }
    fn is_end_stream(&self) -> bool {
        self.body.is_end_stream()
    }
    fn size_hint(&self) -> http_body::SizeHint {
        self.body.size_hint()
    }
}

async fn limit_event_streams(
    State(slots): State<Arc<Semaphore>>,
    request: Request<Body>,
    next: Next,
) -> Response {
    // Reserve before dispatch so rejection cannot leave a newly-created MCP
    // session or an unobserved request behind. DELETE remains available.
    let permit = if request.method() == Method::GET || request.method() == Method::POST {
        match slots.try_acquire_owned() {
            Ok(permit) => Some(permit),
            Err(_) => {
                return (
                    StatusCode::SERVICE_UNAVAILABLE,
                    "Too many active MCP event streams",
                )
                    .into_response();
            }
        }
    } else {
        None
    };
    let response = next.run(request).await;
    let is_event_stream = response
        .headers()
        .get(header::CONTENT_TYPE)
        .and_then(|value| value.to_str().ok())
        .is_some_and(|value| {
            value
                .split(';')
                .next()
                .is_some_and(|value| value.trim().eq_ignore_ascii_case("text/event-stream"))
        });
    if !is_event_stream {
        return response;
    }
    let (parts, body) = response.into_parts();
    Response::from_parts(parts, Body::new(LimitedStream { body, permit }))
}

struct SessionAdmission {
    sessions: Arc<LocalSessionManager>,
    initialization: tokio::sync::Mutex<()>,
    posts: tokio::sync::Semaphore,
}

async fn limit_sessions(
    State(admission): State<Arc<SessionAdmission>>,
    request: Request<Body>,
    next: Next,
) -> Response {
    if request.method() != Method::POST {
        return next.run(request).await;
    }
    let Ok(_post) = admission.posts.try_acquire() else {
        return (
            StatusCode::SERVICE_UNAVAILABLE,
            "Too many active MCP requests",
        )
            .into_response();
    };
    let has_session = request.headers().contains_key("mcp-session-id");
    let (parts, body) = request.into_parts();
    let body = match tokio::time::timeout(
        Duration::from_secs(5),
        axum::body::to_bytes(body, 64 * 1024),
    )
    .await
    {
        Ok(Ok(body)) => body,
        Ok(Err(_)) => return StatusCode::PAYLOAD_TOO_LARGE.into_response(),
        Err(_) => return StatusCode::REQUEST_TIMEOUT.into_response(),
    };
    let initialize = serde_json::from_slice::<serde_json::Value>(&body)
        .ok()
        .and_then(|value| {
            value
                .get("method")
                .and_then(|method| method.as_str())
                .map(str::to_owned)
        })
        .is_some_and(|method| method == "initialize");
    let request = Request::from_parts(parts, Body::from(body));
    if has_session || !initialize {
        return next.run(request).await;
    }
    // Serialize only initialization so the capacity check and session creation
    // cannot race; the session manager removes closed and expired sessions.
    let Ok(_guard) =
        tokio::time::timeout(Duration::from_secs(2), admission.initialization.lock()).await
    else {
        return (
            StatusCode::SERVICE_UNAVAILABLE,
            "MCP session admission busy",
        )
            .into_response();
    };
    if admission.sessions.sessions.read().await.len() >= MAX_SESSIONS {
        return (
            StatusCode::SERVICE_UNAVAILABLE,
            "Too many active MCP sessions",
        )
            .into_response();
    }
    match tokio::time::timeout(Duration::from_secs(5), next.run(request)).await {
        Ok(response) => response,
        Err(_) => (
            StatusCode::SERVICE_UNAVAILABLE,
            "MCP session initialization timed out",
        )
            .into_response(),
    }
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
    let port = env::var("CALCULATOR_PORT").unwrap_or_else(|_| "3101".into());
    if port.is_empty() || !port.bytes().all(|b| b.is_ascii_digit()) {
        return Err("Invalid CALCULATOR_PORT".into());
    }
    let port: u16 = port.parse().map_err(|_| "Invalid CALCULATOR_PORT")?;
    if port == 0 {
        return Err("Invalid CALCULATOR_PORT".into());
    }
    let origin = env::var("CALCULATOR_ORIGIN").unwrap_or_else(|_| "http://127.0.0.1:8080".into());
    let parsed = url::Url::parse(&origin).map_err(|_| "Invalid CALCULATOR_ORIGIN")?;
    if !matches!(parsed.scheme(), "http" | "https")
        || parsed.origin().ascii_serialization() != origin
    {
        return Err("Invalid CALCULATOR_ORIGIN".into());
    }
    let token = env::var("CALCULATOR_TOKEN").unwrap_or_default();
    if !token.bytes().all(|b| (b'!'..=b'~').contains(&b)) {
        return Err("Invalid CALCULATOR_TOKEN".into());
    }
    let token = if token.is_empty() {
        None
    } else {
        Some(Sha256::digest(format!("Bearer {token}")).into())
    };
    Ok((port, Arc::new(Config { origin, token })))
}

pub async fn serve_http() -> Result<(), Box<dyn Error>> {
    let (port, config) = config()?;
    let sessions = Arc::new(LocalSessionManager::default());
    let admission = Arc::new(SessionAdmission {
        sessions: sessions.clone(),
        initialization: tokio::sync::Mutex::new(()),
        posts: tokio::sync::Semaphore::new(MAX_ACTIVE_POSTS),
    });
    let server_config =
        StreamableHttpServerConfig::default().with_allowed_origins([config.origin.clone()]);
    let cancellation = server_config.cancellation_token.clone();
    let service = StreamableHttpService::new(|| Ok(CalculatorServer), sessions, server_config);
    let app = Router::new()
        .route_service("/mcp", service)
        .layer(RequestBodyLimitLayer::new(64 * 1024))
        .layer(middleware::from_fn_with_state(
            Arc::new(Semaphore::new(MAX_EVENT_STREAMS)),
            limit_event_streams,
        ))
        .layer(middleware::from_fn_with_state(admission, limit_sessions))
        .layer(middleware::from_fn_with_state(config, protect));
    let listener = BoundedListener {
        listener: tokio::net::TcpListener::bind(("127.0.0.1", port)).await?,
        slots: Arc::new(Semaphore::new(MAX_CONNECTIONS)),
    };
    eprintln!("Zero Calculator listening at http://127.0.0.1:{port}/mcp");
    let (shutdown, shutdown_received) = tokio::sync::oneshot::channel::<()>();
    let serving = axum::serve(listener, app)
        .with_graceful_shutdown(async {
            let _ = shutdown_received.await;
        })
        .into_future();
    tokio::pin!(serving);
    tokio::select! {
        result = &mut serving => result?,
        signal = tokio::signal::ctrl_c() => {
            signal?;
            cancellation.cancel();
            let _ = shutdown.send(());
            if let Ok(result) = tokio::time::timeout(Duration::from_secs(2), &mut serving).await {
                result?;
            }
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[tokio::test]
    async fn stream_slots_release_at_eof_and_on_drop() {
        let slots = Arc::new(Semaphore::new(1));
        let permit = slots.clone().try_acquire_owned().unwrap();
        let mut body = LimitedStream {
            body: Body::from("test"),
            permit: Some(permit),
        };
        assert_eq!(slots.available_permits(), 0);
        let first = std::future::poll_fn(|cx| Pin::new(&mut body).poll_frame(cx)).await;
        assert!(first.unwrap().is_ok());
        assert!(
            std::future::poll_fn(|cx| Pin::new(&mut body).poll_frame(cx))
                .await
                .is_none()
        );
        assert_eq!(slots.available_permits(), 1);
        let permit = slots.clone().try_acquire_owned().unwrap();
        drop(Body::new(LimitedStream {
            body: Body::empty(),
            permit: Some(permit),
        }));
        assert_eq!(slots.available_permits(), 1);
    }
}
