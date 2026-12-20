//! Render bounded excerpts and prevent page text from forging card boundaries.
pub(crate) use crate::passages::{evidence_passages, highlights};
use crate::{search::Source, tools};
pub fn escape_separators(text: &str) -> String {
    let mut output = String::new();
    let mut fence: Option<(char, usize)> = None;
    for line in text.split_inclusive('\n') {
        let body = line
            .strip_suffix('\n')
            .unwrap_or(line)
            .strip_suffix('\r')
            .unwrap_or_else(|| line.strip_suffix('\n').unwrap_or(line));
        let trimmed = body.trim_start_matches(' ');
        let indent = body.len() - trimmed.len();
        if indent <= 3 {
            if let Some(marker) = trimmed.chars().next().filter(|c| matches!(c, '`' | '~')) {
                let width = trimmed.chars().take_while(|c| *c == marker).count();
                if width >= 3 {
                    match fence {
                        Some((open, n))
                            if marker == open
                                && width >= n
                                && trimmed[width..].trim().is_empty() =>
                        {
                            fence = None
                        }
                        None if marker != '`' || !trimmed[width..].contains('`') => {
                            fence = Some((marker, width))
                        }
                        _ => {}
                    }
                }
            }
        }
        if fence.is_none() && body.trim() == "---" {
            output.push('—');
            if line.ends_with("\r\n") {
                output.push_str("\r\n");
            } else if line.ends_with('\n') {
                output.push('\n');
            }
        } else {
            output.push_str(line);
        }
    }
    output
}
pub(crate) fn render(sources: &[Source], limit: usize) -> Result<String, String> {
    if sources.is_empty() {
        return Ok(tools::truncate_markdown(
            "No search results found.",
            limit,
            false,
        ));
    }
    let mut output = String::new();
    let mut remaining = limit;
    for s in sources {
        let prefix = if output.is_empty() { "" } else { "\n\n---\n\n" };
        let header = format!(
            "{prefix}Title: {}\nURL: {}\nPublished: {}\nAuthor: {}\nHighlights:\n\n",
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
            }
        );
        let width = header.chars().count();
        if width > remaining {
            if output.is_empty() {
                return Err(format!(
                    "contextMaxCharacters needs at least {width} for the first result"
                ));
            }
            break;
        }
        output.push_str(&header);
        remaining -= width;
        let mut notice = s
            .notice
            .as_ref()
            .map(|s| format!("\n{s}"))
            .unwrap_or_default();
        if notice.chars().count() >= remaining
            && s.notice
                .as_deref()
                .is_some_and(|s| s.starts_with("[Search excerpt only"))
        {
            notice = "\n[Search excerpt only]".into();
        }
        if notice.chars().count() >= remaining {
            break;
        }
        remaining -= notice.chars().count();
        let safe_text = escape_separators(&s.text);
        let body = tools::truncate_markdown(&safe_text, remaining, true);
        remaining = remaining.saturating_sub(body.chars().count());
        output.push_str(&body);
        output.push_str(&notice);
        if remaining == 0 || body.chars().count() < safe_text.chars().count() {
            break;
        }
    }
    Ok(output)
}

#[cfg(test)]
mod tests {
    #[test]
    fn highlights_keep_the_best_code_line_inside_a_closed_fence() {
        let text = format!(
            "Intro.\n\n```rust\n{}\nlet target = 42;\n{}\n```\n",
            "let a = 0;\n".repeat(30),
            "let z = 0;\n".repeat(30)
        );
        let excerpt = super::highlights(&text, "target", 80, 30);
        assert!(excerpt.contains("let target = 42;"), "{excerpt}");
        assert!(excerpt.contains("```rust"), "{excerpt}");
        assert_eq!(excerpt.matches("```").count(), 2, "{excerpt}");
    }
}

#[cfg(test)]
mod evidence_tests {
    #[test]
    fn research_preserves_short_sources_and_selects_relevant_late_passages() {
        assert_eq!(
            super::evidence_passages("Short **whole** page.", &["topic"], 100),
            "Short **whole** page."
        );
        let text = format!(
            "{}\nThe unique target finding is here.",
            "Filler sentence. ".repeat(100)
        );
        let excerpt = super::evidence_passages(&text, &["unique target"], 80);
        assert!(excerpt.contains("unique target"), "{excerpt}");
        assert!(excerpt.chars().count() <= 80);
    }
}

