use serde_json::json;
use zero_web_tools::{
    fetch::PublicClient,
    tools::{fetch_pages, search_cards},
};

#[tokio::test]
async fn batch_limits_and_errors_follow_tool_contract() {
    let client = PublicClient::new(None).unwrap();
    assert!(fetch_pages(&client, &json!({"urls":[]})).await.is_err());
    assert!(
        fetch_pages(
            &client,
            &json!({"urls":["https://example.org"],"maxCharacters":50001})
        )
        .await
        .is_err()
    );
    let (text, error) = fetch_pages(&client, &json!({"urls":["http://127.0.0.1"]}))
        .await
        .unwrap();
    assert!(error);
    assert!(text.contains("Error fetching URL 1"));
}

#[test]
fn formats_search_cards_with_attribution_and_empty_result() {
    use zero_web_tools::search::Source;
    assert_eq!(search_cards(&[]), "No search results found.");
    let source = Source {
        title: "Example".into(),
        url: "https://example.org/".into(),
        text: "Evidence".into(),
        author: String::new(),
        published: String::new(),
        notice: None,
        pdf_url: None,
        pdf_alternative: false,
    };
    let card = search_cards(&[source]);
    assert!(card.contains("Title: Example\nURL: https://example.org/"));
    assert!(card.contains("Published: N/A\nAuthor: N/A\nHighlights:"));
}

#[test]
fn truncation_preserves_unicode_and_does_not_create_partial_urls() {
    use zero_web_tools::tools::truncate_markdown;
    assert_eq!(truncate_markdown("a😀bc", 2, false), "a😀");
    let truncated = truncate_markdown("See https://example.org/a/long/path later", 22, false);
    assert!(!truncated.contains("https://example"));
    let text = truncate_markdown("```rust\nlet a = 1;\nlet b = 2;\n```", 20, true);
    assert!(text.ends_with("```"));
}

#[test]
fn truncated_links_and_sentence_punctuation_remain_safe() {
    use zero_web_tools::tools::truncate_markdown;
    let address = "https://docs.test/release/v2?tab=changes";
    for (text, expected) in [
        (
            format!("Read [Release]({address}) today"),
            "Read [Release]…",
        ),
        (format!("View ![chart]({address}) today"), "View ![chart]…"),
        (format!("Get <{address}> now"), "Get …"),
        (format!("Visit {address} now"), "Visit …"),
        (address.to_owned(), "…"),
    ] {
        let limit = text.find("/v2").unwrap() + 2;
        assert_eq!(truncate_markdown(&text, limit, false), expected, "{text}");
    }
    let full_link = format!("[Release]({address})");
    assert_eq!(
        truncate_markdown(&format!("{full_link}. Next."), full_link.len(), false),
        full_link
    );
    assert_eq!(
        truncate_markdown(&format!("{address} next"), address.len(), false),
        address
    );
    let example = format!("```\n{address}\n```");
    assert!(truncate_markdown(&example, 30, false).contains("https://docs.test"));
    let page = "https://docs.test/api?v=1";
    let sentence = format!("Read {page}");
    for tail in [
        ". More",
        ", then",
        "! Next",
        "?",
        ": notes",
        "; then",
        "...\nNext",
    ] {
        assert_eq!(
            truncate_markdown(&format!("{sentence}{tail}"), sentence.len(), false),
            sentence,
            "{tail}"
        );
    }
    for tail in [
        ".json",
        "?next=details",
        ",more",
        ":version",
        ";part=2",
        "!important",
    ] {
        assert_eq!(
            truncate_markdown(&format!("{sentence}{tail}"), sentence.len(), false),
            "Read …",
            "{tail}"
        );
    }
    let link = format!("[API]({page}");
    assert_eq!(
        truncate_markdown(&format!("{link}. \"More\")"), link.len(), false),
        "[API]…"
    );
}

#[test]
fn open_fence_is_closed_before_a_following_page_at_each_limit() {
    use pulldown_cmark::{Event, Parser, Tag, TagEnd};
    use zero_web_tools::tools::truncate_markdown;
    let code = "~~~ts\nconst label = \"😀\";";
    assert_eq!(truncate_markdown(code, 100, false), code);
    for limit in [100, 24] {
        let clipped = truncate_markdown(code, limit, true);
        assert!(clipped.chars().count() <= limit, "{clipped}");
        let combined = format!("{clipped}\n\n# Next\n\nSecond page");
        let events: Vec<_> = Parser::new(&combined).collect();
        let end_code = events
            .iter()
            .position(|e| matches!(e, Event::End(TagEnd::CodeBlock)))
            .expect("fence must close");
        let heading = events
            .iter()
            .position(|e| matches!(e, Event::Start(Tag::Heading { .. })))
            .expect("next page remains a heading");
        assert!(end_code < heading, "{combined}");
    }
}

#[test]
fn clipped_code_keeps_the_next_page_outside_the_fence() {
    use pulldown_cmark::{Event, Parser, Tag, TagEnd};
    use zero_web_tools::tools::truncate_markdown;
    let first = "```ts\nconst x = \"😀\";\nconst y = 2;\n```";
    let clipped = truncate_markdown(first, 24, true);
    assert_eq!(clipped, "```ts\nconst x = \"😀\";\n```");
    assert!(clipped.chars().count() <= 24);
    let pages = format!("# First\n\n{clipped}\n\n# Next\n\nSecond page");
    let events: Vec<_> = Parser::new(&pages).collect();
    let end = events
        .iter()
        .position(|event| matches!(event, Event::End(TagEnd::CodeBlock)))
        .unwrap();
    let next = events
        .iter()
        .rposition(|event| matches!(event, Event::Start(Tag::Heading { .. })))
        .unwrap();
    assert!(end < next, "{pages}");
}

