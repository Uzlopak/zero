//! Bounded newline transport with a distinct internal ID for each request.
use rmcp::{
    RoleServer,
    model::{ClientNotification, ErrorData, JsonRpcMessage, RequestId},
    service::{NotificationContext, RequestContext, RxJsonRpcMessage, Service, TxJsonRpcMessage},
    transport::Transport,
};
use serde::de::{Deserializer as _, IgnoredAny, MapAccess, Visitor};
use std::{
    collections::{HashMap, HashSet},
    future::Future,
    io::{self, Write as _},
    pin::Pin,
    sync::{Arc, Mutex},
};
use tokio::{
    io::{AsyncBufReadExt, AsyncRead, BufReader},
    sync::{Notify, mpsc, oneshot, watch},
};

const MAX_FRAME: usize = 1024 * 1024;
const MAX_IN_FLIGHT: usize = 16;
const MAX_ID_BYTES: usize = 256 * 1024;
const MAX_OUTPUT: usize = 4 * 1024 * 1024;
const WAIT: std::time::Duration = std::time::Duration::from_secs(30);
type Write = Pin<Box<dyn Future<Output = io::Result<()>> + Send>>;

#[derive(Default)]
struct State {
    requests: HashMap<RequestId, Request>,
    next: u64,
    bytes: usize,
    notifications: usize,
}
struct Request {
    client: RequestId,
    cancelled: bool,
    completed: bool,
    sending: bool,
}
#[derive(Default)]
struct Admission {
    state: Mutex<State>,
    changed: Notify,
}
enum Decision {
    Accepted,
    Full,
    Fatal,
}
fn id_size(id: &RequestId) -> usize {
    match id {
        RequestId::Number(_) => 8,
        RequestId::String(s) => s.len(),
    }
}
impl Admission {
    fn request(&self, id: &mut RequestId) -> Decision {
        let mut s = self.state.lock().unwrap();
        if let Some(r) = s
            .requests
            .values()
            .find(|r| r.client == *id && (!r.cancelled || r.sending))
        {
            return if r.sending {
                Decision::Full
            } else {
                Decision::Fatal
            };
        }
        if id_size(id) > MAX_ID_BYTES || s.next == u64::MAX {
            return Decision::Fatal;
        }
        if s.requests.len() + s.notifications >= MAX_IN_FLIGHT
            || s.bytes + id_size(id) > MAX_ID_BYTES
        {
            return Decision::Full;
        }
        let internal = RequestId::String(format!("stdio:{}", s.next).into());
        s.next += 1;
        s.bytes += id_size(id);
        s.requests.insert(
            internal.clone(),
            Request {
                client: id.clone(),
                cancelled: false,
                completed: false,
                sending: false,
            },
        );
        *id = internal;
        Decision::Accepted
    }
    fn notification(&self) -> Decision {
        let mut s = self.state.lock().unwrap();
        if s.requests.len() + s.notifications >= MAX_IN_FLIGHT {
            return Decision::Full;
        }
        s.notifications += 1;
        Decision::Accepted
    }
    fn notification_done(&self) {
        let mut s = self.state.lock().unwrap();
        s.notifications = s.notifications.saturating_sub(1);
        self.changed.notify_one();
    }
    fn active(&self, id: &RequestId) -> bool {
        self.state
            .lock()
            .unwrap()
            .requests
            .values()
            .any(|r| r.client == *id && (!r.cancelled || r.sending))
    }
    fn cancel(&self, client: &RequestId) -> Option<RequestId> {
        let mut s = self.state.lock().unwrap();
        let id = s
            .requests
            .iter()
            .find(|(_, r)| r.client == *client && !r.cancelled)
            .map(|(id, _)| id.clone())?;
        let r = s.requests.get_mut(&id).unwrap();
        r.cancelled = true;
        if r.completed && !r.sending {
            Self::remove(&mut s, &id);
            self.changed.notify_one();
        }
        Some(id)
    }
    fn response_started(&self, id: &RequestId) -> Option<RequestId> {
        let mut s = self.state.lock().unwrap();
        let r = s.requests.get_mut(id)?;
        if r.cancelled {
            return None;
        }
        r.sending = true;
        Some(r.client.clone())
    }
    fn handler_done(&self, id: &RequestId) {
        let mut s = self.state.lock().unwrap();
        if let Some(r) = s.requests.get_mut(id) {
            r.completed = true;
        }
        if s.requests
            .get(id)
            .is_some_and(|r| r.cancelled && !r.sending)
        {
            Self::remove(&mut s, id);
            self.changed.notify_one();
        }
    }
    fn response_done(&self, id: &RequestId) {
        let mut s = self.state.lock().unwrap();
        Self::remove(&mut s, id);
        self.changed.notify_one();
    }
    fn remove(s: &mut State, id: &RequestId) {
        if let Some(r) = s.requests.remove(id) {
            s.bytes -= id_size(&r.client);
        }
    }
}
struct Guard<'a> {
    admission: &'a Admission,
    id: Option<RequestId>,
}
impl Drop for Guard<'_> {
    fn drop(&mut self) {
        if let Some(id) = &self.id {
            self.admission.handler_done(id);
        } else {
            self.admission.notification_done();
        }
    }
}
pub struct Bounded<S> {
    pub inner: S,
    admission: Arc<Admission>,
}
impl<S: Service<RoleServer>> Service<RoleServer> for Bounded<S> {
    async fn handle_request(
        &self,
        request: rmcp::model::ClientRequest,
        context: RequestContext<RoleServer>,
    ) -> Result<rmcp::model::ServerResult, ErrorData> {
        let _guard = Guard {
            admission: &self.admission,
            id: Some(context.id.clone()),
        };
        self.inner.handle_request(request, context).await
    }
    async fn handle_notification(
        &self,
        notification: ClientNotification,
        context: NotificationContext<RoleServer>,
    ) -> Result<(), ErrorData> {
        let _guard = Guard {
            admission: &self.admission,
            id: None,
        };
        self.inner.handle_notification(notification, context).await
    }
    fn get_info(&self) -> rmcp::model::ServerConfig {
        self.inner.get_info()
    }
    fn supported_protocol_versions(
        &self,
    ) -> std::borrow::Cow<'static, [rmcp::model::ProtocolVersion]> {
        self.inner.supported_protocol_versions()
    }
}

