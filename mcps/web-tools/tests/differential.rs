use serde_json::{Value, json};
use std::{fs, path::PathBuf};
use zero_web_tools::extraction::extract;

// Snapshots were produced by the historical TypeScript pages.ts implementation.
#[test]
fn saved_html_corpus_matches_typescript_semantics() {
    use pulldown_cmark::{Event, Options, Parser, Tag, TagEnd};
    fn tokens(markdown: &str) -> Vec<String> {
        let mut options = Options::empty();
        options.insert(
            Options::ENABLE_TABLES | Options::ENABLE_STRIKETHROUGH | Options::ENABLE_TASKLISTS,
        );
        let mut out = Vec::new();
        let mut text = String::new();
        let mut code = false;
        let flush = |out: &mut Vec<String>, text: &mut String| {
            if !text.is_empty() {
                out.push(format!(
                    "TEXT:{}",
                    text.split_whitespace().collect::<Vec<_>>().join(" ")
                ));
                text.clear();
            }
        };
        for event in Parser::new_ext(markdown, options) {
            match event {
                Event::Text(s) if !code => text.push_str(&s),
                Event::Start(Tag::CodeBlock(kind)) => {
                    flush(&mut out, &mut text);
                    code = true;
                    out.push(format!("START-CODE:{kind:?}"));
                }
                Event::End(TagEnd::CodeBlock) => {
                    flush(&mut out, &mut text);
                    code = false;
                    out.push("END-CODE".into());
                }
                other => {
                    flush(&mut out, &mut text);
                    out.push(format!("{other:?}"));
                }
            }
        }
        flush(&mut out, &mut text);
        out
    }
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
        let body = fs::read_to_string(root.join(format!("html/{name}.html"))).unwrap();
        let expected: Value =
            serde_json::from_slice(&fs::read(root.join(format!("expected/{name}.json"))).unwrap())
                .unwrap();
        match (
            extract("https://docs.test/guide", "text/html", &body),
            expected.get("error"),
        ) {
            (Err(error), Some(wanted)) if wanted.as_str() == Some(error.as_str()) => {}
            (Ok(page), None) => {
                let expected_text = expected["text"].as_str().unwrap();
                let mut actual_tokens = tokens(&page.text);
                // The old extractor dropped this title-matching article heading.
                // Retaining it is an intentional quality improvement.
                if name == "metadata" {
                    let heading = tokens("# News");
                    assert!(actual_tokens.starts_with(&heading));
                    actual_tokens.drain(..heading.len());
                }
                if page.title != expected["title"].as_str().unwrap()
                    || json!(page.author) != expected["author"]
                    || json!(page.published) != expected["published"]
                    || json!(page.links) != expected["links"]
                    || actual_tokens != tokens(expected_text)
                {
                    differences.push(format!(
                        "{name}:\nexpected tokens {:?}\nactual tokens {:?}",
                        tokens(expected_text),
                        tokens(&page.text)
                    ));
                }
            }
            (result, _) => differences.push(format!("{name}: {result:?} expected {expected}")),
        }
    }
    assert!(
        differences.is_empty(),
        "{} fixture differences:\n{}",
        differences.len(),
        differences.join("\n")
    );
}
