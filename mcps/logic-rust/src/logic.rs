use crate::problem::{Problem, Result, chars, failure};
use regex::Regex;
use serde::Deserialize;
use std::{collections::BTreeMap, sync::OnceLock};

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Input {
    #[serde(default)]
    rules: Vec<String>,
    claim: Option<String>,
    equivalent_to: Option<String>,
    #[serde(default)]
    variables: BTreeMap<String, String>,
    timeout_ms: Option<u64>,
}
fn valid_name(s: &str) -> bool {
    let mut c = s.chars();
    let Some(first) = c.next() else { return false };
    (first.is_ascii_alphabetic() || first == '_')
        && s.len() <= 64
        && c.all(|x| x.is_ascii_alphanumeric() || x == '_')
        && !["true", "false", "not", "and", "or", "xor", "_"].contains(&s)
}
#[derive(Clone)]
struct Term {
    text: String,
    sort: String,
}
fn op(token: &str) -> Option<(u8, &'static str)> {
    Some(match token {
        "<->" | "<=>" => (1, "="),
        "->" | "=>" => (2, "=>"),
        "or" | "||" => (3, "or"),
        "xor" => (4, "xor"),
        "and" | "&&" => (5, "and"),
        "=" | "==" => (6, "="),
        "!=" => (6, "distinct"),
        "<" => (6, "<"),
        ">" => (6, ">"),
        "<=" => (6, "<="),
        ">=" => (6, ">="),
        "+" => (7, "+"),
        "-" => (7, "-"),
        "*" => (8, "*"),
        _ => return None,
    })
}
fn combine((prec, op): (u8, &str), a: Term, b: Term) -> Result<Term> {
    let boolean = a.sort == "Bool";
    if boolean != (b.sort == "Bool")
        || (prec < 6 && !boolean)
        || (boolean && !["=", "distinct"].contains(&op) && prec >= 6)
    {
        return Err(failure(
            "syntax",
            format!("Invalid operands for {op}. Declare numeric variables as Int or Real"),
        ));
    }
    let real = a.sort == "Real" || b.sort == "Real";
    let coerce = |t: &Term| {
        if real && t.sort == "Int" {
            format!("(to_real {})", t.text)
        } else {
            t.text.clone()
        }
    };
    Ok(Term {
        text: format!("({op} {} {})", coerce(&a), coerce(&b)),
        sort: if prec <= 6 {
            "Bool"
        } else if real {
            "Real"
        } else {
            "Int"
        }
        .into(),
    })
}
struct Parser<'a> {
    tokens: Vec<&'a str>,
    pos: usize,
    p: &'a mut Problem,
}
impl Parser<'_> {
    fn parse(&mut self, min: u8, depth: usize) -> Result<Term> {
        if depth > 32 {
            return Err(failure("limit", "Expression nesting exceeds 32 levels"));
        }
        let tok = *self
            .tokens
            .get(self.pos)
            .ok_or_else(|| failure("syntax", "Expected an operand"))?;
        self.pos += 1;
        let mut left = match tok {
            "(" => {
                let x = self.parse(0, depth + 1)?;
                if self.tokens.get(self.pos) != Some(&")") {
                    return Err(failure("syntax", "Expected closing parenthesis"));
                }
                self.pos += 1;
                x
            }
            "!" | "not" | "-" => {
                let x = self.parse(9, depth + 1)?;
                if (tok == "-") == (x.sort == "Bool") {
                    return Err(failure("syntax", format!("Invalid operand for {tok}")));
                }
                Term {
                    text: format!("({} {})", if tok == "-" { "-" } else { "not" }, x.text),
                    sort: x.sort,
                }
            }
            "true" | "false" => Term {
                text: tok.into(),
                sort: "Bool".into(),
            },
            t if t.as_bytes()[0].is_ascii_digit() => Term {
                text: t.into(),
                sort: if t.contains('.') { "Real" } else { "Int" }.into(),
            },
            t if valid_name(t) => {
                if !self.p.variables.contains_key(t) {
                    self.p.declare(t, "Bool");
                }
                if self.p.variables.len() > 128 {
                    return Err(failure("limit", "More than 128 variables"));
                }
                Term {
                    text: format!("|{t}|"),
                    sort: self.p.variables[t].clone(),
                }
            }
            _ => {
                return Err(failure(
                    "syntax",
                    "Expected a variable, literal or parenthesis",
                ));
            }
        };
        while let Some((prec, sym)) = self.tokens.get(self.pos).and_then(|t| op(t)) {
            if prec < min {
                break;
            }
            self.pos += 1;
            let right = self.parse(if sym == "=>" { prec } else { prec + 1 }, depth + 1)?;
            left = combine((prec, sym), left, right)?;
        }
        Ok(left)
    }
}
fn term<'a>(source: &'a str, p: &'a mut Problem) -> Result<String> {
    if source.trim().is_empty() || source.encode_utf16().count() > 1024 {
        return Err(failure(
            "input",
            "Expected an expression of 1 to 1024 characters",
        ));
    }
    static PAT: OnceLock<Regex> = OnceLock::new();
    let re=PAT.get_or_init(||Regex::new(r"\A(?:\s+|<=>|<->|=>|->|&&|\|\||<=|>=|==|!=|[()+*!<>=-]|[A-Za-z_][A-Za-z_0-9]*|\d+(?:\.\d+)?)").unwrap());
    let mut tokens = Vec::new();
    let mut offset = 0;
    while offset < source.len() {
        let m = re.find(&source[offset..]).ok_or_else(|| {
            failure(
                "syntax",
                format!(
                    "Unexpected character at position {}",
                    source[..offset].encode_utf16().count() + 1
                ),
            )
        })?;
        let t = m.as_str();
        offset += t.len();
        if !t.trim().is_empty() {
            tokens.push(t);
        }
        if tokens.len() > 256 {
            return Err(failure("limit", "Expression exceeds 256 tokens"));
        }
    }
    let mut parser = Parser { tokens, pos: 0, p };
    let t = parser.parse(0, 0)?;
    if parser.pos != parser.tokens.len() {
        return Err(failure(
            "syntax",
            format!("Expected an operator at token {}", parser.pos + 1),
        ));
    }
    if t.sort != "Bool" {
        return Err(failure("syntax", "Each rule and claim must be Boolean"));
    }
    Ok(t.text)
}
pub fn parse(v: serde_json::Value) -> Result<Problem> {
    let input: Input =
        serde_json::from_value(v).map_err(|_| failure("input", "Invalid arguments"))?;
    if input.rules.is_empty() && input.claim.is_none() {
        return Err(failure("input", "Supply rules or a claim"));
    }
    if input.equivalent_to.is_some() && input.claim.is_none() {
        return Err(failure("input", "equivalent_to needs a claim"));
    }
    if input.rules.len() > 128 || input.variables.len() > 128 {
        return Err(failure("limit", "At most 128 rules and variables"));
    }
    let mut p = Problem {
        timeout_ms: input.timeout_ms.unwrap_or(5000),
        equivalent: input.equivalent_to.is_some(),
        ..Default::default()
    };
    if !(1..=30000).contains(&p.timeout_ms) {
        return Err(failure("input", "timeout_ms must be 1 to 30000"));
    }
    for (name, sort) in input.variables {
        if !valid_name(&name) || !["Bool", "Int", "Real"].contains(&sort.as_str()) {
            return Err(failure("input", "Invalid variable name or sort"));
        }
        p.declare(&name, &sort);
    }
    for (i, s) in input.rules.iter().enumerate() {
        if chars(s) == 0 || chars(s) > 1024 {
            return Err(failure("input", "Invalid rule length"));
        }
        let t = term(s, &mut p)?;
        p.add(t, format!("rule_{}", i + 1));
    }
    if let Some(claim) = input.claim {
        let lhs = term(&claim, &mut p)?;
        p.challenge = Some(if let Some(rhs) = input.equivalent_to {
            format!("(distinct {} {})", lhs, term(&rhs, &mut p)?)
        } else {
            format!("(not {lhs})")
        });
    }
    Ok(p)
}
