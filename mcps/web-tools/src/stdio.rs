//! Newline framing and JSON-RPC classification are owned here. A frame is at
//! most 1 MiB; exceeding that limit closes the session without a reply, because
//! the unread tail could change the envelope classification. Ambiguous duplicate
//! fields also close the session. Only one diagnostic write is pending.
//! Admission is specific to WebServer: at most 16 requests and notification
//! handlers are charged concurrently. At saturation one frame waits up to 30s,
//! delaying later cancellation and client responses; timeout closes the session.
//! Request IDs are remapped per generation; active IDs and bytes are bounded.
//! These bounds do not bound handler allocations or total process memory.
use rmcp::{
    RoleServer,
    model::{ErrorData, GetMeta, JsonRpcMessage, ProtocolVersion},
    service::{RxJsonRpcMessage, TxJsonRpcMessage},
    transport::Transport,
};
use std::{
    future::Future,
    io::{self, Write as _},
    pin::Pin,
};
use tokio::{
    io::{AsyncBufReadExt, BufReader, Stdin},
    sync::{mpsc, oneshot, watch},
};
use zero_web_tools::jobs::Jobs;

const MAX_FRAME: usize = 1024 * 1024;
const RETAINED_FRAME: usize = 64 * 1024;

type Write = Pin<Box<dyn Future<Output = Result<(), io::Error>> + Send + 'static>>;

