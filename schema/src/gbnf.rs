// Only escaped Unicode terminals become regexes. Rule references and repetition
// compile to a graph before the device sees any part of the grammar.

use crate::gbnf_graph::{self, Expr};
use std::collections::BTreeMap;
use std::iter::Peekable;
use std::str::Chars;

type Parsed<T> = Result<T, String>;

struct Reader<'a>(Peekable<Chars<'a>>, u32, &'a dyn Fn(&str) -> i32);
impl Reader<'_> {
    fn peek(&mut self) -> Option<char> { self.0.peek().copied() }
    fn take(&mut self, c: char) -> bool { self.0.next_if_eq(&c).is_some() }
    fn space(&mut self) { while self.0.next_if(|c| matches!(c, ' ' | '\t')).is_some() {} }
    fn character(&mut self) -> Parsed<char> {
        let c = self.0.next().ok_or("unfinished character")?;
        if c != '\\' { return Ok(c); }
        match self.0.next().ok_or("unfinished escape")? {
            'n' => Ok('\n'), 'r' => Ok('\r'), 't' => Ok('\t'),
            c @ ('\\' | '"' | '[' | ']' | '^' | '-') => Ok(c),
            c @ ('x' | 'u' | 'U') => {
                let mut code = 0;
                for _ in 0..match c { 'x' => 2, 'u' => 4, _ => 8 } {
                    let digit = self.0.next().and_then(|d| d.to_digit(16)).ok_or("bad hex escape")?;
                    code = code * 16 + digit;
                }
                char::from_u32(code).ok_or_else(|| "invalid Unicode scalar".into())
            }
            c => Err(format!("unsupported escape \\{c}")),
        }
    }
    fn terminal(&mut self, class: bool) -> Parsed<String> {
        let mut out = String::new();
        if class {
            out.push('[');
            if self.take('^') { out.push('^'); }
            if self.peek() == Some(']') { return Err("empty character class".into()); }
        }
        while !self.take(if class { ']' } else { '"' }) {
            let from = self.character()?;
            out.push_str(&format!(r"\x{{{:x}}}", from as u32));
            if class && self.take('-') {
                if self.peek() == Some(']') { out.push_str(r"\x{2d}"); continue; }
                let to = self.character()?;
                if to < from { return Err("reversed character range".into()); }
                out.push_str(&format!(r"-\x{{{:x}}}", to as u32));
            }
        }
        if class { out.push(']'); }
        Ok(out)
    }
    fn token(&mut self) -> Parsed<Expr> {
        let negate = self.take('!');
        if !self.take('<') { return Err("expected a token after !".into()); }
        let mut text = String::new();
        while !self.take('>') { text.push(self.0.next().ok_or("unfinished token")?); }
        let mut ranges = Vec::new();
        if text.starts_with('[') {
            let ids = text.strip_prefix('[').and_then(|s| s.strip_suffix(']')).ok_or("invalid token list")?;
            let parse = |s: &str| s.trim().parse::<u32>().ok().filter(|n| *n < self.1)
                .ok_or_else(|| format!("invalid token ID '{s}' for this vocabulary"));
            for part in ids.split(',') {
                let (lo, hi) = part.split_once('-').unwrap_or((part, part));
                let (lo, hi) = (parse(lo)?, parse(hi)?);
                if lo > hi { return Err("reversed token range".into()); }
                ranges.push((lo, hi));
            }
        } else {
            let id = (self.2)(&format!("<{text}>"));
            if id < 0 || id as u32 >= self.1 { return Err(format!("<{text}> must encode as one token")); }
            ranges.push((id as u32, id as u32));
        }
        Ok(Expr::Token(negate, ranges))
    }
    fn count(&mut self) -> Parsed<usize> {
        let mut number = String::new();
        while let Some(c) = self.0.next_if(char::is_ascii_digit) { number.push(c); }
        number.parse::<usize>().ok().filter(|n| *n <= 1024).ok_or_else(|| "expected a repetition count from 0 to 1024".into())
    }
    fn repeat(&mut self, atom: Expr) -> Parsed<Expr> {
        self.space();
        let bounds = match self.peek() {
            Some('?') => { self.0.next(); (0, Some(1)) }
            Some('*') => { self.0.next(); (0, None) }
            Some('+') => { self.0.next(); (1, None) }
            Some('{') => {
                self.0.next();
                let min = self.count()?;
                let max = if !self.take(',') { Some(min) } else if self.peek() == Some('}') { None } else { Some(self.count()?) };
                if !self.take('}') || max.is_some_and(|n| n < min) { return Err("invalid repetition range".into()); }
                (min, max)
            }
            _ => return Ok(atom),
        };
        Ok(Expr::Repeat(Box::new(atom), bounds.0, bounds.1))
    }
    fn expression(&mut self, depth: usize) -> Parsed<Expr> {
        if depth > 48 { return Err("grammar nesting is too deep".into()); }
        let mut choices = Vec::new();
        let mut parts = Vec::new();
        loop {
            self.space();
            let atom = match self.peek() {
                None | Some(')') => break,
                Some('|') if !parts.is_empty() => {
                    self.0.next();
                    choices.push(Expr::Seq(std::mem::take(&mut parts)));
                    continue;
                }
                Some('"') => { self.0.next(); Expr::Terminal(self.terminal(false)?) }
                Some('[') => { self.0.next(); Expr::Terminal(self.terminal(true)?) }
                Some('<' | '!') => self.token()?,
                Some('.') => { self.0.next(); Expr::Terminal("(?s:.)".to_owned()) }
                Some('(') => {
                    self.0.next();
                    let group = self.expression(depth + 1)?;
                    if !self.take(')') { return Err("unclosed group".into()); }
                    group
                }
                Some('a'..='z') => {
                    let mut name = String::new();
                    while let Some(c) = self.0.next_if(|c| name_char(*c)) { name.push(c); }
                    Expr::Call(name)
                }
                Some(c) => return Err(format!("unexpected or unsupported symbol '{c}'")),
            };
            parts.push(self.repeat(atom)?);
        }
        if parts.is_empty() { return Err("expected a rule, literal, group or character class".into()); }
        choices.push(Expr::Seq(parts));
        Ok(Expr::Alt(choices))
    }
}

