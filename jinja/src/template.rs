use minijinja::machinery::{tokenize, Token};
use minijinja::{context, Environment, Error, ErrorKind, Value};
use std::fmt::Write;

use crate::tojson::tojson;

pub type Chat = Environment<'static>;

fn translate(source: &str) -> Result<String, Error> {
    // At inference a generation block emits its body. Replace only statement names
    // identified by the lexer, preserving whitespace controls, raw blocks and strings.
    let mut translated = String::new();
    let mut offset = 0;
    let mut after_start = false;
    for token in tokenize(source, false, Default::default(), Default::default()) {
        let (token, span) = token?;
        if after_start {
            let replacement = match token {
                Token::Ident("generation") => Some("call __zero_generation()"),
                Token::Ident("endgeneration") => Some("endcall"),
                _ => None,
            };
            if let Some(replacement) = replacement {
                translated.push_str(&source[offset..span.start_offset as usize]);
                translated.push_str(replacement);
                offset = span.end_offset as usize;
            }
        }
        after_start = matches!(token, Token::BlockStart);
    }
    translated.push_str(&source[offset..]);
    Ok(translated)
}

pub fn compile(source: &str, directory: &str) -> Result<Chat, Error> {
    let mut env = Environment::new();
    if !directory.is_empty() {
        let root = std::fs::canonicalize(directory).map_err(|e|
            Error::new(ErrorKind::InvalidOperation, "cannot open Jinja directory").with_source(e))?;
        if !root.is_dir() {
            return Err(Error::new(ErrorKind::InvalidOperation, "expected a Jinja directory"));
        }
        env.set_loader(move |name| {
            let path = std::path::Path::new(name);
            if name.contains('\\') || path.components().any(|c| !matches!(c, std::path::Component::Normal(_))) {
                return Err(Error::new(ErrorKind::InvalidOperation, "expected a relative template name"));
            }
            let file = match root.join(path).canonicalize() {
                Ok(file) => file,
                Err(e) if e.kind() == std::io::ErrorKind::NotFound => return Ok(None),
                Err(e) => return Err(Error::new(ErrorKind::InvalidOperation, "cannot open template").with_source(e)),
            };
            if !file.starts_with(&root) {
                return Err(Error::new(ErrorKind::InvalidOperation, "template outside Jinja directory"));
            }
            let source = std::fs::read_to_string(file).map_err(|e|
                Error::new(ErrorKind::InvalidOperation, "cannot read template").with_source(e))?;
            translate(&source).map(Some)
        });
    }
    env.set_trim_blocks(true);
    env.set_lstrip_blocks(true);
    env.set_fuel(Some(1_000_000));
    env.add_function("__zero_generation", crate::generation::body);
    env.add_function("strftime_now", crate::strftime_now);
    env.add_function(
        "raise_exception",
        |reason: String| -> Result<Value, Error> {
            Err(Error::new(ErrorKind::InvalidOperation, reason))
        },
    );
    env.add_filter("tojson", tojson);
    env.set_formatter(|out, state, value| {
        if value.is_number() && !value.is_integer() {
            let n = f64::try_from(value.clone())?;
            if n != 0.0 && n.abs() < 1e-4 {
                let scientific = format!("{n:e}");
                if let Some((mantissa, exponent)) = scientific.split_once('e') {
                    if let Ok(e) = exponent.parse::<i32>() {
                        return Ok(write!(out, "{mantissa}e{e:+03}")?);
                    }
                }
            }
        }
        minijinja::escape_formatter(out, state, value)
    });
    env.add_template_owned("chat", translate(source)?)?;
    Ok(env)
}

// Untrusted message text can contain any bytes, including literal Inkling control
// spellings. Protect their opening byte before rendering. Zero reverses these
// escapes in ordinary text after identifying template-authored control tokens.
fn literal(bytes: &[u8]) -> String {
    let mut text = String::with_capacity(bytes.len());
    for chunk in bytes.utf8_chunks() {
        for c in chunk.valid().chars() {
            match c {
                '<' => text.push_str("\x003c"),
                '\0' => text.push_str("\x0000"),
                _ => text.push(c),
            }
        }
        for b in chunk.invalid() {
            write!(text, "\0{b:02x}").expect("writing to a String");
        }
    }
    text
}

pub fn render(
    env: &Chat,
    user: &[u8],
    system: Option<&[u8]>,
    first: bool,
    effort: f64,
) -> Result<String, Error> {
    let template = env.get_template("chat")?;
    let message = |role: &str, content: String| context! { role => role, content => content };
    let run = |messages: &[Value]| {
        template.render(context! {
            messages => messages, reasoning_effort => effort, add_generation_prompt => false,
            tools => Value::from(()), documents => Value::from(()),
        })
    };
    let mut messages = Vec::new();
    if first {
        if let Some(system) = system {
            messages.push(message("system", literal(system)));
        }
    }
    messages.push(message("user", literal(user)));
    let mut result = run(&messages)?;
    if !first {
        // Inkling emits the effort preamble only once in a conversation. Its
        // user header marks the start of the suffix needed by the live KV cache.
        let start = result.find("<|message_user|>").ok_or_else(|| {
            Error::new(ErrorKind::InvalidOperation, "missing Inkling user header")
        })?;
        result.drain(..start);
    }
    Ok(result)
}
