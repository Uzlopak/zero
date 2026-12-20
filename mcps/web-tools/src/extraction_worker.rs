//! Isolate parsing so a timed-out page cannot retain the server's runtime.
use super::Page;
use std::{
    io::{Read, Write},
    sync::{Arc, OnceLock},
};
use tokio::io::{AsyncReadExt, AsyncWriteExt};

const HEADER_LIMIT: usize = 64 * 1024;
const INPUT_LIMIT: u64 = 2 * 1024 * 1024;
const OUTPUT_LIMIT: u64 = 16 * 1024 * 1024;
static EXECUTABLE: OnceLock<std::path::PathBuf> = OnceLock::new();
static LIMIT: OnceLock<Arc<tokio::sync::Semaphore>> = OnceLock::new();

#[derive(serde::Serialize, serde::Deserialize)]
struct Request {
    url: String,
    content_type: String,
    collect_links: bool,
}

pub fn enable() -> Result<(), String> {
    EXECUTABLE
        .set(std::env::current_exe().map_err(|_| "Extraction unavailable")?)
        .map_err(|_| "Extraction already enabled".into())
}
#[cfg(test)]
pub(crate) fn enable_for_tests(path: std::path::PathBuf) -> Result<(), String> {
    EXECUTABLE
        .set(path)
        .map_err(|_| "Extraction already enabled".into())
}
pub(super) fn enabled() -> bool {
    EXECUTABLE.get().is_some()
}

pub fn run() -> Result<(), String> {
    let mut stdin = std::io::stdin().lock();
    let mut length = [0; 4];
    stdin
        .read_exact(&mut length)
        .map_err(|_| "Extraction input failed")?;
    let length = u32::from_be_bytes(length) as usize;
    if length > HEADER_LIMIT {
        return Err("Extraction header too large".into());
    }
    let mut header = vec![0; length];
    stdin
        .read_exact(&mut header)
        .map_err(|_| "Extraction input failed")?;
    let req: Request = serde_json::from_slice(&header).map_err(|_| "Invalid extraction input")?;
    let mut input = Vec::new();
    stdin
        .take(INPUT_LIMIT + 1)
        .read_to_end(&mut input)
        .map_err(|_| "Extraction input failed")?;
    if input.len() as u64 > INPUT_LIMIT {
        return Err("Extraction input too large".into());
    }
    let mime = req
        .content_type
        .split(';')
        .next()
        .unwrap_or("")
        .trim()
        .to_ascii_lowercase();
    let body = crate::decoding::decode(&input, &req.content_type);
    let result = super::extract_mode(&req.url, &mime, &body, req.collect_links);
    let output = serde_json::to_vec(&result).map_err(|_| "Extraction output failed")?;
    if output.len() as u64 > OUTPUT_LIMIT {
        return Err("Extraction output too large".into());
    }
    std::io::stdout()
        .lock()
        .write_all(&output)
        .map_err(|_| "Extraction output failed".into())
}