// A single detached OS writer owns stdout. At most 16 queued frames plus one
// in flight are retained, each capped at 4 MiB. Responses wait for queue space;
// advisory progress notifications may be dropped when it is full. A detached thread
// permits bounded shutdown if the peer stops reading. A 30-second output wait
// is fatal. A response too large to serialize becomes a small correlated error.
const OUTPUT_QUEUE: usize = 16;
const MAX_OUTPUT: usize = 4 * 1024 * 1024;
struct Frame {
    bytes: Vec<u8>,
    done: oneshot::Sender<io::Result<()>>,
}
struct Output {
    tx: Option<mpsc::Sender<Frame>>,
    failed: watch::Sender<bool>,
    stopped: Option<oneshot::Receiver<()>>,
    timeout: std::time::Duration,
}
struct Limited(Vec<u8>);
impl io::Write for Limited {
    fn write(&mut self, data: &[u8]) -> io::Result<usize> {
        if data.len() > MAX_OUTPUT.saturating_sub(self.0.len()) {
            return Err(io::Error::other("output frame too large"));
        }
        let required = self.0.len() + data.len();
        if required > self.0.capacity() {
            let target = self
                .0
                .capacity()
                .saturating_mul(2)
                .max(256)
                .max(required)
                .min(MAX_OUTPUT);
            self.0
                .try_reserve_exact(target - self.0.len())
                .map_err(io::Error::other)?;
        }
        self.0.extend_from_slice(data);
        Ok(data.len())
    }
    fn flush(&mut self) -> io::Result<()> {
        Ok(())
    }
}
#[derive(serde::Serialize)]
struct NullIdError<'a> {
    jsonrpc: &'static str,
    id: Option<()>,
    error: &'a ErrorData,
}
impl Output {
    fn new() -> (Self, watch::Receiver<bool>) {
        Self::with_writer_and_timeout(std::io::stdout(), std::time::Duration::from_secs(30))
    }
    #[cfg(test)]
    fn with_writer<W: io::Write + Send + 'static>(out: W) -> (Self, watch::Receiver<bool>) {
        Self::with_writer_and_timeout(out, std::time::Duration::from_secs(30))
    }
    fn with_writer_and_timeout<W: io::Write + Send + 'static>(
        mut out: W,
        timeout: std::time::Duration,
    ) -> (Self, watch::Receiver<bool>) {
        let (tx, mut rx) = mpsc::channel::<Frame>(OUTPUT_QUEUE);
        let (failed, failure) = watch::channel(false);
        let failure_tx = failed.clone();
        let (stopped_tx, stopped) = oneshot::channel();
        std::thread::spawn(move || {
            while let Some(frame) = rx.blocking_recv() {
                let result = out.write_all(&frame.bytes).and_then(|_| out.flush());
                let bad = result.is_err();
                let _ = frame.done.send(result);
                if bad {
                    let _ = failure_tx.send(true);
                    break;
                }
            }
            let _ = stopped_tx.send(());
        });
        (
            Self {
                tx: Some(tx),
                failed,
                stopped: Some(stopped),
                timeout,
            },
            failure,
        )
    }
    fn send(&self, message: TxJsonRpcMessage<RoleServer>) -> Write {
        let tx = self.tx.clone();
        let failed = self.failed.clone();
        let timeout = self.timeout;
        Box::pin(async move {
            if *failed.borrow() {
                return Err(io::Error::other("output writer stopped"));
            }
            let response = !matches!(
                &message,
                JsonRpcMessage::Notification(notification)
                    if matches!(notification.notification, rmcp::model::ServerNotification::ProgressNotification(_))
            );
            let Some(tx) = tx else {
                return Err(io::Error::other("output writer stopped"));
            };
            let permit = if response {
                match tokio::time::timeout(timeout, tx.reserve_owned()).await {
                    Ok(Ok(permit)) => permit,
                    _ => {
                        let _ = failed.send(true);
                        return Err(io::Error::other("output queue stalled or closed"));
                    }
                }
            } else {
                match tx.try_reserve_owned() {
                    Ok(permit) => permit,
                    Err(_) => return Ok(()), // Progress is advisory and may be dropped.
                }
            };
            let mut data = Limited(Vec::new());
            let result = match &message {
                JsonRpcMessage::Error(error) if error.id.is_none() => serde_json::to_writer(
                    &mut data,
                    &NullIdError {
                        jsonrpc: "2.0",
                        id: None,
                        error: &error.error,
                    },
                ),
                _ => serde_json::to_writer(&mut data, &message),
            };
            if result.is_err() || data.write_all(b"\n").is_err() {
                let id = match &message {
                    JsonRpcMessage::Response(response) => Some(response.id.clone()),
                    JsonRpcMessage::Error(error) => error.id.clone(),
                    _ => None,
                };
                let Some(id) = id else {
                    let _ = failed.send(true);
                    return Err(io::Error::other(
                        "output frame exceeds limit or cannot be serialized",
                    ));
                };
                data = Limited(Vec::new());
                let replacement = TxJsonRpcMessage::<RoleServer>::error(
                    ErrorData::internal_error(
                        "Response exceeds output limit or cannot be serialized",
                        None,
                    ),
                    Some(id),
                );
                if serde_json::to_writer(&mut data, &replacement).is_err()
                    || data.write_all(b"\n").is_err()
                {
                    let _ = failed.send(true);
                    return Err(io::Error::other("cannot serialize replacement error"));
                }
            }
            if *failed.borrow() {
                return Err(io::Error::other("output writer stopped"));
            }
            let (done, completion) = oneshot::channel();
            permit.send(Frame {
                bytes: data.0,
                done,
            });
            match tokio::time::timeout(timeout, completion).await {
                Ok(result) => {
                    result.unwrap_or_else(|_| Err(io::Error::other("output writer stopped")))
                }
                Err(_) => {
                    let _ = failed.send(true);
                    Err(io::Error::other("output writer stalled"))
                }
            }
        })
    }
    async fn close(&mut self) -> io::Result<()> {
        self.tx.take();
        if let Some(stopped) = self.stopped.take() {
            let _ = tokio::time::timeout(std::time::Duration::from_secs(1), stopped).await;
        }
        Ok(())
    }
}

