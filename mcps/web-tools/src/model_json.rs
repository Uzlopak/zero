//! Reject duplicate fields and model numbers that cannot round-trip safely.
use serde_json::Value;

// Leave space for the retained job and MCP response envelopes under serde's
// recursion limit, and keep later validation and serialization bounded.
pub(crate) fn safe_depth(value: &Value) -> bool {
    enum Children<'a> {
        Array(std::slice::Iter<'a, Value>),
        Object(serde_json::map::Values<'a>),
    }
    impl<'a> Iterator for Children<'a> {
        type Item = &'a Value;
        fn next(&mut self) -> Option<Self::Item> {
            match self {
                Self::Array(values) => values.next(),
                Self::Object(values) => values.next(),
            }
        }
    }
    fn children(value: &Value) -> Option<Children<'_>> {
        match value {
            Value::Array(values) => Some(Children::Array(values.iter())),
            Value::Object(values) => Some(Children::Object(values.values())),
            _ => None,
        }
    }
    const MAX_DEPTH: usize = 120;
    let mut pending = Vec::new();
    if let Some(root) = children(value) {
        pending.push(root);
    }
    while let Some(iter) = pending.last_mut() {
        if let Some(value) = iter.next() {
            if let Some(nested) = children(value) {
                if pending.len() >= MAX_DEPTH {
                    return false;
                }
                pending.push(nested);
            }
        } else {
            pending.pop();
        }
    }
    true
}
fn fields(value: &Value) -> usize {
    match value {
        Value::Object(o) => o.len() + o.values().map(fields).sum::<usize>(),
        Value::Array(a) => a.iter().map(fields).sum(),
        _ => 0,
    }
}
fn decimal_parts(raw: &str) -> Option<(bool, String, i64)> {
    let negative = raw.starts_with('-');
    let raw = raw.strip_prefix('-').unwrap_or(raw);
    let (mantissa, exponent) = raw.split_once(['e', 'E']).unwrap_or((raw, "0"));
    let exponent = exponent.parse::<i64>().ok()?;
    let (whole, fraction) = mantissa.split_once('.').unwrap_or((mantissa, ""));
    let digits = format!("{whole}{fraction}");
    let digits = digits.trim_start_matches('0');
    if digits.is_empty() {
        return Some((false, "0".into(), 0));
    }
    let trimmed = digits.trim_end_matches('0');
    let removed = digits.len() - trimmed.len();
    Some((
        negative,
        trimmed.to_owned(),
        exponent
            .checked_sub(fraction.len() as i64)?
            .checked_add(removed as i64)?,
    ))
}
fn exact_json_numbers(content: &str) -> bool {
    let bytes = content.as_bytes();
    let mut i = 0;
    let mut quoted = false;
    let mut escaped = false;
    while i < bytes.len() {
        let c = bytes[i];
        if quoted {
            if escaped {
                escaped = false
            } else if c == b'\\' {
                escaped = true
            } else if c == b'"' {
                quoted = false
            }
            i += 1;
            continue;
        }
        if c == b'"' {
            quoted = true;
            i += 1;
            continue;
        }
        if c == b'-' || c.is_ascii_digit() {
            let start = i;
            i += 1;
            while i < bytes.len()
                && (bytes[i].is_ascii_digit()
                    || matches!(bytes[i], b'.' | b'e' | b'E' | b'+' | b'-'))
            {
                i += 1;
            }
            let raw = &content[start..i];
            let Ok(number) = raw.parse::<f64>() else {
                return false;
            };
            if !number.is_finite() || decimal_parts(raw) != decimal_parts(&number.to_string()) {
                return false;
            }
            continue;
        }
        i += 1;
    }
    true
}
pub(crate) fn parse_json(content: &str, check_numbers: bool) -> Result<Value, String> {
    if check_numbers && content.chars().count() > 100000 {
        return Err("Model returned an incomplete or oversized answer".into());
    }
    let value: Value = serde_json::from_str(content).map_err(|error| {
        if error.to_string().starts_with("recursion limit exceeded") {
            "JSON nesting exceeds the supported depth"
        } else if error.to_string().starts_with("number out of range") {
            "Model returned a number outside the supported range"
        } else {
            "Expected valid JSON from the model"
        }
    })?;
    if !value.is_object() {
        return Err("Expected a JSON object from the model".into());
    }
    if !safe_depth(&value) {
        return Err("JSON nesting exceeds the supported depth".into());
    }
    let mut quoted = false;
    let mut escaped = false;
    let mut colons = 0;
    for c in content.chars() {
        if quoted && escaped {
            escaped = false;
            continue;
        }
        if quoted && c == '\\' {
            escaped = true;
            continue;
        }
        if c == '"' {
            quoted = !quoted;
        } else if !quoted && c == ':' {
            colons += 1;
        }
    }
    if fields(&value) != colons {
        return Err("Model returned duplicate JSON fields".into());
    }
    if check_numbers && !exact_json_numbers(content) {
        return Err("Model returned a number that cannot be preserved in JSON. Use strings for precise values.".into());
    }
    Ok(value)
}
pub fn parse_model_json(content: &str) -> Result<Value, String> {
    parse_json(content, true)
}
