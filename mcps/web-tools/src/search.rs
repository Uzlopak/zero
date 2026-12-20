//! SearXNG result normalization. Search providers are explicitly configured;
//! their endpoints can be private, unlike URLs returned for public-page reads.
use crate::destination::public_url;
use futures_util::StreamExt;
use serde_json::Value;
use std::{collections::HashMap, time::Duration};
use url::Url;

#[derive(Debug, Clone)]
pub struct Source {
    pub url: String,
    pub title: String,
    pub text: String,
    pub author: String,
    pub published: String,
    pub notice: Option<String>,
    pub pdf_url: Option<String>,
    pub pdf_alternative: bool,
}
pub struct Batch {
    pub sources: Vec<Source>,
    pub incomplete: bool,
}
const INCOMPLETE: &str =
    "No matching results and some SearXNG engines were unavailable. Try again later.";

fn label(value: Option<&Value>) -> String {
    let value = value.and_then(Value::as_str).unwrap_or("");
    let normalized = value.split_whitespace().collect::<Vec<_>>().join(" ");
    if normalized == "N/A" {
        return String::new();
    }
    crate::tools::truncate_markdown(&normalized, 512, false)
}

pub fn parse_results(data: &Value, limit: usize) -> Result<Vec<Source>, String> {
    let batch = parse_batch(data, limit)?;
    if batch.sources.is_empty() && batch.incomplete {
        return Err(INCOMPLETE.into());
    }
    Ok(batch.sources)
}
pub fn parse_batch(data: &Value, limit: usize) -> Result<Batch, String> {
    parse_batch_for(data, limit, false, false, None)
}
fn published_date(row: &Value) -> String {
    static TIME: std::sync::OnceLock<regex::Regex> = std::sync::OnceLock::new();
    let pattern = TIME.get_or_init(|| regex::Regex::new(r"(?i)^[T ](?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d(?:\.\d+)?)?(?:Z|[+-](?:[01]\d|2[0-3]):?[0-5]\d)?$").expect("valid pattern"));
    for key in ["publishedDate", "published_date", "pubdate"] {
        let raw = row.get(key).and_then(Value::as_str).unwrap_or("").trim();
        let Some(day) = raw.get(..10) else { continue };
        if crate::search_options::date(day)
            && (raw[10..].is_empty() || pattern.is_match(&raw[10..]))
        {
            return day.to_owned();
        }
    }
    String::new()
}
fn parse_batch_for(
    data: &Value,
    limit: usize,
    pdf_mode: bool,
    preserve_dates: bool,
    filter: Option<&crate::search_options::SearchOptions>,
) -> Result<Batch, String> {
    if data
        .get("error")
        .is_some_and(|e| !e.is_null() && e != false)
    {
        return Err("SearXNG returned an error".into());
    }
    let rows = data
        .get("results")
        .and_then(Value::as_array)
        .ok_or("Expected SearXNG JSON results")?;
    let mut index = HashMap::<(String, Option<String>, String), usize>::new();
    let mut sources: Vec<Source> = Vec::new();
    for row in rows {
        let primary = row
            .get("url")
            .and_then(Value::as_str)
            .and_then(|raw| public_url(raw, None).ok())
            .map(|link| link.target.to_string());
        let pdf_url = if pdf_mode {
            row.get("pdf_url")
                .and_then(Value::as_str)
                .and_then(|raw| public_url(raw, None).ok())
                .map(|link| link.target.to_string())
        } else {
            None
        };
        let alternative = primary.is_none();
        let Some(url) = primary.or_else(|| pdf_url.clone()) else {
            continue;
        };
        // Distinct downloads can have different domain-filter outcomes. Keep
        // them until the caller selects and filters the actual destination.
        let published = published_date(row);
        if let Some(filter) = filter {
            let mut candidate = Source {
                url: url.clone(),
                title: String::new(),
                text: String::new(),
                author: String::new(),
                published: published.clone(),
                notice: None,
                pdf_url: pdf_url.clone(),
                pdf_alternative: alternative,
            };
            if !filter.allows(&candidate) {
                if pdf_mode {
                    if let Some(pdf) = &pdf_url {
                        candidate.url = pdf.clone();
                        candidate.pdf_alternative = true;
                    }
                }
                if !filter.allows(&candidate) {
                    continue;
                }
            }
        }
        let key = (
            url.clone(),
            if pdf_mode { pdf_url.clone() } else { None },
            if preserve_dates {
                published.clone()
            } else {
                String::new()
            },
        );
        let i = if let Some(i) = index.get(&key) {
            *i
        } else {
            if sources.len() >= limit {
                continue;
            }
            let i = sources.len();
            index.insert(key, i);
            sources.push(Source {
                url,
                title: String::new(),
                text: String::new(),
                author: String::new(),
                published,
                notice: None,
                pdf_url: pdf_url.clone(),
                pdf_alternative: alternative,
            });
            i
        };
        let source = &mut sources[i];
        if source.pdf_url.is_none() {
            source.pdf_url = pdf_url;
        }
        if source.title.is_empty() {
            source.title = label(row.get("title"));
        }
        if source.text.is_empty() {
            source.text = label(row.get("content"));
        }
        if source.author.is_empty() {
            source.author = label(row.get("author"));
            if source.author.is_empty() {
                if let Some(authors) = row.get("authors").and_then(Value::as_array) {
                    source.author = authors
                        .iter()
                        .map(|author| label(Some(author)))
                        .filter(|name| !name.is_empty())
                        .collect::<Vec<_>>()
                        .join(", ")
                        .chars()
                        .take(512)
                        .collect();
                }
            }
        }
        if source.published.is_empty() {
            source.published = published_date(row);
        }
    }
    let incomplete = data
        .get("unresponsive_engines")
        .and_then(Value::as_array)
        .is_some_and(|v| !v.is_empty());
    Ok(Batch {
        sources,
        incomplete,
    })
}