// Only use a parsed envelope after verifying that every top-level key is
// unique. Nested duplicate fields are invalid, but must not turn a response
// or notification into a response-generating request.
enum DuplicateEnvelope {
    Request(rmcp::model::RequestId),
    Ignore,
    Ambiguous,
}
fn duplicate_envelope(line: &[u8]) -> DuplicateEnvelope {
    use serde::de::{Deserializer as _, IgnoredAny, MapAccess, Visitor};
    struct Keys;
    impl<'de> Visitor<'de> for Keys {
        type Value = bool;
        fn expecting(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
            f.write_str("an object")
        }
        fn visit_map<A: MapAccess<'de>>(self, mut map: A) -> Result<bool, A::Error> {
            let mut keys = std::collections::HashSet::new();
            let mut unique = true;
            while let Some(key) = map.next_key::<String>()? {
                unique &= keys.insert(key);
                map.next_value::<IgnoredAny>()?;
            }
            Ok(unique)
        }
    }
    let mut deserializer = serde_json::Deserializer::from_slice(line);
    if !matches!(deserializer.deserialize_map(Keys), Ok(true)) || deserializer.end().is_err() {
        return DuplicateEnvelope::Ambiguous;
    }
    let Ok(serde_json::Value::Object(object)) = serde_json::from_slice(line) else {
        return DuplicateEnvelope::Ambiguous;
    };
    if object.get("jsonrpc").and_then(|v| v.as_str()) != Some("2.0") {
        return DuplicateEnvelope::Ambiguous;
    }
    let method = object.get("method").and_then(|v| v.as_str()).is_some();
    let response = object.contains_key("result") || object.contains_key("error");
    match (method, response, object.get("id")) {
        (true, false, None) | (false, true, _) => DuplicateEnvelope::Ignore,
        (true, false, Some(id)) => serde_json::from_value(id.clone())
            .map(DuplicateEnvelope::Request)
            .unwrap_or(DuplicateEnvelope::Ambiguous),
        _ => DuplicateEnvelope::Ambiguous,
    }
}

pub struct StdioTransport {
    reader: BufReader<Stdin>,
    writer: Output,
    failed: watch::Receiver<bool>,
    jobs: Jobs,
    frame: Vec<u8>,
    pending: Option<Write>,
    eof: bool,
    shutdown_started: bool,
    admission: std::sync::Arc<crate::stdio_admission::Admission>,
    held: Option<(RxJsonRpcMessage<RoleServer>, tokio::time::Instant)>,
    lifecycle_started: bool,
    shutdown: watch::Sender<bool>,
}

pub fn transport(
    jobs: Jobs,
    admission: std::sync::Arc<crate::stdio_admission::Admission>,
) -> StdioTransport {
    let (writer, failed) = Output::new();
    let (shutdown, _) = watch::channel(false);
    StdioTransport {
        reader: BufReader::new(tokio::io::stdin()),
        writer,
        failed,
        jobs,
        frame: Vec::new(),
        pending: None,
        eof: false,
        shutdown_started: false,
        admission,
        held: None,
        lifecycle_started: false,
        shutdown,
    }
}

impl StdioTransport {
    #[cfg_attr(test, allow(dead_code))]
    pub fn shutdown_signal(&self) -> watch::Receiver<bool> {
        self.shutdown.subscribe()
    }
    fn error(&mut self, error: ErrorData, id: Option<rmcp::model::RequestId>) {
        if id.as_ref().is_some_and(|id| self.admission.active(id)) {
            self.eof = true;
            return;
        }
        self.pending = Some(Box::pin(
            self.writer
                .send(TxJsonRpcMessage::<RoleServer>::error(error, id)),
        ));
    }

