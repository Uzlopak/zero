use serde_json::{json, Value};
use std::cell::OnceCell;
use std::collections::{BTreeMap, BTreeSet};
use crate::dfa::Dfa;

pub struct Shape {
    pub types: BTreeSet<String>,
    pub properties: BTreeMap<String, Shape>,
    pub item: Option<Box<Shape>>,
    pub constants: Vec<Value>,
    pub universe: OnceCell<Dfa>,
}
fn gather<'a>(schema: &'a Value, nodes: &mut Vec<&'a Value>) {
    nodes.push(schema);
    for key in ["allOf", "anyOf", "oneOf"] {
        if let Some(items) = schema.get(key).and_then(Value::as_array) {
            for item in items { gather(item, nodes); }
        }
    }
    for key in ["not", "if", "then", "else"] {
        if let Some(item) = schema.get(key) { gather(item, nodes); }
    }
    if let Some(dependencies) = schema.get("dependentSchemas").and_then(Value::as_object) {
        for dependency in dependencies.values() { gather(dependency, nodes); }
    }
}
fn sample(value: &Value) -> Value {
    match value {
        Value::Object(object) => {
            let properties: serde_json::Map<String, Value> = object.iter().map(|(key, value)| (key.clone(), sample(value))).collect();
            json!({"type":"object","properties":properties,"additionalProperties":false})
        }
        Value::Array(values) if values.is_empty() => json!({"type":"array","maxItems":0}),
        Value::Array(values) => json!({"type":"array","items":{"anyOf":values.iter().map(sample).collect::<Vec<_>>()}}),
        Value::String(_) => json!({"type":"string"}),
        Value::Number(_) => json!({"type":"number"}),
        Value::Bool(_) => json!({"type":"boolean"}),
        Value::Null => json!({"type":"null"}),
    }
}
impl Shape {
    pub fn infer(schemas: &[&Value], depth: usize) -> Result<Self, String> {
        if depth >= 16 { return Err("GPU schema nesting exceeds 16 value levels".into()); }
        let mut nodes = Vec::new();
        for schema in schemas { gather(schema, &mut nodes); }
        let mut samples = Vec::new(); let mut constants = Vec::new();
        for node in &nodes {
            if let Some(value) = node.get("const") { samples.push(sample(value)); constants.push(value.clone()); }
            if let Some(values) = node.get("enum").and_then(Value::as_array) {
                for value in values { samples.push(sample(value)); constants.push(value.clone()); }
            }
        }
        nodes.extend(samples.iter());
        let mut types = BTreeSet::new(); let mut fields = BTreeMap::<String, Vec<&Value>>::new();
        let mut items = Vec::new();
        for node in &nodes {
            if let Some(kind) = node.get("type") {
                if let Some(kind) = kind.as_str() { types.insert(kind.to_owned()); }
                if let Some(kinds) = kind.as_array() { for kind in kinds {
                    if let Some(kind) = kind.as_str() { types.insert(kind.to_owned()); }
                } }
            } else {
                if node.get("properties").is_some() || node.get("required").is_some() { types.insert("object".into()); }
                if node.get("items").is_some() || node.get("prefixItems").is_some() { types.insert("array".into()); }
                if node.get("pattern").is_some() || node.get("minLength").is_some() { types.insert("string".into()); }
            }
            if let Some(properties) = node.get("properties").and_then(Value::as_object) {
                for (key, value) in properties { fields.entry(key.clone()).or_default().push(value); }
            }
            if let Some(required) = node.get("required").and_then(Value::as_array) {
                for key in required { if let Some(key) = key.as_str() { fields.entry(key.into()).or_default(); } }
            }
            if let Some(item) = node.get("items") { items.push(item); }
            if let Some(item) = node.get("contains") { items.push(item); }
            if let Some(prefix) = node.get("prefixItems").and_then(Value::as_array) { items.extend(prefix.iter()); }
        }
        if types.is_empty() {
            if schemas.iter().all(|node| node.as_bool() == Some(false)) { types.insert("null".into()); }
            else { return Err("GPU grammar needs explicit value types or finite enum/const values".into()); }
        }
        if fields.len() > 32 { return Err("GPU object grammar exceeds 32 declared properties".into()); }
        let mut properties = BTreeMap::new();
        for (key, mut schemas) in fields {
            for node in &nodes {
                if let Some(additional) = node.get("additionalProperties").filter(|value| value.is_object()) { schemas.push(additional); }
                if let Some(patterns) = node.get("patternProperties").and_then(Value::as_object) {
                    for (pattern, value) in patterns {
                        let test = crate::compile(serde_json::to_string(&json!({"type":"string","pattern":pattern})).unwrap().as_bytes())?;
                        if test.is_valid(&Value::String(key.clone())) { schemas.push(value); }
                    }
                }
            }
            properties.insert(key, Self::infer(&schemas, depth + 1)?);
        }
        if types.contains("object") && properties.is_empty() && !nodes.iter().any(|node|
            node.get("additionalProperties").and_then(Value::as_bool) == Some(false) || node.get("maxProperties").and_then(Value::as_u64) == Some(0)) {
            return Err("GPU object grammar requires declared properties or a closed empty object".into());
        }
        let item = if types.contains("array") && !items.is_empty() { Some(Box::new(Self::infer(&items, depth + 1)?)) }
            else if types.contains("array") && !nodes.iter().any(|node| node.get("maxItems").and_then(Value::as_u64) == Some(0)) {
                return Err("GPU array grammar requires a typed items schema".into());
            } else { None };
        Ok(Self { types, properties, item, constants, universe: OnceCell::new() })
    }
}

