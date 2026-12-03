use minijinja::value::Kwargs;
use minijinja::{Environment, Error, ErrorKind, State, Value};
use std::collections::hash_map::RandomState;
use std::hash::BuildHasher;

pub fn body(state: &State, kwargs: Kwargs) -> Result<Value, Error> {
    let caller: Value = kwargs.get("caller")?;
    kwargs.assert_all_used()?;
    caller.call(state, &[])
}

pub struct Rendered {
    pub text: String,
    pub spans: Vec<(usize, usize)>,
    pub decisions: Vec<u64>,
}

pub fn render(env: &Environment, context: Value, masked: bool, path: Option<&[u64]>) -> Result<Rendered, Error> {
    let (text, decisions) = crate::branches::render(env, context.clone(), path)?;
    if !masked {
        return Ok(Rendered { text, spans: Vec::new(), decisions });
    }

    // Observe only boundaries surviving in the final output. Identical text in a
    // different macro or a discarded capture cannot establish provenance.
    if let Ok(mut located) = locate_buffered(env, context.clone(), &decisions) {
        if located.text == text { located.decisions = decisions; return Ok(located); }
    }
    locate_by_character(env, context, text, decisions)
}

// A template can use a macro result both as text and in a length calculation.
// In that case inserted boundaries change its length. Replay with one private
// character per original scalar and require every unmarked scalar to agree.
fn locate_by_character(env: &Environment, context: Value, text: String, decisions: Vec<u64>) -> Result<Rendered, Error> {
    let unaligned = || Error::new(ErrorKind::InvalidOperation,
        "cannot align emitted generation spans with the unmodified chat text");
    let marker = ('\u{e000}'..='\u{f8ff}').find(|c| !text.contains(*c)).ok_or_else(unaligned)?;
    let mut tracked = env.clone();
    tracked.add_function("__zero_generation", move |state: &State, kwargs: Kwargs| {
        let value = body(state, kwargs)?;
        Ok(std::iter::repeat_n(marker, value.to_string().chars().count()).collect::<String>())
    });
    let (replay, _) = crate::branches::render(&tracked, context, Some(&decisions))?;
    let mut actual = text.char_indices();
    let mut spans = Vec::new();
    let mut start = None;
    for next in replay.chars() {
        let (offset, original) = actual.next().ok_or_else(unaligned)?;
        if next == marker {
            start.get_or_insert(offset);
        } else {
            if next != original { return Err(unaligned()); }
            if let Some(from) = start.take() { spans.push((from, offset)); }
        }
    }
    if actual.next().is_some() { return Err(unaligned()); }
    if let Some(from) = start { spans.push((from, text.len())); }
    Ok(Rendered { text, spans, decisions })
}

fn locate_buffered(env: &Environment, context: Value, decisions: &[u64]) -> Result<Rendered, Error> {
    // A render-local delimiter follows output through macro captures and includes.
    // Request strings can contain arbitrary Unicode, including NUL and control-token text.
    let delimiter = format!("\0[{}]\0", RandomState::new().hash_one(0u8));
    let mark = delimiter.clone();
    let mut tracked = env.clone();
    tracked.add_function("__zero_generation", move |state: &State, kwargs: Kwargs| {
        let value = body(state, kwargs)?;
        Ok(format!("{mark}+{value}{mark}-"))
    });
    let (output, _) = crate::branches::render(&tracked, context, Some(decisions))?;
    let mut text = String::with_capacity(output.len());
    let mut spans = Vec::new();
    let mut rest = output.as_str();
    let mut depth = 0usize;
    let mut start = 0;
    while let Some((before, after)) = rest.split_once(&delimiter) {
        text.push_str(before);
        if let Some(tail) = after.strip_prefix('+') {
            if depth == 0 { start = text.len(); }
            depth += 1;
            rest = tail;
        } else if let Some(tail) = after.strip_prefix('-').filter(|_| depth > 0) {
            depth -= 1;
            if depth == 0 && start < text.len() { spans.push((start, text.len())); }
            rest = tail;
        } else {
            return Err(Error::new(ErrorKind::InvalidOperation, "invalid generation boundary"));
        }
    }
    if depth != 0 {
        return Err(Error::new(ErrorKind::InvalidOperation, "unclosed generation boundary"));
    }
    text.push_str(rest);
    Ok(Rendered { text, spans, decisions: Vec::new() })
}