    fn classify(&mut self) -> Option<RxJsonRpcMessage<RoleServer>> {
        let line = self.frame.strip_suffix(b"\r").unwrap_or(&self.frame);
        let line = line.strip_prefix(b"\xef\xbb\xbf").unwrap_or(line);
        if line.is_empty() {
            return None;
        }
        if crate::stdio_invalid::has_duplicate_fields(line) {
            match duplicate_envelope(line) {
                DuplicateEnvelope::Request(id) => self.error(
                    ErrorData::invalid_request("Duplicate field", None),
                    Some(id),
                ),
                DuplicateEnvelope::Ignore => {}
                DuplicateEnvelope::Ambiguous => {
                    self.eof = true;
                }
            }
        } else if crate::stdio_invalid::has_sanitized_duplicate_fields(line) {
            // A sanitized frame is not trustworthy enough to recover an ID.
            self.eof = true;
        } else if let Some(id) = crate::stdio_invalid::invalid_unicode_request(line) {
            self.error(
                ErrorData::invalid_params("Tool arguments must contain valid Unicode", None),
                Some(id),
            );
        } else if let Some(id) = crate::stdio_invalid::invalid_numeric_request(line) {
            self.error(
                ErrorData::invalid_params("Tool arguments must contain only finite numbers", None),
                Some(id),
            );
        } else {
            match serde_json::from_slice::<RxJsonRpcMessage<RoleServer>>(line) {
                Ok(message) => return Some(message),
                Err(_) => match serde_json::from_slice::<serde_json::Value>(line) {
                    Ok(serde_json::Value::Object(object))
                        if object.get("jsonrpc").and_then(|v| v.as_str()) == Some("2.0")
                            && object.get("method").and_then(|v| v.as_str()).is_some()
                            && !object.contains_key("result")
                            && !object.contains_key("error") =>
                    {
                        if let Some(raw_id) = object.get("id") {
                            if let Ok(id) = serde_json::from_value(raw_id.clone()) {
                                self.error(
                                    ErrorData::invalid_params("Invalid parameters or method", None),
                                    Some(id),
                                );
                            } else {
                                self.error(
                                    ErrorData::invalid_request("Unsupported request ID", None),
                                    None,
                                );
                            }
                        }
                    }
                    Ok(serde_json::Value::Object(object))
                        if !object.contains_key("method")
                            && (object.contains_key("result") || object.contains_key("error")) => {}
                    Ok(_) => self.error(ErrorData::invalid_request("Invalid request", None), None),
                    Err(_) => {
                        let sanitized = crate::stdio_invalid::sanitize_unrepresentable(line)
                            .and_then(|bytes| {
                                serde_json::from_slice::<serde_json::Value>(&bytes).ok()
                            });
                        match sanitized {
                            Some(serde_json::Value::Object(object))
                                if object.get("jsonrpc").and_then(|v| v.as_str())
                                    == Some("2.0")
                                    && ((object
                                        .get("method")
                                        .and_then(|v| v.as_str())
                                        .is_some()
                                        && !object.contains_key("id")
                                        && !object.contains_key("result")
                                        && !object.contains_key("error"))
                                        || (!object.contains_key("method")
                                            && (object.contains_key("result")
                                                || object.contains_key("error")))) => {}
                            Some(_) => {
                                self.eof = true;
                            }
                            None => self.error(ErrorData::parse_error("Parse error", None), None),
                        }
                    }
                },
            }
        }
        None
    }
}

