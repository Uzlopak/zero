//! Opt-in, bounded diagnostics on stderr; MCP stdout remains protocol-only.
use std::{
    io::Write,
    sync::mpsc::{self, SyncSender},
    time::Duration,
};
use zero_web_tools::metrics::{self, Snapshot};

type Message = (Snapshot, Option<SyncSender<()>>);

pub struct Reporter {
    sender: SyncSender<Message>,
    ticker: tokio::task::JoinHandle<()>,
}

impl Reporter {
    pub fn start() -> std::io::Result<Self> {
        let (sender, receiver) = mpsc::sync_channel::<Message>(1);
        #[cfg(unix)]
        let output = {
            use std::os::fd::AsFd;
            std::fs::File::from(std::io::stderr().as_fd().try_clone_to_owned()?)
        };
        #[cfg(not(unix))]
        let output = std::io::stderr();
        std::thread::Builder::new()
            .name("web-tools-metrics".into())
            .spawn(move || {
                let mut output = output;
                while let Ok((snapshot, acknowledge)) = receiver.recv() {
                    let Ok(json) = serde_json::to_string(&snapshot) else {
                        continue;
                    };
                    let result = output.write_all(format!("web_tools_metrics {json}\n").as_bytes());
                    if let Some(acknowledge) = acknowledge {
                        let _ = acknowledge.try_send(());
                    }
                    if result.is_err() {
                        break;
                    }
                }
            })?;
        let periodic = sender.clone();
        let ticker = tokio::spawn(async move {
            let mut interval = tokio::time::interval(Duration::from_secs(30));
            interval.tick().await;
            loop {
                interval.tick().await;
                let _ = periodic.try_send((metrics::global().snapshot(), None));
            }
        });
        Ok(Self { sender, ticker })
    }
}

impl Drop for Reporter {
    fn drop(&mut self) {
        self.ticker.abort();
        let (acknowledge, done) = mpsc::sync_channel(1);
        if self
            .sender
            .try_send((metrics::global().snapshot(), Some(acknowledge)))
            .is_ok()
        {
            let _ = done.recv_timeout(Duration::from_millis(100));
        }
    }
}
