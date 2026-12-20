//! Progress contains only local phases and aggregate counts, never provider
//! responses, search terms, URLs or retrieved page content.
use std::sync::{Arc, Mutex};
use tokio::sync::watch;
#[derive(Clone, Copy)]
pub enum Activity {
    Searching,
    Query,
    Reading,
    Page,
    Source,
    Writing,
}
struct State {
    phase: &'static str,
    searches: usize,
    pages: usize,
    sources: usize,
}
#[derive(Clone)]
pub struct Progress {
    inner: Arc<Mutex<State>>,
    sender: watch::Sender<String>,
    started: tokio::time::Instant,
}
impl Default for Progress {
    fn default() -> Self {
        Self::new()
    }
}
impl Progress {
    pub fn new() -> Self {
        let state = State {
            phase: "Planning research",
            searches: 0,
            pages: 0,
            sources: 0,
        };
        let (sender, _) = watch::channel(Self::describe(&state));
        Self {
            inner: Arc::new(Mutex::new(state)),
            sender,
            started: tokio::time::Instant::now(),
        }
    }
    fn describe(s: &State) -> String {
        fn count(n: usize, singular: &str, plural: &str) -> String {
            format!("{n} {}", if n == 1 { singular } else { plural })
        }
        format!(
            "{}, {}, {}, {}",
            s.phase,
            count(s.searches, "search", "searches"),
            count(s.pages, "page", "pages"),
            count(s.sources, "source", "sources")
        )
    }
    pub fn update(&self, event: Activity) {
        if let Ok(mut state) = self.inner.lock() {
            match event {
                Activity::Searching => state.phase = "Searching the web",
                Activity::Query => state.searches += 1,
                Activity::Reading => state.phase = "Reading pages",
                Activity::Page => state.pages += 1,
                Activity::Source => state.sources += 1,
                Activity::Writing => state.phase = "Writing report",
            }
            self.sender.send_replace(Self::describe(&state));
        }
    }
    pub fn summary(&self) -> String {
        self.sender.borrow().clone()
    }
    pub fn elapsed(&self) -> std::time::Duration {
        self.started.elapsed()
    }
    pub fn subscribe(&self) -> watch::Receiver<String> {
        self.sender.subscribe()
    }
}
