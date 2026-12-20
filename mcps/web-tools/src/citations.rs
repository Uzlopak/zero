//! Validate visible citations and map them to declared source records.
use crate::search::Source;
use pulldown_cmark::{Event, Options, Parser, Tag, TagEnd};
use regex::Regex;
use serde_json::{Value, json};
use std::{collections::HashSet, sync::OnceLock};
fn add_id(id: usize, declared: &HashSet<usize>, found: &mut Vec<usize>) -> Result<(), String> {
    if !declared.contains(&id) {
        return Err("Unknown citation in report".into());
    }
    if !found.contains(&id) {
        found.push(id);
    }
    Ok(())
}
fn scan_prose(text: &str, declared: &HashSet<usize>, found: &mut Vec<usize>) -> Result<(), String> {
    static RE: OnceLock<Regex> = OnceLock::new();
    let re = RE.get_or_init(|| Regex::new(r"\[([\d\s,;–—-]+)\]").expect("valid regex"));
    for group in re.captures_iter(text) {
        let group = &group[1];
        if !group.chars().any(|c| c.is_ascii_digit()) {
            continue;
        }
        for part in group.split([',', ';']) {
            let mut range = part.trim().split(['-', '–', '—']);
            let first: usize = range
                .next()
                .unwrap_or("")
                .trim()
                .parse()
                .map_err(|_| "Malformed citation in report")?;
            let last: usize = match range.next() {
                Some(v) => v
                    .trim()
                    .parse()
                    .map_err(|_| "Malformed citation in report")?,
                None => first,
            };
            if range.next().is_some() || last < first || last > declared.len().saturating_add(10000)
            {
                return Err("Invalid citation range in report".into());
            }
            for id in first..=last {
                add_id(id, declared, found)?;
            }
        }
    }
    Ok(())
}

fn hidden_html_tags(raw: &str, hidden: &mut Vec<String>) -> bool {
    static TAGS: OnceLock<Regex> = OnceLock::new();
    let tags = TAGS.get_or_init(|| {
        Regex::new(r"(?i)<\s*(/?)\s*(code|kbd|samp|a|s|del|strike|pre)\b[^>]*>")
            .expect("valid regex")
    });
    let mut matched = false;
    for tag in tags.captures_iter(raw) {
        matched = true;
        let name = tag[2].to_ascii_lowercase();
        if &tag[1] == "/" {
            if hidden.last() == Some(&name) {
                hidden.pop();
            }
        } else if !tag[0].trim_end().ends_with("/>") {
            hidden.push(name);
        }
    }
    matched
}

pub fn grounding(text: &str, ids: &Value, sources: &[Source]) -> Result<Vec<Value>, String> {
    let ids = ids
        .as_array()
        .filter(|v| !v.is_empty())
        .ok_or("Missing or invalid source IDs")?;
    let mut declared = HashSet::new();
    for id in ids {
        let n = id
            .as_u64()
            .and_then(|n| usize::try_from(n).ok())
            .filter(|n| *n >= 1 && *n <= sources.len())
            .ok_or("Missing or invalid source IDs")?;
        declared.insert(n);
    }
    let mut prose = String::new();
    let mut found = Vec::new();
    let mut blocked = 0usize;
    let mut link: Option<(String, String)> = None;
    let mut hidden_html: Vec<String> = Vec::new();
    let mut options = Options::empty();
    options.insert(Options::ENABLE_STRIKETHROUGH | Options::ENABLE_TABLES);
    for (event, range) in Parser::new_ext(text, options).into_offset_iter() {
        match event {
            Event::Start(
                Tag::CodeBlock(_) | Tag::Image { .. } | Tag::Strikethrough | Tag::HtmlBlock,
            ) => {
                scan_prose(&prose, &declared, &mut found)?;
                prose.clear();
                blocked += 1;
            }
            Event::End(
                TagEnd::CodeBlock | TagEnd::Image | TagEnd::Strikethrough | TagEnd::HtmlBlock,
            ) => {
                blocked = blocked.saturating_sub(1);
                prose.push(' ');
            }
            Event::Start(Tag::Link { dest_url, .. }) if blocked == 0 && hidden_html.is_empty() => {
                scan_prose(&prose, &declared, &mut found)?;
                prose.clear();
                link = Some((String::new(), dest_url.to_string()));
            }
            Event::End(TagEnd::Link) if blocked == 0 && hidden_html.is_empty() => {
                if let Some((label, dest)) = link.take() {
                    if let Ok(id) = label.trim().parse::<usize>() {
                        add_id(id, &declared, &mut found)?;
                        let mut url = url::Url::parse(&dest)
                            .map_err(|_| "Numbered citation link does not match the source URL")?;
                        url.set_fragment(None);
                        if url.as_str() != sources[id - 1].url {
                            return Err(
                                "Numbered citation link does not match the source URL".into()
                            );
                        }
                    } else if label.chars().any(|c| c.is_ascii_digit())
                        && label.chars().all(|c| {
                            c.is_ascii_digit()
                                || c.is_whitespace()
                                || matches!(c, ',' | ';' | '-' | '–' | '—')
                        })
                    {
                        return Err("A citation link must identify one source".into());
                    }
                }
            }
            Event::InlineHtml(ref raw) if blocked == 0 => {
                if hidden_html_tags(raw, &mut hidden_html) {
                    prose.push('\0');
                }
            }
            Event::Html(ref raw) if !hidden_html.is_empty() => {
                hidden_html_tags(raw, &mut hidden_html);
            }
            Event::Text(content) if blocked == 0 && hidden_html.is_empty() => {
                if let Some((label, _)) = &mut link {
                    label.push_str(&content);
                } else if text[range.clone()].starts_with('\\')
                    || (range.start > 0 && text.as_bytes()[range.start - 1] == b'\\')
                {
                    prose.push(' ');
                } else {
                    prose.push_str(&content);
                }
            }
            Event::Code(_) | Event::InlineMath(_) | Event::DisplayMath(_) => {
                if let Some((label, _)) = &mut link {
                    label.push('\0');
                } else {
                    prose.push('\0');
                }
            }
            Event::End(
                TagEnd::Paragraph | TagEnd::Heading(_) | TagEnd::Item | TagEnd::TableCell,
            )
            | Event::SoftBreak
            | Event::HardBreak => {
                scan_prose(&prose, &declared, &mut found)?;
                prose.clear();
            }
            _ => {}
        }
    }
    scan_prose(&prose, &declared, &mut found)?;
    if found.is_empty() {
        return Err("Missing citation in report".into());
    }
    Ok(found
        .into_iter()
        .map(|id| json!({"id":id,"url":sources[id-1].url,"title":sources[id-1].title}))
        .collect())
}
