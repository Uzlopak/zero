use serde_json::json;
use zero_web_tools::search::Source;
use zero_web_tools::search_options::SearchOptions;

#[tokio::test]
async fn snippet_mode_retrieval_options_fail_before_provider_dispatch() {
    use std::time::Duration;
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
    let endpoint = format!("http://{}/search", listener.local_addr().unwrap());
    let client = PublicClient::new(None).unwrap();
    for mode in ["fast", "lite", "instant"] {
        let args = json!({"query":"birds","type":mode,"includeText":["feathers"],"enableSummary":true,"maxAgeHours":0});
        let error = execute("web_search_advanced", &args, &endpoint, &client, None)
            .await
            .unwrap_err();
        for field in [mode, "includeText", "enableSummary", "maxAgeHours", "auto"] {
            assert!(error.contains(field), "{error}");
        }
    }
    for (field, value) in [
        ("includeText", json!(["birds"])),
        ("excludeText", json!(["fish"])),
        ("subpages", json!(1)),
        ("enableSummary", json!(true)),
        ("textMaxCharacters", json!(100)),
        ("maxAgeHours", json!(0)),
        ("livecrawlTimeout", json!(500)),
        ("enableHighlights", json!(true)),
    ] {
        let mut args = json!({"query":"birds","type":"lite"});
        args[field] = value;
        let error = execute("web_search_advanced", &args, &endpoint, &client, None)
            .await
            .unwrap_err();
        assert!(
            error.contains("lite") && error.contains(field) && error.contains("auto"),
            "{error}"
        );
    }
    assert!(
        tokio::time::timeout(Duration::from_millis(100), listener.accept())
            .await
            .is_err()
    );
}

fn source(url: &str, date: &str) -> Source {
    Source {
        url: url.into(),
        title: "Example".into(),
        text: "excerpt".into(),
        author: String::new(),
        published: date.into(),
        notice: None,
        pdf_url: None,
        pdf_alternative: false,
    }
}

#[test]
fn validates_filters_and_rejects_unsupported_crawl_dates() {
    assert!(
        SearchOptions::parse(
            "web_search_advanced",
            &json!({"query":"rust","includeDomains":["https://evil/"]})
        )
        .is_err()
    );
    assert!(
        SearchOptions::parse(
            "web_search_advanced",
            &json!({"query":"rust","startCrawlDate":"2025-01-01"})
        )
        .is_err()
    );
    assert!(
        SearchOptions::parse(
            "web_search_advanced",
            &json!({"query":"rust","startPublishedDate":"2025-02-31"})
        )
        .is_err()
    );
    assert!(
        SearchOptions::parse(
            "web_search_advanced",
            &json!({"query":"rust","highlightsQuery":"x"})
        )
        .is_err()
    );
    assert!(
        SearchOptions::parse(
            "web_search_advanced",
            &json!({"query":"rust","type":"fast","enableHighlights":true})
        )
        .is_err()
    );
}

#[test]
fn domain_and_date_filters_apply_to_each_result() {
    let o=SearchOptions::parse("web_search_advanced", &json!({"query":"rust","includeDomains":["example.org"],"excludeDomains":["old.example.org"],"startPublishedDate":"2024-01-01"})).unwrap();
    assert!(o.allows(&source("https://docs.example.org/a", "2024-03-01")));
    assert!(!o.allows(&source("https://notexample.org/a", "2024-03-01")));
    assert!(!o.allows(&source("https://old.example.org/a", "2024-03-01")));
    assert!(!o.allows(&source("https://example.org/a", "2023-12-31")));
    assert!(!o.allows(&source("https://example.org/a", "")));
}

