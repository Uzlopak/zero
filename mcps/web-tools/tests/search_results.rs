use serde_json::json;
use zero_web_tools::search::parse_results;

#[tokio::test]
async fn malformed_unicode_in_provider_url_rejects_the_entire_response_safely() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut input = [0; 4096];
        socket.read(&mut input).await.unwrap();
        let body = r#"{"results":[{"url":"https://docs.test/\ud800guide","content":"private"},{"url":"https://docs.test/%EF%BF%BD%09guide","title":"Guide"}]}"#;
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
    });
    let error = zero_web_tools::search::query(&format!("http://{address}/search"), "guide", 1)
        .await
        .unwrap_err();
    assert!(error.contains("Invalid JSON"), "{error}");
    assert!(
        !error.contains("private") && !error.contains("docs.test"),
        "{error}"
    );
    provider.await.unwrap();
}

#[tokio::test]
async fn filtered_provider_rows_do_not_consume_the_candidate_limit() {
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
        socket.read(&mut input).await.unwrap();
        let mut rows: Vec<_> = (0..100)
            .map(|i| json!({"url":format!("https://outside.test/{i}"),"title":"Excluded"}))
            .collect();
        rows.push(json!({"url":"https://docs.test/allowed","title":"Allowed"}));
        let body = json!({"results":rows}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
    });
    let cards = execute(
        "web_search_advanced",
        &json!({"query":"test","type":"lite","includeDomains":["docs.test"]}),
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(cards.contains("https://docs.test/allowed"), "{cards}");
    server.await.unwrap();
}

#[test]
fn duplicates_after_the_result_limit_fill_missing_metadata_without_changing_rank() {
    let rows = json!({"results":[
        {"url":"https://example.org/a#one","title":"First"},
        {"url":"https://example.org/b","title":"Second","content":"second excerpt"},
        {"url":"https://example.org/outside","title":"Outside"},
        {"url":"https://example.org/a#two","content":"first excerpt","author":"Ada","publishedDate":"2025-01-03"}
    ]});
    let results = parse_results(&rows, 2).unwrap();
    assert_eq!(results.len(), 2);
    assert_eq!(results[0].url, "https://example.org/a");
    assert_eq!(results[0].title, "First");
    assert_eq!(results[0].text, "first excerpt");
    assert_eq!(results[0].author, "Ada");
    assert_eq!(results[0].published, "2025-01-03");
    assert_eq!(results[1].title, "Second");
}

#[test]
fn provider_private_fields_and_malformed_metadata_never_reach_result_cards() {
    let rows = json!({"requestTags":{"trace":"SECRET_TRACE"},"results":[
        {"url":"https://example.org/a","title":"Public title","content":"Public excerpt",
         "author":{"name":"SECRET_AUTHOR"},"entities":[{"private":"SECRET_ENTITY"}],"requestTags":["SECRET_TAG"]},
        null, "invalid", {"url":false,"title":"SECRET_BAD_ROW"}
    ]});
    let results = parse_results(&rows, 10).unwrap();
    assert_eq!(results.len(), 1);
    assert_eq!(results[0].author, "");
    let cards = zero_web_tools::tools::search_cards(&results);
    assert!(cards.contains("Public title") && cards.contains("Public excerpt"));
    assert!(!cards.contains("SECRET"), "{cards}");
}

#[test]
fn rejects_unsafe_urls_and_deduplicates_results() {
    let input = json!({"results": [
        {"url":"http://127.0.0.1/", "title":"private"},
        {"url":"https://example.org/a#one", "title":"First", "content":"one"},
        {"url":"https://example.org/a#two", "title":"Second", "content":"two"},
        {"url":"javascript:alert(1)", "title":"bad"}
    ]});
    let results = parse_results(&input, 10).unwrap();
    assert_eq!(results.len(), 1);
    assert_eq!(results[0].title, "First");
    assert_eq!(results[0].url, "https://example.org/a");
}

