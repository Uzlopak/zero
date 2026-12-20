//! Original synthetic pages with independently specified content expectations.
use zero_web_tools::extraction::{Page, extract};

fn heading_texts(markdown: &str) -> Vec<String> {
    use pulldown_cmark::{Event, Parser, Tag, TagEnd};
    let mut headings = Vec::new();
    let mut active = None::<String>;
    for event in Parser::new(markdown) {
        match event {
            Event::Start(Tag::Heading { .. }) => active = Some(String::new()),
            Event::Text(text) | Event::Code(text) if active.is_some() => {
                active.as_mut().unwrap().push_str(&text);
            }
            Event::End(TagEnd::Heading(_)) => headings.push(active.take().unwrap()),
            _ => {}
        }
    }
    headings
}

fn page(fixture: &str) -> Page {
    extract("https://docs.example.org/report", "text/html", fixture).unwrap()
}

fn contains_all(text: &str, expected: &[&str]) {
    for value in expected {
        assert!(text.contains(value), "missing {value:?} in {text}");
    }
}

fn excludes_all(text: &str, excluded: &[&str]) {
    for value in excluded {
        assert!(!text.contains(value), "unexpected {value:?} in {text}");
    }
}

#[test]
fn long_report_preserves_evidence_metadata_citations_and_excludes_noise() {
    let page = page(include_str!("fixtures/production/observatory.html"));
    assert_eq!(page.title, "Winter Observatory Report");
    assert_eq!(page.author.as_deref(), Some("Leila Vale"));
    assert_eq!(page.published.as_deref(), Some("2025-02-11"));
    let headings = heading_texts(&page.text);
    assert!(headings.iter().any(|h| h == "Winter Observatory Report"));
    assert!(
        headings
            .iter()
            .any(|h| h == "How the observations were checked")
    );
    contains_all(
        &page.text,
        &[
            "Winter Observatory Report",
            "28 clear nights",
            "19 clear nights",
            "more than two minutes",
            "How the observations were checked",
            "https://docs.example.org/methods/clouds#clock",
            "https://references.example.org/archive/42",
        ],
    );
    excludes_all(
        &page.text,
        &[
            "Hidden access token",
            "Invisible advertisement",
            "injectedSecret",
            "Subscribe to the newsletter",
            "Footer subscription noise",
        ],
    );
    assert!(
        page.links
            .contains(&"https://docs.example.org/methods/clouds".to_owned())
    );
    assert!(
        !page
            .links
            .iter()
            .any(|url| url.contains("references.example.org"))
    );
}

#[test]
fn manual_preserves_table_and_code_while_disarming_unsafe_links() {
    let page = page(include_str!("fixtures/production/repair-manual.html"));
    assert_eq!(page.title, "Valve Maintenance");
    let headings = heading_texts(&page.text);
    assert!(headings.iter().any(|h| h == "Inspection thresholds"));
    assert!(headings.iter().any(|h| h == "Example record"));
    let events: Vec<_> =
        pulldown_cmark::Parser::new_ext(&page.text, pulldown_cmark::Options::ENABLE_TABLES)
            .collect();
    assert!(events.iter().any(|event| matches!(
        event,
        pulldown_cmark::Event::Start(pulldown_cmark::Tag::Table(_))
    )));
    assert!(events.iter().any(|event| matches!(
        event,
        pulldown_cmark::Event::Start(pulldown_cmark::Tag::CodeBlock(_))
    )));
    contains_all(
        &page.text,
        &[
            "Inspection thresholds",
            "Below 12 kPa",
            "Record a low reading",
            "At least 12 kPa",
            "Continue inspection",
            "let pressure_kpa = 12;",
            "let label = \"inspection\";",
            "https://docs.example.org/manual/examples#records",
        ],
    );
    excludes_all(
        &page.text,
        &["javascript:", "127.0.0.1", "PRIVATE TRAINING NOTE"],
    );
    assert_eq!(page.links, ["https://docs.example.org/manual/examples"]);
}

#[test]
fn multilingual_malformed_document_preserves_facts_and_link() {
    let page = page(include_str!("fixtures/production/multilingual.html"));
    assert_eq!(page.title, "Community Garden Notes");
    assert_eq!(page.author.as_deref(), Some("Sana Mori"));
    contains_all(
        &page.text,
        &[
            "Spring planting",
            "東京の区画にはトマトを二十株植えました。",
            "En el jardín se plantaron 14 árboles.",
            "في الحديقة ست زهرات.",
            "6 April",
            "still contains the final observation",
            "Rainfall total: 31 mm",
            "https://docs.example.org/garden/events#exchange",
        ],
    );
    excludes_all(&page.text, &["Navigation panel", "Footer noise"]);
    assert_eq!(page.links, ["https://docs.example.org/garden/events"]);
}
