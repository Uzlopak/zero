//! Reserve active JSON-RPC IDs per session until their response stream ends.
use axum::{
    body::Body,
    extract::Request,
    http::{Method, StatusCode, header},
    response::{IntoResponse, Response},
};
use futures_util::StreamExt;
use std::{
    collections::HashSet,
    sync::{Arc, Mutex},
};

#[derive(Clone, Debug, Eq, Hash, PartialEq)]
enum Id {
    Number(i64),
    String(String),
}
type Key = (String, Id);
#[derive(Clone, Default)]
pub struct ActiveCalls(Arc<Mutex<HashSet<Key>>>);
pub(crate) struct Reservation {
    calls: ActiveCalls,
    key: Key,
}
impl Drop for Reservation {
    fn drop(&mut self) {
        if let Ok(mut calls) = self.calls.0.lock() {
            calls.remove(&self.key);
        }
    }
}
impl ActiveCalls {
    pub async fn reserve(
        &self,
        request: Request<Body>,
    ) -> Result<(Request<Body>, Option<Reservation>), Response> {
        if request.method() != Method::POST
            || !request.headers().contains_key("mcp-session-id")
            || !request
                .headers()
                .get(header::CONTENT_TYPE)
                .and_then(|v| v.to_str().ok())
                .is_some_and(|v| {
                    v.split(';')
                        .next()
                        .is_some_and(|v| v.trim().eq_ignore_ascii_case("application/json"))
                })
        {
            return Ok((request, None));
        }
        let session = request
            .headers()
            .get("mcp-session-id")
            .and_then(|v| v.to_str().ok())
            .unwrap_or("")
            .to_owned();
        let (mut parts, body) = request.into_parts();
        let bytes = axum::body::to_bytes(body, 256 * 1024)
            .await
            .map_err(|_| StatusCode::PAYLOAD_TOO_LARGE.into_response())?;
        let value: Option<serde_json::Value> = serde_json::from_slice(&bytes).ok();
        let message = value.as_ref().and_then(|v| match v {
            serde_json::Value::Object(_) => Some(v),
            serde_json::Value::Array(a) if a.len() == 1 => a.first(),
            _ => None,
        });
        let id = message.and_then(|m| m.get("id")).and_then(|v| match v {
            serde_json::Value::String(s) => Some(Id::String(s.clone())),
            serde_json::Value::Number(n) => n.as_i64().map(Id::Number),
            _ => None,
        });
        let reservation = if let Some(id) = id {
            let key = (session, id);
            let mut active = self
                .0
                .lock()
                .map_err(|_| StatusCode::INTERNAL_SERVER_ERROR.into_response())?;
            if !active.insert(key.clone()) {
                return Err((StatusCode::CONFLICT, "Request ID already in use").into_response());
            }
            Some(Reservation {
                calls: self.clone(),
                key,
            })
        } else {
            None
        };
        parts.headers.remove(header::CONTENT_LENGTH);
        Ok((Request::from_parts(parts, Body::from(bytes)), reservation))
    }
}
pub fn hold(response: Response, reservation: Option<Reservation>) -> Response {
    let Some(reservation) = reservation else {
        return response;
    };
    let (parts, body) = response.into_parts();
    let stream = body.into_data_stream().map(move |chunk| {
        let _ = &reservation;
        chunk
    });
    Response::from_parts(parts, Body::from_stream(stream))
}