#[test]
fn distinguishes_invalid_and_incomplete_provider_results() {
    assert!(
        parse_results(
            &json!({"results": [], "unresponsive_engines": [["google", "error"]]}),
            10
        )
        .is_err()
    );
    assert!(parse_results(&json!({"error": "secret"}), 10).is_err());
    assert!(parse_results(&json!({"other": []}), 10).is_err());
    assert!(
        parse_results(&json!({"results": []}), 10)
            .unwrap()
            .is_empty()
    );
}

#[tokio::test]
async fn queries_configured_backend() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let addr = listener.local_addr().unwrap();
    let task = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut request = vec![0; 4096];
        let len = socket.read(&mut request).await.unwrap();
        let request = String::from_utf8_lossy(&request[..len]);
        assert!(request.contains("q=rust+language"));
        assert!(request.contains("format=json"));
        assert!(!request.contains("stale"));
        let body = r#"{"results":[{"url":"https://example.org/","title":"Example"}]}"#;
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{}", body.len(), body).as_bytes()).await.unwrap();
    });
    let results = zero_web_tools::search::query(
        &format!("http://{addr}/search?q=stale&format=stale"),
        "rust language",
        10,
    )
    .await
    .unwrap();
    assert_eq!(results[0].title, "Example");
    task.await.unwrap();
}

#[tokio::test]
async fn degraded_queries_remain_visible_when_every_candidate_is_filtered() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for degraded in [true, false] {
            for invalid in [true, false] {
                let (mut socket, _) = listener.accept().await.unwrap();
                let mut input = [0; 4096];
                let _ = socket.read(&mut input).await.unwrap();
                let rows = if invalid {
                    json!([null,{"url":"bad"}])
                } else {
                    json!([{"url":"https://docs.test/guide"}])
                };
                let engines = if degraded {
                    json!([["private engine", "timeout"]])
                } else {
                    json!([])
                };
                let body = json!({"results":rows,"unresponsive_engines":engines}).to_string();
                socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
            }
        }
    });
    let client = PublicClient::new(None).unwrap();
    for degraded in [true, false] {
        for args in [
            json!({"query":"invalid","type":"lite"}),
            json!({"query":"guide","type":"lite","includeDomains":["other.test"]}),
        ] {
            let result = execute(
                "web_search_advanced",
                &args,
                &format!("http://{address}/search"),
                &client,
                None,
            )
            .await;
            if degraded {
                let error = result.unwrap_err();
                assert!(
                    error.contains("engines were unavailable") && !error.contains("private engine"),
                    "{error}"
                );
            } else {
                assert_eq!(result.unwrap(), "No search results found.");
            }
        }
    }
    server.await.unwrap();
}

#[tokio::test]
async fn pdf_selection_filters_and_deduplicates_by_selected_download() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{fetch::PublicClient, search_tools::execute};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let article = "https://journal.test/abs/123";
        let body = json!({"results":[
            {"url":article,"pdf_url":"https://outside.test/file.pdf"},
            {"url":article,"pdf_url":"https://excluded.papers.test/pdf/123"},
            {"url":article,"pdf_url":"http://127.0.0.1/file.pdf"},
            {"url":article,"pdf_url":"https://papers.test/pdf/123#p1","title":"Paper"},
            {"url":article,"pdf_url":"https://papers.test/pdf/123#p2","title":"Duplicate"},
            {"url":"https://papers.test/456.PDF?v=2","pdf_url":"https://papers.test/other.pdf"},
            {"url":"https://papers.test/abstract"}
        ]})
        .to_string();
        for _ in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let args = json!({"query":"paper","category":"pdf","type":"lite","includeDomains":["papers.test"],"excludeDomains":["excluded.papers.test"]});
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
        cards.contains("Title: Paper\nURL: https://papers.test/pdf/123"),
        "{cards}"
    );
    assert!(
        cards.contains("URL: https://papers.test/456.PDF?v=2"),
        "{cards}"
    );
    assert_eq!(
        cards.matches("URL: https://papers.test/pdf/123").count(),
        1,
        "{cards}"
    );
    assert!(
        !cards.contains("outside.test")
            && !cards.contains("excluded.papers.test")
            && !cards.contains("127.0.0.1"),
        "{cards}"
    );
    let unscoped = execute(
        "web_search_advanced",
        &json!({"query":"paper","category":"pdf","type":"lite"}),
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(!unscoped.contains("127.0.0.1"), "{unscoped}");
    server.await.unwrap();
}

