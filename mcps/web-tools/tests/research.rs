use serde_json::json;
use zero_web_tools::{
    research::{grounding, parse_model_json},
    search::Source,
};

fn sources() -> Vec<Source> {
    ["A", "B", "C"]
        .into_iter()
        .map(|name| Source {
            title: name.into(),
            url: format!("https://docs.test/{name}"),
            text: name.into(),
            author: String::new(),
            published: String::new(),
            notice: None,
            pdf_url: None,
            pdf_alternative: false,
        })
        .collect()
}

#[test]
fn rejects_duplicate_json_fields_and_non_object_answers() {
    assert!(parse_model_json(r#"{"text":"first","text":"second"}"#).is_err());
    assert!(parse_model_json(r#"{"outer":{"x":1,"x":2}}"#).is_err());
    assert!(parse_model_json("[]").is_err());
    assert_eq!(
        parse_model_json(r#"{"text":"ok","n":42}"#).unwrap()["n"],
        42
    );
}

#[test]
fn citations_must_be_declared_and_present_in_prose() {
    let sources = sources();
    let ground = grounding("Third [3], then [1-2].", &json!([1, 2, 3]), &sources).unwrap();
    assert_eq!(
        ground
            .iter()
            .map(|v| v["id"].as_u64().unwrap())
            .collect::<Vec<_>>(),
        vec![3, 1, 2]
    );
    for invalid in [
        "Example `items[1]`",
        "```text\n[1]\n```",
        "![1](https://docs.test/A)",
        "Fact [99]",
        "Fact [1](https://docs.test/B)",
    ] {
        assert!(
            grounding(invalid, &json!([1, 2, 3]), &sources).is_err(),
            "{invalid}"
        );
    }
}

#[test]
fn hidden_examples_and_indented_code_do_not_supply_citations() {
    let sources = sources();
    for sample in [
        "`items[1]`",
        "~~~ts\nitems[1]\n~~~",
        r"\[1]",
        "![1](https://docs.test/A)",
        "Example <code class=\"js\">items[1]</code>",
        "Example <code>items[1]\n\n</code>\n\n",
        "Output <samp>items[1]</samp>",
        "Press <kbd>[1]</kbd>",
        "Link <a href=\"https://elsewhere.test/\">[1]</a>",
        "Example <CODE>[1](https://docs.test/A)</CODE>",
        "Withdrawn ~~claim [1]~~",
        "    data[1]",
        "\tdata[1]",
        "\r\n    data[1]",
    ] {
        assert!(
            grounding(sample, &json!([1, 2]), &sources).is_err(),
            "{sample:?}"
        );
        let with_citation = format!("{sample}\n\nActual citation [2].");
        let result = grounding(&with_citation, &json!([1, 2]), &sources)
            .unwrap_or_else(|e| panic!("{sample:?}: {e}"));
        assert_eq!(
            result
                .iter()
                .map(|r| r["id"].as_u64().unwrap())
                .collect::<Vec<_>>(),
            vec![2],
            "{sample:?}"
        );
    }
}

#[test]
fn citations_use_visible_markdown_without_crossing_hidden_content_or_blocks() {
    let sources = sources();
    for text in [
        "Facts [**2**, *1*].",
        "Facts [&#50;, 1].",
        "Quote [***2***].\n\n- Footnote [**1**]",
        "| Topic | Fact |\n|---|---|\n| [**2**] | [*1*] |",
    ] {
        let result = grounding(text, &json!([1, 2]), &sources).unwrap();
        assert_eq!(
            result
                .iter()
                .map(|r| r["id"].as_u64().unwrap())
                .collect::<Vec<_>>(),
            vec![2, 1],
            "{text}"
        );
    }
    for text in [
        "First [\n\n1]",
        "| Row | Row |\n|---|---|\n| [ | 1] |",
        "Example [~~omitted~~1]",
        "Example [`code`1]",
        "Example [![alt](/image)1]",
        "Example [<code>example</code>1]",
        "Example <kbd>[**1**]</kbd>",
        r"Example \[**1**]",
    ] {
        assert!(grounding(text, &json!([1]), &sources).is_err(), "{text}");
    }
    for text in [
        "First [1]. Also [**2**]",
        "First [1]. Also [&#50;]",
        "First [1]. Also [1, *2*]",
        "First [1]. Also [1&ndash;**2**]",
    ] {
        assert!(grounding(text, &json!([1]), &sources).is_err(), "{text}");
    }
}

#[test]
fn formatted_citation_links_resolve_entities_and_validate_destinations() {
    let mut sources = sources();
    sources[0].url = "https://docs.test/page?edition=2&lang=en".into();
    for label in ["**1**", "_1_", "&#49;", "1"] {
        let good = format!("See [{label}](https://docs.test/page?edition=2&amp;lang=en#intro)");
        assert!(grounding(&good, &json!([1]), &sources).is_ok(), "{good}");
        let wrong = format!("Correct [1]. Wrong [{label}](https://elsewhere.test/).");
        assert!(grounding(&wrong, &json!([1]), &sources).is_err(), "{wrong}");
    }
}

#[tokio::test]
async fn research_runs_search_then_grounded_synthesis_with_local_providers() {
    use std::sync::Arc;
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::{
        fetch::PublicClient,
        research::{Model, conduct},
    };
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let mock = tokio::spawn(async move {
        for step in 0..3 {
            let (mut stream, _) = listener.accept().await.unwrap();
            let mut input = [0; 8192];
            let count = stream.read(&mut input).await.unwrap();
            let request = String::from_utf8_lossy(&input[..count]);
            let body = match step {
                0 => {
                    assert!(request.starts_with("POST /model"));
                    json!({"choices":[{"message":{"content":"{\"queries\":[\"topic\"]}"}}]})
                        .to_string()
                }
                1 => {
                    assert!(request.starts_with("GET /search?"));
                    json!({"results":[{"url":"https://example.invalid/doc","title":"Evidence","content":"A useful source"}]}).to_string()
                }
                _ => {
                    assert!(request.starts_with("POST /model"));
                    json!({"choices":[{"message":{"content":"{\"text\":\"A finding [1].\",\"sourceIds\":[1]}"}}]}).to_string()
                }
            };
            stream.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let client = Arc::new(PublicClient::new(None).unwrap());
    let report = conduct(
        &model,
        &format!("http://{address}/search"),
        &client,
        "Find the topic",
        &json!({}),
    )
    .await
    .unwrap();
    assert_eq!(report["text"], "A finding [1].");
    assert_eq!(report["grounding"][0]["url"], "https://example.invalid/doc");
    mock.await.unwrap();
}

#[test]
fn examples_deleted_text_and_escaped_markers_are_not_evidence() {
    let sources = sources();
    for sample in [
        r"\[1]",
        "~~~ts\nitems[1]\n~~~",
        "Example <code class=\"js\">items[1]</code>",
        "Press <kbd>[1]</kbd>",
        "Link <a href=\"https://elsewhere.test/\">[1]</a>",
        "Withdrawn ~~claim [1]~~",
        "    data[1]",
        "Example [`code`1]",
        "Example [![alt](/image)1]",
    ] {
        assert!(
            grounding(sample, &json!([1]), &sources).is_err(),
            "{sample}"
        );
    }
}

#[test]
fn numeric_links_must_point_to_the_declared_source() {
    let sources = sources();
    assert!(
        grounding(
            "See [1](https://docs.test/A#details).",
            &json!([1]),
            &sources
        )
        .is_ok()
    );
    assert!(
        grounding(
            "Correct [1]. Wrong [1](https://docs.test/B).",
            &json!([1]),
            &sources
        )
        .is_err()
    );
    assert!(grounding("See [1, 2](https://docs.test/A).", &json!([1, 2]), &sources).is_err());
}

// Exercise the full model response and citation validation path using a local provider.
async fn synthesize_fixture(
    text: &str,
    ids: serde_json::Value,
) -> Result<serde_json::Value, String> {
    use tokio::{
        io::{AsyncReadExt, AsyncWriteExt},
        net::TcpListener,
    };
    use zero_web_tools::research::{Model, synthesize};
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let response = json!({"choices":[{"message":{"content":json!({"text":text,"sourceIds":ids}).to_string()}}]}).to_string();
    let provider = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut bytes = [0; 8192];
        socket.read(&mut bytes).await.unwrap();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{response}",response.len()).as_bytes()).await.unwrap();
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let result = synthesize(&model, &sources(), &json!({}), None).await;
    provider.await.unwrap();
    result
}

#[tokio::test]
async fn synthesis_validates_examples_and_numbered_link_destinations() {
    for text in [
        "`items[1]`",
        "~~~ts\nitems[1]\n~~~",
        r"\[1]",
        "![1](https://docs.test/A)",
    ] {
        assert!(
            synthesize_fixture(text, json!([1])).await.is_err(),
            "{text}"
        );
    }
    let valid = "Read `items[0]` first [1].\n\n```js\nitems[99]\n```";
    assert_eq!(
        synthesize_fixture(valid, json!([1])).await.unwrap()["text"],
        valid
    );
    for reference in [
        "[1](https://docs.test/B)",
        "[2](https://other.test/B)",
        "[1, 2](https://docs.test/A)",
        "[1]\n\n[1]: https://docs.test/B",
    ] {
        let text = format!("First [1]. Also {reference}");
        assert!(
            synthesize_fixture(&text, json!([1, 2])).await.is_err(),
            "{text}"
        );
    }
    let result = synthesize_fixture("Details [2](https://docs.test/B#install).", json!([1, 2]))
        .await
        .unwrap();
    assert_eq!(
        result["grounding"],
        json!([{"id":2,"title":"B","url":"https://docs.test/B"}])
    );
    let result = synthesize_fixture("Third [3]. Repeated [3]. Second [2].", json!([1, 2, 3]))
        .await
        .unwrap();
    assert_eq!(
        result["grounding"]
            .as_array()
            .unwrap()
            .iter()
            .map(|r| r["id"].as_u64().unwrap())
            .collect::<Vec<_>>(),
        vec![3, 2]
    );
}

#[tokio::test]
async fn synthesis_validates_indented_examples_and_report_length() {
    for indent in ["    ", "\t", "\r\n    "] {
        let example = format!("{indent}data[1]");
        assert!(
            synthesize_fixture(&example, json!([1])).await.is_err(),
            "{example:?}"
        );
        let valid = format!("{indent}data[99]\n\nActual claim [1].");
        assert_eq!(
            synthesize_fixture(&valid, json!([1])).await.unwrap()["text"],
            valid
        );
    }
    for text in ["   ".to_string(), format!("{}[1]", "x".repeat(50000))] {
        assert!(
            synthesize_fixture(&text, json!([1]))
                .await
                .unwrap_err()
                .contains("report must")
        );
    }
}

#[test]
fn rejects_rounded_model_numbers_and_accepts_equivalent_decimal_spellings() {
    for number in ["9007199254740993", "1.00000000000000001", "1e-400", "1e400"] {
        assert!(
            parse_model_json(&format!("{{\"n\":{number}}}")).is_err(),
            "{number}"
        );
    }
    for number in ["42.0", "4.20e1", "4200e-2", "0.04200E+3"] {
        assert!(
            parse_model_json(&format!("{{\"n\":{number}}}")).is_ok(),
            "{number}"
        );
    }
}

#[test]
fn continuation_uses_only_valid_prior_citation_hints() {
    use zero_web_tools::research::previous_context;
    let state = json!({"id":"agent_run_previous","status":"completed","outputReady":true,"output":{"text":"Earlier report [1].","grounding":[{"id":1,"url":"https://docs.test/page","title":"Docs"},{"id":2,"url":"http://127.0.0.1/secret","title":"secret"}]}});
    let context = previous_context(&state).unwrap();
    assert_eq!(context["previousReport"], "Earlier report [1].");
    assert_eq!(context["previousSources"].as_array().unwrap().len(), 1);
    assert_eq!(context["previousSources"][0]["host"], "docs.test");
    assert!(!context.to_string().contains("127.0.0.1"));
    assert!(previous_context(&json!({"status":"running","outputReady":false})).is_err());
}

#[test]
fn continuation_preserves_structured_context_and_filters_unsafe_source_hints() {
    use zero_web_tools::research::previous_context;
    for grounding in [
        json!([
            null,
            {"field":"private field", "confidence":0.9},
            {"id":1,"title":"private service","url":"http://127.0.0.1/"},
            {"id":2,"title":"private fragment","url":"/local"},
            {"id":3,"url":"https://docs.test/guide?token=private"},
            {"id":3,"title":"private duplicate","url":"https://other.test/"},
            {"id":"private id","title":"private label","url":"https://docs.test/"}
        ]),
        json!({"field":"private field"}),
    ] {
        let state = json!({"status":"completed", "outputReady":true,
            "output":{"text":null,"structured":{"details":"private value"},"grounding":grounding}});
        let context = previous_context(&state).unwrap();
        assert_eq!(
            context["previousStructured"],
            json!({"details":"private value"})
        );
        let hints = context.get("previousSources").cloned().unwrap_or(json!([]));
        if grounding.is_array() {
            assert_eq!(
                hints,
                json!([{"id":3,"title":"docs.test","host":"docs.test"}])
            );
        } else {
            assert_eq!(hints, json!([]));
        }
        assert!(!hints.to_string().contains("private"));
    }
    for output in [json!(null), json!({}), json!({"text":"  ","grounding":[]})] {
        let state = json!({"status":"completed","outputReady":true,"output":output});
        assert!(
            previous_context(&state)
                .unwrap_err()
                .contains("previousRunId")
        );
    }
}

#[test]
fn research_presets_control_search_breadth() {
    use zero_web_tools::research::research_breadth;
    assert_eq!(research_breadth(&json!({})).unwrap(), 2);
    assert_eq!(research_breadth(&json!({"effort":"ultra"})).unwrap(), 6);
    assert_eq!(research_breadth(&json!({"model":"research"})).unwrap(), 3);
    assert_eq!(
        research_breadth(&json!({"type":"deep-reasoning"})).unwrap(),
        4
    );
    assert!(research_breadth(&json!({"effort":"impossible"})).is_err());
}

#[test]
fn nested_html_examples_cannot_become_citations() {
    let source = sources();
    let text = "Example <code><kbd>skip</kbd> still example [1]</code>.";
    assert!(grounding(text, &json!([1]), &source).is_err());
}
