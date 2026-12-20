#[path = "extraction_worker.rs"]
pub mod worker;
// HTML cleanup, article extraction and Markdown rendering.
use crate::destination::public_url;
use dom_smoothie::{Readability, dom_query::Document};
use std::collections::HashMap;

fn metadata(value: &str) -> Option<String> {
    let normalized = value.split_whitespace().collect::<Vec<_>>().join(" ");
    if normalized.is_empty() || normalized == "N/A" {
        None
    } else {
        Some(crate::tools::truncate_markdown(&normalized, 512, false))
    }
}

#[derive(Debug, serde::Serialize, serde::Deserialize)]
pub struct Page {
    pub url: String,
    pub title: String,
    pub text: String,
    pub links: Vec<String>,
    pub link_labels: HashMap<String, String>,
    pub author: Option<String>,
    pub published: Option<String>,
}

pub fn extract(url: &str, content_type: &str, body: &str) -> Result<Page, String> {
    extract_mode(url, content_type, body, true)
}

pub(super) fn extract_mode(
    url: &str,
    content_type: &str,
    body: &str,
    collect_links: bool,
) -> Result<Page, String> {
    let page_url = public_url(url, None).map_err(|e| e.to_string())?.target;
    if !matches!(
        content_type,
        "text/plain" | "text/markdown" | "text/html" | "application/xhtml+xml"
    ) {
        return Err(format!("Unsupported content type: {content_type}"));
    }
    if body.trim().is_empty() {
        return Err("Page has no readable text".into());
    }
    if matches!(content_type, "text/plain" | "text/markdown") {
        let mut links = Vec::new();
        let mut link_labels = HashMap::new();
        if collect_links && content_type == "text/markdown" {
            let mut active: Option<(String, String)> = None;
            let mut blocked = 0usize;
            for event in
                pulldown_cmark::Parser::new_ext(body, pulldown_cmark::Options::ENABLE_STRIKETHROUGH)
            {
                use pulldown_cmark::{Event, Tag, TagEnd};
                match event {
                    Event::Start(Tag::Image { .. } | Tag::CodeBlock(_) | Tag::Strikethrough) => {
                        blocked += 1
                    }
                    Event::End(TagEnd::Image | TagEnd::CodeBlock | TagEnd::Strikethrough) => {
                        blocked = blocked.saturating_sub(1)
                    }
                    Event::Start(Tag::Link { dest_url, .. }) if blocked == 0 => {
                        active = Some((dest_url.to_string(), String::new()))
                    }
                    Event::Text(text) if blocked == 0 => {
                        if let Some((_, label)) = &mut active {
                            label.push_str(&text);
                        }
                    }
                    Event::End(TagEnd::Link) if blocked == 0 => {
                        if let Some((raw, label)) = active.take() {
                            if let Ok(link) = public_url(&raw, Some(&page_url)) {
                                let target = link.target.to_string();
                                if link.target.origin() == page_url.origin()
                                    && link.target != page_url
                                    && links.len() < 200
                                {
                                    if !links.contains(&target) {
                                        links.push(target.clone());
                                    }
                                    let label =
                                        label.split_whitespace().collect::<Vec<_>>().join(" ");
                                    if !label.is_empty() {
                                        link_labels
                                            .insert(target, label.chars().take(512).collect());
                                    }
                                }
                            }
                        }
                    }
                    _ => {}
                }
            }
        }
        return Ok(Page {
            url: page_url.to_string(),
            title: page_url.host_str().unwrap_or("").to_owned(),
            text: body.to_owned(),
            links,
            link_labels,
            author: None,
            published: None,
        });
    }
    let doc = Document::from(body);
    if doc.select("*").length() > 30000 {
        return Err("HTML element limit exceeded".into());
    }
    let base = doc
        .select_single("base[href]")
        .attr("href")
        .and_then(|s| page_url.join(&s).ok())
        .unwrap_or_else(|| page_url.clone());
    let title = doc.select_single("title").text().to_string();
    let author = doc
        .select_single("meta[name=author]")
        .attr("content")
        .map(|s| s.to_string());
    let published = doc
        .select_single("meta[property=\"article:published_time\"]")
        .attr("content")
        .map(|s| s.to_string());
    doc.select("script,style,noscript,iframe,object,embed,canvas,svg,form,nav,footer,template,[hidden],base").remove();
    for node in doc.select("[aria-hidden], [style]").nodes() {
        if node
            .attr("aria-hidden")
            .is_some_and(|s| s.eq_ignore_ascii_case("true"))
            || node.attr("style").is_some_and(|s| crate::style::hidden(&s))
        {
            node.remove_from_parent();
        }
    }
    if doc.select_single("body").nodes().is_empty() {
        return Err("No readable content. This page may require JavaScript.".into());
    }
    for node in doc.select("input[type=checkbox]").nodes() {
        if node
            .ancestors(None)
            .iter()
            .any(|a| matches!(a.node_name().as_deref(), Some("li" | "td" | "th")))
        {
            node.replace_with_html(if node.has_attr("checked") {
                "<span data-zero-task=checked>☑</span> "
            } else {
                "<span data-zero-task=unchecked>☐</span> "
            });
        }
    }
    for node in doc.select("table br").nodes() {
        if !node
            .ancestors(None)
            .iter()
            .any(|a| matches!(a.node_name().as_deref(), Some("pre" | "code")))
        {
            node.replace_with_html(" ");
        }
    }
    for pre in doc.select("pre").nodes() {
        let selection = dom_smoothie::dom_query::Selection::from(pre.clone());
        let classes = [
            selection
                .select_single("code")
                .attr("class")
                .map(|v| v.to_string()),
            pre.attr("class").map(|v| v.to_string()),
            pre.parent()
                .and_then(|p| p.attr("class"))
                .map(|v| v.to_string()),
        ];
        let language = classes
            .iter()
            .flatten()
            .flat_map(|value| value.split_whitespace())
            .find_map(|class| {
                ["language-", "lang-", "highlight-source-"]
                    .iter()
                    .find_map(|prefix| class.strip_prefix(prefix))
            })
            .filter(|value| {
                !value.is_empty()
                    && value.chars().all(|c| {
                        c.is_ascii_alphanumeric() || matches!(c, '_' | '+' | '#' | '.' | '-')
                    })
            });
        if let Some(language) = language {
            pre.set_attr("data-zero-language", language);
        }
        for br in selection.select("br").nodes() {
            br.replace_with_html("\n");
        }
    }
    let mut links = Vec::new();
    let mut link_labels: HashMap<String, String> = HashMap::new();
    for node in doc.select("a[href],img[src]").nodes() {
        let is_link = node.node_name().as_deref() == Some("a");
        let attr = if is_link { "href" } else { "src" };
        let raw = node.attr(attr).unwrap_or_default().to_string();
        if let Ok(link) = public_url(&raw, Some(&base)) {
            node.set_attr(attr, link.href.as_str());
            if collect_links
                && is_link
                && !node.ancestors(None).iter().any(|a| {
                    matches!(
                        a.node_name().as_deref(),
                        Some("pre" | "code" | "kbd" | "samp" | "del" | "s" | "strike")
                    )
                })
                && link.target.origin() == page_url.origin()
                && link.target != page_url
                && links.len() < 200
            {
                let target = link.target.to_string();
                if !links.contains(&target) {
                    links.push(target.clone());
                }
                let label = node.text().split_whitespace().collect::<Vec<_>>().join(" ");
                if !label.is_empty() {
                    let old = link_labels.get(&target).cloned().unwrap_or_default();
                    let combined = if old.is_empty() {
                        label
                    } else {
                        format!("{old}\n{label}")
                    };
                    link_labels.insert(target, combined.chars().take(512).collect::<String>());
                }
            }
        } else {
            node.remove_attr(attr);
        }
    }
    crate::lists::normalize(&doc);
    let normalized = if doc.select("table [rowspan], table [colspan]").length() > 0 {
        Some(crate::tables::normalize(&doc.html().to_string()))
    } else {
        None
    };
    let doc = match &normalized {
        Some(html) => Document::from(html.as_str()),
        None => doc,
    };
    drop(normalized);
    crate::tables::normalize_headers(&doc);
    for node in doc.select("[data-zero-heading]").nodes() {
        node.remove_attr("data-zero-heading");
    }
    let fallback = if doc.select_single("main,article").nodes().is_empty() {
        doc.select_single("body").html().to_string()
    } else {
        doc.select_single("main,article").html().to_string()
    };
    // Readability drops a title-like heading even when it is part of the article.
    // Protect the leading article heading while still letting selection discard it
    // with its surrounding content; restore only if it survives selection.
    let leading = doc
        .select_single("main,article")
        .select_single("h1,h2,h3,h4,h5,h6");
    if let Some(node) = leading.nodes().first() {
        if let Some(name) = node.node_name() {
            node.set_attr("data-zero-heading", &name);
            node.rename("p");
        }
    }
    let parsed = Readability::with_document(doc, Some(page_url.as_str()), None)
        .and_then(|mut reader| reader.parse())
        .ok();
    let (content, parsed_title, parsed_author, parsed_date) = match parsed {
        Some(article) => {
            drop(fallback);
            (
                article.content.to_string(),
                article.title,
                article.byline,
                article.published_time,
            )
        }
        None => (fallback, String::new(), None, None),
    };
    // Readability can synthesize src attributes from lazy-loading attributes
    // after the initial cleanup. Validate every emitted URL again.
    let content = {
        let extracted = Document::from(content.as_str());
        for node in extracted.select("p[data-zero-heading]").nodes() {
            if let Some(name) = node.attr("data-zero-heading") {
                if matches!(name.as_ref(), "h1" | "h2" | "h3" | "h4" | "h5" | "h6") {
                    node.rename(&name);
                }
                node.remove_attr("data-zero-heading");
            }
        }
        for node in extracted.select("a[href],img[src]").nodes() {
            let attr = if node.node_name().as_deref() == Some("a") {
                "href"
            } else {
                "src"
            };
            let raw = node.attr(attr).unwrap_or_default().to_string();
            match public_url(&raw, Some(&base)) {
                Ok(link) => node.set_attr(attr, link.href.as_str()),
                Err(_) => node.remove_attr(attr),
            }
        }
        crate::tables::normalize_headers(&extracted);
        extracted.select_single("body").inner_html().to_string()
    };
    let markdown = crate::markdown_convert::convert(&content)?;
    if markdown.trim().is_empty() {
        return Err("No readable content. This page may require JavaScript.".into());
    }
    Ok(Page {
        url: page_url.to_string(),
        title: metadata(&parsed_title)
            .or_else(|| metadata(&title))
            .unwrap_or_else(|| page_url.host_str().unwrap_or("").to_owned()),
        text: crate::markdown::preserve_entities(&crate::markdown::format_nested_lists(
            &crate::markdown::format_tables(markdown.trim()),
        )),
        links,
        link_labels,
        author: parsed_author
            .as_deref()
            .and_then(metadata)
            .or_else(|| author.as_deref().and_then(metadata)),
        published: parsed_date
            .as_deref()
            .and_then(metadata)
            .or_else(|| published.as_deref().and_then(metadata)),
    })
}

