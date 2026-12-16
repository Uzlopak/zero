use crate::dfa::{Dfa, Op};
use crate::grammar::Compiler;
use crate::grammar_shape::Shape;
use crate::nfa::{concat, Nfa};
use serde_json::{json, Value};
use std::collections::BTreeSet;

pub fn language(compiler: &mut Compiler, shape: &Shape, schema: &Value) -> Result<Dfa, String> {
    if !shape.types.contains("object") { return Ok(Dfa::none()); }
    let required: BTreeSet<&str> = schema.get("required").and_then(Value::as_array).into_iter()
        .flatten().filter_map(Value::as_str).collect();
    if required.iter().any(|name| !shape.properties.contains_key(*name)) { return Ok(Dfa::none()); }
    let names = schema.get("propertyNames").map(|schema| crate::compile(serde_json::to_string(schema).unwrap().as_bytes())).transpose()?;
    let mut fields = Vec::new();
    for (name, child) in &shape.properties {
        let mut value = compiler.universe(child)?;
        let mut declared = false;
        if let Some(property) = schema.get("properties").and_then(|properties| properties.get(name)) {
            value = value.product(&compiler.value(property, child)?, Op::And)?; declared = true;
        }
        if let Some(patterns) = schema.get("patternProperties").and_then(Value::as_object) {
            for (pattern, predicate) in patterns {
                let matcher = crate::compile(serde_json::to_string(&json!({"type":"string","pattern":pattern})).unwrap().as_bytes())?;
                if matcher.is_valid(&Value::String(name.clone())) {
                    value = value.product(&compiler.value(predicate, child)?, Op::And)?; declared = true;
                }
            }
        }
        if !declared {
            if let Some(additional) = schema.get("additionalProperties") {
                value = value.product(&compiler.value(additional, child)?, Op::And)?;
            }
        }
        if names.as_ref().is_some_and(|validator| !validator.is_valid(&Value::String(name.clone()))) { value = Dfa::none(); }
        let key = Dfa::literal(format!("{}:", serde_json::to_string(name).unwrap()).as_bytes());
        fields.push((required.contains(name.as_str()), concat(&[key, value])?));
    }
    let count = fields.len();
    let min = schema.get("minProperties").and_then(Value::as_u64).unwrap_or(0) as usize;
    let max = schema.get("maxProperties").and_then(Value::as_u64).unwrap_or(count as u64).min(count as u64) as usize;
    if min > max { return Ok(Dfa::none()); }
    let cap = if max < count { max.max(1) } else { min.max(1) };
    let mut nfa = Nfa::new(); let start = nfa.state()?; let end = nfa.state()?;
    let mut stages = Vec::new();
    for _ in 0..=count {
        let mut states = Vec::new(); for _ in 0..=cap { states.push(nfa.state()?); } stages.push(states);
    }
    nfa.embed(start, stages[0][0], &Dfa::literal(b"{"))?;
    for (i, (required, field)) in fields.iter().enumerate() {
        let mut entries = vec![None; cap+1];
        for used in 0..=cap {
            if !required { nfa.epsilon(stages[i][used], stages[i + 1][used]); }
            if used >= max { continue; }
            let next = (used + 1).min(cap);
            // Once the count saturates, both comma paths enter the same value.
            let entry = if let Some(id) = entries[next] { id } else {
                let id = nfa.state()?;
                nfa.embed(id, stages[i + 1][next], field)?;
                entries[next] = Some(id);
                id
            };
            if used == 0 { nfa.epsilon(stages[i][used], entry); }
            else { nfa.embed(stages[i][used], entry, &Dfa::literal(b","))?; }
        }
    }
    for used in min..=cap { if used <= max { nfa.embed(stages[count][used], end, &Dfa::literal(b"}"))?; } }
    nfa.finish(start, end)
}
