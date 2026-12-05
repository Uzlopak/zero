use minijinja::machinery::{tokenize, Token};
use minijinja::{Environment, Error, ErrorKind, Value};
use std::fmt::Write;

use crate::tojson::tojson;

pub type Chat = Environment<'static>;

fn translate(source: &str, name: &str) -> Result<String, Error> {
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
    crate::branch_expr::instrument(translated, name)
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
            translate(&source, name).map(Some)
        });
    }
    env.set_auto_escape_callback(|_| minijinja::AutoEscape::None);
    env.set_trim_blocks(true);
    env.set_lstrip_blocks(true);
    env.set_fuel(Some(1_000_000));
    env.add_filter("__zero_condition", crate::branches::condition);
    env.add_function("__zero_generation", crate::generation::body);
    env.add_function("strftime_now", crate::strftime_now);
    env.add_function(
        "raise_exception",
        |reason: String| -> Result<Value, Error> {
            Err(Error::new(ErrorKind::InvalidOperation, reason).with_source(UserRejection))
        },
    );
    env.add_filter("tojson", tojson);
    env.set_unknown_method_callback(crate::pycompat::method);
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
    env.add_template_owned("chat", translate(source, "chat")?)?;
    Ok(env)
}

#[derive(Debug)]
pub struct UserRejection;
impl std::fmt::Display for UserRejection {
    fn fmt(&self, out: &mut std::fmt::Formatter) -> std::fmt::Result { out.write_str("chat input rejected") }
}
impl std::error::Error for UserRejection {}
