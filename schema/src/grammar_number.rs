use crate::dfa::{Dfa, Op};
use crate::nfa::concat;
use serde_json::Value;
use std::collections::HashMap;

pub fn canonical_number(text: &str) -> Result<String, String> {
    let (negative, text) = if let Some(text) = text.strip_prefix('-') { (true, text) } else { (false, text) };
    let (mantissa, exponent) = text.split_once(['e', 'E']).unwrap_or((text, "0"));
    let exponent: i32 = exponent.parse().map_err(|_| "numeric exponent exceeds the GPU compiler limit")?;
    if exponent.unsigned_abs() > 2048 { return Err("numeric exponent exceeds the GPU compiler limit".into()); }
    let (integer, fraction) = mantissa.split_once('.').unwrap_or((mantissa, ""));
    let digits = format!("{integer}{fraction}");
    let point = integer.len() as i32 + exponent;
    if point.unsigned_abs() > 1024 || digits.len() > 2048 { return Err("numeric literal exceeds the GPU compiler digit budget".into()); }
    let (integer, fraction) = if point <= 0 { ("0".to_owned(), format!("{}{digits}", "0".repeat((-point) as usize))) }
        else if point as usize >= digits.len() { (format!("{digits}{}", "0".repeat(point as usize - digits.len())), String::new()) }
        else { (digits[..point as usize].into(), digits[point as usize..].into()) };
    let integer = integer.trim_start_matches('0');
    let integer = if integer.is_empty() { "0" } else { integer };
    let fraction = fraction.trim_end_matches('0');
    let sign = if negative && (integer != "0" || !fraction.is_empty()) { "-" } else { "" };
    Ok(if fraction.is_empty() { format!("{sign}{integer}") } else { format!("{sign}{integer}.{fraction}") })
}
pub fn canonical(value: &Value) -> Result<String, String> {
    match value {
        Value::Number(number) => canonical_number(&number.to_string()),
        Value::Array(values) => Ok(format!("[{}]", values.iter().map(canonical).collect::<Result<Vec<_>, _>>()?.join(","))),
        Value::Object(values) => {
            let mut fields = Vec::new();
            let mut names: Vec<_> = values.keys().collect(); names.sort();
            for name in names { fields.push(format!("{}:{}", serde_json::to_string(name).unwrap(), canonical(&values[name])?)); }
            Ok(format!("{{{}}}", fields.join(",")))
        }
        _ => serde_json::to_string(value).map_err(|error| error.to_string()),
    }
}
pub fn integer() -> Result<Dfa, String> { Dfa::regex("(?:0|-?[1-9][0-9]*)") }
pub fn number() -> Result<Dfa, String> {
    Dfa::regex("(?:0|-?[1-9][0-9]*|-?(?:0|[1-9][0-9]*)\\.[0-9]*[1-9])")
}

// Compares canonical, nonnegative decimal spellings without converting to floating point.
fn magnitude(bound: &str, less: bool, inclusive: bool) -> Result<Dfa, String> {
    let (integer, fraction) = bound.split_once('.').unwrap_or((bound, ""));
    let integer = integer.as_bytes(); let fraction = fraction.as_bytes();
    // phase, position, comparison; positions saturate after the bound's last digit.
    type State = (bool, usize, i8);
    let initial: State = (false, 0, 0);
    let mut states = vec![initial]; let mut ids = HashMap::from([(initial, 1u32)]);
    let mut out = Dfa::none(); out.start = 1; out.next.push([0; 256]); out.accept.push(false);
    let order = |state: State| {
        let (decimal, position, compare) = state;
        if !decimal {
            let compare = if position < integer.len() { -1 } else if position > integer.len() { 1 } else { compare };
            if compare == 0 && fraction.iter().any(|&byte| byte != b'0') { -1 } else { compare }
        } else if compare == 0 && fraction.get(position..).unwrap_or(&[]).iter().any(|&byte| byte != b'0') { -1 } else { compare }
    };
    let mut i = 0;
    while i < states.len() {
        let (decimal, position, compare) = states[i];
        let relation = order(states[i]);
        out.accept[i + 1] = (decimal || position != 0) &&
            (if less { relation < 0 } else { relation > 0 } || inclusive && relation == 0);
        let mut edges = Vec::new();
        for byte in b'0'..=b'9' {
            let target = if decimal {
                let expected = *fraction.get(position).unwrap_or(&b'0');
                (true, (position + 1).min(fraction.len()), if compare == 0 { byte.cmp(&expected) as i8 } else { compare })
            } else {
                let expected = *integer.get(position).unwrap_or(&b'0');
                (false, (position + 1).min(integer.len() + 1), if compare == 0 { byte.cmp(&expected) as i8 } else { compare })
            };
            edges.push((byte, target));
        }
        if !decimal && position != 0 {
            let relation = if position < integer.len() { -1 } else if position > integer.len() { 1 } else { compare };
            edges.push((b'.', (true, 0, relation)));
        }
        for (byte, target) in edges {
            let id = if let Some(&id) = ids.get(&target) { id } else {
                if states.len() >= crate::dfa::LIMIT { return Err("numeric comparison exceeds the DFA budget".into()); }
                let id = (states.len() + 1) as u32; ids.insert(target, id); states.push(target);
                out.next.push([0; 256]); out.accept.push(false); id
            };
            out.next[i + 1][byte as usize] = id;
        }
        i += 1;
    }
    Ok(out.trim())
}
pub fn comparison(bound: &Value, less: bool, inclusive: bool) -> Result<Dfa, String> {
    let text = canonical_number(&bound.to_string())?;
    let positive = Dfa::regex("(?:0|[1-9][0-9]*)(?:\\.[0-9]+)?")?;
    let negative = concat(&[Dfa::literal(b"-"), positive.clone()])?;
    if let Some(absolute) = text.strip_prefix('-') {
        let constrained = concat(&[Dfa::literal(b"-"), magnitude(absolute, !less, inclusive)?])?;
        if less { Ok(constrained) } else { constrained.product(&positive, Op::Or) }
    } else {
        let constrained = magnitude(&text, less, inclusive)?;
        if less { constrained.product(&negative, Op::Or) } else { Ok(constrained) }
    }
}