pub fn expand(schema: &Value) -> Result<Value, String> {
    fn visit(node: &Value, root: &Value, path: &mut BTreeSet<String>, depth: usize) -> Result<Value, String> {
        if depth > 64 { return Err("GPU schema expansion exceeds 64 levels".into()); }
        if node.is_boolean() { return Ok(node.clone()); }
        let object = node.as_object().ok_or("a schema must be an object or boolean")?;
        if depth != 0 && object.contains_key("$id") { return Err("nested schema resources are not supported by this GPU profile".into()); }
        let mut result = serde_json::Map::new();
        for (key, value) in object {
            let value = match key.as_str() {
                "$defs" | "definitions" => continue,
                "$ref" => {
                    let reference = value.as_str().ok_or("invalid local reference")?;
                    let pointer = reference.strip_prefix('#').filter(|text| text.starts_with('/')).ok_or("GPU references must be local JSON Pointers")?;
                    if !path.insert(reference.into()) { return Err("recursive schemas need a pushdown grammar and are not supported by this GPU profile".into()); }
                    let target = root.pointer(pointer).ok_or("unresolved local schema reference")?;
                    let expanded = visit(target, root, path, depth + 1)?;
                    path.remove(reference);
                    // A $ref and its siblings both apply, regardless of member order.
                    let mut children = result.remove("allOf").and_then(|v| v.as_array().cloned()).unwrap_or_default();
                    children.push(expanded);
                    result.insert("allOf".into(), Value::Array(children)); continue;
                }
                "properties" | "patternProperties" | "dependentSchemas" => {
                    let mut children = serde_json::Map::new();
                    for (name, child) in value.as_object().ok_or("invalid schema dictionary")? {
                        children.insert(name.clone(), visit(child, root, path, depth + 1)?);
                    }
                    Value::Object(children)
                }
                "allOf" | "anyOf" | "oneOf" | "prefixItems" => {
                    let mut children = Vec::new();
                    for child in value.as_array().ok_or("invalid schema list")? { children.push(visit(child, root, path, depth + 1)?); }
                    if key == "allOf" { if let Some(prior) = result.remove("allOf").and_then(|v| v.as_array().cloned()) { children.extend(prior); } }
                    Value::Array(children)
                }
                "items" | "contains" | "additionalProperties" | "propertyNames" | "not" | "if" | "then" | "else" => visit(value, root, path, depth + 1)?,
                _ => value.clone(),
            };
            result.insert(key.clone(), value);
        }
        Ok(Value::Object(result))
    }
    let mut root = schema.clone();
    crate::dialect::normalize(&mut root)?;
    visit(&root, &root, &mut BTreeSet::new(), 0)
}
