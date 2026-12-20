//! The existing tool schemas are trusted application assets. User-provided
//! output schemas are restricted before compilation and cannot resolve refs.
use crate::selection::NAMES;
use jsonschema::Validator;
use serde_json::Value;
use std::sync::OnceLock;

pub fn schema_text(name: &str) -> Option<&'static str> {
    Some(match name {
        "web_search" => include_str!("../schemas/web_search.schema.json"),
        "web_fetch" => include_str!("../schemas/web_fetch.schema.json"),
        "web_search_advanced" => {
            include_str!("../schemas/web_search_advanced.schema.json")
        }
        "crawling" => include_str!("../schemas/crawling.schema.json"),
        "get_code_context" => include_str!("../schemas/get_code_context.schema.json"),
        "company_research" => include_str!("../schemas/company_research.schema.json"),
        "people_search" => include_str!("../schemas/people_search.schema.json"),
        "linkedin_search" => include_str!("../schemas/linkedin_search.schema.json"),
        "deep_search" => include_str!("../schemas/deep_search.schema.json"),
        "agent_run" => include_str!("../schemas/agent_run.schema.json"),
        "agent_run_status" => include_str!("../schemas/agent_run_status.schema.json"),
        "deep_researcher_start" => {
            include_str!("../schemas/deep_researcher_start.schema.json")
        }
        "deep_researcher_check" => {
            include_str!("../schemas/deep_researcher_check.schema.json")
        }
        _ => return None,
    })
}

static VALIDATORS: [OnceLock<Validator>; 13] = [const { OnceLock::new() }; 13];
pub fn valid_job_state(value: &Value) -> bool {
    static VALIDATOR: OnceLock<Validator> = OnceLock::new();
    VALIDATOR
        .get_or_init(|| {
            let schema: Value = serde_json::from_str(include_str!(
                "../schemas/agent_run.output.schema.json"
            ))
            .expect("valid embedded schema");
            jsonschema::options()
                .with_draft(jsonschema::Draft::Draft7)
                .build(&schema)
                .expect("valid embedded schema")
        })
        .is_valid(value)
}
pub fn validate_input(name: &str, value: &Value) -> Result<(), String> {
    if value.to_string().chars().count() > 65536 {
        return Err("Tool arguments exceed 65536 characters".into());
    }
    let index = NAMES
        .iter()
        .position(|n| *n == name)
        .ok_or("Unknown tool")?;
    let schema = schema_text(name).ok_or("Unknown tool")?;
    let validator = VALIDATORS[index].get_or_init(|| {
        let schema: Value = serde_json::from_str(schema).expect("valid embedded schema");
        jsonschema::options()
            .with_draft(jsonschema::Draft::Draft7)
            .build(&schema)
            .expect("valid embedded schema")
    });
    validator
        .validate(value)
        .map_err(|e| format!("Invalid tool arguments: {e}"))
}

pub fn validate_output_schema(schema: &Value) -> Result<Validator, String> {
    if schema.to_string().chars().count() > 8192 {
        return Err("outputSchema exceeds 8192 characters".into());
    }
    fn visit(schema: &Value, depth: usize) -> Result<(), String> {
        if depth > 8 {
            return Err("Invalid or deeply nested outputSchema".into());
        }
        let obj = schema
            .as_object()
            .ok_or("Invalid or deeply nested outputSchema")?;
        for (key, value) in obj {
            match key.as_str() {
                "properties" => {
                    let properties = value.as_object().ok_or("Invalid properties")?;
                    for (name, nested) in properties {
                        if matches!(name.as_str(), "__proto__" | "prototype" | "constructor") {
                            return Err("Unsupported property name".into());
                        }
                        visit(nested, depth + 1)?;
                    }
                }
                "items" => visit(value, depth + 1)?,
                "additionalProperties" if value.is_boolean() => {}
                "type" | "description" | "title" | "enum" | "const" | "required" | "minimum"
                | "maximum" | "maxLength" | "minLength" | "maxItems" | "minItems" => {}
                _ => return Err(format!("Unsupported outputSchema keyword {key}")),
            }
        }
        Ok(())
    }
    visit(schema, 0)?;
    jsonschema::options()
        .with_draft(jsonschema::Draft::Draft7)
        .build(schema)
        .map_err(|_| "Invalid outputSchema".into())
}