struct Limited(Vec<u8>);
impl io::Write for Limited {
    fn write(&mut self, data: &[u8]) -> io::Result<usize> {
        if data.len() > MAX_OUTPUT.saturating_sub(self.0.len()) {
            return Err(io::Error::other("output frame too large"));
        }
        self.0.extend_from_slice(data);
        Ok(data.len())
    }
    fn flush(&mut self) -> io::Result<()> {
        Ok(())
    }
}
struct Frame {
    bytes: Vec<u8>,
    done: oneshot::Sender<io::Result<()>>,
}
#[derive(Clone)]
struct Output {
    tx: mpsc::Sender<Frame>,
    failed: watch::Sender<bool>,
}
impl Output {
    fn new() -> Self {
        Self::with_writer(io::stdout())
    }
    fn with_writer<W: io::Write + Send + 'static>(mut out: W) -> Self {
        let (tx, mut rx) = mpsc::channel::<Frame>(16);
        let (failed, _) = watch::channel(false);
        let writer_failed = failed.clone();
        std::thread::spawn(move || {
            while let Some(frame) = rx.blocking_recv() {
                let result = out.write_all(&frame.bytes).and_then(|_| out.flush());
                let failed = result.is_err();
                let _ = frame.done.send(result);
                if failed {
                    let _ = writer_failed.send(true);
                    break;
                }
            }
        });
        Self { tx, failed }
    }
    fn send<T: serde::Serialize + Send + 'static>(&self, message: T) -> Write {
        let tx = self.tx.clone();
        let failed = self.failed.clone();
        Box::pin(async move {
            let result = async move {
                let permit = tokio::time::timeout(WAIT, tx.reserve_owned())
                    .await
                    .map_err(|_| io::Error::other("output queue timed out"))?
                    .map_err(|_| io::Error::other("output closed"))?;
                let mut out = Limited(Vec::new());
                serde_json::to_writer(&mut out, &message).map_err(io::Error::other)?;
                out.write_all(b"\n")?;
                let (done, completion) = oneshot::channel();
                permit.send(Frame { bytes: out.0, done });
                tokio::time::timeout(WAIT, completion)
                    .await
                    .map_err(|_| io::Error::other("output timed out"))?
                    .map_err(|_| io::Error::other("output closed"))?
            }
            .await;
            if result.is_err() {
                let _ = failed.send(true);
            }
            result
        })
    }
}