pub async fn query(endpoint: &str, query: &str, limit: usize) -> Result<Vec<Source>, String> {
    query_with(endpoint, query, limit, false, None, None).await
}
pub async fn query_with(
    endpoint: &str,
    query: &str,
    limit: usize,
    news: bool,
    moderation: Option<bool>,
    language: Option<&str>,
) -> Result<Vec<Source>, String> {
    let batch = query_batch(endpoint, query, limit, news, moderation, language, false).await?;
    if batch.sources.is_empty() && batch.incomplete {
        return Err(INCOMPLETE.into());
    }
    Ok(batch.sources)
}
pub async fn query_batch(
    endpoint: &str,
    query: &str,
    limit: usize,
    news: bool,
    moderation: Option<bool>,
    language: Option<&str>,
    pdf_mode: bool,
) -> Result<Batch, String> {
    query_batch_inner(
        endpoint, query, limit, news, moderation, language, pdf_mode, None,
    )
    .await
}
pub(crate) async fn query_batch_filtered(
    endpoint: &str,
    query: &str,
    limit: usize,
    news: bool,
    moderation: Option<bool>,
    language: Option<&str>,
    pdf_mode: bool,
    filter: &crate::search_options::SearchOptions,
) -> Result<Batch, String> {
    query_batch_inner(
        endpoint,
        query,
        limit,
        news,
        moderation,
        language,
        pdf_mode,
        Some(filter),
    )
    .await
}
async fn query_batch_inner(
    endpoint: &str,
    query: &str,
    limit: usize,
    news: bool,
    moderation: Option<bool>,
    language: Option<&str>,
    pdf_mode: bool,
    filter: Option<&crate::search_options::SearchOptions>,
) -> Result<Batch, String> {
    crate::metrics::global().increment(crate::metrics::Counter::SearchOperation);
    let timer = crate::metrics::Timer::new(
        crate::metrics::DurationMetric::Search,
        crate::metrics::Counter::SearchCancelled,
    );
    let result = tokio::time::timeout(
        Duration::from_secs(15),
        query_batch_operation(
            endpoint, query, limit, news, moderation, language, pdf_mode, filter,
        ),
    )
    .await
    .map_err(|_| "SearXNG search timed out. Try again later.".to_owned())
    .and_then(std::convert::identity);
    timer.complete();
    if result.is_err() {
        crate::metrics::global().increment(crate::metrics::Counter::SearchFailure);
    }
    result
}

