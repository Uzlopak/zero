//! Bound stdio shutdown even when startup or synchronous OS work cannot yield.
#[cfg(target_os = "linux")]
pub fn start() -> std::io::Result<std::sync::Arc<std::sync::atomic::AtomicBool>> {
    use std::{
        sync::{
            Arc,
            atomic::{AtomicBool, Ordering},
        },
        time::{Duration, Instant},
    };
    let stopped = Arc::new(AtomicBool::new(false));
    let done = stopped.clone();
    std::thread::Builder::new()
        .name("stdio-shutdown-watchdog".into())
        .spawn(move || {
            let mut input = libc::pollfd {
                fd: libc::STDIN_FILENO,
                events: 0,
                revents: 0,
            };
            while !done.load(Ordering::Acquire) {
                // Poll only for hangup/errors; consuming stdin would corrupt MCP framing.
                let ready = unsafe { libc::poll(&mut input, 1, 500) };
                if ready > 0
                    && input.revents & (libc::POLLHUP | libc::POLLERR | libc::POLLNVAL) != 0
                {
                    let deadline = Instant::now() + Duration::from_secs(6);
                    while Instant::now() < deadline {
                        if done.load(Ordering::Acquire) {
                            return;
                        }
                        std::thread::sleep(Duration::from_millis(50));
                    }
                    // The client is gone and graceful shutdown failed; terminate all
                    // threads without waiting for a stalled runtime or filesystem.
                    unsafe { libc::_exit(124) }
                }
            }
        })?;
    Ok(stopped)
}
