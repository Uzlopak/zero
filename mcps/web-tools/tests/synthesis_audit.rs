use serde_json::{Value, json};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    net::TcpListener,
};
use zero_web_tools::{
    research::{Model, complete, synthesize},
    search::Source,
    validation::validate_output_schema,
};

fn source() -> Source {
    Source {
        title: "Guide".into(),
        url: "https://docs.test/".into(),
        text: "evidence".into(),
        author: String::new(),
        published: String::new(),
        notice: None,
        pdf_url: None,
        pdf_alternative: false,
    }
}

async fn respond(content: &str, schema: Option<&Value>) -> Result<Value, String> {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let body = json!({"choices":[{"message":{"content":content}}]}).to_string();
    let provider = tokio::spawn(async move {
        let (mut socket, _) = listener.accept().await.unwrap();
        let mut bytes = [0; 8192];
        let _ = socket.read(&mut bytes).await.unwrap();
        socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}",body.len()).as_bytes()).await.unwrap();
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    let result = if let Some(schema) = schema {
        synthesize(&model, &[source()], &json!({}), Some(schema)).await
    } else {
        complete(&model, "report", &json!({})).await
    };
    provider.await.unwrap();
    result
}

#[test]
fn schema_validators_are_independent_after_schema_changes_and_invalid_schemas() {
    let mut schema = json!({"type":"object","const":{"label":"first"}});
    let first = validate_output_schema(&schema).unwrap();
    schema["const"]["label"] = json!("second");
    assert!(first.is_valid(&json!({"label":"first"})));
    assert!(!first.is_valid(&json!({"label":"second"})));
    assert!(validate_output_schema(&json!({"type":"object","pattern":"unsupported"})).is_err());
    let second = validate_output_schema(&schema).unwrap();
    assert!(second.is_valid(&json!({"label":"second"})));
    assert!(!second.is_valid(&json!({"label":"first"})));
    assert!(first.is_valid(&json!({"label":"first"})));
}

#[test]
fn schema_character_limit_counts_unicode_code_points() {
    let mut schema = json!({"type":"string","description":""});
    let padding = 8192 - schema.to_string().chars().count();
    schema["description"] = json!("😀".repeat(padding));
    assert_eq!(schema.to_string().chars().count(), 8192);
    assert!(
        validate_output_schema(&schema)
            .unwrap()
            .is_valid(&json!("ok"))
    );
    schema["description"] = json!(format!("{}a", schema["description"].as_str().unwrap()));
    assert!(
        validate_output_schema(&schema)
            .unwrap_err()
            .contains("8192")
    );
}

#[test]
fn unrepresentable_schema_number_cannot_mutate_null_validator() {
    let null_schema = json!({"const":null});
    let before = validate_output_schema(&null_schema).unwrap();
    assert!(before.is_valid(&Value::Null));
    assert!(serde_json::from_str::<Value>("{\"const\":1e400}").is_err());
    let after = validate_output_schema(&null_schema).unwrap();
    assert!(before.is_valid(&Value::Null) && after.is_valid(&Value::Null));
    assert!(!before.is_valid(&json!(42)) && !after.is_valid(&json!(42)));
}

#[tokio::test]
async fn model_answer_limit_counts_unicode_code_points() {
    let empty = json!({"text":""}).to_string();
    let text = "😀".repeat(100000 - empty.chars().count());
    let content = json!({"text":text}).to_string();
    assert_eq!(content.chars().count(), 100000);
    assert_eq!(respond(&content, None).await.unwrap()["text"], text);
    let too_large = json!({"text":format!("{text}a")}).to_string();
    assert!(
        respond(&too_large, None)
            .await
            .unwrap_err()
            .contains("oversized")
    );
}

#[tokio::test]
async fn invalid_unicode_never_reaches_model_output() {
    for content in [
        r#"{"text":"\ud800"}"#,
        r#"{"structured":["\udc00"]}"#,
        r#"{"structured":{"\ud800":1}}"#,
    ] {
        assert!(respond(content, None).await.is_err(), "{content}");
    }
    let valid = r#"{"text":"\ud83d\ude00","structured":[1.25e-3,0.10,-0.000]}"#;
    let result = respond(valid, None).await.unwrap();
    assert_eq!(result["text"], "😀");
    for (actual, expected) in result["structured"]
        .as_array()
        .unwrap()
        .iter()
        .zip([0.00125, 0.1, 0.0])
    {
        assert_eq!(actual.as_f64().unwrap(), expected);
    }
}

#[tokio::test]
async fn invalid_numbers_cannot_become_null_or_rounded_structured_results() {
    let array_schema = json!({"type":"array","items":{"type":"number"}});
    let invalid = r#"{"text":"Result [1]","sourceIds":[1],"structured":[1e400]}"#;
    let error = respond(invalid, Some(&array_schema)).await.unwrap_err();
    assert!(error.to_ascii_lowercase().contains("number"), "{error}");
    let valid = invalid.replace("1e400", "1e10");
    assert_eq!(
        respond(&valid, Some(&array_schema)).await.unwrap()["structured"],
        json!([1e10])
    );

    let integer_schema = json!({"type":"integer"});
    for number in [
        "9007199254740993",
        "1e-400",
        "1.00000000000000001",
        "-9007199254740993",
    ] {
        let content =
            format!("{{\"text\":\"Result [1]\",\"sourceIds\":[1],\"structured\":{number}}}");
        assert!(
            respond(&content, Some(&integer_schema))
                .await
                .unwrap_err()
                .contains("number"),
            "{number}"
        );
    }
    let rounded_id = r#"{"text":"Result [1]","sourceIds":[1.00000000000000001],"structured":1}"#;
    assert!(
        respond(rounded_id, Some(&integer_schema))
            .await
            .unwrap_err()
            .contains("number")
    );
    for number in ["42.0", "4.20e1", "4200e-2", "0.04200E+3"] {
        let content =
            format!("{{\"text\":\"Result [1]\",\"sourceIds\":[1],\"structured\":{number}}}");
        assert_eq!(
            respond(&content, Some(&integer_schema)).await.unwrap()["structured"],
            json!(42.0)
        );
    }
}

#[tokio::test]
async fn incomplete_and_refused_model_choices_are_not_successful_answers() {
    let listener = TcpListener::bind("127.0.0.1:0").await.unwrap();
    let address = listener.local_addr().unwrap();
    let provider = tokio::spawn(async move {
        let content = json!({"text":"usable-looking answer"}).to_string();
        for reason in [
            "length",
            "content_filter",
            "tool_calls",
            "function_call",
            "refusal",
            "stop",
        ] {
            let (mut socket, _) = listener.accept().await.unwrap();
            let mut input = [0; 4096];
            let _ = socket.read(&mut input).await.unwrap();
            let choice = if reason == "refusal" {
                json!({"finish_reason":"stop","message":{"content":content,"refusal":"unavailable"}})
            } else {
                json!({"finish_reason":reason,"message":{"content":content}})
            };
            let body = json!({"choices":[choice]}).to_string();
            socket.write_all(format!("HTTP/1.1 200 OK\r\nContent-Type: application/json\r\nContent-Length: {}\r\nConnection: close\r\n\r\n{body}", body.len()).as_bytes()).await.unwrap();
        }
    });
    let model = Model {
        url: format!("http://{address}/model"),
        name: "fixture".into(),
        key: None,
    };
    for _ in 0..4 {
        assert!(
            complete(&model, "summary", &json!({}))
                .await
                .unwrap_err()
                .contains("incomplete")
        );
    }
    assert!(
        complete(&model, "summary", &json!({}))
            .await
            .unwrap_err()
            .contains("refused")
    );
    assert_eq!(
        complete(&model, "summary", &json!({})).await.unwrap(),
        json!({"text":"usable-looking answer"})
    );
    provider.await.unwrap();
}
