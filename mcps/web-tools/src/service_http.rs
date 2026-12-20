//! Bind MCP selections and owner to an HTTP session and apply request headers.
use crate::service::WebServer;
use rmcp::{ErrorData, RoleServer, service::RequestContext};
#[cfg(feature = "http")]
use std::sync::Arc;
#[cfg(feature = "http")]
pub(crate) fn request_client(
    default: &Arc<crate::fetch::PublicClient>,
    headers: &axum::http::HeaderMap,
) -> Arc<crate::fetch::PublicClient> {
    let agent = headers
        .get("x-zero-user-agent")
        .and_then(|v| v.to_str().ok())
        .unwrap_or("")
        .trim();
    if agent.is_empty() {
        default.clone()
    } else {
        Arc::new(default.with_user_agent(Some(agent)))
    }
}
#[cfg(feature = "http")]
pub struct HttpState {
    pub enabled: String,
    pub token: String,
    pub stateless: bool,
    pub(crate) session: std::sync::Mutex<Option<HttpSession>>,
}
#[cfg(feature = "http")]
#[derive(Clone)]
pub(crate) struct HttpSession {
    tools: Vec<&'static str>,
    owner: String,
    origin: String,
}
#[cfg(feature = "http")]
impl HttpState {
    pub fn new(enabled: String, token: String, stateless: bool) -> Self {
        Self {
            enabled,
            token,
            stateless,
            session: std::sync::Mutex::new(None),
        }
    }
}

impl WebServer {
    #[cfg(feature = "http")]
    pub(crate) fn with_http_session(
        &self,
        ctx: &RequestContext<RoleServer>,
    ) -> Result<Self, ErrorData> {
        let Some(http) = &self.http else {
            return Ok(self.clone());
        };
        let parts = ctx
            .extensions
            .get::<axum::http::request::Parts>()
            .ok_or_else(|| ErrorData::invalid_request("Missing HTTP session context", None))?;
        let origin = parts
            .headers
            .get(axum::http::header::ORIGIN)
            .and_then(|v| v.to_str().ok())
            .unwrap_or("");
        let state = http
            .session
            .lock()
            .map_err(|_| ErrorData::internal_error("Session unavailable", None))?;
        let derived;
        let session = if let Some(session) = state.as_ref() {
            session
        } else if http.stateless {
            derived = self.http_session(parts, http)?;
            &derived
        } else {
            return Err(ErrorData::invalid_request("Session not initialized", None));
        };
        if origin != session.origin {
            return Err(ErrorData::invalid_request("Session origin changed", None));
        }
        let mut server = self.clone();
        server.tools = session.tools.clone();
        server.owner = session.owner.clone();
        server.client = request_client(&self.client, &parts.headers);
        Ok(server)
    }
    #[cfg(feature = "http")]
    pub(crate) fn http_session(
        &self,
        parts: &axum::http::request::Parts,
        http: &HttpState,
    ) -> Result<HttpSession, ErrorData> {
        use sha2::{Digest, Sha256};
        let value = parts.uri.query().and_then(|q| {
            url::form_urlencoded::parse(q.as_bytes())
                .find(|(k, _)| k == "tools")
                .map(|(_, v)| v.into_owned())
        });
        let tools = crate::selection::selected(value.as_deref(), &http.enabled)
            .map_err(|_| ErrorData::invalid_request("Invalid tool selection", None))?;
        let origin = parts
            .headers
            .get(axum::http::header::ORIGIN)
            .and_then(|v| v.to_str().ok())
            .unwrap_or("")
            .to_owned();
        let owner = format!(
            "{:x}",
            Sha256::digest(format!("http:{}:{}", http.token, origin))
        );
        Ok(HttpSession {
            tools,
            owner,
            origin,
        })
    }
    #[cfg(not(feature = "http"))]
    pub(crate) fn with_http_session(
        &self,
        _: &RequestContext<RoleServer>,
    ) -> Result<Self, ErrorData> {
        Ok(self.clone())
    }
}
