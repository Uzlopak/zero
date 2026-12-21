use crate::CalcError;
use crate::exact::{CalcResult, Rational, bounded, literal, power};
use crate::functions;
use num_bigint::BigInt;
use num_traits::Zero;

pub(crate) fn tokenize(s: &str) -> CalcResult<Vec<String>> {
    if s.encode_utf16().count() > 2048 {
        return Err(CalcError::limit(
            "Expression exceeds the 2048 character limit",
        ));
    }
    let bytes = s.as_bytes();
    let mut tokens = Vec::new();
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i].is_ascii_whitespace() {
            i += 1;
            continue;
        }
        if !bytes[i].is_ascii() {
            let ch = s[i..].chars().next().expect("character boundary");
            if ch.is_whitespace() {
                i += ch.len_utf8();
                continue;
            }
            if ch == 'π' {
                if tokens.len() >= 256 {
                    return Err(CalcError::limit("Expression exceeds the 256 token limit"));
                }
                tokens.push(ch.to_string());
                i += ch.len_utf8();
                continue;
            }
            return Err("Unexpected character".into());
        }
        let start = i;
        if bytes[i].is_ascii_digit()
            || (bytes[i] == b'.' && bytes.get(i + 1).is_some_and(u8::is_ascii_digit))
        {
            while bytes.get(i).is_some_and(u8::is_ascii_digit) {
                i += 1;
            }
            if bytes.get(i) == Some(&b'.') {
                i += 1;
                while bytes.get(i).is_some_and(u8::is_ascii_digit) {
                    i += 1;
                }
            }
            if matches!(bytes.get(i), Some(b'e' | b'E')) {
                let exp = i;
                i += 1;
                if matches!(bytes.get(i), Some(b'+' | b'-')) {
                    i += 1;
                }
                let digits = i;
                while bytes.get(i).is_some_and(u8::is_ascii_digit) {
                    i += 1;
                }
                if i == digits {
                    i = exp;
                }
            }
        } else if bytes[i].is_ascii_alphabetic() {
            i += 1;
            while bytes.get(i).is_some_and(u8::is_ascii_alphanumeric) {
                i += 1;
            }
        } else if b"()+-*/^%,".contains(&bytes[i]) {
            i += 1;
            if i < bytes.len()
                && ((bytes[start] == b'*' && bytes[i] == b'*')
                    || (bytes[start] == b'/' && bytes[i] == b'/'))
            {
                i += 1;
            }
        } else {
            return Err("Unexpected character".into());
        }
        if tokens.len() >= 256 {
            return Err(CalcError::limit("Expression exceeds the 256 token limit"));
        }
        tokens.push(s[start..i].to_owned());
    }
    Ok(tokens)
}

struct Parser {
    tokens: Vec<String>,
    index: usize,
}
impl Parser {
    fn take(&mut self, token: &str) -> bool {
        if self.tokens.get(self.index).is_some_and(|s| s == token) {
            self.index += 1;
            true
        } else {
            false
        }
    }
    fn expression(&mut self, min: u8, depth: usize) -> CalcResult<Rational> {
        if depth > 32 {
            return Err(CalcError::limit("Expression nesting limit exceeded"));
        }
        let mut left = if self.take("-") {
            -self.expression(3, depth + 1)?
        } else if self.take("+") {
            self.expression(3, depth + 1)?
        } else if self.take("(") {
            let result = self.expression(0, depth + 1)?;
            if !self.take(")") {
                return Err("Expected closing parenthesis".into());
            }
            result
        } else {
            let token = self
                .tokens
                .get(self.index)
                .ok_or("Expected a number")?
                .clone();
            self.index += 1;
            if token.as_bytes()[0].is_ascii_alphabetic() || token == "π" {
                if !self.take("(") {
                    if matches!(token.as_str(), "pi" | "π" | "e") {
                        return Err(CalcError::irrational(
                            "Constant requires a symbolic or approximate operation",
                        ));
                    }
                    return Err("Expected a function call".into());
                }
                let mut args = vec![self.expression(0, depth + 1)?];
                while self.take(",") {
                    args.push(self.expression(0, depth + 1)?);
                }
                if !self.take(")") {
                    return Err("Expected closing parenthesis".into());
                }
                functions::apply(&token, args)?
            } else {
                literal(&token)?
            }
        };
        if self.take("%") {
            left = bounded(left / Rational::from_integer(BigInt::from(100)))?;
        }
        while let Some(op) = self.tokens.get(self.index).cloned() {
            let prec = match op.as_str() {
                "+" | "-" => 1,
                "*" | "/" | "//" => 2,
                "^" | "**" => 3,
                _ => break,
            };
            if prec < min {
                break;
            }
            self.index += 1;
            let right = self.expression(if prec == 3 { prec } else { prec + 1 }, depth + 1)?;
            left = match op.as_str() {
                "+" => bounded(left + right)?,
                "-" => bounded(left - right)?,
                "*" => bounded(left * right)?,
                "/" => {
                    if right.is_zero() {
                        return Err(CalcError::division());
                    }
                    bounded(left / right)?
                }
                "//" => {
                    if !left.is_integer() || !right.is_integer() {
                        return Err(CalcError::domain("Expected integers"));
                    }
                    if right.is_zero() {
                        return Err(CalcError::division());
                    }
                    Rational::from_integer(left.to_integer() / right.to_integer())
                }
                _ => power(left, right)?,
            };
        }
        Ok(left)
    }
}

pub fn parse(input: &str) -> CalcResult<Rational> {
    let mut parser = Parser {
        tokens: tokenize(input)?,
        index: 0,
    };
    let result = parser.expression(0, 0)?;
    if parser.index != parser.tokens.len() {
        return Err("Expected an operator".into());
    }
    Ok(result)
}