fn name_char(c: char) -> bool { c.is_ascii_lowercase() || c.is_ascii_digit() || c == '-' }

// A comment starts outside quoted literals and character classes.
fn uncomment(line: &str) -> Parsed<&str> {
    let mut end = None;
    let mut chars = line.char_indices();
    while let Some((i, c)) = chars.next() {
        match (end, c) {
            (None, '#') => return Ok(&line[..i]),
            (None, '"') => end = Some('"'),
            (None, '<') => end = Some('>'),
            (None, '[') => end = Some(']'),
            (Some(_), '\\') => { chars.next(); }
            (Some(delimiter), _) if delimiter == c => end = None,
            _ => {}
        }
    }
    if end.is_some() { return Err("unterminated literal or character class".into()); }
    Ok(line)
}

pub fn compile(source: &[u8], depth: u32, vocab: u32, resolve: &dyn Fn(&str) -> i32) -> Parsed<Vec<u32>> {
    if source.len() > 64 * 1024 { return Err("grammar exceeds 64 KiB".into()); }
    let source = std::str::from_utf8(source).map_err(|_| "grammar must be valid UTF-8")?;
    let mut lines: Vec<(&str, String)> = Vec::new();
    for (index, line) in source.lines().enumerate() {
        let line = uncomment(line)?.trim();
        if line.is_empty() { continue; }
        let (prefix, rest) = line.split_at(line.find(|c| !name_char(c)).unwrap_or(line.len()));
        if let Some(body) = rest.trim_start().strip_prefix("::=") {
            if !prefix.starts_with(|c: char| c.is_ascii_lowercase()) {
                return Err(format!("line {}: invalid rule name", index + 1));
            }
            lines.push((prefix, body.to_owned()));
        } else if let Some((_, body)) = lines.last_mut() {
            body.push(' ');
            body.push_str(line);
        } else { return Err(format!("line {}: expected rule ::= expression", index + 1)); }
    }
    let mut rules = BTreeMap::new();
    for (name, body) in lines {
        let mut reader = Reader(body.chars().peekable(), vocab, resolve);
        let expr = reader.expression(0).map_err(|e| format!("{name}: {e}"))?;
        if reader.peek().is_some() { return Err(format!("{name}: unexpected closing parenthesis")); }
        if rules.insert(name, expr).is_some() { return Err(format!("duplicate rule '{name}'")); }
    }
    gbnf_graph::compile(&rules, depth)
}
