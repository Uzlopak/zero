#[cfg(feature = "http")]
mod http;
#[cfg(feature = "http")]
mod http_calls;
mod metrics_reporter;
mod stdio;
mod stdio_admission;
mod stdio_invalid;
#[cfg(target_os = "linux")]
mod stdio_watchdog;
use rmcp::ServiceExt;
use std::{env, sync::Arc};
use zero_web_tools::{
    config, fetch::PublicClient, jobs::Jobs, selection::selected, service::WebServer,
};

fn main() -> Result<(), Box<dyn std::error::Error>> {
    if env::args().nth(1).as_deref() == Some("--extraction-worker") {
        return zero_web_tools::extraction::worker::run().map_err(Into::into);
    }
    #[cfg(target_os = "linux")]
    let watchdog = if env::args().skip(1).any(|arg| arg == "--http") {
        None
    } else {
        Some(stdio_watchdog::start()?)
    };
    zero_web_tools::extraction::worker::enable()?;
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()?;
    let result = runtime.block_on(run());
    #[cfg(target_os = "linux")]
    if let Some(watchdog) = watchdog {
        watchdog.store(true, std::sync::atomic::Ordering::Release);
    }
    runtime.shutdown_timeout(std::time::Duration::from_secs(1));
    result
}

async fn run() -> Result<(), Box<dyn std::error::Error>> {
    let metrics = match env::var("WEB_TOOLS_METRICS") {
        Err(env::VarError::NotPresent) => false,
        Ok(value) if value == "stderr" => true,
        _ => return Err("WEB_TOOLS_METRICS must be unset or stderr".into()),
    };
    zero_web_tools::metrics::configure(metrics)?;
    zero_web_tools::metrics::install_privacy_panic_hook();
    let _metrics_reporter = if metrics {
        Some(metrics_reporter::Reporter::start()?)
    } else {
        None
    };
    let mut selected_tools = None;
    let mut http = false;
    let mut transport_seen = false;
    for arg in env::args().skip(1) {
        match arg.as_str() {
            "--stdio" if !transport_seen => {
                transport_seen = true;
            }
            "--http" if !transport_seen => {
                transport_seen = true;
                http = true;
            }
            _ if arg.starts_with("--tools=") && selected_tools.is_none() => {
                selected_tools = Some(arg[8..].to_owned())
            }
            _ => return Err("Usage: zero-web-tools [--stdio|--http] [--tools=selection]".into()),
        }
    }
    if http && selected_tools.is_some() {
        return Err("Use the tools query parameter with HTTP; --tools applies to stdio".into());
    }
    let enabled = env::var("WEB_TOOLS_ENABLED").unwrap_or_else(|_| "all".into());
    let tools = selected(selected_tools.as_deref(), &enabled)?;
    zero_web_tools::coordination_config::init_from_env().await?;
    let agent = env::var("WEB_TOOLS_USER_AGENT").unwrap_or_default();
    config::user_agent(&agent)?;
    let client = Arc::new(PublicClient::new(if agent.trim().is_empty() {
        None
    } else {
        Some(agent.trim())
    })?);
    let override_path = env::var("WEB_TOOLS_DB").ok();
    let temporary = if override_path.is_none() {
        Some(config::TemporaryDatabase::in_user_cache()?)
    } else {
        None
    };
    let path = override_path
        .as_deref()
        .map(std::path::PathBuf::from)
        .unwrap_or_else(|| {
            temporary
                .as_ref()
                .expect("temporary database created")
                .path()
                .to_owned()
        });
    let jobs = Jobs::open(path.to_str().ok_or("Invalid research database path")?)?;
    let endpoint = env::var("SEARXNG_URL")
        .ok()
        .filter(|s| !s.is_empty())
        .map(|url| config::endpoint("SEARXNG_URL", &url))
        .transpose()?;
    let model_url = env::var("MODEL_URL")
        .ok()
        .filter(|s| !s.is_empty())
        .map(|url| config::endpoint("MODEL_URL", &url))
        .transpose()?;
    let key = env::var("MODEL_KEY").ok().filter(|s| !s.is_empty());
    if model_url.is_some() {
        if let Some(key) = &key {
            config::bearer("MODEL_KEY", key)?;
        }
    }
    let model = model_url.map(|url| zero_web_tools::research::Model {
        url,
        name: env::var("MODEL_NAME")
            .ok()
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| "qwen4".into()),
        key,
    });
    let server = WebServer {
        tools,
        owner: "stdio".into(),
        jobs,
        endpoint,
        client,
        model,
        #[cfg(feature = "http")]
        http: None,
    };
    if http {
        #[cfg(feature = "http")]
        return http::serve(server, enabled).await;
        #[cfg(not(feature = "http"))]
        return Err("HTTP support is disabled; rebuild with the http feature".into());
    }
    let jobs = server.jobs.clone();
    let admission = Arc::new(stdio_admission::Admission::default());
    let transport = stdio::transport(jobs.clone(), admission.clone());
    let mut shutdown = transport.shutdown_signal();
    let server = stdio_admission::BoundedService {
        inner: server,
        admission,
    };
    let result = match server.serve(transport).await {
        Ok(service) => {
            let waiting = service.waiting();
            tokio::pin!(waiting);
            tokio::select! {
                result = &mut waiting => Some(result),
                _ = shutdown.changed() => {
                    tokio::time::timeout(std::time::Duration::from_secs(3), &mut waiting).await.ok()
                }
            }
        }
        Err(error) => {
            let _ =
                tokio::time::timeout(std::time::Duration::from_secs(1), jobs.close_async()).await;
            return Err(error.into());
        }
    };
    tokio::time::timeout(std::time::Duration::from_secs(1), jobs.close_async())
        .await
        .map_err(|_| "Job shutdown timed out")??;
    result.ok_or("MCP shutdown timed out")??;
    Ok(())
}