// Only unique top-level envelopes can safely identify a request to answer.
fn unique_envelope(line: &[u8]) -> bool {
    struct Keys;
    impl<'de> Visitor<'de> for Keys {
        type Value = bool;
        fn expecting(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
            f.write_str("an object")
        }
        fn visit_map<A: MapAccess<'de>>(self, mut map: A) -> Result<bool, A::Error> {
            let mut keys = HashSet::new();
            let mut unique = true;
            while let Some(key) = map.next_key::<String>()? {
                unique &= keys.insert(key);
                map.next_value::<IgnoredAny>()?;
            }
            Ok(unique)
        }
    }
    let mut de = serde_json::Deserializer::from_slice(line);
    matches!(de.deserialize_map(Keys), Ok(true)) && de.end().is_ok()
}

fn has_duplicate_fields(input: &[u8]) -> bool {
    use serde::de::{DeserializeSeed, Error, SeqAccess};
    struct Check;
    impl<'de> DeserializeSeed<'de> for Check {
        type Value = ();
        fn deserialize<D: serde::Deserializer<'de>>(self, d: D) -> Result<(), D::Error> {
            d.deserialize_any(Check)
        }
    }
    impl<'de> Visitor<'de> for Check {
        type Value = ();
        fn expecting(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
            f.write_str("JSON value")
        }
        fn visit_bool<E: Error>(self, _: bool) -> Result<(), E> {
            Ok(())
        }
        fn visit_i64<E: Error>(self, _: i64) -> Result<(), E> {
            Ok(())
        }
        fn visit_u64<E: Error>(self, _: u64) -> Result<(), E> {
            Ok(())
        }
        fn visit_f64<E: Error>(self, _: f64) -> Result<(), E> {
            Ok(())
        }
        fn visit_str<E: Error>(self, _: &str) -> Result<(), E> {
            Ok(())
        }
        fn visit_string<E: Error>(self, _: String) -> Result<(), E> {
            Ok(())
        }
        fn visit_unit<E: Error>(self) -> Result<(), E> {
            Ok(())
        }
        fn visit_none<E: Error>(self) -> Result<(), E> {
            Ok(())
        }
        fn visit_seq<A: SeqAccess<'de>>(self, mut a: A) -> Result<(), A::Error> {
            while a.next_element_seed(Check)?.is_some() {}
            Ok(())
        }
        fn visit_map<A: MapAccess<'de>>(self, mut a: A) -> Result<(), A::Error> {
            let mut keys = std::collections::HashSet::new();
            while let Some(key) = a.next_key::<String>()? {
                if !keys.insert(key) {
                    return Err(A::Error::custom("duplicate field"));
                }
                a.next_value_seed(Check)?;
            }
            Ok(())
        }
    }
    let mut de = serde_json::Deserializer::from_slice(input);
    Check
        .deserialize(&mut de)
        .is_err_and(|e| e.to_string().starts_with("duplicate field"))
}

