//! Expand table spans before Markdown conversion so cells stay under their
//! headings. Generated cells are capped across each document.
use dom_smoothie::dom_query::{Document, Selection};

pub fn normalize_headers(doc: &Document) {
    for head in doc.select("table thead").nodes() {
        let rows: Vec<_> = head
            .children()
            .into_iter()
            .filter(|row| row.node_name().as_deref() == Some("tr"))
            .collect();
        if rows.len() <= 1 {
            continue;
        }
        let extra = head.tree.new_element("tbody");
        head.insert_after(&extra);
        for row in rows.iter().skip(1) {
            // Markdown has one header row; htmd only reads td cells in body rows.
            for cell in row.children() {
                if cell.node_name().as_deref() == Some("th") {
                    cell.rename("td");
                }
            }
            row.remove_from_parent();
            extra.append_child(row);
        }
    }
}

pub fn normalize(content: &str) -> String {
    let doc = Document::from(content);
    let mut budget = 30_000usize;
    for table in doc.select("table").nodes() {
        let rows: Vec<_> = Selection::from(table.clone())
            .select("tr")
            .nodes()
            .iter()
            .filter(|row| {
                row.ancestors(None)
                    .iter()
                    .find(|ancestor| ancestor.node_name().as_deref() == Some("table"))
                    .is_some_and(|parent| parent.id == table.id)
            })
            .cloned()
            .collect();
        let mut until: Vec<usize> = Vec::new();
        let mut group = None;
        let mut additions = Vec::new();
        let mut count = 0usize;
        let mut overflow = false;
        for (index, row) in rows.iter().enumerate() {
            let parent = row.parent().map(|p| p.id);
            if parent != group {
                group = parent;
                until.clear();
            }
            let mut column = 0usize;
            for cell in row
                .children()
                .into_iter()
                .filter(|cell| matches!(cell.node_name().as_deref(), Some("td" | "th")))
            {
                let start = column;
                while until.get(column).copied().unwrap_or(0) > index {
                    column += 1;
                }
                let before = column - start;
                let colspan = cell
                    .attr("colspan")
                    .and_then(|v| v.parse::<usize>().ok())
                    .unwrap_or(1)
                    .clamp(1, 1000);
                let rowspan = cell
                    .attr("rowspan")
                    .and_then(|v| v.parse::<usize>().ok())
                    .unwrap_or(1)
                    .min(65534);
                let after = colspan - 1;
                count = count.saturating_add(before).saturating_add(after);
                if count > budget {
                    overflow = true;
                    break;
                }
                if before > 0 || after > 0 {
                    additions.push((cell.clone(), before, after));
                }
                let end = column + colspan;
                if rowspan != 1 {
                    until.resize(until.len().max(end), 0);
                    let stop = if rowspan == 0 {
                        usize::MAX
                    } else {
                        index.saturating_add(rowspan)
                    };
                    for item in &mut until[column..end] {
                        *item = stop;
                    }
                }
                column = end;
            }
            if overflow {
                break;
            }
        }
        if overflow {
            continue;
        }
        budget -= count;
        for (cell, before, after) in additions {
            let tag = if cell.node_name().as_deref() == Some("th") {
                "th"
            } else {
                "td"
            };
            for _ in 0..before {
                let blank = cell.tree.new_element(tag);
                cell.insert_before(&blank);
            }
            for _ in 0..after {
                let blank = cell.tree.new_element(tag);
                cell.insert_after(&blank);
            }
        }
    }
    doc.html().to_string()
}

#[cfg(test)]
mod tests {
    #[test]
    fn expands_spanning_cells_in_html() {
        let input = "<table><tr><th>A</th><th>B</th><th>C</th></tr><tr><td colspan='2' rowspan='2'>X</td><td>Y</td></tr><tr><td>Z</td></tr></table>";
        let output = super::normalize(input);
        assert!(
            output.contains("<td colspan=\"2\" rowspan=\"2\">X</td><td></td><td>Y</td>"),
            "{output}"
        );
        assert!(output.contains("<td></td><td></td><td>Z</td>"), "{output}");
    }
}
