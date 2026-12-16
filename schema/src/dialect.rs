use jsonschema::Draft;
use serde_json::Value;

pub fn draft(schema: &Value) -> Result<Draft, String> {
    match schema.get("$schema") {
        None => Ok(Draft::Draft202012),
        Some(uri) => match uri.as_str().unwrap_or("").trim_end_matches('#') {
            "https://json-schema.org/draft/2020-12/schema" => Ok(Draft::Draft202012),
            "http://json-schema.org/draft-07/schema" | "https://json-schema.org/draft-07/schema" => Ok(Draft::Draft7),
            _ => Err("expected JSON Schema Draft 7 or Draft 2020-12".into()),
        }
    }
}

// Convert the shared generation subset before embedding a tool in a 2020-12
// envelope. Draft 7 references replace their entire containing schema.
pub fn normalize(root: &mut Value) -> Result<(), String> {
    if draft(root)? != Draft::Draft7 { return Ok(()); }
    fn visit(node: &mut Value) -> Result<(), String> {
        let Some(obj) = node.as_object_mut() else { return Ok(()) };
        obj.remove("$schema");
        if obj.contains_key("$ref") {
            obj.retain(|key, _| matches!(key.as_str(), "$ref" | "definitions" | "$id"));
        }
        for (key, value) in obj {
            match key.as_str() {
                "properties" | "patternProperties" | "definitions" => {
                    if let Some(fields) = value.as_object_mut() {
                        for child in fields.values_mut() { visit(child)?; }
                    }
                }
                "allOf" | "anyOf" | "oneOf" => {
                    if let Some(items) = value.as_array_mut() {
                        for child in items { visit(child)?; }
                    }
                }
                "items" if value.is_array() => return Err("Draft 7 tuple items are validation-only".into()),
                "items" | "additionalProperties" | "contains" | "propertyNames" |
                "not" | "if" | "then" | "else" => visit(value)?,
                "dependencies" | "additionalItems" | "prefixItems" | "dependentRequired" |
                "dependentSchemas" | "minContains" | "maxContains" | "unevaluatedItems" |
                "unevaluatedProperties" => return Err(format!("unsupported Draft 7 generation keyword '{key}'")),
                _ => {}
            }
        }
        Ok(())
    }
    visit(root)
}
