pub use crate::search_format::escape_separators;
#[derive(Default)]
pub struct ReadBudget {
    used: usize,
}
impl ReadBudget {
    pub fn new() -> Self {
        Self::default()
    }
    pub fn reserve(&mut self) -> bool {
        if self.used >= 30 {
            false
        } else {
            self.used += 1;
            true
        }
    }
}
use crate::search_format::{highlights, render};
// Search orchestration and bounded, scoped page enrichment.
use crate::{
    destination::DestinationError,
    fetch::PublicClient,
    page_budget::PageBudget,
    research::{self, Model},
    search::{self, Source},
    search_options::SearchOptions,
    tools,
};
use serde_json::{Value, json};
use std::{
    collections::{HashMap, HashSet},
    time::Duration,
};

pub fn merge_result(results: &mut Vec<Source>, mut source: Source) -> bool {
    if let Some(prior) = results.iter_mut().find(|prior| prior.url == source.url) {
        if prior.notice.is_some() && source.notice.is_none() {
            if !prior.title.is_empty() {
                source.title = prior.title.clone();
            }
            if source.author.is_empty() {
                source.author = prior.author.clone();
            }
            if source.published.is_empty() {
                source.published = prior.published.clone();
            }
            *prior = source;
        }
        return false;
    }
    results.push(source);
    true
}