#[cfg(test)]
mod passage_cases {
    use super::{evidence_passages, highlights};
    #[test]
    fn late_matches_keep_ties_and_cr_line_breaks() {
        let text = format!(
            "First line.\n{}Arc driver details.\nArc instructions. Driver notes.\nLast line.",
            "Contents. ".repeat(1500)
        );
        assert_eq!(
            highlights(&text, "driver arc", 1200, 3),
            "Arc driver details. Arc instructions. Driver notes."
        );
        assert_eq!(
            highlights("Title\rNew release\rMore", "release", 1200, 1),
            "New release"
        );
    }
    #[test]
    fn tight_passages_keep_late_unicode_focus_and_safe_url_boundaries() {
        let line = format!("{}{} Gravity 🌕", "İ".repeat(80), "😀".repeat(20));
        for (text, limit) in [(line.clone(), 20), (format!("~~~txt\n{line}\n~~~"), 31)] {
            let excerpt = highlights(&text, "gravity", limit, 5);
            assert!(excerpt.contains("Gravity 🌕"), "{excerpt}");
            assert!(excerpt.chars().count() <= limit, "{excerpt}");
        }
        assert_eq!(
            highlights("Some lengthy text about C++ pointers", "c++", 3, 5),
            "C++"
        );
        let url = "https://docs.test/releases/next/2026/more/updates/details";
        let text = format!("{}{}", "Start with ".repeat(5), url);
        for (query, limit) in [
            ("docs", 40),
            ("https://docs.test", 17),
            ("https://docs.test/releases", 26),
        ] {
            let excerpt = highlights(&text, query, limit, 5);
            let link =
                pulldown_cmark::Parser::new_ext(&excerpt, pulldown_cmark::Options::ENABLE_GFM).any(
                    |event| {
                        matches!(
                            event,
                            pulldown_cmark::Event::Start(pulldown_cmark::Tag::Link { .. })
                        )
                    },
                );
            assert!(!link, "{excerpt}");
            assert!(excerpt.chars().count() <= limit);
        }
    }
    #[test]
    fn fenced_examples_remain_closed_and_keep_late_matches() {
        let code = "~~~~ts\nfunction install() {\n  log(\"Step one. Step two.\");\n}\n~~~~";
        let text = format!("Introduction.\n{code}\nInstall instructions.");
        assert_eq!(
            highlights(&text, "install log", 1200, 2),
            format!("{code}\nInstall instructions.")
        );
        let open = "~~~ts\nexample()";
        assert_eq!(
            highlights(open, "example", 1200, 5),
            "~~~ts\nexample()\n~~~"
        );
        let long = format!(
            "```js\n{}const answer = 42;\n```",
            "// unrelated line\n".repeat(10)
        );
        let excerpt = highlights(&long, "answer", 40, 1);
        assert!(
            excerpt.starts_with("```js\n")
                && excerpt.ends_with("\n```")
                && excerpt.contains("const answer = 42;"),
            "{excerpt}"
        );
        assert!(excerpt.chars().count() <= 40);
    }
    #[test]
    fn research_terms_include_later_queries_within_the_term_budget() {
        let text = format!(
            "{}The orbital period is 42 days. 🌙",
            "Introduction. ".repeat(60)
        );
        let primary = "planet ".repeat(21);
        let excerpt =
            evidence_passages(&text, &["Client question", &primary, "orbital period"], 54);
        assert!(excerpt.contains("orbital period is 42 days"), "{excerpt}");
        let address = format!("HTTPS://EXAMPLE.ORG/{}", "target".repeat(20));
        assert_eq!(evidence_passages(&address, &["target"], 20), "");
    }
}

#[cfg(test)]
mod card_cases {
    use crate::search::Source;
    fn source() -> Source {
        Source {
            title: "Guide".into(),
            url: "https://docs.test/".into(),
            text: "Example 😀".into(),
            author: String::new(),
            published: String::new(),
            notice: None,
            pdf_url: None,
            pdf_alternative: false,
        }
    }
    #[test]
    fn context_limits_never_hide_the_excerpt_notice() {
        let mut empty = source();
        empty.text.clear();
        let header = super::render(&[empty], 1000).unwrap();
        let mut fallback = source();
        fallback.notice = Some("[Search excerpt only. Page read failed: HTTP 503]".into());
        let notice = fallback.notice.clone().unwrap();
        assert_eq!(
            super::render(&[fallback.clone()], 1000).unwrap(),
            format!("{header}Example 😀\n{notice}")
        );
        let short = "[Search excerpt only]";
        assert_eq!(
            super::render(
                &[fallback.clone()],
                header.chars().count() + short.chars().count() + 4
            )
            .unwrap(),
            format!("{header}Exa\n{short}")
        );
        assert_eq!(
            super::render(&[fallback.clone()], header.chars().count() + 6).unwrap(),
            header
        );
        assert_eq!(
            super::render(
                &[fallback],
                header.chars().count() + notice.chars().count() + 4
            )
            .unwrap(),
            format!("{header}Exa\n{notice}")
        );
    }

    #[test]
    fn card_context_limits_close_fences_without_cutting_delimiters() {
        let mut page = source();
        page.text.clear();
        let header = super::render(&[page.clone()], 1000).unwrap();
        page.text = "Intro\n~~~~js\nfirst\n~~~\nlast line\n~~~~".into();
        for (budget, expected) in [
            (100, page.text.as_str()),
            (15, "Intro\n"),
            (27, "Intro\n~~~~js\nfirst\n~~~\n~~~~"),
            (10, "Intro\n"),
        ] {
            let actual = super::render(&[page.clone()], header.chars().count() + budget).unwrap();
            assert_eq!(actual, format!("{header}{expected}"), "budget {budget}");
        }
    }
}
