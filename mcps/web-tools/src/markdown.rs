//! Preserve literal HTML entities across downstream Markdown parsers. Code spans
//! and fenced blocks are excluded because they must retain their exact bytes.
use pulldown_cmark::{Event, Options, Parser, Tag};
use regex::Regex;
use std::sync::OnceLock;

fn destination_offset(link: &str) -> Option<usize> {
    let bytes = link.as_bytes();
    let mut depth = 0usize;
    let mut i = 0;
    while i < bytes.len() {
        match bytes[i] {
            b'\\' => {
                i += 2;
                continue;
            }
            b'[' => depth += 1,
            b']' if depth > 0 => {
                depth -= 1;
                if depth == 0 && bytes.get(i + 1) == Some(&b'(') {
                    return Some(i + 2);
                }
            }
            _ => {}
        }
        i += 1;
    }
    None
}

pub fn preserve_entities(markdown: &str) -> String {
    static ENTITY: OnceLock<Regex> = OnceLock::new();
    let entity = ENTITY.get_or_init(|| {
        Regex::new(r"(?i)^&(?:[a-z][a-z0-9]*|#\d+|#x[0-9a-f]+);").expect("valid regex")
    });
    let mut protected = Vec::new();
    let mut destinations = Vec::new();
    for (event, range) in Parser::new(markdown).into_offset_iter() {
        if matches!(event, Event::Code(_) | Event::Start(Tag::CodeBlock(_))) {
            protected.push(range);
        } else if matches!(event, Event::Start(Tag::Link { .. } | Tag::Image { .. })) {
            if let Some(offset) = destination_offset(&markdown[range.clone()]) {
                destinations.push(range.start + offset..range.end);
            }
        }
    }
    destinations.sort_unstable_by_key(|r| r.start);
    let mut merged: Vec<std::ops::Range<usize>> = Vec::new();
    for range in destinations {
        if let Some(last) = merged.last_mut().filter(|last| last.end >= range.start) {
            last.end = last.end.max(range.end);
        } else {
            merged.push(range);
        }
    }
    let bytes = markdown.as_bytes();
    let mut result = String::with_capacity(markdown.len());
    let mut i = 0;
    let mut protected_index = 0;
    let mut destination_index = 0;
    while i < bytes.len() {
        while protected.get(protected_index).is_some_and(|r| r.end <= i) {
            protected_index += 1;
        }
        if let Some(range) = protected.get(protected_index).filter(|r| r.contains(&i)) {
            result.push_str(&markdown[i..range.end]);
            i = range.end;
            continue;
        }
        let mut slashes = 0usize;
        while bytes.get(i + slashes) == Some(&b'\\') {
            slashes += 1;
        }
        let start = i + slashes;
        while merged
            .get(destination_index)
            .is_some_and(|r| r.end <= start)
        {
            destination_index += 1;
        }
        if start < bytes.len() && bytes[start] == b'<' && slashes % 2 == 1 {
            for _ in 0..slashes - 1 {
                result.push('\\');
            }
            result.push_str("&lt;");
            i = start + 1;
            continue;
        }
        if start < bytes.len() && bytes[start] == b'&' && entity.is_match(&markdown[start..]) {
            let retain = slashes - (slashes % 2);
            for _ in 0..retain {
                result.push('\\');
            }
            result.push_str("&amp;");
            i = start + 1;
            continue;
        }
        if start < bytes.len()
            && bytes[start] == b'&'
            && slashes % 2 == 1
            && merged
                .get(destination_index)
                .is_some_and(|r| r.contains(&start))
        {
            for _ in 0..slashes - 1 {
                result.push('\\');
            }
            result.push('&');
            i = start + 1;
            continue;
        }
        if slashes > 0 {
            result.push_str(&markdown[i..start]);
            i = start;
            continue;
        }
        let ch = markdown[i..].chars().next().expect("character boundary");
        result.push(ch);
        i += ch.len_utf8();
    }
    result
}

