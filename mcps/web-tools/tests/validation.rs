use serde_json::json;
use zero_web_tools::validation::{validate_input, validate_output_schema};

#[test]
fn validates_original_tool_contracts_and_size() {
    assert!(validate_input("web_fetch", &json!({"urls":["https://example.org"]})).is_ok());
    assert!(validate_input("web_fetch", &json!({"urls":"bad"})).is_err());
    assert!(validate_input("web_fetch", &json!({"urls":[], "extra":true})).is_err());
    assert!(validate_input("web_fetch", &json!({"urls":["x".repeat(65537)]})).is_err());
    assert!(validate_input("no_such_tool", &json!({})).is_err());
}

#[test]
fn rejects_untrusted_schema_references_and_excessive_depth() {
    assert!(
        validate_output_schema(&json!({"type":"object","properties":{"answer":{"type":"string"}}}))
            .is_ok()
    );
    assert!(validate_output_schema(&json!({"$ref":"http://attacker/schema"})).is_err());
    assert!(
        validate_output_schema(&json!({"properties":{"constructor":{"type":"string"}}})).is_err()
    );
    assert!(validate_output_schema(&json!({"properties":{"a":{"properties":{"a":{"properties":{"a":{"properties":{"a":{"properties":{"a":{"properties":{"a":{"properties":{"a":{"properties":{"a":{"properties":{"a":{"type":"string"}}}}}}}}}}}}}}}}}}})).is_err());
}

#[test]
fn rejects_unsafe_and_invalid_report_schemas() {
    for schema in [
        json!({"$ref":"https://remote.test"}),
        json!({"type":"string","pattern":".*"}),
        json!({"type":"invalid"}),
        json!({"description":"x".repeat(9000)}),
        json!({"type":"string","maxLength":-1}),
    ] {
        assert!(validate_output_schema(&schema).is_err(), "{schema}");
    }
}