/// HTML parsing can be CPU intensive. Keep it off the MCP runtime and allow
/// only one extraction worker at a time, including after caller cancellation.
pub async fn extract_async(
    url: String,
    content_type: String,
    body: String,
) -> Result<Page, String> {
    extract_async_mode(url, content_type, body, true).await
}

pub(crate) async fn extract_async_mode(
    url: String,
    content_type: String,
    body: String,
    collect_links: bool,
) -> Result<Page, String> {
    extract_worker(move || extract_mode(&url, &content_type, &body, collect_links)).await
}

pub(crate) async fn extract_document_async_mode(
    doc: crate::fetch::Document,
    collect_links: bool,
) -> Result<Page, String> {
    if worker::enabled() {
        return worker::extract(doc, collect_links).await;
    }
    extract_worker(move || {
        let mime = doc
            .content_type
            .split(';')
            .next()
            .unwrap_or("")
            .trim()
            .to_ascii_lowercase();
        let body = crate::decoding::decode(&doc.bytes, &doc.content_type);
        extract_mode(doc.url.as_str(), &mime, &body, collect_links)
    })
    .await
}

async fn extract_worker(
    work: impl FnOnce() -> Result<Page, String> + Send + 'static,
) -> Result<Page, String> {
    static LIMIT: std::sync::OnceLock<std::sync::Arc<tokio::sync::Semaphore>> =
        std::sync::OnceLock::new();
    let queue_timer = crate::metrics::Timer::new(
        crate::metrics::DurationMetric::ExtractionQueue,
        crate::metrics::Counter::ExtractionQueueCancelled,
    );
    let permit = LIMIT
        .get_or_init(|| std::sync::Arc::new(tokio::sync::Semaphore::new(1)))
        .clone()
        .acquire_owned()
        .await
        .map_err(|_| "Extraction unavailable")?;
    queue_timer.complete();
    crate::metrics::global().increment(crate::metrics::Counter::ExtractionStarted);
    tokio::task::spawn_blocking(move || {
        let _permit = permit;
        work()
    })
    .await
    .map_err(|_| "Extraction failed".to_owned())?
}

