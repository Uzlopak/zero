//! Bounded ranking and clipping of prose and fenced examples.
use crate::tools;
use pulldown_cmark::{Event, Parser, Tag};
use regex::{Regex, RegexBuilder};
use std::cell::OnceCell;

fn terms(groups: &[&str], interleave: bool) -> Vec<String> {
    let groups: Vec<Vec<String>> = groups
        .iter()
        .map(|g| {
            g.split_whitespace()
                .take(20)
                .map(str::to_lowercase)
                .collect()
        })
        .collect();
    let mut result = Vec::new();
    for i in 0..20 {
        for group in &groups {
            if let Some(term) = group.get(i) {
                if !result.contains(term) {
                    result.push(term.clone());
                }
                if result.len() == 20 {
                    return result;
                }
            }
        }
        if !interleave && groups.len() == 1 && i + 1 >= groups[0].len() {
            break;
        }
    }
    result
}
fn score(text: &str, terms: &[String]) -> usize {
    let lower = text.to_lowercase();
    terms
        .iter()
        .filter(|term| lower.contains(term.as_str()))
        .count()
}
fn sentences(text: &str, emit: impl FnMut(&str) -> bool) -> bool {
    sentences_bounded(text, usize::MAX, emit)
}
fn sentences_bounded(text: &str, budget: usize, mut emit: impl FnMut(&str) -> bool) -> bool {
    let mut start = 0;
    let mut previous = None;
    let mut whitespace = false;
    for (index, ch) in text.char_indices() {
        if index >= budget {
            return false;
        }
        let split = ch == '\r'
            || ch == '\n'
            || (ch.is_whitespace() && (whitespace || matches!(previous, Some('.' | '!' | '?'))));
        if split {
            if !whitespace {
                let part = text[start..index].trim();
                if !part.is_empty() {
                    if !emit(part) {
                        return false;
                    }
                }
            }
            start = index + ch.len_utf8();
            whitespace = true;
        } else {
            whitespace = false;
        }
        previous = Some(ch);
    }
    let part = text[start..].trim();
    if !part.is_empty() {
        if !emit(part) {
            return false;
        }
    }
    true
}
// Only skip the Markdown parser after enough perfect prose matches appear
// before any possible fence. Bound speculative work when matches are scarce.
fn early_perfect(
    text: &str,
    terms: &[String],
    count: usize,
    mut observe: impl FnMut(&str),
) -> Option<Vec<String>> {
    if terms.is_empty() || count == 0 {
        return None;
    }
    let mut matched = Vec::new();
    let mut marker = false;
    sentences_bounded(text, 64 * 1024, |item| {
        if item.contains(['`', '~']) {
            marker = true;
            return false;
        }
        observe(item);
        if score(item, terms) == terms.len() {
            matched.push(item.to_owned());
        }
        matched.len() < count
    });
    if !marker && matched.len() == count {
        Some(matched)
    } else {
        None
    }
}
fn clip(text: &str, limit: usize) -> String {
    tools::truncate_markdown(text, limit, false)
}
fn focused_line(
    text: &str,
    terms: &[String],
    patterns: &[OnceCell<Option<Regex>>],
    limit: usize,
) -> String {
    let prefix = clip(text, limit);
    if text.chars().count() <= limit || limit == 0 {
        return prefix;
    }
    for (term, cached) in terms.iter().zip(patterns) {
        if term.chars().count() > limit {
            continue;
        }
        let Some(pattern) = cached
            .get_or_init(|| {
                RegexBuilder::new(&regex::escape(term))
                    .case_insensitive(true)
                    .build()
                    .ok()
            })
            .as_ref()
        else {
            continue;
        };
        let Some(found) = pattern.find(text) else {
            continue;
        };
        if found.end() <= prefix.len() {
            return prefix;
        }
        let width = text[found.start()..found.end()].chars().count();
        let spare = limit.saturating_sub(width);
        if spare == 0 {
            return clip(&text[found.start()..], limit);
        }
        let left = (spare - 1) / 2;
        let start = text[..found.start()]
            .char_indices()
            .rev()
            .nth(left.saturating_sub(1))
            .map(|(i, _)| i)
            .unwrap_or(0);
        let start = if left == 0 { found.start() } else { start };
        let excerpt = clip(&text[start..], limit - 1);
        if excerpt.len() >= found.end() - start {
            return format!("…{excerpt}");
        }
        let suffix = &text[found.start()..];
        if suffix.chars().count() > limit - 1 {
            return clip(suffix, width);
        }
        let count = text.chars().count();
        let tail = text
            .chars()
            .skip(count.saturating_sub(limit - 1))
            .collect::<String>();
        return format!("…{tail}");
    }
    prefix
}
fn candidates(
    text: &str,
    terms: &[String],
    patterns: &[OnceCell<Option<Regex>>],
    limit: usize,
    mut emit: impl FnMut(&str) -> bool,
) {
    let mut start = 0;
    for (event, range) in Parser::new(text).into_offset_iter() {
        if !matches!(event, Event::Start(Tag::CodeBlock(_))) || range.start < start {
            continue;
        }
        let block = &text[range.clone()];
        let Some(open) = block.lines().next() else {
            continue;
        };
        let stripped = open.trim_start_matches(' ');
        let marker = stripped.chars().next().unwrap_or('\0');
        let width = stripped.chars().take_while(|c| *c == marker).count();
        if open.len() - stripped.len() > 3 || width < 3 || !matches!(marker, '`' | '~') {
            continue;
        }
        if !sentences(&text[start..range.start], &mut emit) {
            return;
        }
        start = range.end;
        let fence = marker.to_string().repeat(width);
        let rest = block.lines().skip(1);
        let closed = rest.clone().last().is_some_and(|line| {
            let line = line.trim();
            line.chars().take_while(|c| *c == marker).count() >= width
                && line.chars().all(|c| c == marker)
        });
        if block.chars().count() <= limit {
            let mut item = block.trim_end_matches(['\r', '\n']).to_owned();
            if !closed {
                item.push('\n');
                item.push_str(&fence);
            }
            if !emit(&item) {
                return;
            }
        } else {
            let mut best = None;
            for line in rest.filter(|s| !s.trim().is_empty()) {
                if closed && line.trim().chars().all(|c| c == marker) && line.trim().len() >= width
                {
                    continue;
                }
                let n = score(line, terms);
                if best.as_ref().is_none_or(|(_, prior)| n > *prior) {
                    best = Some((line, n));
                }
            }
            if let Some((line, _)) = best {
                let overhead = open.chars().count() + fence.len() + 2;
                if overhead >= limit {
                    if !emit("…") {
                        return;
                    }
                } else {
                    if !emit(&format!(
                        "{open}\n{}\n{fence}",
                        focused_line(line, terms, patterns, limit - overhead)
                    )) {
                        return;
                    }
                }
            }
        }
    }
    let _ = sentences(&text[start..], emit);
}
fn ranked(text: &str, terms: &[String], limit: usize, count: usize) -> String {
    let patterns: Vec<OnceCell<Option<Regex>>> =
        (0..terms.len()).map(|_| OnceCell::new()).collect();
    let items = early_perfect(text, terms, count, |_| {}).unwrap_or_else(|| {
        let mut buckets = vec![Vec::new(); terms.len() + 1];
        candidates(text, terms, &patterns, limit, |item| {
            let bucket = &mut buckets[score(item, terms)];
            if bucket.len() < count {
                bucket.push(item.to_owned());
            }
            buckets[terms.len()].len() < count
        });
        buckets.into_iter().rev().flatten().take(count).collect()
    });
    let mut output = String::new();
    let mut previous_code = false;
    for item in items {
        let code = item.contains(['\n', '\r']);
        if !output.is_empty() {
            output.push(if previous_code || code { '\n' } else { ' ' });
        }
        output.push_str(&if code {
            item
        } else {
            focused_line(&item, terms, &patterns, limit)
        });
        previous_code = code;
    }
    tools::truncate_markdown(&output, limit, true)
}
pub(crate) fn highlights(text: &str, focus: &str, limit: usize, count: usize) -> String {
    ranked(text, &terms(&[focus], false), limit, count)
}
pub(crate) fn evidence_passages(text: &str, queries: &[&str], limit: usize) -> String {
    if text.chars().count() <= limit {
        return text.to_owned();
    }
    let trimmed = text.trim().trim_start_matches('<');
    if (["http://", "https://", "www."].iter().any(|prefix| {
        trimmed
            .get(..prefix.len())
            .is_some_and(|value| value.eq_ignore_ascii_case(prefix))
    })) && !trimmed.chars().any(char::is_whitespace)
    {
        return String::new();
    }
    let terms = terms(queries, true);
    let lower = text.to_lowercase();
    if !terms.iter().any(|term| lower.contains(term)) {
        return tools::truncate_markdown(text, limit, true);
    }
    drop(lower);
    ranked(text, &terms, limit, 30)
}

#[cfg(test)]
mod early_tests {
    use super::*;

    #[test]
    fn perfect_matches_stop_before_later_candidates() {
        let text = "unrelated\nFirst match\nSecond match\nLater match";
        let terms = terms(&["match MATCH"], false);
        let result = early_perfect(text, &terms, 2, |candidate| {
            assert_ne!(candidate, "Later match", "later input must not be consumed");
        })
        .unwrap();
        assert_eq!(result, ["First match", "Second match"]);
        assert_eq!(ranked(text, &terms, 100, 2), "First match Second match");
    }

    #[test]
    fn possible_fences_and_scan_budget_use_the_markdown_path() {
        let terms = terms(&["match"], false);
        for text in [
            "```text\nmatch\n```\nmatch",
            "~~~text\nmatch\n~~~\nmatch",
            "`match`\nmatch",
        ] {
            assert!(early_perfect(text, &terms, 2, |_| {}).is_none(), "{text}");
        }
        let text = format!("{}\nmatch\nmatch", "x".repeat(70_000));
        assert!(early_perfect(&text, &terms, 2, |_| {}).is_none());
        assert!(early_perfect("match", &terms, 0, |_| {}).is_none());
    }
}