#[tokio::test]
async fn later_duplicate_does_not_fill_snippet_with_filtered_metadata() {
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
        let body = json!({"results":[
            {"url":"https://docs.test/article","title":"First","publishedDate":"2025-03-01"},
            {"url":"https://docs.test/b","content":"Outside the result limit"},
            {"url":"https://docs.test/article","content":"Too old","publishedDate":"2021-01-01"},
            {"url":"https://docs.test/article#first","content":"Useful","author":"Ada","title":"Second","publishedDate":"2025-03-02"},
            {"url":"https://docs.test/article","content":"Other","publishedDate":"2025-03-03"}
        ]}).to_string();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
    });
    let args =
        json!({"query":"paper","type":"lite","numResults":1,"startPublishedDate":"2025-01-01"});
    let cards = execute(
        "web_search_advanced",
        &args,
        &format!("http://{address}/search"),
        &PublicClient::new(None).unwrap(),
        None,
    )
    .await
    .unwrap();
    assert!(cards.contains("Title: First\nURL: https://docs.test/article\nPublished: 2025-03-01\nAuthor: Ada\nHighlights:\n\nUseful"), "{cards}");
    assert!(
        !cards.contains("Too old") && !cards.contains("Outside the result limit"),
        "{cards}"
    );
    server.await.unwrap();
}

#[test]
fn extracts_authors_and_valid_publication_dates() {
    let rows = json!({"results":[{"url":"https://example.org/","title":"A","authors":["Alice","Bob"],"publishedDate":"2025-03-04T10:20:30Z"}]});
    let result = parse_results(&rows, 10).unwrap();
    assert_eq!(result[0].author, "Alice, Bob");
    assert_eq!(result[0].published, "2025-03-04");
}

#[test]
fn papers_keep_article_url_and_use_clean_authors_and_fallback_publication_dates() {
    let rows = json!({"results":[
        {"url":"https://journals.test/abs/123","pdf_url":"https://papers.test/pdf/123", "title":"Paper", "author":"N/A", "authors":["Ada\nLovelace", null, {"name":"hidden"}, "", "N/A", "Charles Babbage"], "publishedDate":"unknown", "pubdate":"2025-02-02 12:00:00+0000"},
        {"url":"https://journals.test/abs/456","author":"Author","authors":["Ignored"], "publishedDate":{},"published_date":"2025-02-03"},
        {"url":"https://journals.test/abs/789","pubdate":"2025-02-01 11:00:00+0000"}
    ]});
    let options = zero_web_tools::search_options::SearchOptions::parse(
        "web_search_advanced",
        &json!({"query":"paper","type":"lite","startPublishedDate":"2025-02-02"}),
    )
    .unwrap();
    let results = parse_results(&rows, 10)
        .unwrap()
        .into_iter()
        .filter(|s| options.allows(s))
        .collect::<Vec<_>>();
    assert_eq!(results.len(), 2);
    assert_eq!(
        (
            &results[0].url[..],
            &results[0].author[..],
            &results[0].published[..]
        ),
        (
            "https://journals.test/abs/123",
            "Ada Lovelace, Charles Babbage",
            "2025-02-02"
        )
    );
    assert_eq!(
        (
            &results[1].url[..],
            &results[1].author[..],
            &results[1].published[..]
        ),
        ("https://journals.test/abs/456", "Author", "2025-02-03")
    );
}

#[test]
fn malformed_provider_urls_cannot_consume_the_requested_result_slot() {
    let valid = "https://docs.test/%EF%BF%BD%09guide";
    let rows = json!({"results":[
        {"url":"https://docs.\ntest/guide","content":"split host"},
        {"url":"https://docs.test/part\tial","content":"split path"},
        {"url":valid,"title":"Guide","content":"encoded characters"}
    ]});
    let hits = parse_results(&rows, 1).unwrap();
    assert_eq!(hits.len(), 1);
    assert_eq!(hits[0].url, valid);
}

