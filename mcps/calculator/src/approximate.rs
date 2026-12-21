//! Explicit approximate evaluation. Two working precisions must agree after
//! decimal rounding; agreement is a stability check, not a proof of rounding.
use crate::{
    CalcError,
    exact::{self, CalcResult, Rational},
};
use astro_float::{BigFloat, Consts, Radix, RoundingMode};
use num_bigint::BigInt;
use num_integer::Integer;
use num_traits::{One, Signed, ToPrimitive, Zero};
use serde::Serialize;

const RM: RoundingMode = RoundingMode::ToEven;
const MAX_BITS: i32 = 3322;

#[derive(Debug, Serialize)]
pub struct ApproximateAnswer {
    pub result: String,
    pub exact: bool,
    pub precision: u32,
}

enum Value {
    Exact(Rational),
    Float(BigFloat),
}
struct Parser {
    tokens: Vec<String>,
    index: usize,
    bits: usize,
    degrees: bool,
    constants: Consts,
}
impl Parser {
    fn new(expression: &str, bits: usize, degrees: bool) -> CalcResult<Self> {
        Ok(Self {
            tokens: crate::parser::tokenize(expression)?,
            index: 0,
            bits,
            degrees,
            constants: Consts::new()
                .map_err(|_| CalcError::engine("Cannot initialize precision context"))?,
        })
    }
    fn take(&mut self, token: &str) -> bool {
        if self.tokens.get(self.index).is_some_and(|s| s == token) {
            self.index += 1;
            true
        } else {
            false
        }
    }
    fn float(&mut self, value: Value) -> CalcResult<BigFloat> {
        let v = match value {
            Value::Float(v) => v,
            Value::Exact(r) => {
                let a = BigFloat::parse(
                    &r.numer().to_string(),
                    Radix::Dec,
                    self.bits,
                    RM,
                    &mut self.constants,
                );
                let b = BigFloat::parse(
                    &r.denom().to_string(),
                    Radix::Dec,
                    self.bits,
                    RM,
                    &mut self.constants,
                );
                a.div(&b, self.bits, RM)
            }
        };
        self.check(v)
    }
    fn check(&self, value: BigFloat) -> CalcResult<BigFloat> {
        if value.is_nan() || value.is_inf() {
            return Err(CalcError::domain("Undefined or non-finite result"));
        }
        if value
            .exponent()
            .is_some_and(|e| e.unsigned_abs() > MAX_BITS as u32)
        {
            return Err(CalcError::limit(
                "Approximate magnitude exceeds supported range",
            ));
        }
        Ok(value)
    }
    fn binary(&mut self, op: &str, left: Value, right: Value) -> CalcResult<Value> {
        if let (Value::Exact(a), Value::Exact(b)) = (&left, &right) {
            let exact = match op {
                "+" => Some(exact::bounded(a + b)?),
                "-" => Some(exact::bounded(a - b)?),
                "*" => Some(exact::bounded(a * b)?),
                "/" => {
                    if b.is_zero() {
                        return Err(CalcError::division());
                    }
                    Some(exact::bounded(a / b)?)
                }
                "^" | "**" => match exact::power(a.clone(), b.clone()) {
                    Ok(result) => Some(result),
                    Err(e) if e.code() == "irrational" => None,
                    Err(e) => return Err(e),
                },
                _ => return Err("Unsupported operator".into()),
            };
            if let Some(value) = exact {
                return Ok(Value::Exact(value));
            }
        }
        let a = self.float(left)?;
        let b = self.float(right)?;
        let v = match op {
            "+" => a.add(&b, self.bits, RM),
            "-" => a.sub(&b, self.bits, RM),
            "*" => a.mul(&b, self.bits, RM),
            "/" => {
                if b.is_zero() {
                    return Err(CalcError::division());
                }
                a.div(&b, self.bits, RM)
            }
            "^" | "**" => {
                if a.is_zero() && !b.is_positive() {
                    return Err(CalcError::domain("Zero requires a positive exponent"));
                }
                if b.abs()
                    .cmp(&BigFloat::from_word(10000, self.bits))
                    .is_some_and(|c| c > 0)
                {
                    return Err(CalcError::limit("Power exceeds exponent limit"));
                }
                a.pow(&b, self.bits, RM, &mut self.constants)
            }
            _ => return Err("Unsupported operator".into()),
        };
        if matches!(op, "+" | "-") && !a.is_zero() && !b.is_zero() {
            let largest = a.exponent().unwrap_or(0).max(b.exponent().unwrap_or(0));
            // Agreement at two precisions is not meaningful when both may
            // have discarded the significant part of a cancellation.
            if v.is_zero()
                || v.exponent()
                    .is_some_and(|e| i64::from(largest) - i64::from(e) > (self.bits / 2) as i64)
            {
                return Err(CalcError::limit(
                    "Approximate cancellation exceeds precision budget",
                ));
            }
        }
        Ok(Value::Float(self.check(v)?))
    }
    fn function(&mut self, name: &str, args: Vec<Value>) -> CalcResult<Value> {
        if args.is_empty() {
            return Err("Expected an argument".into());
        }
        let rational: Option<Vec<_>> = args
            .iter()
            .map(|v| match v {
                Value::Exact(r) => Some(r.clone()),
                _ => None,
            })
            .collect();
        if let Some(ref values) = rational {
            if values.len() == 1 {
                let zero = values[0].is_zero();
                let one = values[0] == Rational::from_integer(BigInt::from(1));
                if (zero && matches!(name, "sin" | "tan" | "asin" | "atan"))
                    || (one && matches!(name, "ln" | "log" | "log2" | "log10"))
                {
                    return Ok(Value::Exact(Rational::from_integer(BigInt::from(0))));
                }
                if zero && matches!(name, "cos" | "exp") {
                    return Ok(Value::Exact(Rational::from_integer(BigInt::from(1))));
                }
            }
            match crate::functions::apply(name, values.clone()) {
                Ok(v) => return Ok(Value::Exact(v)),
                Err(e) if matches!(e.code(), "irrational" | "needs_scientific") => {}
                Err(e) => return Err(e),
            }
            if matches!(name, "stdev" | "sampleStdev") {
                let variance = if name == "stdev" {
                    "variance"
                } else {
                    "sampleVariance"
                };
                let v = crate::statistics::apply(variance, values.clone())?;
                let f = self.float(Value::Exact(v))?;
                return Ok(Value::Float(self.check(f.sqrt(self.bits, RM))?));
            }
        }
        if name == "root" {
            if args.len() != 2 {
                return Err("root requires two arguments".into());
            }
            let mut it = args.into_iter();
            let a = self.float(it.next().unwrap())?;
            let degree = match it.next().unwrap() {
                Value::Exact(r) if r.is_integer() => {
                    r.to_integer().to_u32().filter(|v| *v > 0 && *v <= 10000)
                }
                _ => None,
            }
            .ok_or_else(|| CalcError::domain("Root degree must be an integer from 1 to 10000"))?;
            if a.is_negative() && degree % 2 == 0 {
                return Err(CalcError::domain("Even root of a negative number"));
            }
            let exponent = BigFloat::from_word(1, self.bits).div(
                &BigFloat::from_word(degree as _, self.bits),
                self.bits,
                RM,
            );
            let v = a.abs().pow(&exponent, self.bits, RM, &mut self.constants);
            return Ok(Value::Float(self.check(if a.is_negative() {
                v.neg()
            } else {
                v
            })?));
        }
        if name == "log" && args.len() == 2 {
            let mut args = args.into_iter();
            let first = args.next().unwrap();
            let exact_one =
                matches!(&first, Value::Exact(r) if r == &Rational::from_integer(BigInt::from(1)));
            let a = self.float(first)?;
            let b = self.float(args.next().unwrap())?;
            if !a.is_positive()
                || !b.is_positive()
                || b.cmp(&BigFloat::from_word(1, self.bits)) == Some(0)
            {
                return Err(CalcError::domain("Invalid logarithm argument or base"));
            }
            let v = a.log(&b, self.bits, RM, &mut self.constants);
            if v.is_zero() && !exact_one {
                return Err(CalcError::limit(
                    "Approximate zero is not established exactly",
                ));
            }
            return Ok(Value::Float(self.check(v)?));
        }
        if args.len() != 1 {
            return Err("Expected one argument".into());
        }
        let mut a = self.float(args.into_iter().next().unwrap())?;
        if matches!(name, "sin" | "cos" | "tan" | "exp") && a.exponent().is_some_and(|e| e > 20) {
            return Err(CalcError::limit("Function argument is too large"));
        }
        if self.degrees && matches!(name, "sin" | "cos" | "tan") {
            let pi = self.constants.pi(self.bits, RM);
            a = a
                .mul(&pi, self.bits, RM)
                .div(&BigFloat::from_word(180, self.bits), self.bits, RM);
        }
        let v = match name {
            "sqrt" => a.sqrt(self.bits, RM),
            "sin" => a.sin(self.bits, RM, &mut self.constants),
            "cos" => a.cos(self.bits, RM, &mut self.constants),
            "tan" => a.tan(self.bits, RM, &mut self.constants),
            "asin" => a.asin(self.bits, RM, &mut self.constants),
            "acos" => a.acos(self.bits, RM, &mut self.constants),
            "atan" => a.atan(self.bits, RM, &mut self.constants),
            "ln" => a.ln(self.bits, RM, &mut self.constants),
            "log2" => a.log2(self.bits, RM, &mut self.constants),
            "log" | "log10" => a.log10(self.bits, RM, &mut self.constants),
            "exp" => a.exp(self.bits, RM, &mut self.constants),
            _ => return Err("Unsupported approximate function".into()),
        };
        if v.is_zero() && !a.is_zero() {
            return Err(CalcError::limit(
                "Approximate zero is not established exactly",
            ));
        }
        let v = if self.degrees && matches!(name, "asin" | "acos" | "atan") {
            let pi = self.constants.pi(self.bits, RM);
            v.mul(&BigFloat::from_word(180, self.bits), self.bits, RM)
                .div(&pi, self.bits, RM)
        } else {
            v
        };
        Ok(Value::Float(self.check(v)?))
    }
    fn expression(&mut self, min: u8, depth: usize) -> CalcResult<Value> {
        if depth > 32 {
            return Err(CalcError::limit("Expression nesting limit exceeded"));
        }
        let mut left = if self.take("-") {
            let v = self.expression(3, depth + 1)?;
            match v {
                Value::Exact(r) => Value::Exact(-r),
                Value::Float(f) => Value::Float(f.neg()),
            }
        } else if self.take("+") {
            self.expression(3, depth + 1)?
        } else if self.take("(") {
            let v = self.expression(0, depth + 1)?;
            if !self.take(")") {
                return Err("Expected closing parenthesis".into());
            }
            v
        } else {
            let token = self
                .tokens
                .get(self.index)
                .ok_or("Expected a number")?
                .clone();
            self.index += 1;
            if token.as_bytes()[0].is_ascii_alphabetic() || token == "π" {
                if matches!(token.as_str(), "pi" | "π" | "e")
                    && !self.tokens.get(self.index).is_some_and(|v| v == "(")
                {
                    Value::Float(if token == "e" {
                        self.constants.e(self.bits, RM)
                    } else {
                        self.constants.pi(self.bits, RM)
                    })
                } else {
                    if !self.take("(") {
                        return Err("Expected function call".into());
                    }
                    let mut args = Vec::new();
                    if !self.take(")") {
                        loop {
                            args.push(self.expression(0, depth + 1)?);
                            if self.take(")") {
                                break;
                            }
                            if !self.take(",") {
                                return Err("Expected comma or closing parenthesis".into());
                            }
                        }
                    }
                    self.function(&token, args)?
                }
            } else {
                Value::Exact(exact::literal(&token)?)
            }
        };
        if self.take("%") {
            left = self.binary(
                "/",
                left,
                Value::Exact(Rational::from_integer(BigInt::from(100))),
            )?;
        }
        while let Some(op) = self.tokens.get(self.index).cloned() {
            let prec = match op.as_str() {
                "+" | "-" => 1,
                "*" | "/" => 2,
                "^" | "**" => 3,
                _ => break,
            };
            if prec < min {
                break;
            }
            self.index += 1;
            let right = self.expression(if prec == 3 { prec } else { prec + 1 }, depth + 1)?;
            left = self.binary(&op, left, right)?;
        }
        Ok(left)
    }
    fn evaluate(mut self) -> CalcResult<BigFloat> {
        let value = self.expression(0, 0)?;
        if self.index != self.tokens.len() {
            return Err("Expected an operator".into());
        }
        self.float(value)
    }
}