#[cfg(test)]
mod link_tests {
    use super::*;

    #[test]
    fn cancelled_extraction_keeps_worker_slot_until_blocking_work_finishes() {
        const CHILD: &str = "ZERO_EXTRACTION_ISOLATED_CHILD";
        if std::env::var_os(CHILD).is_none() {
            let output = std::process::Command::new(std::env::current_exe().unwrap())
                .args([
                    "--exact",
                    "extraction::link_tests::cancelled_extraction_keeps_worker_slot_until_blocking_work_finishes",
                    "--nocapture",
                ])
                .env(CHILD, "1")
                .output()
                .unwrap();
            assert!(
                output.status.success(),
                "{}\n{}",
                String::from_utf8_lossy(&output.stdout),
                String::from_utf8_lossy(&output.stderr)
            );
            return;
        }

        crate::metrics::configure(true).unwrap();
        let runtime = tokio::runtime::Builder::new_current_thread()
            .enable_all()
            .build()
            .unwrap();
        runtime.block_on(async {
            use std::time::Duration;
            let (started_tx, started_rx) = tokio::sync::oneshot::channel();
            let (release_tx, release_rx) = std::sync::mpsc::channel();
            let running = tokio::spawn(extract_worker(move || {
                let _ = started_tx.send(());
                let _ = release_rx.recv();
                extract("https://docs.test/", "text/plain", "first")
            }));
            tokio::time::timeout(Duration::from_secs(5), started_rx)
                .await
                .unwrap()
                .unwrap();
            running.abort();
            assert!(running.await.unwrap_err().is_cancelled());

            let doc = || crate::fetch::Document {
                url: "https://docs.test/".parse().unwrap(),
                content_type: "text/plain".into(),
                bytes: b"later".to_vec(),
            };
            let budget = crate::page_budget::PageBudget::new(Duration::from_millis(150));
            let (queued, timer) = tokio::join!(budget.extract(doc(), false), async {
                tokio::time::timeout(
                    Duration::from_secs(1),
                    tokio::time::sleep(Duration::from_millis(10)),
                )
                .await
            });
            assert!(timer.is_ok(), "blocking worker stalled runtime timer");
            assert_eq!(queued.unwrap_err(), "Page operation timed out");
            let snapshot = crate::metrics::global().snapshot();
            assert_eq!(
                snapshot.counters[crate::metrics::Counter::ExtractionTimeout as usize],
                1
            );
            assert_eq!(
                snapshot.counters[crate::metrics::Counter::ExtractionQueueCancelled as usize],
                1
            );
            assert_eq!(
                snapshot.counters[crate::metrics::Counter::PageFailure as usize],
                1
            );
            assert_eq!(
                snapshot.counters[crate::metrics::Counter::PageCancelled as usize],
                0
            );
            assert_eq!(
                snapshot.durations[crate::metrics::DurationMetric::Page as usize]
                    .iter()
                    .sum::<u64>(),
                1
            );
            assert_eq!(
                crate::metrics::global().snapshot().counters
                    [crate::metrics::Counter::ExtractionStarted as usize],
                1,
                "queued extraction must not start"
            );

            release_tx.send(()).unwrap();
            let completed_budget = crate::page_budget::PageBudget::new(Duration::from_secs(5));
            let page = completed_budget.extract(doc(), false).await.unwrap();
            assert_eq!(page.text, "later");
            let before_drop = crate::metrics::global().snapshot().durations
                [crate::metrics::DurationMetric::Page as usize];
            assert_eq!(before_drop.iter().sum::<u64>(), 2);
            tokio::time::sleep(Duration::from_millis(10)).await;
            drop(completed_budget);
            assert_eq!(
                crate::metrics::global().snapshot().durations
                    [crate::metrics::DurationMetric::Page as usize],
                before_drop
            );
            assert_eq!(
                crate::metrics::global().snapshot().counters
                    [crate::metrics::Counter::ExtractionStarted as usize],
                2
            );
        });
    }