#[test]
fn international_domains_and_subdomain_exclusions_are_normalized() {
    let options = SearchOptions::parse("web_search_advanced", &json!({"query":"book","type":"lite","includeDomains":[" BÜCHER.example. "],"excludeDomains":["secret.bücher.example"]})).unwrap();
    assert!(options.allows(&source("https://news.bücher.example./article", "")));
    assert!(options.allows(&source("https://xn--bcher-kva.example/", "")));
    for url in [
        "https://notbücher.example/",
        "https://secret.xn--bcher-kva.example/",
        "https://deep.secret.bücher.example/",
    ] {
        assert!(!options.allows(&source(url, "")), "{url}");
    }
    for host in [
        "-bad.example",
        "host-.example",
        "docs.example/path",
        "docs.example?flag",
        "docs.example#part",
        "docs.example:443",
        "docs.exa\tmple",
    ] {
        assert!(
            SearchOptions::parse(
                "web_search_advanced",
                &json!({"query":"book","type":"lite","excludeDomains":[host]})
            )
            .is_err(),
            "{host:?}"
        );
    }
}

#[tokio::test]
async fn executes_domain_and_date_filters_against_provider_results() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let addr = listener.local_addr().unwrap();
    let task = tokio::spawn(async move {
        let (mut stream, _) = listener.accept().await.unwrap();
        let mut req = [0; 4096];
        stream.read(&mut req).await.unwrap();
        let body=json!({"results":[{"url":"https://wrong.org/","title":"Wrong","publishedDate":"2025-01-01"},{"url":"https://example.org/","title":"Right","publishedDate":"2025-01-01"},{"url":"https://old.example.org/","title":"Old","publishedDate":"2023-01-01"}]}).to_string();
        stream.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
    });
    let args = json!({"query":"rust","type":"fast","includeDomains":["example.org"],"startPublishedDate":"2024-01-01"});
    let result = execute(
        "web_search_advanced",
        &args,
        &format!("http://{addr}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(result.contains("Title: Right"));
    assert!(!result.contains("Title: Wrong"));
    assert!(!result.contains("Title: Old"));
    task.await.unwrap();
}

#[tokio::test]
async fn lite_combines_provider_parameters_and_local_filters_without_page_reads() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let mut queries = Vec::new();
        for _ in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let count = socket.read(&mut input).await.unwrap();
            let request = std::str::from_utf8(&input[..count]).unwrap();
            let path = request
                .lines()
                .next()
                .unwrap()
                .split_whitespace()
                .nth(1)
                .unwrap();
            let url = url::Url::parse(&format!("http://{address}{path}")).unwrap();
            let params: std::collections::HashMap<_, _> = url.query_pairs().into_owned().collect();
            assert_eq!(params.get("categories").map(String::as_str), Some("news"));
            assert_eq!(params.get("language").map(String::as_str), Some("de-DE"));
            assert_eq!(params.get("safesearch").map(String::as_str), Some("2"));
            assert_eq!(params.get("format").map(String::as_str), Some("json"));
            queries.push(params["q"].clone());
            let body = json!({"results":[
                {"url":"https://other.test/","publishedDate":"2025-03-01","content":"Other site"},
                {"url":"https://ads.docs.test/","publishedDate":"2025-03-01","content":"Advertisement"},
                {"url":"https://docs.test/old","publishedDate":"2025-02-28","content":"Old story"},
                {"url":"https://docs.test/new","publishedDate":"2025-03-02","content":"New story"},
                {"url":"https://docs.test/guide","publishedDate":"2025-03-01","content":"Birds fly"},
                {"url":"https://docs.test/extra","publishedDate":"2025-03-01","content":"Extra story"}
            ]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
        queries.sort();
        queries
    });
    let args = json!({"query":"birds","type":"lite","additionalQueries":["flight"],"category":"news","moderation":true,"userLocation":"DE","numResults":1,"includeDomains":["docs.test"],"excludeDomains":["ads.docs.test"],"startPublishedDate":"2025-03-01","endPublishedDate":"2025-03-01"});
    let cards = execute(
        "web_search_advanced",
        &args,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(cards.contains("URL: https://docs.test/guide"), "{cards}");
    assert!(
        !cards.contains("Extra story") && !cards.contains("Other site"),
        "{cards}"
    );
    assert_eq!(server.await.unwrap(), ["birds", "flight"]);
}

#[tokio::test]
async fn source_cards_exclude_private_and_invalid_metadata() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        let _ = socket.read(&mut input).await.unwrap();
        let body = json!({"privateTrace":"hidden","results":[null,"invalid",{"url":false},
            {"url":"https://early.test","publishedDate":"2025-02-01invalid"},
            {"url":"https://late.test","publishedDate":"2025-02-02T30:05:00Z"},
            {"url":"https://docs.test/","publishedDate":"2025-02-03T10:00:00+01:00","title":"N/A","author":{"name":"hidden"},"content":"visible","privateTrace":"hidden"}
        ]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
    });
    let args = json!({"query":"birds","type":"lite","startPublishedDate":"2025-02-01","endPublishedDate":"2025-02-03"});
    let cards = execute(
        "web_search_advanced",
        &args,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(
        !cards.contains("early") && !cards.contains("late") && !cards.contains("hidden"),
        "{cards}"
    );
    assert_eq!(
        cards,
        "Title: docs.test\nURL: https://docs.test/\nPublished: 2025-02-03\nAuthor: N/A\nHighlights:\n\nvisible"
    );
    server.await.unwrap();
}

#[tokio::test]
async fn search_context_limit_never_cuts_a_result_url() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for _ in 0..3 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            let body = json!({"results":[{"url":"https://docs.test/first","title":"First","content":"first result"},{"url":"https://docs.test/second","title":"Second","content":"second result"}]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let endpoint = format!("http://{address}/search");
    let client = PublicClient::new(None).unwrap();
    let full = execute(
        "web_search_advanced",
        &json!({"query":"x","type":"lite"}),
        &endpoint,
        &client,
        None,
    )
    .await
    .unwrap();
    let first = full.split("\n\n---\n\n").next().unwrap();
    let cut = |url: &str| {
        full[..full.find(url).unwrap() + url.len() - 1]
            .chars()
            .count()
    };
    let clipped = execute(
        "web_search_advanced",
        &json!({"query":"x","type":"lite","contextMaxCharacters":cut("https://docs.test/second")}),
        &endpoint,
        &client,
        None,
    )
    .await
    .unwrap();
    assert_eq!(clipped, first);
    let error = execute(
        "web_search_advanced",
        &json!({"query":"x","type":"lite","contextMaxCharacters":cut("https://docs.test/first")}),
        &endpoint,
        &client,
        None,
    )
    .await
    .unwrap_err();
    assert!(error.contains("contextMaxCharacters"), "{error}");
    server.await.unwrap();
}

#[test]
fn basic_search_supports_inline_category_hints() {
    let o = SearchOptions::parse(
        "web_search",
        &json!({"query":"quantum computing category:publication"}),
    )
    .unwrap();
    assert_eq!(o.query, "quantum computing");
    assert_eq!(o.category, "publication");
}

#[tokio::test]
async fn basic_category_hints_do_not_modify_literal_urls() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let mut queries = Vec::new();
        for _ in 0..4 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let count = socket.read(&mut input).await.unwrap();
            let request = std::str::from_utf8(&input[..count]).unwrap();
            let path = request
                .lines()
                .next()
                .unwrap()
                .split_whitespace()
                .nth(1)
                .unwrap();
            let url = url::Url::parse(&format!("http://{address}{path}")).unwrap();
            queries.push(
                url.query_pairs()
                    .find(|(k, _)| k == "q")
                    .unwrap()
                    .1
                    .into_owned(),
            );
            let body = r#"{"results":[]}"#;
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
        queries
    });
    for query in [
        "Ada CATEGORY:personal   site Lovelace",
        "category:personalsite Ada Lovelace",
        "Ada category:company Lovelace",
        "https://docs.test/category:news",
    ] {
        execute(
            "web_search",
            &json!({"query":query}),
            &format!("http://{address}/search"),
            &PublicClient::new(None).unwrap(),
            None,
        )
        .await
        .unwrap();
    }
    assert_eq!(
        server.await.unwrap(),
        [
            "Ada Lovelace personal homepage",
            "Ada Lovelace personal homepage",
            "Ada Lovelace company official",
            "https://docs.test/category:news"
        ]
    );
}