pub(super) async fn extract(
    doc: crate::fetch::Document,
    collect_links: bool,
) -> Result<Page, String> {
    let queue_timer = crate::metrics::Timer::new(
        crate::metrics::DurationMetric::ExtractionQueue,
        crate::metrics::Counter::ExtractionQueueCancelled,
    );
    let permit = LIMIT
        .get_or_init(|| Arc::new(tokio::sync::Semaphore::new(1)))
        .clone()
        .acquire_owned()
        .await
        .map_err(|_| "Extraction unavailable")?;
    queue_timer.complete();
    crate::metrics::global().increment(crate::metrics::Counter::ExtractionStarted);
    let req = Request {
        url: doc.url.to_string(),
        content_type: doc.content_type,
        collect_links,
    };
    let input = serde_json::to_vec(&req).map_err(|_| "Extraction input failed")?;
    if input.len() > HEADER_LIMIT || doc.bytes.len() as u64 > INPUT_LIMIT {
        return Err("Extraction input too large".into());
    }
    let body = doc.bytes;
    let (mut tx, rx) = tokio::sync::oneshot::channel();
    tokio::spawn(async move {
        let _permit = permit;
        let mut command = tokio::process::Command::new(EXECUTABLE.get().expect("enabled"));
        command
            .arg("--extraction-worker")
            .stdin(std::process::Stdio::piped())
            .stdout(std::process::Stdio::piped())
            .stderr(std::process::Stdio::null())
            .kill_on_drop(true);
        #[cfg(target_os = "linux")]
        let parent = std::process::id() as libc::pid_t;
        #[cfg(target_os = "linux")]
        unsafe {
            command.pre_exec(move || {
                if libc::prctl(libc::PR_SET_PDEATHSIG, libc::SIGKILL) != 0 {
                    return Err(std::io::Error::last_os_error());
                }
                if libc::getppid() != parent || parent == 1 {
                    return Err(std::io::Error::from_raw_os_error(libc::ESRCH));
                }
                Ok(())
            });
        }
        let mut child = match command.spawn() {
            Ok(child) => child,
            Err(_) => {
                let _ = tx.send(Err("Extraction unavailable".into()));
                return;
            }
        };
        let mut stdin = child.stdin.take().expect("piped stdin");
        let stdout = child.stdout.take().expect("piped stdout");
        let result = {
            let work = async {
                stdin
                    .write_all(&(input.len() as u32).to_be_bytes())
                    .await
                    .map_err(|_| "Extraction input failed")?;
                stdin
                    .write_all(&input)
                    .await
                    .map_err(|_| "Extraction input failed")?;
                stdin
                    .write_all(&body)
                    .await
                    .map_err(|_| "Extraction input failed")?;
                drop(stdin);
                let mut output = Vec::new();
                stdout
                    .take(OUTPUT_LIMIT + 1)
                    .read_to_end(&mut output)
                    .await
                    .map_err(|_| "Extraction output failed")?;
                if output.len() as u64 > OUTPUT_LIMIT {
                    return Err("Extraction output too large".to_owned());
                }
                let status = child.wait().await.map_err(|_| "Extraction failed")?;
                if !status.success() {
                    return Err("Extraction failed".to_owned());
                }
                serde_json::from_slice(&output)
                    .map_err(|_| "Invalid extraction output".to_owned())?
            };
            tokio::pin!(work);
            tokio::select! { result = &mut work => Some(result), _ = tx.closed() => None }
        };
        // If cancelled or output was rejected, terminate before releasing the slot.
        if result.is_none() || result.as_ref().is_some_and(|r| r.is_err()) {
            let _ = child.kill().await;
        }
        let _ = child.wait().await;
        if let Some(result) = result {
            let _ = tx.send(result);
        }
    });
    rx.await.map_err(|_| "Extraction failed".to_owned())?
}

#[cfg(all(test, target_os = "linux"))]
mod tests {
    use super::*;
    use std::{os::unix::fs::PermissionsExt, time::Duration};

    #[test]
    fn cancelled_worker_is_reaped_and_next_request_runs() {
        const CHILD: &str = "ZERO_WORKER_TEST_CHILD";
        if std::env::var_os(CHILD).is_none() {
            let output = std::process::Command::new(std::env::current_exe().unwrap())
                .args([
                    "--exact",
                    "extraction::worker::tests::cancelled_worker_is_reaped_and_next_request_runs",
                ])
                .env(CHILD, "1")
                .output()
                .unwrap();
            assert!(
                output.status.success(),
                "{} {}",
                String::from_utf8_lossy(&output.stdout),
                String::from_utf8_lossy(&output.stderr)
            );
            return;
        }
        let dir = std::env::temp_dir().join(format!("zero-worker-test-{}", std::process::id()));
        std::fs::create_dir(&dir).unwrap();
        let script = dir.join("worker");
        let marker = dir.join("pid");
        let oversized = dir.join("oversized");
        let program = format!(
            "#!/bin/sh\nif [ ! -f '{}' ]; then echo $$ > '{}.tmp'; /bin/mv '{}.tmp' '{}'; exec /bin/sleep 60; fi\n/bin/cat >/dev/null\nif [ -f '{}' ]; then exec /usr/bin/head -c 16777217 /dev/zero; fi\nprintf '%s' '{{\"Ok\":{{\"url\":\"https://example.com/\",\"title\":\"\",\"text\":\"next\",\"links\":[],\"link_labels\":{{}},\"author\":null,\"published\":null}}}}'\n",
            marker.display(),
            marker.display(),
            marker.display(),
            marker.display(),
            oversized.display()
        );
        std::fs::write(&script, program).unwrap();
        std::fs::set_permissions(&script, std::fs::Permissions::from_mode(0o700)).unwrap();
        EXECUTABLE.set(script).unwrap();
        let runtime = tokio::runtime::Builder::new_current_thread()
            .enable_all()
            .build()
            .unwrap();
        runtime.block_on(async {
            let document = || crate::fetch::Document {
                url: "https://example.com/".parse().unwrap(),
                content_type: "text/plain".into(),
                bytes: b"hello".to_vec(),
            };
            let task = tokio::spawn(extract(document(), false));
            tokio::time::timeout(Duration::from_secs(5), async {
                while !marker.exists() {
                    tokio::time::sleep(Duration::from_millis(10)).await;
                }
            })
            .await
            .unwrap();
            let pid: u32 = std::fs::read_to_string(&marker)
                .unwrap()
                .trim()
                .parse()
                .unwrap();
            task.abort();
            let page = tokio::time::timeout(Duration::from_secs(5), extract(document(), false))
                .await
                .unwrap()
                .unwrap();
            assert_eq!(page.text, "next");
            std::fs::write(&oversized, b"1").unwrap();
            let error = tokio::time::timeout(Duration::from_secs(5), extract(document(), false))
                .await
                .unwrap()
                .unwrap_err();
            assert_eq!(error, "Extraction output too large");
            assert!(
                !std::path::Path::new(&format!("/proc/{pid}")).exists(),
                "worker must be reaped before next request"
            );
        });
        std::fs::remove_dir_all(dir).unwrap();
    }