impl Transport<RoleServer> for StdioTransport {
    type Error = io::Error;
    fn send(
        &mut self,
        message: TxJsonRpcMessage<RoleServer>,
    ) -> impl Future<Output = Result<(), io::Error>> + Send + 'static {
        let mut message = message;
        let id = match &mut message {
            JsonRpcMessage::Response(response) => {
                let internal = response.id.clone();
                let Some(client) = self.admission.response_started(&internal) else {
                    return Box::pin(async { Ok(()) }) as Write;
                };
                response.id = client;
                Some(internal)
            }
            JsonRpcMessage::Error(error) if error.id.is_some() => {
                let internal = error.id.clone().unwrap();
                let Some(client) = self.admission.response_started(&internal) else {
                    return Box::pin(async { Ok(()) }) as Write;
                };
                error.id = Some(client);
                Some(internal)
            }
            _ => None,
        };
        let send = self.writer.send(message);
        let admission = self.admission.clone();
        Box::pin(async move {
            let result = send.await;
            if let Some(id) = id {
                admission.response_done(&id);
            }
            result
        }) as Write
    }
    async fn receive(&mut self) -> Option<RxJsonRpcMessage<RoleServer>> {
        loop {
            // The service cancels receive during other work. Store both partial
            // input and diagnostic writes on self so neither is duplicated.
            if *self.failed.borrow() {
                self.shutdown.send_replace(true);
                return None;
            }
            if self.eof && !self.shutdown_started {
                self.shutdown_started = true;
                self.shutdown.send_replace(true);
                let jobs = self.jobs.clone();
                // Start cancellation immediately, but do not delay the service's
                // bounded drain when storage is blocked.
                tokio::spawn(async move {
                    let _ = jobs.close_async().await;
                });
            }
            if let Some(pending) = self.pending.as_mut() {
                tokio::select! {
                    result = pending.as_mut() => {
                        if result.is_err() {
                            self.shutdown.send_replace(true);
                            return None;
                        }
                        self.pending = None;
                    }
                    _ = self.failed.changed() => {
                        self.shutdown.send_replace(true);
                        return None;
                    },
                }
            }
            if self.eof {
                return None;
            }
            if let Some((message, deadline)) = self.held.as_mut() {
                let notified = self.admission.changed.notified();
                let decision = match message {
                    JsonRpcMessage::Request(request) => self.admission.request(&mut request.id),
                    JsonRpcMessage::Notification(_) if self.lifecycle_started => {
                        self.admission.notification()
                    }
                    _ => crate::stdio_admission::Admit::Accepted,
                };
                match decision {
                    crate::stdio_admission::Admit::Accepted => {
                        let (mut message, _) = self.held.take().unwrap();
                        if let JsonRpcMessage::Request(request) = &message {
                            let request = &request.request;
                            self.lifecycle_started |= match request {
                                rmcp::model::ClientRequest::InitializeRequest(_) => true,
                                rmcp::model::ClientRequest::PingRequest(_)
                                | rmcp::model::ClientRequest::DiscoverRequest(_) => false,
                                _ => request
                                    .get_meta()
                                    .protocol_version()
                                    .is_some_and(|version| {
                                        request
                                            .get_meta()
                                            .missing_required_keys(&ProtocolVersion::V_2026_07_28)
                                            .is_empty()
                                            && ProtocolVersion::KNOWN_VERSIONS.contains(&version)
                                    }),
                            };
                        }
                        if let JsonRpcMessage::Notification(notification) = &mut message {
                            if let rmcp::model::ClientNotification::CancelledNotification(cancel) =
                                &mut notification.notification
                            {
                                if let Some(id) = &cancel.params.request_id {
                                    cancel.params.request_id = self.admission.cancel(id);
                                }
                            }
                        }
                        return Some(message);
                    }
                    crate::stdio_admission::Admit::Fatal => {
                        self.shutdown.send_replace(true);
                        return None;
                    }
                    crate::stdio_admission::Admit::Full => {
                        tokio::select! {
                            _ = tokio::time::sleep_until(*deadline) => {
                                self.shutdown.send_replace(true);
                                return None;
                            },
                            _ = notified => {},
                            _ = self.failed.changed() => {
                                self.shutdown.send_replace(true);
                                return None;
                            },
                        }
                        continue;
                    }
                }
            }
            let buf = tokio::select! {
                result = self.reader.fill_buf() => match result {
                    Ok(buf) => buf,
                    Err(_) => {
                        self.shutdown.send_replace(true);
                        return None;
                    }
                },
                _ = self.failed.changed() => {
                    self.shutdown.send_replace(true);
                    return None;
                },
            };
            if buf.is_empty() {
                self.eof = true;
                if !self.frame.is_empty() {
                    self.frame.clear();
                    self.error(ErrorData::parse_error("Incomplete frame", None), None);
                }
                continue;
            }
            let count = buf
                .iter()
                .position(|&b| b == b'\n')
                .map_or(buf.len(), |i| i + 1);
            let newline = buf[count - 1] == b'\n';
            let data = &buf[..count - usize::from(newline)];
            if data.len() > MAX_FRAME.saturating_sub(self.frame.len()) {
                self.frame = Vec::new();
                self.eof = true;
                continue;
            }
            self.frame.extend_from_slice(data);
            self.reader.consume(count);
            if newline {
                let message = self.classify();
                self.frame.clear();
                if self.frame.capacity() > RETAINED_FRAME {
                    self.frame.shrink_to(RETAINED_FRAME);
                }
                if message.is_some() {
                    self.held = Some((
                        message.unwrap(),
                        tokio::time::Instant::now() + std::time::Duration::from_secs(30),
                    ));
                }
            }
        }
    }
    async fn close(&mut self) -> Result<(), io::Error> {
        if let Some(pending) = self.pending.take() {
            let _ = tokio::time::timeout(std::time::Duration::from_secs(1), pending).await;
        }
        self.writer.close().await
    }
}

#[cfg(test)]
mod output_tests {
    use super::*;
    use std::sync::{Arc, Mutex, mpsc as sync_mpsc};