#[test]
fn subpage_target_ranks_links_using_their_visible_labels() {
    use std::collections::HashMap;
    use zero_web_tools::search_tools::rank_subpages;
    let links = vec![
        "https://docs.test/news".to_owned(),
        "https://docs.test/guide".to_owned(),
    ];
    let labels = HashMap::from([(
        "https://docs.test/guide".to_owned(),
        "Installation instructions".to_owned(),
    )]);
    let ranked = rank_subpages(links, &labels, &["installation".to_owned()]);
    assert_eq!(ranked[0], "https://docs.test/guide");
}

#[test]
fn subpage_target_uses_visible_labels_after_duplicate_anchor_links() {
    use zero_web_tools::{extraction::extract, search_tools::rank_subpages};
    for (content_type, body) in [
        (
            "text/html",
            "<main><p><a href=\"/1\">Introduction</a> <a href=\"/2#intro\">Details</a> <a href=\"/2#install\"><b>Setup</b> &amp; use</a></p></main>",
        ),
        (
            "text/markdown",
            "[Introduction](/1) [Details](/2#intro) [**Setup** &amp; use](/2#install)",
        ),
    ] {
        let page = extract("https://docs.test/", content_type, body).unwrap();
        let ranked = rank_subpages(
            page.links.clone(),
            &page.link_labels,
            &["Setup & use".into()],
        );
        assert_eq!(
            ranked[0], "https://docs.test/2",
            "{content_type}: {:?}",
            page.link_labels
        );
        let unranked = rank_subpages(page.links, &page.link_labels, &[]);
        assert_eq!(unranked[0], "https://docs.test/1");
    }
}

