//! Bounded stdio admission with a unique internal ID for each request generation.
use rmcp::{RoleServer, model::RequestId};
use std::{
    collections::HashMap,
    sync::{Arc, Mutex},
};
use tokio::sync::Notify;

const MAX_IN_FLIGHT: usize = 16;
const MAX_ID_BYTES: usize = 256 * 1024;

#[derive(Default)]
struct State {
    requests: HashMap<RequestId, RequestState>,
    notifications: usize,
    next_id: u64,
    id_bytes: usize,
}
#[derive(Default)]
struct RequestState {
    client_id: Option<RequestId>,
    cancelled: bool,
    sending: bool,
    completed: bool,
}
#[derive(Default)]
pub(crate) struct Admission {
    state: Mutex<State>,
    pub(crate) changed: Notify,
}
#[derive(Debug, PartialEq)]
pub(crate) enum Admit {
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
    pub(crate) fn request(&self, id: &mut RequestId) -> Admit {
        let mut s = self.state.lock().unwrap();
        if let Some(request) = s
            .requests
            .values()
            .find(|r| r.client_id.as_ref() == Some(id) && (!r.cancelled || r.sending))
        {
            // Once a response is being written it may already be visible on the
            // wire; wait for its completion before accepting the next generation.
            return if request.sending {
                Admit::Full
            } else {
                Admit::Fatal
            };
        }
        if id_size(id) > MAX_ID_BYTES || s.next_id == u64::MAX {
            return Admit::Fatal;
        }
        if s.requests.len() + s.notifications >= MAX_IN_FLIGHT
            || s.id_bytes + id_size(id) > MAX_ID_BYTES
        {
            return Admit::Full;
        }
        let internal = RequestId::String(format!("stdio:{}", s.next_id).into());
        s.next_id += 1;
        s.id_bytes += id_size(id);
        s.requests.insert(
            internal.clone(),
            RequestState {
                client_id: Some(id.clone()),
                ..Default::default()
            },
        );
        *id = internal;
        Admit::Accepted
    }
    pub(crate) fn notification(&self) -> Admit {
        let mut s = self.state.lock().unwrap();
        if s.requests.len() + s.notifications >= MAX_IN_FLIGHT {
            return Admit::Full;
        }
        s.notifications += 1;
        Admit::Accepted
    }
    pub(crate) fn notification_done(&self) {
        let mut s = self.state.lock().unwrap();
        s.notifications = s.notifications.saturating_sub(1);
        self.changed.notify_one();
    }
    pub(crate) fn active(&self, id: &RequestId) -> bool {
        self.state
            .lock()
            .unwrap()
            .requests
            .values()
            .any(|r| r.client_id.as_ref() == Some(id) && (!r.cancelled || r.sending))
    }
    pub(crate) fn cancel(&self, id: &RequestId) -> Option<RequestId> {
        let mut s = self.state.lock().unwrap();
        let internal = s
            .requests
            .iter()
            .find(|(_, r)| r.client_id.as_ref() == Some(id) && !r.cancelled)
            .map(|(id, _)| id.clone())?;
        let request = s.requests.get_mut(&internal).unwrap();
        request.cancelled = true;
        if request.completed && !request.sending {
            let request = s.requests.remove(&internal).unwrap();
            s.id_bytes -= id_size(request.client_id.as_ref().unwrap());
            self.changed.notify_one();
        }
        Some(internal)
    }
    pub(crate) fn response_started(&self, id: &RequestId) -> Option<RequestId> {
        let mut s = self.state.lock().unwrap();
        let request = s.requests.get_mut(id)?;
        if request.cancelled {
            return None;
        }
        request.sending = true;
        request.client_id.clone()
    }
    pub(crate) fn handler_done(&self, id: &RequestId) {
        let mut s = self.state.lock().unwrap();
        if let Some(request) = s.requests.get_mut(id) {
            request.completed = true;
        }
        if s.requests
            .get(id)
            .is_some_and(|r| r.cancelled && !r.sending)
        {
            let request = s.requests.remove(id).unwrap();
            s.id_bytes -= id_size(request.client_id.as_ref().unwrap());
            self.changed.notify_one();
        }
    }
    pub(crate) fn response_done(&self, id: &RequestId) {
        let mut s = self.state.lock().unwrap();
        if let Some(request) = s.requests.remove(id) {
            s.id_bytes -= id_size(request.client_id.as_ref().unwrap());
            self.changed.notify_one();
        }
    }
}

