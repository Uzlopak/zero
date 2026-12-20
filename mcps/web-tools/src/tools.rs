use crate::{
    destination::public_url, fetch::PublicClient, page_budget::PageBudget, search::Source,
};
use futures_util::{
    future::{BoxFuture, FutureExt, Shared},
    stream::{self, StreamExt},
};
use serde_json::Value;
use std::collections::HashMap;
use std::time::Duration;

pub(crate) fn useful_text(value: &str) -> bool {
    let value = value.trim();
    !value.is_empty() && value != "N/A" && value != "…"
}

pub fn number(
    value: Option<&Value>,
    default: usize,
    maximum: usize,
    name: &str,
) -> Result<usize, String> {
    let Some(value) = value else {
        return Ok(default);
    };
    let n = value
        .as_f64()
        .filter(|n| n.is_finite() && n.fract() == 0. && *n >= 1. && *n <= maximum as f64)
        .ok_or_else(|| format!("{name} must be an integer from 1 to {maximum}"))?;
    Ok(n as usize)
}

fn trim_cut_address(text: &str, mut excerpt: String, end: usize) -> String {
    let tail = &text[end..];
    if tail.is_empty()
        || tail.starts_with(|c: char| c.is_whitespace() || matches!(c, '<' | '>' | '"' | '`'))
    {
        return excerpt;
    }
    let mut start = excerpt
        .rfind(|c: char| c.is_whitespace() || matches!(c, '<' | '>' | '"' | '`'))
        .map_or(0, |i| i + excerpt[i..].chars().next().unwrap().len_utf8());
    let link = excerpt.rfind("](");
    if let Some(position) = link.filter(|position| *position >= start) {
        start = position + 2;
    }
    let lower = excerpt[start..].to_ascii_lowercase();
    let address = ["https://", "http://", "www."]
        .iter()
        .filter_map(|needle| lower.find(needle))
        .min();
    let Some(address) = address else {
        return excerpt;
    };
    start += address;
    if link.is_some_and(|position| start == position + 2) {
        let mut depth = 1usize;
        let mut escaped = false;
        for ch in excerpt[start..].chars() {
            if escaped {
                escaped = false;
                continue;
            }
            match ch {
                '\\' => escaped = true,
                '(' => depth += 1,
                ')' => {
                    depth -= 1;
                    if depth == 0 {
                        return excerpt;
                    }
                }
                _ => {}
            }
        }
        start -= 1;
    } else if start > 0 && excerpt.as_bytes()[start - 1] == b'<' {
        start -= 1;
    } else {
        let punctuation = tail
            .bytes()
            .take_while(|b| matches!(b, b'.' | b',' | b'!' | b'?' | b':' | b';'))
            .count();
        if punctuation > 0
            && tail[punctuation..]
                .chars()
                .next()
                .is_none_or(char::is_whitespace)
        {
            return excerpt;
        }
    }
    excerpt.truncate(start);
    excerpt.push('…');
    excerpt
}

pub fn truncate_markdown(text: &str, limit: usize, followed: bool) -> String {
    let end = text
        .char_indices()
        .nth(limit)
        .map(|(i, _)| i)
        .unwrap_or(text.len());
    let mut result = text[..end].to_owned();
    if end == text.len() && !followed {
        return result;
    }
    let mut open: Option<(usize, usize, String)> = None;
    let mut offset = 0;
    for line in result.split_inclusive('\n') {
        let trimmed = line.trim_start_matches(' ');
        if line.len() - trimmed.len() <= 3 {
            let character = trimmed.chars().next();
            if matches!(character, Some('`' | '~')) {
                let c = character.unwrap();
                let width = trimmed.chars().take_while(|x| *x == c).count();
                if width >= 3 {
                    if let Some((_, _, marker)) = &open {
                        if marker.chars().next() == Some(c)
                            && width >= marker.len()
                            && trimmed[width..].trim().is_empty()
                        {
                            open = None;
                        }
                    } else if c != '`' || !trimmed[width..].contains('`') {
                        open = Some((
                            offset,
                            offset + line.trim_end_matches(['\r', '\n']).len(),
                            c.to_string().repeat(width),
                        ));
                    }
                }
            }
        }
        offset += line.len();
    }
    if let Some((start, opening_end, marker)) = open {
        if limit <= marker.len() + 1 {
            return "…".into();
        }
        let count = limit - marker.len() - 1;
        let cut = result
            .char_indices()
            .nth(count)
            .map(|(i, _)| i)
            .unwrap_or(result.len());
        if cut <= opening_end.saturating_add(1) {
            return if start == 0 {
                "…".into()
            } else {
                result[..start].to_owned()
            };
        }
        result.truncate(cut);
        return format!("{}\n{marker}", result.trim_end_matches(['\n', '\r']));
    }
    trim_cut_address(text, result, end)
}