#[test]
fn subpage_target_ranks_plain_and_formatted_markdown_labels() {
    use zero_web_tools::{extraction::extract, search_tools::rank_subpages};
    let mut failures = Vec::new();
    for (hint, body, expected) in [
        ("docs", "[Intro](/1) [Docs](/2)", "https://docs.test/2"),
        (
            "docs",
            "<https://docs.test/1> [Read more](/docs/2)",
            "https://docs.test/docs/2",
        ),
        (
            "Use append()",
            "[Intro](/1) [Use `append()`](/2)",
            "https://docs.test/2",
        ),
        (
            "call a_b",
            "[Intro](/1) [Call a\\_b](/2)",
            "https://docs.test/2",
        ),
        (
            "https://docs.test/2",
            "[Intro](/1) [More](/2)",
            "https://docs.test/2",
        ),
    ] {
        let page = extract("https://docs.test/", "text/markdown", body).unwrap();
        let ranked = rank_subpages(page.links, &page.link_labels, &[hint.into()]);
        if ranked[0] != expected {
            failures.push(format!(
                "hint {hint:?}, body {body:?}: got {}, expected {expected}",
                ranked[0]
            ));
        }
    }
    assert!(failures.is_empty(), "{}", failures.join("\n"));
}

#[test]
fn localizes_region_to_provider_language() {
    use zero_web_tools::search_tools::locale_for;
    assert_eq!(locale_for("us").unwrap(), "en-US");
    assert_eq!(locale_for("DE").unwrap(), "de-DE");
    assert!(locale_for("USA").is_err());
}

#[tokio::test]
async fn a_failed_engine_in_one_query_does_not_hide_results_from_another() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for attempt in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut request = [0; 4096];
            let _ = socket.read(&mut request).await.unwrap();
            let body=if attempt==0 {json!({"results":[],"unresponsive_engines":[["engine","timeout"]]})}else{json!({"results":[{"url":"https://example.org/","title":"Recovered","content":"excerpt"}]})}.to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
    });
    let result = execute(
        "web_search_advanced",
        &json!({"query":"one","type":"fast","additionalQueries":["two"]}),
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(result.contains("Recovered"));
    server.await.unwrap();
}

#[test]
fn source_text_cannot_forge_result_card_separators() {
    use zero_web_tools::search_tools::escape_separators;
    assert_eq!(
        escape_separators("first\n  ---  \nsecond\n```\n---\n```\n---"),
        "first\n—\nsecond\n```\n---\n```\n—"
    );
}