pub(crate) struct BoundedService<S> {
    pub(crate) inner: S,
    pub(crate) admission: Arc<Admission>,
}
async fn contain_panic<T>(
    future: impl std::future::Future<Output = Result<T, rmcp::ErrorData>>,
    message: &'static str,
) -> Result<T, rmcp::ErrorData> {
    use futures_util::FutureExt;
    std::panic::AssertUnwindSafe(future)
        .catch_unwind()
        .await
        .unwrap_or_else(|_| Err(rmcp::ErrorData::internal_error(message, None)))
}
enum Lifecycle<'a> {
    Request(&'a Admission, RequestId),
    Notification(&'a Admission),
}
impl Drop for Lifecycle<'_> {
    fn drop(&mut self) {
        match self {
            Self::Request(admission, id) => admission.handler_done(id),
            Self::Notification(admission) => admission.notification_done(),
        }
    }
}
impl<S: rmcp::service::Service<RoleServer>> rmcp::service::Service<RoleServer>
    for BoundedService<S>
{
    async fn handle_request(
        &self,
        request: rmcp::model::ClientRequest,
        context: rmcp::service::RequestContext<RoleServer>,
    ) -> Result<rmcp::model::ServerResult, rmcp::ErrorData> {
        let _lifecycle = Lifecycle::Request(&self.admission, context.id.clone());
        contain_panic(
            async { self.inner.handle_request(request, context).await },
            "Request handler failed",
        )
        .await
    }
    async fn handle_notification(
        &self,
        notification: rmcp::model::ClientNotification,
        context: rmcp::service::NotificationContext<RoleServer>,
    ) -> Result<(), rmcp::ErrorData> {
        let _lifecycle = Lifecycle::Notification(&self.admission);
        contain_panic(
            async { self.inner.handle_notification(notification, context).await },
            "Notification handler failed",
        )
        .await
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

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn reuse_isolated_from_late_completion_and_many_cancellations() {
        let a = Admission::default();
        for _ in 0..300 {
            let mut first = RequestId::Number(7);
            assert_eq!(a.request(&mut first), Admit::Accepted);
            assert_eq!(a.cancel(&RequestId::Number(7)), Some(first.clone()));
            let mut second = RequestId::Number(7);
            assert_eq!(a.request(&mut second), Admit::Accepted);
            assert_ne!(first, second);
            a.handler_done(&first);
            assert_eq!(a.response_started(&first), None);
            a.response_done(&first);
            assert_eq!(a.response_started(&second), Some(RequestId::Number(7)));
            a.response_done(&second);
        }
        assert_eq!(a.state.lock().unwrap().requests.len(), 0);
    }
    #[test]
    fn duplicate_live_ids_fail_and_pipelined_cancel_targets_current_generation() {
        let a = Admission::default();
        let mut first = RequestId::Number(1);
        assert_eq!(a.request(&mut first), Admit::Accepted);
        assert_eq!(a.request(&mut RequestId::Number(1)), Admit::Fatal);
        assert_eq!(a.cancel(&RequestId::Number(1)), Some(first.clone()));
        let mut next = RequestId::Number(1);
        assert_eq!(a.request(&mut next), Admit::Accepted);
        assert_eq!(a.cancel(&RequestId::Number(1)), Some(next.clone()));
        assert_eq!(a.cancel(&RequestId::Number(1)), None);
        a.handler_done(&first);
        a.handler_done(&next);
        assert_eq!(a.state.lock().unwrap().requests.len(), 0);
    }
    #[test]
    fn bounds_and_inflight_writes_are_preserved() {
        let a = Admission::default();
        let mut ids = Vec::new();
        for n in 0..MAX_IN_FLIGHT {
            let mut id = RequestId::Number(n as i64);
            assert_eq!(a.request(&mut id), Admit::Accepted);
            ids.push(id);
        }
        assert_eq!(a.notification(), Admit::Full);
        assert_eq!(a.response_started(&ids[0]), Some(RequestId::Number(0)));
        assert_eq!(a.cancel(&RequestId::Number(0)), Some(ids[0].clone()));
        a.handler_done(&ids[0]);
        assert_eq!(a.request(&mut RequestId::Number(0)), Admit::Full);
        a.response_done(&ids[0]);
        assert_eq!(a.request(&mut RequestId::Number(0)), Admit::Accepted);
        assert_eq!(
            a.request(&mut RequestId::String("x".repeat(MAX_ID_BYTES + 1).into())),
            Admit::Fatal
        );
    }
    #[tokio::test]
    async fn panic_response_does_not_expose_panic_payload() {
        let result: Result<(), rmcp::ErrorData> = contain_panic(
            async { panic!("private panic payload") },
            "Request handler failed",
        )
        .await;
        let error = result.unwrap_err();
        assert_eq!(error.code.0, -32603);
        assert_eq!(error.message, "Request handler failed");
        assert!(error.data.is_none());
    }
    #[test]
    fn string_client_id_round_trips() {
        let a = Admission::default();
        let original = RequestId::String("client:stdio:7".into());
        let mut internal = original.clone();
        assert_eq!(a.request(&mut internal), Admit::Accepted);
        assert_eq!(a.response_started(&internal), Some(original));
        a.response_done(&internal);
    }
}
