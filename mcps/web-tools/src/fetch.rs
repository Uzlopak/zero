//! Public-page HTTP access. The resolver validates the same addresses that the
//! HTTP connector receives, and redirects are never followed automatically.
use crate::destination::{DestinationError, checked_addresses, public_url};
use futures_util::StreamExt;
use reqwest::dns::{Addrs, Name, Resolve, Resolving};
use std::{collections::HashSet, net::SocketAddr, sync::Arc, time::Duration};
use url::Url;

pub(crate) fn transient_connection(error: &reqwest::Error) -> bool {
    let mut transient = error.is_timeout();
    let mut cause: Option<&(dyn std::error::Error + 'static)> = Some(error);
    while let Some(error) = cause {
        if error.is::<DestinationError>() {
            return false;
        }
        if let Some(io) = error.downcast_ref::<std::io::Error>() {
            transient |= matches!(
                io.kind(),
                std::io::ErrorKind::ConnectionReset
                    | std::io::ErrorKind::ConnectionAborted
                    | std::io::ErrorKind::TimedOut
                    | std::io::ErrorKind::UnexpectedEof
                    | std::io::ErrorKind::BrokenPipe
            );
            transient |= io
                .to_string()
                .to_ascii_lowercase()
                .contains("temporary failure in name resolution");
        }
        if let Some(hyper) = error.downcast_ref::<hyper::Error>() {
            transient |= hyper.is_incomplete_message() || hyper.is_closed() || hyper.is_timeout();
        }
        cause = error.source();
    }
    transient
}

fn retry_after(value: &str) -> Option<(Duration, String)> {
    if !value.is_empty() && value.len() <= 9 && value.bytes().all(|b| b.is_ascii_digit()) {
        let seconds = value.parse::<u64>().ok()?;
        Some((
            Duration::from_secs(seconds),
            format!(
                "{seconds} {}",
                if seconds == 1 { "second" } else { "seconds" }
            ),
        ))
    } else {
        let date = httpdate::parse_http_date(value).ok()?;
        if httpdate::fmt_http_date(date) != value {
            return None;
        }
        Some((
            date.duration_since(std::time::SystemTime::now())
                .unwrap_or_default(),
            value.to_owned(),
        ))
    }
}

pub(crate) fn retry_guidance(status: u16, value: Option<&str>) -> String {
    if !matches!(status, 429 | 503) {
        return String::new();
    }
    value
        .and_then(retry_after)
        .map(|(_, label)| format!(" Retry after {label}."))
        .unwrap_or_default()
}

pub fn retry_delay(
    status: u16,
    attempt: usize,
    retry_after_header: Option<&str>,
) -> Option<Duration> {
    if attempt >= 2 || !matches!(status, 408 | 429 | 500 | 502 | 503 | 504) {
        return None;
    }
    let default = Duration::from_millis(200u64 << attempt);
    let Some(value) = retry_after_header else {
        return Some(default);
    };
    let (delay, _) = retry_after(value)?;
    if delay > Duration::from_secs(2) {
        None
    } else {
        Some(default.max(delay))
    }
}

pub struct FetchPolicy {
    current: Url,
    seen: HashSet<String>,
    redirects: u8,
}
impl FetchPolicy {
    pub fn new(url: &str) -> Result<Self, DestinationError> {
        let current = public_url(url, None)?.target;
        let seen = HashSet::from([current.to_string()]);
        Ok(Self {
            current,
            seen,
            redirects: 0,
        })
    }
    pub fn current(&self) -> &Url {
        &self.current
    }
    pub fn redirect(&mut self, location: &str) -> Result<(), DestinationError> {
        if self.redirects == 5 {
            return Err(DestinationError("Redirect limit exceeded"));
        }
        let next = public_url(location, Some(&self.current))?.target;
        if !self.seen.insert(next.to_string()) {
            return Err(DestinationError("Redirect loop detected"));
        }
        self.current = next;
        self.redirects += 1;
        Ok(())
    }
}

struct SystemResolver;
impl Resolve for SystemResolver {
    fn resolve(&self, name: Name) -> Resolving {
        let host = name.as_str().to_owned();
        Box::pin(async move {
            let addresses: Vec<SocketAddr> =
                tokio::net::lookup_host((host.as_str(), 0)).await?.collect();
            Ok(Box::new(addresses.into_iter()) as Addrs)
        })
    }
}

struct CheckedResolver<R>(R);
impl<R: Resolve> Resolve for CheckedResolver<R> {
    fn resolve(&self, name: Name) -> Resolving {
        let resolving = self.0.resolve(name);
        Box::pin(async move {
            let addresses: Vec<SocketAddr> = resolving.await?.collect();
            checked_addresses(&addresses.iter().map(|a| a.ip()).collect::<Vec<_>>())?;
            Ok(Box::new(addresses.into_iter()) as Addrs)
        })
    }
}

#[derive(Debug)]
pub struct Document {
    pub url: Url,
    pub content_type: String,
    pub bytes: Vec<u8>,
}

#[derive(Clone)]
pub struct PublicClient {
    client: reqwest::Client,
    agent: Option<String>,
}
impl PublicClient {
    pub fn new(user_agent: Option<&str>) -> Result<Self, reqwest::Error> {
        let mut builder = reqwest::Client::builder()
            .redirect(reqwest::redirect::Policy::none())
            .dns_resolver(Arc::new(CheckedResolver(SystemResolver)))
            .no_proxy()
            .connect_timeout(Duration::from_secs(10));
        if let Some(agent) = user_agent {
            builder = builder.user_agent(agent);
        }
        Ok(Self {
            client: builder.build()?,
            agent: None,
        })
    }

    #[cfg(any(feature = "http", test))]
    pub(crate) fn with_user_agent(&self, agent: Option<&str>) -> Self {
        Self {
            client: self.client.clone(),
            agent: agent.map(str::to_owned),
        }
    }

    pub async fn read(
        &self,
        raw: &str,
    ) -> Result<Document, Box<dyn std::error::Error + Send + Sync>> {
        tokio::time::timeout(Duration::from_secs(15), self.read_inner(raw, None))
            .await
            .map_err(|_| std::io::Error::new(std::io::ErrorKind::TimedOut, "Request timed out"))?
    }

    pub async fn read_scoped<F>(
        &self,
        raw: &str,
        timeout: Duration,
        allowed: &F,
    ) -> Result<Document, Box<dyn std::error::Error + Send + Sync>>
    where
        F: Fn(&Url) -> bool + Send + Sync,
    {
        tokio::time::timeout(timeout, self.read_inner(raw, Some(allowed)))
            .await
            .map_err(|_| std::io::Error::new(std::io::ErrorKind::TimedOut, "Request timed out"))?
    }

    async fn read_inner(
        &self,
        raw: &str,
        allowed: Option<&(dyn Fn(&Url) -> bool + Send + Sync)>,
    ) -> Result<Document, Box<dyn std::error::Error + Send + Sync>> {
        let mut policy = FetchPolicy::new(raw)?;
        loop {
            if allowed.is_some_and(|check| !check(policy.current())) {
                return Err(DestinationError("URL outside the requested source scope").into());
            }
            let mut attempt = 0;
            let response = loop {
                crate::coordination_config::page(policy.current()).await?;
                let mut request = self.client.get(policy.current().clone()).header(
                    reqwest::header::ACCEPT,
                    "text/html, text/markdown, text/plain, application/xhtml+xml",
                );
                if let Some(agent) = &self.agent {
                    request = request.header(reqwest::header::USER_AGENT, agent);
                }
                crate::metrics::global().increment(crate::metrics::Counter::PageAttempt);
                let result = request.send().await;
                match result {
                    Ok(response) => {
                        let header = response.headers().get(reqwest::header::RETRY_AFTER);
                        let delay = match header {
                            Some(value) => value.to_str().ok().and_then(|v| {
                                retry_delay(response.status().as_u16(), attempt, Some(v))
                            }),
                            None => retry_delay(response.status().as_u16(), attempt, None),
                        };
                        if let Some(delay) = delay {
                            drop(response);
                            tokio::time::sleep(delay).await;
                            attempt += 1;
                            continue;
                        }
                        break response;
                    }
                    Err(error) if attempt < 2 && transient_connection(&error) => {
                        tokio::time::sleep(Duration::from_millis(200u64 << attempt)).await;
                        attempt += 1;
                    }
                    Err(error) => return Err(error.into()),
                }
            };
            let status = response.status();
            if matches!(status.as_u16(), 301 | 302 | 303 | 307 | 308) {
                if let Some(location) = response.headers().get(reqwest::header::LOCATION) {
                    policy.redirect(location.to_str()?)?;
                    continue;
                }
            }
            if status.as_u16() == 206 || !status.is_success() {
                let partial = if status.as_u16() == 206 {
                    " (partial response)"
                } else {
                    ""
                };
                return Err(format!("HTTP {}{partial}", status.as_u16()).into());
            }
            let content_type = response
                .headers()
                .get(reqwest::header::CONTENT_TYPE)
                .and_then(|v| v.to_str().ok())
                .unwrap_or("")
                .to_owned();
            let mime = content_type
                .split(';')
                .next()
                .unwrap_or("")
                .trim()
                .to_ascii_lowercase();
            if !matches!(
                mime.as_str(),
                "text/html" | "application/xhtml+xml" | "text/plain" | "text/markdown"
            ) {
                return Err(format!(
                    "Unsupported content type: {}",
                    if mime.is_empty() { "missing" } else { &mime }
                )
                .into());
            }
            let mut bytes = Vec::new();
            let mut stream = response.bytes_stream();
            while let Some(chunk) = stream.next().await {
                let chunk = chunk?;
                if chunk.len() > 2 * 1024 * 1024 - bytes.len() {
                    return Err("Response exceeds byte limit of 2097152".into());
                }
                bytes.extend_from_slice(&chunk);
            }
            return Ok(Document {
                url: policy.current().clone(),
                content_type,
                bytes,
            });
        }
    }
}

#[cfg(test)]
#[path = "fetch_test.rs"]
mod resolver_tests;

#[cfg(test)]
#[path = "mcp_fixture.rs"]
mod mcp_fixture;