    #[tokio::test]
    async fn document_extraction_decodes_charset_and_normalizes_mime() {
        let doc = crate::fetch::Document {
            url: "https://docs.test/guide".parse().unwrap(),
            content_type: "TEXT/PLAIN; charset=windows-1252".into(),
            bytes: b"caf\xe9".to_vec(),
        };
        let page = extract_document_async_mode(doc, false).await.unwrap();
        assert_eq!(page.text, "caf\u{e9}");
    }

    #[test]
    fn optional_link_discovery_preserves_page_content_and_metadata() {
        for (mime, body) in [
            ("text/markdown", "[One](/one) [Two](/two)"),
            (
                "text/html",
                "<title>Guide</title><main><p>Article <a href='/one'>One</a> <a href='/two'>Two</a></p></main>",
            ),
        ] {
            let with = extract_mode("https://docs.test/guide", mime, body, true).unwrap();
            let without = extract_mode("https://docs.test/guide", mime, body, false).unwrap();
            assert_eq!(with.text, without.text);
            assert_eq!(with.title, without.title);
            assert_eq!(with.author, without.author);
            assert!(!with.links.is_empty(), "{mime}");
            assert!(without.links.is_empty(), "{mime}");
            assert!(without.link_labels.is_empty(), "{mime}");
        }
    }
}