#[test]
fn linkedin_search_accepts_only_indexed_profile_paths() {
    use zero_web_tools::search_tools::linkedin_profile;
    for path in ["/in/alice", "/in/alice/en", "/pub/alice/a/1/b"] {
        assert!(linkedin_profile(path), "{path}");
    }
    for path in [
        "/company/example",
        "/in/",
        "/in/alice/extra/secret",
        "/pub/dir/alice",
        "/pub/alice/1",
    ] {
        assert!(!linkedin_profile(path), "{path}");
    }
}

#[tokio::test]
async fn pdf_search_can_use_a_provider_download_url_without_a_pdf_suffix() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 1024];
        let _ = socket.read(&mut input).await.unwrap();
        let body=json!({"results":[{"url":"https://example.org/paper","pdf_url":"https://example.org/download?id=123","title":"Study","content":"excerpt"}]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
    });
    let result = execute(
        "web_search_advanced",
        &json!({"query":"study","type":"fast","category":"pdf"}),
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(
        result.contains("https://example.org/download?id=123"),
        "{result}"
    );
    server.await.unwrap();
}

#[test]
fn subpage_target_matches_percent_encoded_paths() {
    use std::collections::HashMap;
    use zero_web_tools::search_tools::rank_subpages;
    let links = vec![
        "https://docs.test/news".to_owned(),
        "https://docs.test/install%61tion".to_owned(),
    ];
    let ranked = rank_subpages(links, &HashMap::new(), &["installation".to_owned()]);
    assert_eq!(ranked[0], "https://docs.test/install%61tion");
}

#[test]
fn search_page_read_budget_caps_real_attempts_at_thirty() {
    use zero_web_tools::search_tools::ReadBudget;
    let mut budget = ReadBudget::new();
    for _ in 0..30 {
        assert!(budget.reserve());
    }
    assert!(!budget.reserve());
    assert!(!budget.reserve());
}

#[test]
fn repeated_subpage_hints_do_not_outweigh_distinct_terms() {
    use std::collections::HashMap;
    use zero_web_tools::search_tools::rank_subpages;
    let links = vec![
        "https://docs.test/alpha".to_owned(),
        "https://docs.test/beta-gamma".to_owned(),
    ];
    let ranked = rank_subpages(
        links,
        &HashMap::new(),
        &[
            "alpha".into(),
            "alpha".into(),
            "alpha".into(),
            "beta".into(),
            "gamma".into(),
        ],
    );
    assert_eq!(ranked[0], "https://docs.test/beta-gamma");
}

#[tokio::test]
async fn failed_page_read_limits_the_fallback_excerpt_and_identifies_it() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 1024];
        let _ = socket.read(&mut input).await.unwrap();
        let body=json!({"results":[{"url":"https://example.invalid/doc","title":"Study","content":"ABCDEFGHIJK"}]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
    });
    let result = execute(
        "web_search_advanced",
        &json!({"query":"study","textMaxCharacters":5}),
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(result.contains("ABCDE"), "{result}");
    assert!(!result.contains("ABCDEF"), "{result}");
    assert!(result.contains("Search excerpt only"), "{result}");
    server.await.unwrap();
}

#[test]
fn empty_filter_arrays_do_not_force_page_reads_or_conflict_with_fast_search() {
    let args =
        json!({"query":"rust","type":"fast","includeText":[],"excludeText":[],"subpageTarget":[]});
    let options = SearchOptions::parse("web_search_advanced", &args).unwrap();
    assert!(!options.read_pages);
}

#[test]
fn query_length_counts_unicode_scalars_and_repeated_queries_are_normalized() {
    let full = "𐐀".repeat(2000);
    let accepted =
        SearchOptions::parse("web_search_advanced", &json!({"query":full,"type":"lite"})).unwrap();
    assert_eq!(accepted.query, full);
    assert!(
        SearchOptions::parse(
            "web_search_advanced",
            &json!({"query":format!("{full}a"),"type":"lite"})
        )
        .is_err()
    );

    let options = SearchOptions::parse("web_search_advanced", &json!({"query":" birds ","additionalQueries":["birds"," flight ","flight"],"includeText":[" birds "],"excludeText":[" swim "]})).unwrap();
    assert_eq!(options.queries, ["birds", "flight"]);
}