fn format_digits(negative: bool, mut digits: String, exponent: i32, precision: usize) -> String {
    while digits.len() > 1 && digits.ends_with('0') {
        digits.pop();
    }
    let prefix = if negative { "-" } else { "" };
    if exponent < -6 || exponent >= precision as i32 {
        let mantissa = if digits.len() == 1 {
            digits
        } else {
            format!("{}.{}", &digits[..1], &digits[1..])
        };
        return format!("{prefix}{mantissa}e{exponent}");
    }
    let point = exponent + 1;
    let body = if point <= 0 {
        format!("0.{}{digits}", "0".repeat((-point) as usize))
    } else if point as usize >= digits.len() {
        format!("{digits}{}", "0".repeat(point as usize - digits.len()))
    } else {
        format!(
            "{}.{}",
            &digits[..point as usize],
            &digits[point as usize..]
        )
    };
    format!("{prefix}{body}")
}

fn decimal_rational(value: &Rational, precision: usize) -> String {
    if value.is_zero() {
        return "0".to_owned();
    }
    let numerator = value.numer().abs();
    let denominator = value.denom();
    let ten = BigInt::from(10u8);
    let mut exponent = numerator.to_string().len() as i32 - denominator.to_string().len() as i32;
    let below = if exponent >= 0 {
        numerator < denominator * ten.pow(exponent as u32)
    } else {
        &numerator * ten.pow((-exponent) as u32) < *denominator
    };
    if below {
        exponent -= 1;
    }
    let scale = precision as i32 - 1 - exponent;
    let (numer, denom) = if scale >= 0 {
        (numerator * ten.pow(scale as u32), denominator.clone())
    } else {
        (numerator, denominator * ten.pow((-scale) as u32))
    };
    let (mut rounded, remainder) = numer.div_rem(&denom);
    let comparison = (&remainder * 2u8).cmp(&denom);
    if comparison.is_gt() || (comparison.is_eq() && rounded.is_odd()) {
        rounded += BigInt::one();
    }
    let digits = rounded.to_string();
    if digits.len() > precision {
        exponent += 1;
    }
    format_digits(value.is_negative(), digits, exponent, precision)
}

