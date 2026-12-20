//! Markdown cannot express reversed or discontinuous ordered lists. Convert
//! those lists to bullets with explicit ordinals before article extraction.
use dom_smoothie::dom_query::Document;

fn integer(value: &str) -> Option<i64> {
    let value = value.trim_start();
    let bytes = value.as_bytes();
    let mut end = usize::from(bytes.first().is_some_and(|b| matches!(*b, b'+' | b'-')));
    let start = end;
    while bytes.get(end).is_some_and(|b| b.is_ascii_digit()) {
        end += 1;
    }
    if end == start {
        return None;
    }
    value[..end].parse().ok()
}
pub fn normalize(doc: &Document) {
    let lists = doc
        .select("ol")
        .nodes()
        .iter()
        .map(|list| {
            let children = list.children();
            let items: Vec<_> = children
                .iter()
                .filter(|n| n.node_name().as_deref() == Some("li"))
                .cloned()
                .collect();
            let reversed = list.has_attr("reversed");
            let start = list
                .attr("start")
                .and_then(|v| integer(&v))
                .unwrap_or(if reversed { items.len() as i64 } else { 1 });
            let previous = list
                .prev_element_sibling()
                .is_some_and(|n| n.node_name().as_deref() == Some("ol"));
            let exceptional = reversed
                || start < 0
                || start.saturating_add(items.len() as i64) > 1_000_000_000
                || previous
                || items.iter().any(|n| n.has_attr("value"));
            (list.clone(), children, start, reversed, exceptional)
        })
        .collect::<Vec<_>>();
    for (list, children, mut ordinal, reversed, exceptional) in lists {
        if !exceptional {
            continue;
        }
        let replacement = list.tree.new_element("ul");
        list.insert_before(&replacement);
        for child in children {
            if child.node_name().as_deref() == Some("li") {
                if let Some(value) = child.attr("value").and_then(|v| integer(&v)) {
                    ordinal = value;
                }
                let first = child.children().into_iter().find(|node| {
                    node.is_element() || (node.is_text() && !node.text().trim().is_empty())
                });
                let parent = match first {
                    Some(node) if node.node_name().as_deref() == Some("p") => node,
                    _ => child.clone(),
                };
                let text = child.tree.new_text(format!("{ordinal}. "));
                parent.prepend_child(&text);
                ordinal = if reversed {
                    ordinal.saturating_sub(1)
                } else {
                    ordinal.saturating_add(1)
                };
            }
            replacement.append_child(&child);
        }
        list.remove_from_parent();
    }
}
