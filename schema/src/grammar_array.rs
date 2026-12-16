use crate::dfa::{Dfa, Op};
use crate::grammar::Compiler;
use crate::grammar_shape::Shape;
use crate::nfa::Nfa;
use serde_json::Value;
use std::collections::HashMap;

pub fn language(compiler: &mut Compiler, shape: &Shape, schema: &Value) -> Result<Dfa, String> {
    if !shape.types.contains("array") { return Ok(Dfa::none()); }
    if schema.get("uniqueItems").and_then(Value::as_bool) == Some(true) {
        return Err("uniqueItems needs a finite-item GPU grammar and is unsupported in this profile".into());
    }
    let min = schema.get("minItems").and_then(Value::as_u64).unwrap_or(0) as usize;
    let max = schema.get("maxItems").and_then(Value::as_u64).map(|value| value as usize);
    if max.is_some_and(|max| max < min) { return Ok(Dfa::none()); }
    let Some(child) = shape.item.as_deref() else {
        return Ok(if min == 0 { Dfa::literal(b"[]") } else { Dfa::none() });
    };
    let prefix = schema.get("prefixItems").and_then(Value::as_array);
    let prefix = prefix.map(Vec::as_slice).unwrap_or(&[]);
    let limit = max.unwrap_or(min.max(prefix.len()).max(1));
    if limit > 256 { return Err("GPU array cardinality exceeds 256 tracking positions".into()); }
    let contains = schema.get("contains").map(|predicate| compiler.value(predicate, child)).transpose()?;
    let min_contains = if contains.is_some() { schema.get("minContains").and_then(Value::as_u64).unwrap_or(1) as usize } else { 0 };
    let max_contains = if contains.is_some() { schema.get("maxContains").and_then(Value::as_u64).map(|value| value as usize) } else { None };
    if min_contains > 32 || max_contains.is_some_and(|value| value > 32) { return Err("GPU contains count exceeds 32".into()); }
    let contains_cap = max_contains.unwrap_or(min_contains);
    let mut values = Vec::new();
    for position in 0..=prefix.len() {
        let predicate = prefix.get(position).or_else(|| schema.get("items")).unwrap_or(&Value::Bool(true));
        let item = compiler.value(predicate, child)?;
        let (yes, no) = if let Some(contains) = &contains {
            (item.product(contains, Op::And)?, item.product(contains, Op::Minus)?)
        } else { (Dfa::none(), item) };
        values.push((yes, no));
    }
    let mut nfa = Nfa::new(); let start = nfa.state()?; let end = nfa.state()?;
    let first = nfa.state()?;
    nfa.embed(start, first, &Dfa::literal(b"["))?;
    let mut work = vec![((0usize, 0usize), first)];
    let mut ids = HashMap::from([((0usize, 0usize), first)]);
    let mut entries = HashMap::new();
    let mut i = 0;
    while i < work.len() {
        let ((position, found), state) = work[i];
        if position >= min && found >= min_contains && max_contains.is_none_or(|max| found <= max) {
            nfa.embed(state, end, &Dfa::literal(b"]"))?;
        }
        if max.is_some_and(|max| position >= max) { i += 1; continue; }
        let (yes, no) = &values[position.min(prefix.len())];
        for (matches, value) in [(true, yes), (false, no)] {
            if value.start == 0 || matches && max_contains.is_some_and(|max| found >= max) { continue; }
            let next_found = if matches { (found + 1).min(contains_cap) } else { found };
            let next_position = (position + 1).min(limit);
            let key = (next_position, next_found);
            let next = if let Some(&next) = ids.get(&key) { next } else {
                if work.len() >= 2048 { return Err("GPU array counting exceeds its state budget".into()); }
                let next = nfa.state()?; ids.insert(key, next); work.push((key, next)); next
            };
            let slot = (position.min(prefix.len()),matches,next);
            let entry = if let Some(&id) = entries.get(&slot) { id } else {
                let id = nfa.state()?;
                nfa.embed(id,next,value)?;
                entries.insert(slot,id);
                id
            };
            if position == 0 { nfa.epsilon(state,entry); }
            else { nfa.embed(state,entry,&Dfa::literal(b","))?; }
        }
        i += 1;
    }
    nfa.finish(start, end)
}