fn focus<'a>(args: &'a Value, key: &str, fallback: &'a str) -> &'a str {
    args[key]
        .as_str()
        .map(str::trim)
        .filter(|s| !s.is_empty())
        .unwrap_or(fallback)
}
fn phrases(args: &Value, key: &str) -> Vec<String> {
    args[key]
        .as_array()
        .map(|a| {
            a.iter()
                .filter_map(Value::as_str)
                .map(|s| s.trim().to_lowercase())
                .collect()
        })
        .unwrap_or_default()
}
fn matches_text(text: &str, include: &[String], exclude: &[String]) -> bool {
    let text = text.to_lowercase();
    include.iter().all(|p| text.contains(p)) && exclude.iter().all(|p| !text.contains(p))
}
fn destination_rejected(error: &(dyn std::error::Error + 'static)) -> bool {
    let mut e = Some(error);
    while let Some(cause) = e {
        if cause.is::<DestinationError>() {
            return true;
        }
        e = cause.source()
    }
    false
}
fn hints(category: &str) -> &str {
    match category {
        "company" => "company official",
        "publication" => "research paper",
        "people" => "professional profile",
        "financial report" => "annual report",
        "personal site" => "personal homepage",
        "pdf" => "filetype:pdf",
        "github" => "site:github.com",
        _ => "",
    }
}
pub fn locale_for(region: &str) -> Result<String, String> {
    if region.len() != 2 || !region.bytes().all(|b| b.is_ascii_alphabetic()) {
        return Err("userLocation needs a two-letter country code".into());
    }
    let mut locale: icu_locale::Locale = format!("und-{}", region.to_ascii_uppercase())
        .parse()
        .map_err(|_| "userLocation needs a two-letter country code")?;
    icu_locale::LocaleExpander::new_common().maximize(&mut locale.id);
    Ok(match locale.id.region {
        Some(region) => format!("{}-{region}", locale.id.language),
        None => locale.id.language.to_string(),
    })
}
pub fn rank_subpages(
    mut links: Vec<String>,
    labels: &HashMap<String, String>,
    hints: &[String],
) -> Vec<String> {
    let mut seen_terms = HashSet::new();
    let tokens: Vec<String> = hints
        .iter()
        .flat_map(|h| h.split(|c: char| !c.is_alphanumeric()))
        .filter(|s| !s.is_empty())
        .map(str::to_lowercase)
        .filter(|term| seen_terms.insert(term.clone()))
        .collect();
    links.sort_by_cached_key(|url| {
        let parsed = url::Url::parse(url).ok();
        let relative = parsed
            .as_ref()
            .map(|u| format!("{}?{}", u.path(), u.query().unwrap_or("")))
            .unwrap_or_else(|| url.clone());
        let decoded = percent_encoding::percent_decode_str(&relative)
            .decode_utf8()
            .unwrap_or_else(|_| relative.as_str().into());
        let label = labels.get(url).map(String::as_str).unwrap_or("");
        let origin = parsed.as_ref().map(|u| u.origin().ascii_serialization());
        let label = origin
            .as_deref()
            .map_or_else(|| label.to_owned(), |origin| label.replace(origin, ""));
        let text = format!("{} {} {}", relative, decoded, label).to_lowercase();
        std::cmp::Reverse(
            tokens
                .iter()
                .filter(|token| text.contains(token.as_str()))
                .count(),
        )
    });
    links
}
pub fn linkedin_profile(path: &str) -> bool {
    static PROFILE: std::sync::OnceLock<regex::Regex> = std::sync::OnceLock::new();
    let pattern = PROFILE.get_or_init(|| {
        regex::Regex::new(r"(?i)^(?:/in/[^/]+(?:/[a-z]{2})?/?|/pub/[^/]+(?:/[a-f0-9]+){3}/?)$")
            .expect("valid regex")
    });
    !path.to_ascii_lowercase().starts_with("/pub/dir/") && pattern.is_match(path)
}
pub async fn execute(
    tool: &str,
    args: &Value,
    endpoint: &str,
    client: &PublicClient,
    model: Option<&Model>,
) -> Result<String, String> {
    let options = SearchOptions::parse(tool, args)?;
    let language = args
        .get("userLocation")
        .and_then(Value::as_str)
        .map(locale_for)
        .transpose()?;
    if args["enableSummary"] == true && model.is_none() {
        return Err("Set MODEL_URL for generated summaries".into());
    }
    let include = phrases(args, "includeText");
    let exclude = phrases(args, "excludeText");
    let timeout = Duration::from_millis(tools::number(
        args.get("livecrawlTimeout"),
        15000,
        30000,
        "livecrawlTimeout",
    )? as u64);
    let subpages = if args.get("subpages").is_some() {
        tools::number(args.get("subpages"), 1, 10, "subpages")?
    } else {
        0
    };
    let mut batches = Vec::new();
    let mut incomplete = false;
    for q in &options.queries {
        let hint = hints(&options.category);
        let q = if hint.is_empty() {
            q.clone()
        } else {
            format!("{q} {hint}")
        };
        let batch = search::query_batch_filtered(
            endpoint,
            &q,
            100,
            options.category == "news",
            args["moderation"].as_bool(),
            language.as_deref(),
            options.category == "pdf",
            &options,
        )
        .await?;
        incomplete |= batch.incomplete;
        batches.push(batch.sources);
    }
    let mut seen = HashMap::<String, usize>::new();
    let mut candidates = Vec::<Source>::new();
    for rank in 0..batches.iter().map(Vec::len).max().unwrap_or(0) {
        for batch in &batches {
            if let Some(source) = batch.get(rank) {
                let mut source = source.clone();
                if !options.allows(&source) && options.category == "pdf" {
                    if let Some(pdf) = source.pdf_url.clone() {
                        source.url = pdf;
                        source.pdf_alternative = true;
                    }
                }
                if options.allows(&source) {
                    if let Some(index) = seen.get(&source.url).copied() {
                        let prior = &mut candidates[index];
                        if prior.title.is_empty() {
                            prior.title = source.title;
                        }
                        if prior.text.is_empty() {
                            prior.text = source.text;
                        }
                        if prior.author.is_empty() {
                            prior.author = source.author;
                        }
                        if prior.published.is_empty() {
                            prior.published = source.published;
                        }
                    } else {
                        seen.insert(source.url.clone(), candidates.len());
                        candidates.push(source);
                    }
                }
            }
        }
    }
    let mut result = Vec::<Source>::new();
    let mut budget = ReadBudget::new();
    let mut children: HashMap<String, Result<Option<(String, String)>, String>> = HashMap::new();
    for mut source in candidates {
        if options.read_pages {
            if !budget.reserve() {
                break;
            }
            let page_budget = PageBudget::new(timeout);
            match page_budget
                .read(client.read_scoped(&source.url, timeout, &|url| options.allowed_host(url)))
                .await
            {
                Ok(document) => {
                    let origin = document.url.origin();
                    let page = page_budget.extract(document, subpages > 0).await;
                    match page {
                        Ok(page)
                            if tools::useful_text(&page.text)
                                && matches_text(&page.text, &include, &exclude) =>
                        {
                            if source.url != page.url {
                                source.pdf_alternative = false;
                            }
                            source.url = page.url.clone();
                            if !options.allows(&source) {
                                continue;
                            }
                            if result
                                .iter()
                                .any(|prior| prior.url == source.url && prior.notice.is_none())
                            {
                                continue;
                            }
                            if source.title.is_empty() {
                                source.title = page.title.clone();
                            }
                            if source.author.is_empty() {
                                source.author = page.author.unwrap_or_default();
                            }
                            if source.published.is_empty() {
                                source.published = page.published.unwrap_or_default();
                            }
                            let mut parts = Vec::new();
                            if args["enableHighlights"] == true {
                                let limit = tools::number(
                                    args.get("highlightsMaxCharacters"),
                                    1200,
                                    10000,
                                    "highlightsMaxCharacters",
                                )?;
                                let focus = focus(args, "highlightsQuery", &options.query);
                                let sentences = tools::number(
                                    args.get("highlightsNumSentences"),
                                    5,
                                    30,
                                    "highlightsNumSentences",
                                )?;
                                parts.push(highlights(&page.text, focus, limit, sentences));
                            }
                            if args["enableSummary"] == true {
                                let focus = focus(args, "summaryQuery", &options.query);
                                let evidence = crate::search_format::evidence_passages(
                                    &page.text,
                                    &[focus],
                                    12000,
                                );
                                if !tools::useful_text(&evidence) {
                                    continue;
                                }
                                let summary = research::complete(
                                    model.expect("model checked"),
                                    "Summarize the page in JSON as {\"text\":\"summary\"}.",
                                    &json!({"focus":focus,"text":evidence}),
                                )
                                .await?;
                                let text = summary["text"]
                                    .as_str()
                                    .filter(|v| !v.trim().is_empty())
                                    .ok_or("Invalid summary")?;
                                parts.push(tools::truncate_markdown(text, 2000, subpages > 0));
                            }
                            if (args["enableHighlights"] != true && args["enableSummary"] != true)
                                || args.get("textMaxCharacters").is_some()
                            {
                                parts.push(tools::truncate_markdown(
                                    &page.text,
                                    options.text_limit,
                                    subpages > 0,
                                ));
                            }
                            let mut fetched = HashSet::from([page.url.clone()]);
                            let targets = phrases(args, "subpageTarget");
                            let links = if targets.is_empty() {
                                page.links
                            } else {
                                rank_subpages(page.links, &page.link_labels, &targets)
                            };
                            let mut attempted = 0;
                            for link in links {
                                if attempted >= subpages {
                                    break;
                                }
                                if fetched.contains(&link) {
                                    continue;
                                }
                                attempted += 1;
                                let scoped = |url: &url::Url| url.origin() == origin;
                                let child = if let Some(cached) = children.get(&link) {
                                    cached.clone()
                                } else {
                                    if !budget.reserve() {
                                        break;
                                    }
                                    let child_budget = PageBudget::new(timeout);
                                    let child = match child_budget
                                        .read(client.read_scoped(&link, timeout, &scoped))
                                        .await
                                    {
                                        Ok(child) => {
                                            let page = child_budget.extract(child, false).await;
                                            match page {
                                                Ok(page)
                                                    if matches_text(
                                                        &page.text, &include, &exclude,
                                                    ) =>
                                                {
                                                    Ok(Some((
                                                        page.url,
                                                        tools::truncate_markdown(
                                                            &page.text,
                                                            options.text_limit,
                                                            true,
                                                        ),
                                                    )))
                                                }
                                                Ok(_) => Ok(None),
                                                Err(_) => Err("Could not read page".into()),
                                            }
                                        }
                                        Err(error) => {
                                            if let Some(message) =
                                                crate::coordination_config::failure(error.as_ref())
                                            {
                                                return Err(message);
                                            }
                                            Err("Could not read page".into())
                                        }
                                    };
                                    children.insert(link.clone(), child.clone());
                                    child
                                };
                                match child {
                                    Ok(Some((url, text))) if fetched.insert(url.clone()) => {
                                        parts.push(format!("Subpage: {url}\n{text}"))
                                    }
                                    Err(_) => parts
                                        .push("Subpage unavailable: Could not read page".into()),
                                    _ => {}
                                }
                            }
                            source.text = parts.join("\n");
                        }
                        _ => {
                            if !include.is_empty()
                                || !exclude.is_empty()
                                || args["enableSummary"] == true
                                || args.get("maxAgeHours").is_some()
                                || subpages > 0
                            {
                                continue;
                            }
                            source.notice = Some(
                                "[Search excerpt only. Page read failed: No readable text]".into(),
                            );
                        }
                    }
                }
                Err(error) => {
                    if let Some(message) = crate::coordination_config::failure(error.as_ref()) {
                        return Err(message);
                    }
                    if destination_rejected(error.as_ref())
                        || source.text.is_empty()
                        || !include.is_empty()
                        || !exclude.is_empty()
                        || args["enableSummary"] == true
                        || args.get("maxAgeHours").is_some()
                        || subpages > 0
                    {
                        continue;
                    }
                    let error = error.to_string();
                    let safe_status = error
                        .strip_prefix("HTTP ")
                        .and_then(|code| code.parse::<u16>().ok())
                        .filter(|code| (400..=599).contains(code))
                        .filter(|code| error == format!("HTTP {code}"));
                    source.notice = Some(if error == "Unsupported content type: application/pdf" {
                        "[Search excerpt only. Page read failed: Unsupported content type: application/pdf]".into()
                    } else if let Some(code) = safe_status {
                        format!("[Search excerpt only. Page read failed: HTTP {code}]")
                    } else {
                        "[Search excerpt only. Page read failed]".into()
                    });
                }
            }
        }
        if tool == "linkedin_search" {
            let url = url::Url::parse(&source.url).map_err(|_| "Invalid result URL")?;
            let path = url.path();
            if !linkedin_profile(path) {
                continue;
            }
        }
        if source.notice.is_some() {
            let show_text = (args["enableHighlights"] != true && args["enableSummary"] != true)
                || args.get("textMaxCharacters").is_some();
            source.text = if show_text {
                tools::truncate_markdown(&source.text, options.text_limit, false)
            } else {
                let limit = tools::number(
                    args.get("highlightsMaxCharacters"),
                    1200,
                    10000,
                    "highlightsMaxCharacters",
                )?;
                let count = tools::number(
                    args.get("highlightsNumSentences"),
                    5,
                    30,
                    "highlightsNumSentences",
                )?;
                highlights(
                    &source.text,
                    focus(args, "highlightsQuery", &options.query),
                    limit,
                    count,
                )
            };
        }
        if options.read_pages && !tools::useful_text(&source.text) {
            continue;
        }
        merge_result(&mut result, source);
        if result.len() >= options.count {
            break;
        }
    }
    for source in &mut result {
        if source.title.is_empty() {
            source.title = url::Url::parse(&source.url)
                .ok()
                .and_then(|u| u.host_str().map(str::to_owned))
                .unwrap_or_default();
        }
    }
    if result.is_empty() && incomplete {
        return Err(
            "No matching results and some SearXNG engines were unavailable. Try again later."
                .into(),
        );
    }
    render(&result, options.context_limit)
}

#[cfg(test)]
mod tests {
    #[test]
    fn blank_focus_uses_the_main_query() {
        let args = serde_json::json!({"highlightsQuery":"  ","summaryQuery":"\t"});
        assert_eq!(
            super::focus(&args, "highlightsQuery", "default topic"),
            "default topic"
        );
        assert_eq!(
            super::focus(&args, "summaryQuery", "default topic"),
            "default topic"
        );
    }
}