    struct Gate {
        started: Option<oneshot::Sender<()>>,
        release: sync_mpsc::Receiver<()>,
        bytes: Arc<Mutex<Vec<u8>>>,
    }
    impl io::Write for Gate {
        fn write(&mut self, data: &[u8]) -> io::Result<usize> {
            if let Some(started) = self.started.take() {
                let _ = started.send(());
                self.release.recv().map_err(io::Error::other)?;
            }
            self.bytes.lock().unwrap().extend_from_slice(data);
            Ok(data.len())
        }
        fn flush(&mut self) -> io::Result<()> {
            Ok(())
        }
    }
    #[tokio::test]
    async fn dropping_waiter_does_not_cancel_accepted_frame() {
        let (started_tx, started_rx) = oneshot::channel();
        let (release_tx, release_rx) = sync_mpsc::channel();
        let bytes = Arc::new(Mutex::new(Vec::new()));
        let (mut output, _failure) = Output::with_writer(Gate {
            started: Some(started_tx),
            release: release_rx,
            bytes: bytes.clone(),
        });
        let first = tokio::spawn(output.send(TxJsonRpcMessage::<RoleServer>::error(
            ErrorData::parse_error("first", None),
            None,
        )));
        started_rx.await.unwrap();
        first.abort();
        release_tx.send(()).unwrap();
        output
            .send(TxJsonRpcMessage::<RoleServer>::error(
                ErrorData::parse_error("second", None),
                None,
            ))
            .await
            .unwrap();
        output.close().await.unwrap();
        let data = bytes.lock().unwrap();
        let frames: Vec<serde_json::Value> = data
            .split(|b| *b == b'\n')
            .filter(|s| !s.is_empty())
            .map(|s| serde_json::from_slice(s).unwrap())
            .collect();
        assert_eq!(frames.len(), 2);
        assert_eq!(frames[0]["error"]["message"], "first");
        assert_eq!(frames[1]["error"]["message"], "second");
        assert!(
            frames
                .iter()
                .all(|f| f.get("id").is_some_and(serde_json::Value::is_null))
        );
    }
    #[test]
    fn limited_writer_grows_geometrically_and_enforces_cap() {
        let mut data = Limited(Vec::new());
        let mut changes = 0;
        let mut previous = 0;
        for _ in 0..8192 {
            data.write_all(b"x").unwrap();
            if data.0.capacity() != previous {
                changes += 1;
                previous = data.0.capacity();
            }
        }
        assert!(changes < 20, "{changes} allocations");
        assert!(data.0.capacity() <= MAX_OUTPUT);
        assert!(data.write_all(&vec![0; MAX_OUTPUT]).is_err());
    }
    #[tokio::test]
    async fn failed_writer_rejects_before_serializing() {
        let (output, _failure) = Output::with_writer(io::sink());
        output.failed.send(true).unwrap();
        let error = output
            .send(TxJsonRpcMessage::<RoleServer>::error(
                ErrorData::parse_error("x".repeat(MAX_OUTPUT), None),
                None,
            ))
            .await
            .unwrap_err();
        assert_eq!(error.to_string(), "output writer stopped");
    }
    #[tokio::test]
    async fn oversized_response_becomes_small_correlated_error() {
        let (release_tx, release_rx) = sync_mpsc::channel();
        release_tx.send(()).unwrap();
        let bytes = Arc::new(Mutex::new(Vec::new()));
        let (mut output, _failure) = Output::with_writer(Gate {
            started: Some(oneshot::channel().0),
            release: release_rx,
            bytes: bytes.clone(),
        });
        output
            .send(TxJsonRpcMessage::<RoleServer>::error(
                ErrorData::internal_error("x".repeat(MAX_OUTPUT), None),
                Some(rmcp::model::RequestId::Number(42)),
            ))
            .await
            .unwrap();
        output.close().await.unwrap();
        let bytes = bytes.lock().unwrap();
        let response: serde_json::Value = serde_json::from_slice(&bytes).unwrap();
        assert_eq!(response["id"], 42);
        assert_eq!(response["error"]["code"], -32603);
        assert!(bytes.len() < 1024);
    }
    #[tokio::test]
    async fn stalled_writer_fails_after_configured_timeout() {
        let (started_tx, started_rx) = oneshot::channel();
        let (release_tx, release_rx) = sync_mpsc::channel();
        let (mut output, mut failure) = Output::with_writer_and_timeout(
            Gate {
                started: Some(started_tx),
                release: release_rx,
                bytes: Arc::new(Mutex::new(Vec::new())),
            },
            std::time::Duration::from_millis(50),
        );
        let send = tokio::spawn(output.send(TxJsonRpcMessage::<RoleServer>::error(
            ErrorData::parse_error("test", None),
            None,
        )));
        started_rx.await.unwrap();
        assert_eq!(
            send.await.unwrap().unwrap_err().to_string(),
            "output writer stalled"
        );
        failure.changed().await.unwrap();
        assert!(*failure.borrow());
        release_tx.send(()).unwrap();
        output.close().await.unwrap();
    }
}