fn decimal(value: &BigFloat, precision: usize) -> CalcResult<String> {
    if value.is_zero() {
        return Ok("0".to_owned());
    }
    let mut constants =
        Consts::new().map_err(|_| CalcError::engine("Cannot initialize precision context"))?;
    let raw = value
        .format(Radix::Dec, RM, &mut constants)
        .map_err(|_| CalcError::engine("Cannot format approximate result"))?;
    let (mantissa, exponent) = raw
        .split_once('e')
        .ok_or_else(|| CalcError::engine("Invalid approximate result"))?;
    let mut exponent: i32 = exponent
        .parse()
        .map_err(|_| CalcError::engine("Invalid approximate exponent"))?;
    let negative = mantissa.starts_with('-');
    let mut digits: Vec<u8> = mantissa.bytes().filter(u8::is_ascii_digit).collect();
    if digits.len() > precision {
        let next = digits[precision];
        let round_up = next > b'5'
            || (next == b'5'
                && (digits[precision + 1..].iter().any(|d| *d != b'0')
                    || (digits[precision - 1] - b'0') % 2 == 1));
        digits.truncate(precision);
        if round_up {
            let mut carry = true;
            for d in digits.iter_mut().rev() {
                if *d == b'9' {
                    *d = b'0';
                } else {
                    *d += 1;
                    carry = false;
                    break;
                }
            }
            if carry {
                digits[0] = b'1';
                exponent += 1;
            }
        }
    }
    let digits =
        String::from_utf8(digits).map_err(|_| CalcError::engine("Invalid approximate digits"))?;
    Ok(format_digits(negative, digits, exponent, precision))
}

/// Evaluate an explicitly approximate real expression with 1–100 significant
/// decimal digits. Independent evaluations at two precisions must agree; this
/// detects many unstable results but does not prove correct rounding.
pub fn approximate(
    expression: &str,
    precision: u32,
    degrees: bool,
) -> Result<ApproximateAnswer, CalcError> {
    if !(1..=100).contains(&precision) {
        return Err(CalcError::limit("Precision must be between 1 and 100"));
    }
    if let Ok(value) = crate::parser::parse(expression) {
        return Ok(ApproximateAnswer {
            result: decimal_rational(&value, precision as usize),
            exact: false,
            precision,
        });
    }
    let bits = precision as usize * 4 + 128;
    let first = Parser::new(expression, bits, degrees)?.evaluate()?;
    let second = Parser::new(expression, bits + 256, degrees)?.evaluate()?;
    let low = decimal(&first, precision as usize)?;
    let high = decimal(&second, precision as usize)?;
    if low != high {
        return Err(CalcError::domain(
            "Approximate result is unstable at the requested precision",
        ));
    }
    Ok(ApproximateAnswer {
        result: high,
        exact: false,
        precision,
    })
}