#[test]
fn provider_metadata_limit_preserves_unicode_scalar_boundaries() {
    let prefix = "x".repeat(511);
    let rows = json!({"results":[{"url":"https://docs.test/","title":format!("{prefix}😀y"),"content":"a😀b"}]});
    let results = zero_web_tools::search::parse_results(&rows, 1).unwrap();
    assert_eq!(results[0].title, format!("{prefix}😀"));
}

#[test]
fn advanced_search_schema_accepts_known_modes_and_rejects_unknown_modes() {
    use zero_web_tools::validation::validate_input;
    for mode in ["auto", "lite", "fast", "instant"] {
        assert!(
            validate_input("web_search_advanced", &json!({"query":"q","type":mode})).is_ok(),
            "{mode}"
        );
    }
    assert!(validate_input("web_search_advanced", &json!({"query":"q"})).is_ok());
    for mode in ["deep", "deep-lite", "neural", "FAST", ""] {
        assert!(
            validate_input("web_search_advanced", &json!({"query":"q","type":mode})).is_err(),
            "{mode:?}"
        );
    }
}

#[test]
fn each_short_search_mode_rejects_retrieval_options() {
    let options = [
        json!({"includeText":["birds"]}),
        json!({"excludeText":["fish"]}),
        json!({"subpages":1}),
        json!({"enableSummary":true}),
        json!({"textMaxCharacters":100}),
        json!({"maxAgeHours":0}),
        json!({"livecrawlTimeout":500}),
        json!({"enableHighlights":true}),
    ];
    for mode in ["fast", "lite", "instant"] {
        for option in &options {
            let mut args = json!({"query":"birds","type":mode});
            args.as_object_mut()
                .unwrap()
                .extend(option.as_object().unwrap().clone());
            let error = SearchOptions::parse("web_search_advanced", &args)
                .err()
                .unwrap();
            assert!(error.contains("auto"), "{mode}, {option}: {error}");
        }
    }
}

#[test]
fn escaping_search_card_separators_preserves_adjacent_whitespace() {
    let text = "Heading\n\n---\n\n    indented\n\nend";
    assert_eq!(
        zero_web_tools::search_tools::escape_separators(text),
        "Heading\n\n—\n\n    indented\n\nend"
    );
}

#[test]
fn card_context_truncation_closes_only_complete_fences() {
    use zero_web_tools::tools::truncate_markdown;
    let text = "Intro\n~~~~js\nfirst\n~~~\nlast line\n~~~~";
    for (budget, expected) in [
        (100, text),
        (15, "Intro\n"),
        (27, "Intro\n~~~~js\nfirst\n~~~\n~~~~"),
        (10, "Intro\n"),
    ] {
        assert_eq!(
            truncate_markdown(text, budget, true),
            expected,
            "budget {budget}"
        );
    }
}

#[test]
fn a_full_page_replaces_an_earlier_excerpt_without_changing_rank() {
    use zero_web_tools::search_tools::merge_result;
    let mut stale = source("https://example.org/page", "");
    stale.title = "First title".into();
    stale.text = "Stale".into();
    stale.notice = Some("Search excerpt only".into());
    let other = source("https://example.org/other", "");
    let mut results = vec![stale, other];
    let mut current = source("https://example.org/page", "");
    current.title = "Alias title".into();
    current.text = "Current page".into();
    current.author = "Ada".into();
    assert!(!merge_result(&mut results, current));
    assert_eq!(results.len(), 2);
    assert_eq!(results[0].title, "First title");
    assert_eq!(results[0].text, "Current page");
    assert_eq!(results[0].author, "Ada");
    assert!(results[0].notice.is_none());
}