pub async fn share_and_run<'a, F>(keys: &[String], load: F) -> Vec<Result<String, String>>
where
    F: Fn(String) -> BoxFuture<'a, Result<String, String>>,
{
    let mut pending: HashMap<String, Shared<BoxFuture<'a, Result<String, String>>>> =
        HashMap::new();
    let tasks = keys
        .iter()
        .map(|key| {
            pending
                .entry(key.clone())
                .or_insert_with(|| load(key.clone()).shared())
                .clone()
        })
        .collect::<Vec<_>>();
    stream::iter(tasks).buffered(3).collect().await
}
async fn render_page(
    client: &PublicClient,
    raw: &str,
    limit: usize,
    followed: bool,
) -> Result<String, String> {
    let budget = PageBudget::new(Duration::from_secs(15));
    let link = public_url(raw, None).map_err(|e| {
        budget.fail();
        e.to_string()
    })?;
    let doc = budget
        .read(client.read(link.target.as_str()))
        .await
        .map_err(|e| e.to_string())?;
    let page = budget.extract(doc, false).await?;
    let mut lines = vec![format!("# {}", page.title), format!("URL: {}", page.url)];
    if let Some(published) = page.published {
        lines.push(format!("Published: {published}"));
    }
    if let Some(author) = page.author {
        lines.push(format!("Author: {author}"));
    }
    lines.push(String::new());
    lines.push(truncate_markdown(&page.text, limit, followed));
    Ok(lines.join("\n"))
}
pub async fn fetch_pages(client: &PublicClient, args: &Value) -> Result<(String, bool), String> {
    let urls = args
        .get("urls")
        .and_then(Value::as_array)
        .ok_or("urls must be an array")?;
    if urls.is_empty() || urls.len() > 10 {
        return Err("urls.length must be an integer from 1 to 10".into());
    }
    let limit = number(args.get("maxCharacters"), 3000, 50000, "maxCharacters")?;
    if limit * urls.len() > 100000 {
        return Err("Batch exceeds 100000 characters".into());
    }
    let keys = urls
        .iter()
        .map(|entry| {
            entry.as_str().ok_or("URL must be a string").map(|raw| {
                public_url(raw, None)
                    .map(|link| link.target.to_string())
                    .unwrap_or_else(|_| raw.to_owned())
            })
        })
        .collect::<Result<Vec<_>, _>>()?;
    let results = share_and_run(&keys, |key| {
        async move { render_page(client, &key, limit, urls.len() > 1).await }.boxed()
    })
    .await;
    let mut pages = Vec::new();
    let mut success = false;
    for (i, result) in results.into_iter().enumerate() {
        match result {
            Ok(text) => {
                success = true;
                pages.push(text);
            }
            Err(error) => pages.push(format!("Error fetching URL {}: {error}", i + 1)),
        }
    }
    Ok((pages.join("\n\n"), !success))
}

pub fn search_cards(sources: &[Source]) -> String {
    if sources.is_empty() {
        return "No search results found.".into();
    }
    sources
        .iter()
        .map(|s| {
            format!(
                "Title: {}\nURL: {}\nPublished: {}\nAuthor: {}\nHighlights:\n\n{}",
                s.title,
                s.url,
                if s.published.is_empty() {
                    "N/A"
                } else {
                    &s.published
                },
                if s.author.is_empty() {
                    "N/A"
                } else {
                    &s.author
                },
                s.text
            )
        })
        .collect::<Vec<_>>()
        .join("\n\n---\n\n")
}
