//! Convert cleaned article HTML to Markdown using the custom web rules.
use htmd::{
    HtmlToMarkdown,
    element_handler::{Element, Handlers},
};
fn text(node: &htmd::node::Node<'_>) -> String {
    if let Some(t) = node.text() {
        return t.to_string();
    }
    if node.tag_name() == Some("br") {
        return "\n".to_owned();
    }
    node.children().iter().map(|child| text(&child)).collect()
}

fn contains_link(node: &htmd::node::Node<'_>) -> bool {
    node.children()
        .iter()
        .any(|child| child.tag_name() == Some("a") || contains_link(&child))
}

pub fn convert(content: &str) -> Result<String, String> {
    let converter = HtmlToMarkdown::builder()
        .options(htmd::options::Options {
            pad_table_cells: false,
            ..Default::default()
        })
        .add_handler(
            vec!["del", "s", "strike"],
            |h: &dyn Handlers, e: &Element| {
                let content = h.walk_children_content(e.node, e.context);
                Some(format!("~{content}~").into())
            },
        )
        .add_handler(vec!["sup", "sub"], |h: &dyn Handlers, e: &Element| {
            if contains_link(e.node) {
                return Some(h.walk_children(e.node, e.context));
            }
            let raw = text(e.node).trim().replace('−', "-");
            if !raw.is_empty()
                && raw
                    .chars()
                    .all(|c| c.is_ascii_digit() || c == '+' || c == '-')
            {
                let symbols: Vec<char> = if e.tag == "sup" {
                    "⁰¹²³⁴⁵⁶⁷⁸⁹⁺⁻"
                } else {
                    "₀₁₂₃₄₅₆₇₈₉₊₋"
                }
                .chars()
                .collect();
                let mapped: String = raw
                    .chars()
                    .map(|c| symbols["0123456789+-".find(c).expect("validated character")])
                    .collect();
                Some(mapped.into())
            } else {
                let content = h.walk_children_content(e.node, e.context);
                Some(format!("{}({content})", if e.tag == "sup" { "^" } else { "_" }).into())
            }
        })
        .add_handler(vec!["span"], |h: &dyn Handlers, e: &Element| {
            match e.node.attr("data-zero-task").as_deref() {
                Some("checked") => Some("[x]".into()),
                Some("unchecked") => Some("[ ]".into()),
                _ => Some(h.walk_children(e.node, e.context)),
            }
        })
        .add_handler(vec!["pre"], |_: &dyn Handlers, e: &Element| {
            let raw = text(e.node);
            let code = raw.strip_suffix('\n').unwrap_or(&raw);
            let max = code
                .lines()
                .map(|l| l.trim_start().chars().take_while(|c| *c == '`').count())
                .max()
                .unwrap_or(0);
            let fence = "`".repeat(3.max(max + 1));
            let class = e
                .node
                .attr("class")
                .map(|s| s.to_string())
                .or_else(|| {
                    e.node
                        .children()
                        .iter()
                        .find_map(|c| c.attr("class").map(|s| s.to_string()))
                })
                .unwrap_or_default();
            let hint = e
                .node
                .attr("data-zero-language")
                .map(|s| s.to_string())
                .or_else(|| {
                    class
                        .split_whitespace()
                        .find_map(|s| {
                            ["language-", "lang-", "highlight-source-"]
                                .iter()
                                .find_map(|prefix| s.strip_prefix(prefix))
                        })
                        .map(str::to_owned)
                })
                .unwrap_or_default();
            let hint = if hint
                .chars()
                .all(|c| c.is_ascii_alphanumeric() || matches!(c, '_' | '+' | '#' | '.' | '-'))
            {
                hint
            } else {
                String::new()
            };
            Some(format!("\n\n{fence}{hint}\n{code}\n{fence}\n\n").into())
        })
        .build();
    converter
        .convert(content)
        .map_err(|error| error.to_string())
}

#[cfg(test)]
mod regression_tests {
    #[test]
    fn multirow_table_header_keeps_later_header_rows() {
        let html = "<table><thead><tr><th>Code</th><th>Meaning</th></tr><tr><th>Number</th><th>Name</th></tr></thead><tbody><tr><td>200</td><td>OK</td></tr></tbody></table>";
        let doc = dom_smoothie::dom_query::Document::from(html);
        crate::tables::normalize_headers(&doc);
        let output = super::convert(&doc.html()).unwrap();
        assert!(
            output.contains("Number") && output.contains("Name"),
            "{output}\n{}",
            doc.html()
        );
    }
}