pub fn format_tables(markdown: &str) -> String {
    let mut ranges = Vec::new();
    for (event, range) in Parser::new_ext(markdown, Options::ENABLE_TABLES).into_offset_iter() {
        if matches!(event, Event::Start(Tag::Table(_))) {
            ranges.push(range);
        }
    }
    let mut result = String::new();
    let mut offset = 0;
    for range in ranges {
        result.push_str(&markdown[offset..range.start]);
        for (line_index, line) in markdown[range.clone()].split_inclusive('\n').enumerate() {
            if line_index != 1 {
                result.push_str(line);
                continue;
            }
            let body = line.trim_end_matches('\n');
            let cells: Vec<_> = body.split('|').collect();
            let divider = cells.len() > 2
                && cells.iter().any(|c| c.contains('-'))
                && cells
                    .iter()
                    .filter(|c| !c.trim().is_empty())
                    .all(|c| c.trim().chars().all(|ch| matches!(ch, ':' | '-')) && c.contains('-'));
            if divider {
                for (i, cell) in cells.iter().enumerate() {
                    if i > 0 {
                        result.push('|');
                    }
                    let cell = cell.trim();
                    if cell.is_empty() {
                        continue;
                    }
                    result.push(' ');
                    if cell.starts_with(':') {
                        result.push(':');
                    }
                    result.push_str("---");
                    if cell.ends_with(':') {
                        result.push(':');
                    }
                    result.push(' ');
                }
                if line.ends_with('\n') {
                    result.push('\n');
                }
            } else {
                result.push_str(line);
            }
        }
        offset = range.end;
    }
    result.push_str(&markdown[offset..]);
    result
}

pub fn format_nested_lists(markdown: &str) -> String {
    let protected: Vec<_> = Parser::new(markdown)
        .into_offset_iter()
        .filter_map(|(event, range)| {
            matches!(event, Event::Start(Tag::CodeBlock(_))).then_some(range)
        })
        .collect();
    let mut result = String::new();
    let mut offset = 0;
    let mut protected_index = 0;
    let mut previous: Option<&str> = None;
    let mut lines = markdown.split_inclusive('\n').peekable();
    while let Some(line) = lines.next() {
        while protected
            .get(protected_index)
            .is_some_and(|r| r.end <= offset)
        {
            protected_index += 1;
        }
        if matches!(line, "\n" | "\r\n")
            && previous.is_some()
            && lines.peek().is_some()
            && !protected
                .get(protected_index)
                .is_some_and(|r| r.contains(&offset))
        {
            let previous = previous.unwrap().trim_start_matches(' ');
            let next = *lines.peek().unwrap();
            let indent = next.len() - next.trim_start_matches(' ').len();
            let item = next.trim_start_matches(' ');
            let digits = item.bytes().take_while(u8::is_ascii_digit).count();
            if indent >= 4
                && ["* ", "- ", "+ "]
                    .iter()
                    .any(|marker| previous.starts_with(marker))
                && digits > 0
                && item.as_bytes().get(digits) == Some(&b'.')
                && item.as_bytes().get(digits + 1) == Some(&b' ')
            {
                result.push_str(&" ".repeat(indent));
            }
        }
        result.push_str(line);
        offset += line.len();
        previous = Some(line);
    }
    result
}

#[cfg(test)]
mod tests {
    use super::{format_nested_lists, format_tables, preserve_entities};
    #[test]
    fn compact_table_separator_does_not_change_dash_cells_or_code() {
        let source = "| A | B |\n| - | - |\n| - | x |\n\n```\n| A | B |\n| - | - |\n```";
        let output = format_tables(source);
        assert_eq!(
            output,
            "| A | B |\n| --- | --- |\n| - | x |\n\n```\n| A | B |\n| - | - |\n```"
        );
    }
    #[test]
    fn nested_list_padding_never_changes_fenced_code() {
        let source = "```\n*   item\n\n    1. nested\n```\n\n*   item\n\n    1. nested";
        let output = format_nested_lists(source);
        assert_eq!(
            output,
            "```\n*   item\n\n    1. nested\n```\n\n*   item\n    \n    1. nested"
        );
    }
    #[test]
    fn unescapes_ampersands_only_in_destinations_and_preserves_entities() {
        let source = r"Outside \& [link](https://example.test/?x=1\&y=2) `\&`";
        let output = preserve_entities(source);
        assert_eq!(
            output,
            r"Outside \& [link](https://example.test/?x=1&y=2) `\&`"
        );
    }
}