#[test]
fn overlong_encoded_url_leaves_room_for_the_next_result() {
    let rows = json!({"results":[{"url":format!("https://docs.test/{}", "旅".repeat(460))}, {"url":"https://docs.test/guide"}]});
    let hits = parse_results(&rows, 1).unwrap();
    assert_eq!(hits.len(), 1);
    assert_eq!(hits[0].url, "https://docs.test/guide");
}

#[test]
fn publication_filters_reject_impossible_timezone_offsets() {
    let offsets = [
        " 10:00:00+9999",
        " 10:00:00-2400",
        " 10:00:00+25:59",
        " 10:00:00+0060",
        "T10:00:00-04:00",
        " 10:00:00+0530",
    ];
    let rows=offsets.iter().enumerate().map(|(i,offset)|json!({"url":format!("https://docs.test/{i}"),"pubdate":format!("2025-03-01{offset}")})).collect::<Vec<_>>();
    let results = parse_results(&json!({"results":rows}), 10).unwrap();
    let options=zero_web_tools::search_options::SearchOptions::parse("web_search_advanced",&json!({"query":"guide","type":"lite","startPublishedDate":"2025-03-01","endPublishedDate":"2025-03-01"})).unwrap();
    let accepted: Vec<_> = results
        .iter()
        .filter(|source| options.allows(source))
        .map(|source| source.url.as_str())
        .collect();
    assert_eq!(accepted, ["https://docs.test/4", "https://docs.test/5"]);
}

#[tokio::test]
async fn provider_errors_do_not_expose_private_response_bodies() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut request = [0; 1024];
        let _ = socket.read(&mut request).await.unwrap();
        let body = "private-provider-details";
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
    });
    let error = zero_web_tools::search::query(&format!("http://{address}/search"), "query", 10)
        .await
        .unwrap_err();
    assert!(error.contains("Invalid JSON"));
    assert!(!error.contains("private-provider-details"));
    server.await.unwrap();
}

#[tokio::test]
async fn provider_retries_transient_status_before_reading_result() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for attempt in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut request = [0; 1024];
            let _ = socket.read(&mut request).await.unwrap();
            let (status, body) = if attempt == 0 {
                ("503 Service Unavailable", "try later")
            } else {
                ("200 OK", r#"{"results":[]}"#)
            };
            socket.write_all(format!("HTTP/1.1 {status}\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
    });
    let result = zero_web_tools::search::query(&format!("http://{address}/search"), "query", 10)
        .await
        .unwrap();
    assert!(result.is_empty());
    server.await.unwrap();
}

#[tokio::test]
async fn provider_limit_is_applied_after_gzip_decompression() {
    use flate2::{Compression, write::GzEncoder};
    use std::io::Write;
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut request = [0; 1024];
        let _ = socket.read(&mut request).await.unwrap();
        let mut encoder = GzEncoder::new(Vec::new(), Compression::fast());
        encoder.write_all(&vec![b'x'; 2 * 1024 * 1024 + 1]).unwrap();
        let body = encoder.finish().unwrap();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Encoding: gzip\r\nContent-Length: {}\r\nConnection: close\r\n\r\n",body.len()).as_bytes()).await.unwrap();
        let _ = socket.write_all(&body).await;
    });
    let error = zero_web_tools::search::query(&format!("http://{address}/search"), "query", 10)
        .await
        .unwrap_err();
    assert!(error.contains("byte limit"), "{error}");
    server.await.unwrap();
}

#[tokio::test]
async fn provider_retries_a_dropped_connection() {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let server = tokio::spawn(async move {
        for attempt in 0..2 {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut request = [0; 1024];
            let _ = socket.read(&mut request).await.unwrap();
            if attempt == 0 {
                drop(socket);
                continue;
            }
            let body = r#"{"results":[]}"#;
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
    });
    let result = zero_web_tools::search::query(&format!("http://{address}/search"), "query", 10)
        .await
        .unwrap();
    assert!(result.is_empty());
    server.await.unwrap();
}