#[tokio::test]
async fn shared_batch_loads_return_duplicate_failures_at_each_original_position() {
    use futures_util::FutureExt;
    use std::sync::{Arc, Mutex};
    use zero_web_tools::{destination::public_url, tools::share_and_run};
    let url = "https://docs.test/guide";
    let other = "https://docs.test/guide?edition=2";
    let raw = [
        format!("{url}#section"),
        other.to_owned(),
        url.to_owned(),
        format!("{other}#end"),
    ];
    let keys: Vec<_> = raw
        .iter()
        .map(|value| public_url(value, None).unwrap().target.to_string())
        .collect();
    let calls = Arc::new(Mutex::new(Vec::new()));
    let results = share_and_run(&keys, |key| {
        let calls = calls.clone();
        async move {
            calls.lock().unwrap().push(key.clone());
            if key.contains("edition=2") {
                Ok("Found".to_owned())
            } else {
                Err("not found".to_owned())
            }
        }
        .boxed()
    })
    .await;
    assert_eq!(
        results,
        [
            Err("not found".into()),
            Ok("Found".into()),
            Err("not found".into()),
            Ok("Found".into())
        ]
    );
    let calls = calls.lock().unwrap();
    assert_eq!(calls.len(), 2);
    assert!(calls.contains(&url.to_owned()));
    assert!(calls.contains(&other.to_owned()));
}

#[tokio::test]
async fn cancelling_a_batch_drops_active_loads_without_polling_queued_loads() {
    use futures_util::FutureExt;
    use std::sync::{
        Arc,
        atomic::{AtomicUsize, Ordering},
    };
    use zero_web_tools::tools::share_and_run;
    struct Active(Arc<AtomicUsize>);
    impl Drop for Active {
        fn drop(&mut self) {
            self.0.fetch_add(1, Ordering::SeqCst);
        }
    }
    let started = Arc::new(AtomicUsize::new(0));
    let dropped = Arc::new(AtomicUsize::new(0));
    let (ready, mut received) = tokio::sync::mpsc::unbounded_channel();
    let task = tokio::spawn({
        let started = started.clone();
        let dropped = dropped.clone();
        async move {
            let keys = (0..5).map(|i| i.to_string()).collect::<Vec<_>>();
            share_and_run(&keys, |_| {
                let ready = ready.clone();
                let started = started.clone();
                let dropped = dropped.clone();
                async move {
                    let _active = Active(dropped);
                    started.fetch_add(1, Ordering::SeqCst);
                    ready.send(()).unwrap();
                    std::future::pending::<Result<String, String>>().await
                }
                .boxed()
            })
            .await
        }
    });
    for _ in 0..3 {
        tokio::time::timeout(std::time::Duration::from_secs(1), received.recv())
            .await
            .unwrap()
            .unwrap();
    }
    task.abort();
    assert!(task.await.unwrap_err().is_cancelled());
    assert_eq!(started.load(Ordering::SeqCst), 3);
    assert_eq!(dropped.load(Ordering::SeqCst), 3);
}

#[test]
fn truncated_fences_keep_the_original_marker_and_do_not_absorb_later_text() {
    use zero_web_tools::tools::truncate_markdown;
    let text = "Before\n~~~~js\n😀 start\n~~~\nmore\n~~~~";
    assert_eq!(truncate_markdown(text, 100, false), text);
    let excerpt = truncate_markdown(text, 29, false);
    assert_eq!(excerpt, "Before\n~~~~js\n😀 start\n~~\n~~~~");
    assert_eq!(excerpt.chars().count(), 29);
    let open = "~~~ts\nexample()";
    assert_eq!(truncate_markdown(open, 100, true), "~~~ts\nexample()\n~~~");
    assert_eq!(
        truncate_markdown("~~~typescript\nconst a = 1;\n~~~", 12, true),
        "…"
    );
}

#[tokio::test]
async fn batch_reads_share_duplicates_limit_concurrency_and_preserve_order() {
    use futures_util::FutureExt;
    use std::{
        sync::{
            Arc,
            atomic::{AtomicUsize, Ordering},
        },
        time::Duration,
    };
    use zero_web_tools::tools::share_and_run;
    let active = Arc::new(AtomicUsize::new(0));
    let maximum = Arc::new(AtomicUsize::new(0));
    let calls = Arc::new(AtomicUsize::new(0));
    let keys = vec!["a", "b", "a", "c", "d"]
        .into_iter()
        .map(str::to_owned)
        .collect::<Vec<_>>();
    let result = share_and_run(&keys, |key| {
        let active = active.clone();
        let maximum = maximum.clone();
        let calls = calls.clone();
        async move {
            calls.fetch_add(1, Ordering::SeqCst);
            let count = active.fetch_add(1, Ordering::SeqCst) + 1;
            maximum.fetch_max(count, Ordering::SeqCst);
            tokio::time::sleep(Duration::from_millis(10)).await;
            active.fetch_sub(1, Ordering::SeqCst);
            Ok(key)
        }
        .boxed()
    })
    .await;
    assert_eq!(result, keys.iter().cloned().map(Ok).collect::<Vec<_>>());
    assert_eq!(calls.load(Ordering::SeqCst), 4);
    assert!(maximum.load(Ordering::SeqCst) <= 3);
}
