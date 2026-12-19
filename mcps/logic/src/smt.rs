use crate::problem::{Problem, Result, failure};
use regex::Regex;
use std::{collections::HashSet, sync::OnceLock};
#[derive(Debug, Clone)]
pub(crate) enum Form {
    Atom(String),
    List(Vec<Form>),
}
impl Form {
    fn atom(&self) -> Option<&str> {
        if let Self::Atom(x) = self {
            Some(x)
        } else {
            None
        }
    }
}
pub(crate) fn read(source: &str) -> Result<Vec<Form>> {
    if source.encode_utf16().count() > 32768 {
        return Err(failure("limit", "SMT-LIB input exceeds 32768 characters"));
    }
    static PAT: OnceLock<Regex> = OnceLock::new();
    let re = PAT.get_or_init(|| {
        Regex::new(r#"\A(?:\s+|;[^\r\n]*|[()]|"(?:[^"\\]|"")*"|\|[^|\\]*\||[^\s();"|\\]+)"#)
            .unwrap()
    });
    let mut stack: Vec<Vec<Form>> = vec![vec![]];
    let mut offset = 0;
    let mut count = 0;
    while offset < source.len() {
        let token = re
            .find(&source[offset..])
            .map(|m| m.as_str())
            .ok_or_else(|| failure("syntax", "Invalid or unterminated SMT-LIB token"))?;
        offset += token.len();
        if token
            .chars()
            .any(|c| matches!(c,'\u{0}'..='\u{8}'|'\u{b}'|'\u{c}'|'\u{e}'..='\u{1f}'))
        {
            return Err(failure("syntax", "Invalid SMT-LIB token"));
        }
        if token.starts_with(';') || token.trim().is_empty() {
            continue;
        }
        count += 1;
        if count > 12000 || stack.len() > 65 {
            return Err(failure(
                "limit",
                "Too many tokens or nesting exceeds 64 levels",
            ));
        }
        match token {
            "(" => stack.push(vec![]),
            ")" => {
                if stack.len() == 1 {
                    return Err(failure("syntax", "Unexpected closing parenthesis"));
                }
                let v = stack.pop().unwrap();
                stack.last_mut().unwrap().push(Form::List(v));
            }
            _ => stack.last_mut().unwrap().push(Form::Atom(token.into())),
        }
    }
    if stack.len() != 1 {
        return Err(failure("syntax", "Unclosed parenthesis"));
    }
    Ok(stack.pop().unwrap())
}
pub(crate) fn render(f: &Form) -> Result<String> {
    match f {
        Form::Atom(x) => {
            if (x.starts_with("#b") && x.len() > 4098) || (x.starts_with("#x") && x.len() > 1026) {
                return Err(failure("limit", "Bit vector literal exceeds 4096 bits"));
            }
            Ok(x.clone())
        }
        Form::List(v) => {
            if v.first().and_then(Form::atom) == Some("!") {
                return Err(failure(
                    "unsupported",
                    "Only outer :named assertion annotations are supported",
                ));
            }
            if v.first().and_then(Form::atom) == Some("_") {
                for index in v.iter().skip(2).filter_map(Form::atom) {
                    if !index.is_empty()
                        && index.bytes().all(|b| b.is_ascii_digit())
                        && index.parse::<u64>().unwrap_or(u64::MAX) > 4096
                    {
                        return Err(failure("limit", "SMT-LIB numeric index exceeds 4096"));
                    }
                }
            }
            Ok(format!(
                "({})",
                v.iter().map(render).collect::<Result<Vec<_>>>()?.join(" ")
            ))
        }
    }
}
fn label_ok(s: &str) -> bool {
    let mut b = s.bytes();
    let Some(c) = b.next() else { return false };
    (c.is_ascii_alphabetic() || c == b'_')
        && s.len() <= 80
        && b.all(|x| x.is_ascii_alphanumeric() || b"_.-".contains(&x))
}
pub fn parse(source: &str) -> Result<Problem> {
    let mut p = Problem {
        smt: true,
        timeout_ms: 5000,
        ..Default::default()
    };
    let mut labels = HashSet::new();
    let mut checked = false;
    let mut query = false;
    for f in read(source)? {
        let Form::List(v) = &f else {
            return Err(failure("syntax", "Expected an SMT-LIB command"));
        };
        let head = v
            .first()
            .and_then(Form::atom)
            .ok_or_else(|| failure("syntax", "Expected an SMT-LIB command"))?;
        if head == "check-sat" && !checked && v.len() == 1 {
            checked = true;
            continue;
        }
        if ["get-model", "get-unsat-core"].contains(&head) && checked && !query && v.len() == 1 {
            query = true;
            continue;
        }
        if checked {
            return Err(failure("unsupported", "Only one query is supported"));
        }
        if head == "set-option"
            && v.len() == 3
            && [Some(":produce-models"), Some(":produce-unsat-cores")].contains(&v[1].atom())
            && v[2].atom() == Some("true")
        {
            continue;
        }
        if head == "set-logic"
            && v.len() == 2
            && v[1].atom().is_some_and(|x| {
                !x.is_empty()
                    && x.bytes()
                        .all(|b| b.is_ascii_uppercase() || b.is_ascii_digit() || b == b'_')
            })
            && p.declarations.is_empty()
            && p.assertions.is_empty()
        {
            p.declarations.push(render(&f)?);
            continue;
        }
        if [
            "declare-const",
            "declare-fun",
            "declare-sort",
            "define-fun",
            "define-sort",
        ]
        .contains(&head)
        {
            if !p.assertions.is_empty() {
                return Err(failure("syntax", "Place declarations before assertions"));
            }
            if p.declarations.len() >= 256 {
                return Err(failure("limit", "Too many declarations"));
            }
            p.declarations.push(render(&f)?);
            continue;
        }
        if head != "assert" || v.len() != 2 {
            return Err(failure(
                "unsupported",
                "Unsupported command or malformed assertion",
            ));
        }
        if p.assertions.len() >= 512 {
            return Err(failure("limit", "Too many assertions"));
        }
        let mut label = format!("assertion_{}", p.assertions.len() + 1);
        let mut t = &v[1];
        if let Form::List(items) = t {
            if items.first().and_then(Form::atom) == Some("!") {
                if items.len() != 4
                    || items[2].atom() != Some(":named")
                    || !items[3].atom().is_some_and(label_ok)
                {
                    return Err(failure("syntax", "Use (! expression :named unique_label)"));
                }
                label = items[3].atom().unwrap().into();
                t = &items[1];
            }
        }
        if !labels.insert(label.clone()) {
            return Err(failure("input", "Duplicate assertion label"));
        }
        p.add(render(t)?, label);
    }
    if p.assertions.is_empty() {
        return Err(failure("input", "Provide at least one assertion"));
    }
    Ok(p)
}