#[tokio::test]
async fn fallback_highlights_follow_the_requested_focus_and_sentence_count() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        let _ = socket.read(&mut input).await.unwrap();
        let body=json!({"results":[{"url":"https://example.invalid/page","title":"Guide","content":"General introduction. More background. Orbital period is 42 days. Further reading."}]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
    });
    let args = json!({"query":"guide","enableHighlights":true,"highlightsQuery":"orbital period","highlightsNumSentences":1,"highlightsMaxCharacters":38});
    let result = execute(
        "web_search_advanced",
        &args,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(result.contains("Orbital period is 42 days."), "{result}");
    assert!(result.contains("Search excerpt only"), "{result}");
    assert!(!result.contains("General introduction"), "{result}");
    server.await.unwrap();
}

#[tokio::test]
async fn highlight_ranking_counts_distinct_terms_and_skips_blank_lines() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for _ in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            let body = json!({"results":[{"url":"https://example.invalid/page","title":"Guide","content":"\nAlpha. Beta Gamma."}]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let endpoint = format!("http://{address}/search");
    let client = PublicClient::new(None).unwrap();
    let focused = execute("web_search_advanced", &json!({"query":"Guide","enableHighlights":true,"highlightsQuery":"alpha ALPHA Alpha beta gamma","highlightsNumSentences":1}), &endpoint, &client, None).await.unwrap();
    assert!(focused.contains("Beta Gamma."), "{focused}");
    assert!(!focused.contains("Alpha."), "{focused}");
    let fallback = execute(
        "web_search_advanced",
        &json!({"query":"Guide","enableHighlights":true,"highlightsNumSentences":1}),
        &endpoint,
        &client,
        None,
    )
    .await
    .unwrap();
    assert!(fallback.contains("Alpha."), "{fallback}");
    assert!(!fallback.contains("Beta Gamma."), "{fallback}");
    server.await.unwrap();
}

#[tokio::test]
async fn clipped_fallback_excerpt_cannot_create_a_partial_url() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for i in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            let prefix = if i == 0 {
                String::new()
            } else {
                "a".repeat(486)
            };
            let body = json!({"results":[{"url":"https://example.invalid/","title":"Guide","content":format!("{prefix}See https://docs.test/download/v1 for details")}]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let endpoint = format!("http://{address}/search");
    let client = PublicClient::new(None).unwrap();
    let fallback = execute(
        "web_search_advanced",
        &json!({"query":"x","textMaxCharacters":26}),
        &endpoint,
        &client,
        None,
    )
    .await
    .unwrap();
    assert!(
        fallback.contains("See …\n[Search excerpt only"),
        "{fallback}"
    );
    assert!(!fallback.contains("https://docs.test/"), "{fallback}");
    let snippet = execute(
        "web_search",
        &json!({"query":"x"}),
        &endpoint,
        &client,
        None,
    )
    .await
    .unwrap();
    assert!(
        snippet.contains(&format!("{}See …", "a".repeat(486))),
        "{snippet}"
    );
    assert!(!snippet.contains("https://docs.test/"), "{snippet}");
    server.await.unwrap();
}

#[tokio::test]
async fn unicode_fallback_highlights_and_context_are_not_split() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for _ in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            let body = json!({"results":[{"url":"https://example.invalid/","title":"Guide","content":"a😀b"}]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let endpoint = format!("http://{address}/search");
    let client = PublicClient::new(None).unwrap();
    let full = execute("web_search_advanced", &json!({"query":"x","enableHighlights":true,"highlightsMaxCharacters":2,"textMaxCharacters":2}), &endpoint, &client, None).await.unwrap();
    assert!(full.contains("a😀"), "{full}");
    assert!(!full.contains("a😀b"), "{full}");
    let cut = full.chars().position(|c| c == '😀').unwrap() + 1;
    let clipped = execute("web_search_advanced", &json!({"query":"x","enableHighlights":true,"highlightsMaxCharacters":2,"textMaxCharacters":2,"contextMaxCharacters":cut}), &endpoint, &client, None).await.unwrap();
    assert!(!clipped.contains('�'), "{clipped}");
    server.await.unwrap();
}
