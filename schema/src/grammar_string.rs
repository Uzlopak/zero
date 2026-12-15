use crate::dfa::{Dfa, Op};
use regex_syntax::hir::{Class, ClassUnicode, ClassUnicodeRange, Hir, HirKind, Look};
use serde_json::Value;

// One canonical JSON-encoded Unicode scalar, including the canonical control escapes.
pub const UNIT: &str = r#"(?:[^"\x00-\x1f\\]|\\["\\bfnrt]|\\u00(?:0[0-7bef]|1[0-9a-f]))"#;
fn literal(character: char) -> String {
    let text = serde_json::to_string(&character.to_string()).unwrap();
    regex_syntax::escape(&text[1..text.len() - 1])
}
fn mapped(hir: &Hir) -> Result<String, String> {
    Ok(match hir.kind() {
        HirKind::Empty => String::new(),
        HirKind::Literal(text) => {
            let text = std::str::from_utf8(&text.0).map_err(|_| "GPU patterns require valid Unicode literals")?;
            text.chars().map(literal).collect::<Vec<_>>().join("")
        }
        HirKind::Class(class) => {
            let ranges: Vec<(u32, u32)> = match class {
                Class::Unicode(class) => class.iter().map(|range| (range.start() as u32, range.end() as u32)).collect(),
                Class::Bytes(class) => class.iter().map(|range| (range.start() as u32, range.end() as u32)).collect(),
            };
            let mut raw = Vec::new(); let mut choices = Vec::new();
            for (start, end) in ranges {
                for code in start..=end.min(31) { if let Some(character) = char::from_u32(code) { choices.push(literal(character)); } }
                for code in [34u32, 92] { if start <= code && code <= end { choices.push(literal(char::from_u32(code).unwrap())); } }
                for (low, high) in [(32, 33), (35, 91), (93, 0x10ffff)] {
                    let a = start.max(low); let b = end.min(high);
                    if a <= b { raw.push(ClassUnicodeRange::new(char::from_u32(a).ok_or("invalid character range")?, char::from_u32(b).ok_or("invalid character range")?)); }
                }
            }
            if !raw.is_empty() { choices.push(Hir::class(Class::Unicode(ClassUnicode::new(raw))).to_string()); }
            if choices.is_empty() { return Err("empty character class".into()); }
            format!("(?:{})", choices.join("|"))
        }
        HirKind::Capture(capture) => mapped(&capture.sub)?,
        HirKind::Concat(parts) => parts.iter().map(mapped).collect::<Result<Vec<_>, _>>()?.join(""),
        HirKind::Alternation(parts) => format!("(?:{})", parts.iter().map(mapped).collect::<Result<Vec<_>, _>>()?.join("|")),
        HirKind::Repetition(repeat) => {
            let suffix = match repeat.max { Some(max) => format!("{{{},{max}}}", repeat.min), None => format!("{{{},}}", repeat.min) };
            format!("(?:{}){suffix}", mapped(&repeat.sub)?)
        }
        HirKind::Look(_) => return Err("GPU patterns support anchors only at alternative boundaries".into()),
    })
}
fn pattern(hir: &Hir) -> Result<Dfa, String> {
    if let HirKind::Alternation(parts) = hir.kind() {
        let mut out = Dfa::none();
        for part in parts { out = out.product(&pattern(part)?, Op::Or)?; }
        return Ok(out);
    }
    let mut parts: Vec<&Hir> = match hir.kind() { HirKind::Concat(parts) => parts.iter().collect(), _ => vec![hir] };
    let start = parts.first().is_some_and(|part| matches!(part.kind(), HirKind::Look(Look::Start)));
    let end = parts.last().is_some_and(|part| matches!(part.kind(), HirKind::Look(Look::End)));
    if start { parts.remove(0); } if end && !parts.is_empty() { parts.pop(); }
    let middle = parts.into_iter().map(mapped).collect::<Result<Vec<_>, _>>()?.join("");
    let prefix = if start { String::new() } else { format!("{UNIT}*") };
    let suffix = if end { String::new() } else { format!("{UNIT}*") };
    Dfa::regex(&format!("\"{prefix}{middle}{suffix}\""))
}
pub fn language(schema: &Value) -> Result<Dfa, String> {
    let min = schema.get("minLength").and_then(Value::as_u64).unwrap_or(0);
    let max = schema.get("maxLength").and_then(Value::as_u64);
    if min > 4096 || max.is_some_and(|max| max > 4096) { return Err("GPU string length constraint exceeds 4096 characters".into()); }
    if max.is_some_and(|max| max < min) { return Ok(Dfa::none()); }
    let length = match max { Some(max) => format!("{{{min},{max}}}"), None => format!("{{{min},}}") };
    let mut out = Dfa::regex(&format!("\"{UNIT}{length}\""))?;
    if let Some(source) = schema.get("pattern").and_then(Value::as_str) {
        let mut class = false; let mut escaped = false;
        for character in source.chars() {
            if escaped {
                if character.is_ascii_alphanumeric() && !"nrtf".contains(character) { return Err("GPU patterns require explicit literals and character ranges".into()); }
                escaped = false; continue;
            }
            match character { '\\' => escaped = true, '[' => class = true, ']' => class = false,
                '.' if !class => return Err("GPU patterns require an explicit character class instead of dot".into()), _ => {} }
        }
        if source.contains("(?") && !source.contains("(?:") { return Err("GPU pattern lookarounds and flags are unsupported".into()); }
        let hir = regex_syntax::Parser::new().parse(source).map_err(|e| e.to_string())?;
        out = out.product(&pattern(&hir)?, Op::And)?;
    }
    Ok(out)
}