async fn query_batch_operation(
    endpoint: &str,
    query: &str,
    limit: usize,
    news: bool,
    moderation: Option<bool>,
    language: Option<&str>,
    pdf_mode: bool,
    filter: Option<&crate::search_options::SearchOptions>,
) -> Result<Batch, String> {
    let mut url = Url::parse(endpoint).map_err(|_| "Invalid SearXNG endpoint")?;
    if !matches!(url.scheme(), "http" | "https")
        || !url.username().is_empty()
        || url.password().is_some()
        || url.fragment().is_some()
    {
        return Err("Invalid SearXNG endpoint".into());
    }
    if query.trim().is_empty() || query.chars().count() > 2000 {
        return Err("query must contain 1 to 2000 characters".into());
    }
    let remaining: Vec<(String, String)> = url
        .query_pairs()
        .filter(|(key, _)| {
            key != "q"
                && key != "format"
                && (!news || key != "categories")
                && (moderation.is_none() || key != "safesearch")
                && (language.is_none() || key != "language")
        })
        .map(|(key, value)| (key.into_owned(), value.into_owned()))
        .collect();
    url.set_query(None);
    url.query_pairs_mut()
        .extend_pairs(remaining)
        .append_pair("q", query.trim())
        .append_pair("format", "json");
    if news {
        url.query_pairs_mut().append_pair("categories", "news");
    }
    if let Some(value) = moderation {
        url.query_pairs_mut()
            .append_pair("safesearch", if value { "2" } else { "0" });
    }
    if let Some(language) = language {
        url.query_pairs_mut().append_pair("language", language);
    }
    let client = reqwest::Client::builder()
        .redirect(reqwest::redirect::Policy::none())
        .build()
        .map_err(|_| "SearXNG request failed. Check the endpoint and connection.")?;
    let mut attempt = 0;
    let response = loop {
        crate::coordination_config::search()
            .await
            .map_err(|error| error.to_string())?;
        crate::metrics::global().increment(crate::metrics::Counter::SearchAttempt);
        match client.get(url.clone()).send().await {
            Ok(response) => {
                let retry_header = response.headers().get(reqwest::header::RETRY_AFTER);
                let delay = match retry_header {
                    Some(value) => value.to_str().ok().and_then(|value| {
                        crate::fetch::retry_delay(response.status().as_u16(), attempt, Some(value))
                    }),
                    None => crate::fetch::retry_delay(response.status().as_u16(), attempt, None),
                };
                if let Some(delay) = delay {
                    drop(response);
                    tokio::time::sleep(delay).await;
                    attempt += 1;
                    continue;
                }
                break response;
            }
            Err(error) if attempt < 2 && crate::fetch::transient_connection(&error) => {
                tokio::time::sleep(Duration::from_millis(200u64 << attempt)).await;
                attempt += 1;
            }
            Err(_) => {
                return Err("SearXNG request failed. Check the endpoint and connection.".into());
            }
        }
    };
    let status = response.status();
    if !status.is_success() || status.as_u16() == 206 {
        let guidance = crate::fetch::retry_guidance(
            status.as_u16(),
            response
                .headers()
                .get(reqwest::header::RETRY_AFTER)
                .and_then(|v| v.to_str().ok()),
        );
        let status = status.as_u16();
        let partial = if status == 206 {
            " (partial response)"
        } else {
            ""
        };
        return Err(format!(
            "SearXNG returned HTTP {status}{partial}.{guidance}"
        ));
    }
    let mut body = Vec::new();
    let mut stream = response.bytes_stream();
    while let Some(chunk) = stream.next().await {
        let chunk = chunk.map_err(|_| "SearXNG: Could not read the response")?;
        if chunk.len() > 2 * 1024 * 1024 - body.len() {
            return Err("SearXNG: Response exceeds byte limit of 2097152".into());
        }
        body.extend_from_slice(&chunk);
    }
    let text = std::str::from_utf8(&body).map_err(|_| "SearXNG: Invalid UTF-8 response")?;
    let text = text.strip_prefix('\u{feff}').unwrap_or(text);
    let data: Value = serde_json::from_str(text).map_err(|_| "SearXNG: Invalid JSON response")?;
    if !data.is_object() {
        return Err("SearXNG: Invalid JSON response".into());
    }
    parse_batch_for(&data, limit, pdf_mode, true, filter)
}