pub struct Stdio {
    reader: BufReader<Box<dyn AsyncRead + Unpin + Send>>,
    output: Output,
    admission: Arc<Admission>,
    frame: Vec<u8>,
    held: Option<(RxJsonRpcMessage<RoleServer>, tokio::time::Instant)>,
    pending: Option<Write>,
    failed: watch::Receiver<bool>,
    eof: bool,
    lifecycle_started: bool,
}
pub fn transport<S>(service: S) -> (Bounded<S>, Stdio) {
    transport_with_io(service, tokio::io::stdin(), Output::new())
}
fn transport_with_io<S>(
    service: S,
    reader: impl AsyncRead + Unpin + Send + 'static,
    output: Output,
) -> (Bounded<S>, Stdio) {
    let admission = Arc::new(Admission::default());
    let failed = output.failed.subscribe();
    (
        Bounded {
            inner: service,
            admission: admission.clone(),
        },
        Stdio {
            reader: BufReader::new(Box::new(reader)),
            output,
            failed,
            admission,
            frame: Vec::new(),
            held: None,
            pending: None,
            eof: false,
            lifecycle_started: false,
        },
    )
}
impl Stdio {
    fn error(&mut self, id: Option<RequestId>, code: i32, message: &'static str) {
        if id.as_ref().is_some_and(|id| self.admission.active(id)) {
            self.eof = true;
            return;
        }
        // Serialize null IDs explicitly: rmcp omits them on its error type.
        self.pending = Some(self.output.send(
            serde_json::json!({"jsonrpc":"2.0","id":id,"error":{"code":code,"message":message}}),
        ));
    }
    fn classify(&mut self) -> Option<RxJsonRpcMessage<RoleServer>> {
        let line = self.frame.strip_suffix(b"\r").unwrap_or(&self.frame);
        let line = line.strip_prefix(b"\xef\xbb\xbf").unwrap_or(line);
        if line.is_empty() {
            return None;
        }
        let value: serde_json::Value = match serde_json::from_slice(line) {
            Ok(v) => v,
            Err(error) => {
                // Valid JSON can contain numbers outside serde_json's range.
                // Its envelope is then unknown, so close rather than reply to
                // a possible notification or response.
                if error.to_string().contains("number out of range") {
                    self.eof = true;
                } else {
                    self.error(None, -32700, "Parse error");
                }
                return None;
            }
        };
        let Some(object) = value.as_object() else {
            self.error(None, -32600, "Invalid request");
            return None;
        };
        if !unique_envelope(line) {
            self.eof = true;
            return None;
        }
        let duplicate = has_duplicate_fields(line);
        if !duplicate {
            if let Ok(message) = serde_json::from_slice(line) {
                return Some(message);
            }
        }
        let method = object.get("method").and_then(|v| v.as_str()).is_some();
        let response = object.contains_key("result") || object.contains_key("error");
        if object.get("jsonrpc").and_then(|v| v.as_str()) == Some("2.0") && method && !response {
            if let Some(id) = object.get("id") {
                let id = serde_json::from_value(id.clone()).ok();
                self.error(id, -32600, "Invalid request parameters or method");
            }
        } else if !method && response { /* Responses never receive replies. */
        } else {
            self.error(None, -32600, "Invalid request");
        }
        None
    }
}
impl Transport<RoleServer> for Stdio {
    type Error = io::Error;
    fn send(
        &mut self,
        mut message: TxJsonRpcMessage<RoleServer>,
    ) -> impl Future<Output = io::Result<()>> + Send + 'static {
        let internal = match &mut message {
            JsonRpcMessage::Response(r) => {
                let id = r.id.clone();
                let Some(client) = self.admission.response_started(&id) else {
                    return Box::pin(async { Ok(()) }) as Write;
                };
                r.id = client;
                Some(id)
            }
            JsonRpcMessage::Error(e) if e.id.is_some() => {
                let id = e.id.clone().unwrap();
                let Some(client) = self.admission.response_started(&id) else {
                    return Box::pin(async { Ok(()) }) as Write;
                };
                e.id = Some(client);
                Some(id)
            }
            _ => None,
        };
        let send = self.output.send(message);
        let admission = self.admission.clone();
        Box::pin(async move {
            let result = send.await;
            if let Some(id) = internal {
                admission.response_done(&id);
            }
            result
        }) as Write
    }
    async fn receive(&mut self) -> Option<RxJsonRpcMessage<RoleServer>> {
        loop {
            if *self.failed.borrow() {
                return None;
            }
            if let Some(pending) = self.pending.as_mut() {
                tokio::select! { result = pending.as_mut() => { result.ok()?; self.pending = None; }, _ = self.failed.changed() => return None }
            }
            if self.eof {
                return None;
            }
            if let Some((message, deadline)) = self.held.as_mut() {
                let notified = self.admission.changed.notified();
                let decision = match message {
                    JsonRpcMessage::Request(r) => self.admission.request(&mut r.id),
                    JsonRpcMessage::Notification(_) if self.lifecycle_started => {
                        self.admission.notification()
                    }
                    _ => Decision::Accepted,
                };
                match decision {
                    Decision::Accepted => {
                        let (mut message, _) = self.held.take().unwrap();
                        if let JsonRpcMessage::Request(r) = &message {
                            if matches!(r.request, rmcp::model::ClientRequest::InitializeRequest(_))
                            {
                                self.lifecycle_started = true;
                            }
                        }
                        if let JsonRpcMessage::Notification(n) = &mut message {
                            if let ClientNotification::CancelledNotification(c) =
                                &mut n.notification
                            {
                                if let Some(id) = &c.params.request_id {
                                    c.params.request_id = self.admission.cancel(id);
                                }
                            }
                        }
                        return Some(message);
                    }
                    Decision::Fatal => return None,
                    Decision::Full => {
                        tokio::select! { _ = tokio::time::sleep_until(*deadline) => return None, _ = notified => {}, _ = self.failed.changed() => return None }
                        continue;
                    }
                }
            }
            let buf = tokio::select! { result = self.reader.fill_buf() => result.ok()?, _ = self.failed.changed() => return None };
            if buf.is_empty() {
                self.eof = true;
                continue;
            }
            let count = buf
                .iter()
                .position(|b| *b == b'\n')
                .map_or(buf.len(), |i| i + 1);
            let newline = buf[count - 1] == b'\n';
            let data = &buf[..count - usize::from(newline)];
            if data.len() > MAX_FRAME.saturating_sub(self.frame.len()) {
                self.eof = true;
                continue;
            }
            self.frame.extend_from_slice(data);
            self.reader.consume(count);
            if newline {
                let message = self.classify();
                self.frame.clear();
                if self.frame.capacity() > 64 * 1024 {
                    self.frame.shrink_to(64 * 1024);
                }
                if let Some(message) = message {
                    self.held = Some((message, tokio::time::Instant::now() + WAIT));
                }
            }
        }
    }
    async fn close(&mut self) -> io::Result<()> {
        Ok(())
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn cancelled_generations_cannot_affect_reused_id() {
        let a = Admission::default();
        let client = RequestId::String("client".into());
        for _ in 0..300 {
            let mut first = client.clone();
            assert!(matches!(a.request(&mut first), Decision::Accepted));
            assert_eq!(a.cancel(&client), Some(first.clone()));
            let mut second = client.clone();
            assert!(matches!(a.request(&mut second), Decision::Accepted));
            assert_ne!(first, second);
            a.handler_done(&first);
            assert_eq!(a.response_started(&first), None);
            a.response_done(&first);
            assert_eq!(a.response_started(&second), Some(client.clone()));
            a.response_done(&second);
        }
        assert!(a.state.lock().unwrap().requests.is_empty());
    }
    #[test]
    fn pipelined_cancellation_and_writing_responses() {
        let a = Admission::default();
        let client = RequestId::Number(1);
        let mut first = client.clone();
        assert!(matches!(a.request(&mut first), Decision::Accepted));
        assert_eq!(a.cancel(&client), Some(first.clone()));
        let mut second = client.clone();
        assert!(matches!(a.request(&mut second), Decision::Accepted));
        assert_eq!(a.cancel(&client), Some(second.clone()));
        assert_eq!(a.cancel(&client), None);
        a.handler_done(&first);
        a.handler_done(&second);
        let mut third = client.clone();
        assert!(matches!(a.request(&mut third), Decision::Accepted));
        assert_eq!(a.response_started(&third), Some(client.clone()));
        assert!(matches!(a.request(&mut client.clone()), Decision::Full));
        a.response_done(&third);
        assert!(matches!(a.request(&mut client.clone()), Decision::Accepted));
    }
    #[derive(Clone)]
    struct HeldService {
        old_started: Arc<tokio::sync::Semaphore>,
        old_release: Arc<tokio::sync::Semaphore>,
        old_finished: Arc<tokio::sync::Semaphore>,
        new_started: Arc<tokio::sync::Semaphore>,
        new_release: Arc<tokio::sync::Semaphore>,
    }
    impl rmcp::ServerHandler for HeldService {
        fn get_info(&self) -> rmcp::model::ServerConfig {
            rmcp::model::ServerConfig::new(
                rmcp::model::ServerCapabilities::builder()
                    .enable_tools()
                    .build(),
            )
        }
        async fn call_tool(
            &self,
            request: rmcp::model::CallToolRequestParams,
            _: RequestContext<RoleServer>,
        ) -> Result<rmcp::model::CallToolResponse, ErrorData> {
            let old = request
                .arguments
                .as_ref()
                .and_then(|a| a.get("generation"))
                .and_then(|v| v.as_str())
                == Some("old");
            let (started, release, result) = if old {
                (&self.old_started, &self.old_release, "old")
            } else {
                (&self.new_started, &self.new_release, "new")
            };
            started.add_permits(1);
            release.acquire().await.unwrap().forget();
            if old {
                self.old_finished.add_permits(1);
            }
            Ok(
                rmcp::model::CallToolResult::success(vec![rmcp::model::ContentBlock::text(result)])
                    .into(),
            )
        }
    }
    struct Capture(mpsc::UnboundedSender<Vec<u8>>);
    impl io::Write for Capture {
        fn write(&mut self, data: &[u8]) -> io::Result<usize> {
            self.0.send(data.to_vec()).map_err(io::Error::other)?;
            Ok(data.len())
        }
        fn flush(&mut self) -> io::Result<()> {
            Ok(())
        }
    }
    async fn acquire(signal: &tokio::sync::Semaphore) {
        tokio::time::timeout(std::time::Duration::from_secs(5), signal.acquire())
            .await
            .unwrap()
            .unwrap()
            .forget();
    }
    async fn read_message(rx: &mut mpsc::UnboundedReceiver<Vec<u8>>) -> serde_json::Value {
        let bytes = tokio::time::timeout(std::time::Duration::from_secs(5), rx.recv())
            .await
            .unwrap()
            .unwrap();
        serde_json::from_slice(&bytes).unwrap()
    }
    #[tokio::test]
    async fn rmcp_old_handler_finishing_first_cannot_answer_reused_client_id() {
        use rmcp::ServiceExt;
        use tokio::io::AsyncWriteExt;
        let service = HeldService {
            old_started: Arc::new(tokio::sync::Semaphore::new(0)),
            old_release: Arc::new(tokio::sync::Semaphore::new(0)),
            old_finished: Arc::new(tokio::sync::Semaphore::new(0)),
            new_started: Arc::new(tokio::sync::Semaphore::new(0)),
            new_release: Arc::new(tokio::sync::Semaphore::new(0)),
        };
        let (mut client, reader) = tokio::io::duplex(8192);
        let (tx, mut responses) = mpsc::unbounded_channel();
        let (server, transport) =
            transport_with_io(service.clone(), reader, Output::with_writer(Capture(tx)));
        let running = tokio::spawn(async move {
            server
                .serve(transport)
                .await
                .unwrap()
                .waiting()
                .await
                .unwrap();
        });
        async fn send(client: &mut tokio::io::DuplexStream, value: serde_json::Value) {
            client
                .write_all(format!("{value}\n").as_bytes())
                .await
                .unwrap();
        }
        send(&mut client, serde_json::json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"reuse-test","version":"1"}}})).await;
        assert_eq!(read_message(&mut responses).await["id"], 1);
        send(
            &mut client,
            serde_json::json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
        )
        .await;
        send(&mut client, serde_json::json!({"jsonrpc":"2.0","id":"reused","method":"tools/call","params":{"name":"held","arguments":{"generation":"old"}}})).await;
        acquire(&service.old_started).await;
        send(&mut client, serde_json::json!({"jsonrpc":"2.0","method":"notifications/cancelled","params":{"requestId":"reused"}})).await;
        send(&mut client, serde_json::json!({"jsonrpc":"2.0","id":"reused","method":"tools/call","params":{"name":"held","arguments":{"generation":"new"}}})).await;
        acquire(&service.new_started).await;
        service.old_release.add_permits(1);
        acquire(&service.old_finished).await;
        // A ping provides an observable service-loop barrier while the new
        // handler is held; any old response must not be sent as that request.
        send(
            &mut client,
            serde_json::json!({"jsonrpc":"2.0","id":"barrier","method":"ping"}),
        )
        .await;
        assert_eq!(read_message(&mut responses).await["id"], "barrier");
        service.new_release.add_permits(1);
        let result = read_message(&mut responses).await;
        assert_eq!(result["id"], "reused");
        assert_eq!(result["result"]["content"][0]["text"], "new");
        assert!(
            tokio::time::timeout(std::time::Duration::from_millis(100), responses.recv())
                .await
                .is_err()
        );
        drop(client);
        tokio::time::timeout(std::time::Duration::from_secs(5), running)
            .await
            .unwrap()
            .unwrap();
    }
}
