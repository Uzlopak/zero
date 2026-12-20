use serde_json::Value;
use std::{fs, path::PathBuf};
use zero_web_tools::extraction::extract;
#[test]
fn saved_html_corpus_matches_typescript_markdown_formatting() {
    let root = PathBuf::from(env!("CARGO_MANIFEST_DIR")).join("tests/fixtures");
    let mut differences = Vec::new();
    for name in [
        "anchors",
        "base",
        "blocked_base",
        "edge_code",
        "edge_styles",
        "edge_sup",
        "entities",
        "fence",
        "hidden",
        "hidden_root",
        "links_example",
        "metadata",
        "ordered",
        "supsub",
        "table",
        "tasks",
        "url_matrix",
        "preformatted",
        "table_caption",
        "table_multihead",
        "mathml_style",
        "list_neighbors",
        "list_starts",
        "table_checkbox",
    ] {
        let html = fs::read_to_string(root.join(format!("html/{name}.html"))).unwrap();
        let expected: Value =
            serde_json::from_slice(&fs::read(root.join(format!("expected/{name}.json"))).unwrap())
                .unwrap();
        match (
            extract("https://docs.test/guide", "text/html", &html),
            expected["text"].as_str(),
        ) {
            (Ok(actual), Some(wanted)) => {
                // The old extractor dropped this title-matching article heading.
                // Preserve it deliberately while comparing the rest exactly.
                let comparable = if name == "metadata" {
                    actual
                        .text
                        .strip_prefix("# News\n\n")
                        .expect("retained News heading")
                } else {
                    &actual.text
                };
                if comparable != wanted {
                    differences.push(format!(
                        "{name}:\nexpected {wanted:?}\nactual   {:?}",
                        actual.text
                    ));
                }
            }
            (Err(error), Some(_)) => {
                differences.push(format!("{name}: extraction failed: {error}"))
            }
            (Err(_), None) => {}
            (Ok(_), None) => differences.push(format!("{name}: expected an extraction error")),
        }
    }
    assert!(differences.is_empty(), "{}", differences.join("\n"));
}