    #[test]
    fn worker_dies_when_parent_is_killed() {
        const FIXTURE: &str = "ZERO_WORKER_PARENT_DEATH_FIXTURE";
        if let Some(dir) = std::env::var_os(FIXTURE) {
            let dir = std::path::PathBuf::from(dir);
            EXECUTABLE.set(dir.join("worker")).unwrap();
            let runtime = tokio::runtime::Builder::new_current_thread()
                .enable_all()
                .build()
                .unwrap();
            runtime.block_on(async {
                let doc = crate::fetch::Document {
                    url: "https://example.com/".parse().unwrap(),
                    content_type: "text/plain".into(),
                    bytes: b"hello".to_vec(),
                };
                let _ = extract(doc, false).await;
            });
            panic!("worker unexpectedly exited");
        }

        struct ChildGuard(Option<std::process::Child>);
        impl Drop for ChildGuard {
            fn drop(&mut self) {
                if let Some(child) = self.0.as_mut() {
                    let _ = child.kill();
                    let _ = child.wait();
                }
            }
        }
        let dir =
            std::env::temp_dir().join(format!("zero-worker-parent-death-{}", std::process::id()));
        std::fs::create_dir(&dir).unwrap();
        let marker = dir.join("pid");
        let script = dir.join("worker");
        let program = format!(
            "#!/bin/sh\necho $$ > '{}.tmp'\n/bin/mv '{}.tmp' '{}'\nexec /bin/sleep 60\n",
            marker.display(),
            marker.display(),
            marker.display()
        );
        std::fs::write(&script, program).unwrap();
        std::fs::set_permissions(&script, std::fs::Permissions::from_mode(0o700)).unwrap();
        let mut parent = ChildGuard(Some(
            std::process::Command::new(std::env::current_exe().unwrap())
                .args([
                    "--exact",
                    "extraction::worker::tests::worker_dies_when_parent_is_killed",
                ])
                .env(FIXTURE, &dir)
                .stdout(std::process::Stdio::null())
                .stderr(std::process::Stdio::null())
                .spawn()
                .unwrap(),
        ));
        let deadline = std::time::Instant::now() + Duration::from_secs(5);
        while !marker.exists() && std::time::Instant::now() < deadline {
            std::thread::sleep(Duration::from_millis(10));
        }
        let pid = std::fs::read_to_string(&marker)
            .ok()
            .and_then(|v| v.trim().parse::<i32>().ok());
        let mut process = parent.0.take().unwrap();
        process.kill().unwrap();
        process.wait().unwrap();
        let Some(pid) = pid else {
            let _ = std::fs::remove_dir_all(&dir);
            panic!("worker did not start before deadline");
        };
        let deadline = std::time::Instant::now() + Duration::from_secs(5);
        let exited = loop {
            let status = std::fs::read_to_string(format!("/proc/{pid}/status"));
            if status
                .as_ref()
                .is_err_and(|e| e.kind() == std::io::ErrorKind::NotFound)
                || status.as_ref().is_ok_and(|s| {
                    s.lines().any(|line| {
                        line.starts_with("State:") && line.split_whitespace().nth(1) == Some("Z")
                    })
                })
            {
                break true;
            }
            if std::time::Instant::now() >= deadline {
                break false;
            }
            std::thread::sleep(Duration::from_millis(10));
        };
        if !exited {
            unsafe {
                libc::kill(pid, libc::SIGKILL);
            }
        }
        std::fs::remove_dir_all(dir).unwrap();
        assert!(exited, "worker survived its parent");
    }
}
