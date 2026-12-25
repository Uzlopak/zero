// Build large isolated values after boolean operations and determinization.
// 0xff is not a UTF-8 byte. A two-byte internal symbol stands for one whole
// value until we know its continuation in the final, deterministic graph.
use crate::dfa::{Dfa, LIMIT};
use serde_json::{json, Value};
use std::collections::{HashMap, HashSet};

#[derive(Clone, Copy, Hash, Eq, PartialEq)]
pub enum Leaf { Map, String { min: u32, max: u32 } }

// Closed tagged alternatives cannot overlap. This also avoids compiling the
// parameters of every other tool in the current branch's property universe.
pub fn disjoint(branches: &[Value]) -> bool {
    let mut tags = HashSet::new();
    let mut untagged = false;
    for branch in branches {
        if branch["type"] != "object" || branch["additionalProperties"] != false ||
           branch.get("patternProperties").is_some() { return false; }
        match branch["properties"].get("name") {
            Some(name) => {
                let Some(tag) = name["const"].as_str() else { return false };
                if !branch["required"].as_array().is_some_and(|keys| keys.iter().any(|k| k == "name"))
                    || !tags.insert(tag) { return false; }
            }
            None if !untagged => untagged = true,
            _ => return false,
        }
    }
    true
}

// Strings bounded at `counted_from` characters or more use the device counter; shorter bounds are spelled out.
pub fn lower(node: &mut Value, slots: &mut Vec<Leaf>, counted_from: u64) -> Result<(), String> {
    let Some(obj) = node.as_object_mut() else { return Ok(()) };
    if obj.len() == 1 {
        if let Some(branches) = obj.get_mut("oneOf").and_then(Value::as_array_mut) {
            if disjoint(branches) {
                for branch in branches { lower(branch, slots, counted_from)?; }
            }
            return Ok(());
        }
    }
    // Never pass a counter or map through negation, intersection, overlapping
    // alternatives or sibling predicates that would inspect the same value.
    let simple = |allowed: &[&str]| obj.keys().all(|key|
        matches!(key.as_str(),"type"|"$schema"|"$comment"|"description"|"title"|"default"|"examples"|
            "deprecated"|"readOnly"|"writeOnly") || allowed.contains(&key.as_str()));
    let leaf = match obj.get("type").and_then(Value::as_str) {
        Some("object") if simple(&["properties","additionalProperties","required","minProperties","maxProperties"]) => {
            if obj.get("properties").and_then(Value::as_object).is_none_or(|fields| fields.is_empty())
                && simple(&["properties","additionalProperties"])
                && obj.get("additionalProperties").is_none_or(|v| v == true || v.as_object().is_some_and(|o| o.is_empty())) {
                Leaf::Map
            } else {
                if let Some(fields) = obj.get_mut("properties").and_then(Value::as_object_mut) {
                    for child in fields.values_mut() { lower(child, slots, counted_from)?; }
                }
                return Ok(());
            }
        }
        Some("array") if simple(&["items","minItems","maxItems"]) => {
            if let Some(item) = obj.get_mut("items") { lower(item, slots, counted_from)?; }
            return Ok(());
        }
        Some("string") if simple(&["minLength","maxLength"]) => {
            let Some(max) = obj.get("maxLength").and_then(Value::as_u64) else { return Ok(()) };
            let min = match obj.get("minLength") {
                None => 0,
                Some(n) => n.as_u64().ok_or("unsupported string length bound")?,
            };
            if max < counted_from || max < min { return Ok(()); }
            if max > 65535 { return Err("GPU string counter exceeds 65535 characters".into()); }
            Leaf::String { min: min as u32, max: max as u32 }
        }
        _ => return Ok(()),
    };
    if slots.len() >= 255 { return Err("too many dynamic grammar values".into()); }
    *node = json!({"type":format!("@{}",slots.len())});
    slots.push(leaf);
    Ok(())
}

pub fn state(graph: &mut Dfa) -> Result<u32, String> {
    if graph.next.len() > LIMIT { return Err("dynamic grammar exceeds the DFA state limit".into()); }
    let id = graph.next.len() as u32;
    graph.next.push([0; 256]);
    graph.accept.push(false);
    Ok(id)
}

// Edge bits 15:14 select load, retain, consume or finish. The high half of
// the running state holds remaining Unicode scalars, even across token splits.
fn counted(graph: &mut Dfa, end: u32, min: u32, max: u32) -> Result<u32, String> {
    let unit = Dfa::regex(crate::grammar_string::UNIT)?;
    let mut ids = vec![0; unit.next.len()];
    let body = state(graph)?;
    for (i, id) in ids.iter_mut().enumerate().skip(1) {
        *id = if unit.accept[i] || i == unit.start as usize { body } else { state(graph)? };
    }
    for (i, row) in unit.next.iter().enumerate().skip(1) {
        if unit.accept[i] { continue; }
        let op = if i == unit.start as usize { 0x8000 } else { 0x4000 };
        for (byte, &to) in row.iter().enumerate() {
            if to != 0 { graph.next[ids[i] as usize][byte] = op | ids[to as usize]; }
        }
    }
    graph.next[body as usize][b'"' as usize] = ((max-min)<<16) | 0xc000 | end;
    Ok((max<<16) | body)
}

pub fn install(graph: &mut Dfa, slots: &[Leaf]) -> Result<(), String> {
    if slots.is_empty() { return Ok(()); }
    let mut cache = HashMap::new();
    for from in 1..graph.next.len() {
        let marker = std::mem::take(&mut graph.next[from][255]) as usize;
        if marker == 0 { continue; }
        let mut edges = graph.next[marker].iter().enumerate().filter(|(_, target)| **target != 0);
        let Some((index, &end)) = edges.next() else { return Err("empty dynamic value".into()) };
        if edges.next().is_some() || index >= slots.len() { return Err("ambiguous dynamic value".into()); }
        let leaf = slots[index];
        let byte = match leaf { Leaf::Map => b'{', Leaf::String {..} => b'"' } as usize;
        if graph.next[from][byte] != 0 { return Err("overlapping dynamic value".into()); }
        let start = if let Some(&id) = cache.get(&(leaf,end)) { id } else {
            let id = match leaf {
                Leaf::Map => crate::grammar_map::build(graph, end)?,
                Leaf::String {min,max} => counted(graph, end, min, max)?,
            };
            cache.insert((leaf,end),id);
            id
        };
        graph.next[from][byte] = start;
    }
    Ok(())
}
