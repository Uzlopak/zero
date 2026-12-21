use crate::{
    CalcError,
    exact::{self, CalcResult},
    functions, parser,
};
use num_bigint::BigInt;
use num_traits::{Signed, ToPrimitive, Zero};

/// Simplify one exact rational root, retaining an irrational root symbolically.
pub fn simplify_radical(expression: &str) -> CalcResult<String> {
    let tokens = parser::tokenize(expression)?;
    let name = tokens
        .first()
        .map(String::as_str)
        .ok_or("Expected a root")?;
    if !matches!(name, "sqrt" | "root") || tokens.get(1).map(String::as_str) != Some("(") {
        return Err("Expected a single sqrt or root call".into());
    }
    let mut depth = 1usize;
    let mut comma = None;
    let mut close = None;
    for (i, token) in tokens.iter().enumerate().skip(2) {
        match token.as_str() {
            "(" => depth += 1,
            ")" => {
                depth -= 1;
                if depth == 0 {
                    close = Some(i);
                    break;
                }
            }
            "," if depth == 1 => {
                if comma.replace(i).is_some() {
                    return Err("Wrong number of root arguments".into());
                }
            }
            _ => (),
        }
    }
    let close = close.ok_or("Expected closing parenthesis")?;
    if close + 1 != tokens.len()
        || (name == "sqrt" && comma.is_some())
        || (name == "root" && comma.is_none())
    {
        return Err("Expected a single sqrt or root call".into());
    }
    let part = |from: usize, to: usize| -> CalcResult<crate::exact::Rational> {
        if from == to {
            return Err("Expected a root argument".into());
        }
        parser::parse(&format!("({})", tokens[from..to].concat()))
    };
    let value = part(2, comma.unwrap_or(close))?;
    let degree = if let Some(comma) = comma {
        let value = part(comma + 1, close)?;
        if !value.is_integer() {
            return Err(CalcError::domain("Root degree must be an integer"));
        }
        if value.is_zero() || value.is_negative() {
            return Err(CalcError::domain("Root degree must be positive"));
        }
        value
            .to_integer()
            .to_u32()
            .filter(|n| (1..=10000).contains(n))
            .ok_or_else(|| CalcError::limit("Root degree outside supported range"))?
    } else {
        2
    };
    match functions::root(&value, &BigInt::from(degree)) {
        Ok(result) => Ok(exact::format(result).fraction),
        Err(error) if error.code() == "irrational" => {
            let value = exact::format(value).fraction;
            Ok(if degree == 2 {
                format!("sqrt({value})")
            } else {
                format!("root({value},{degree})")
            })
        }
        Err(error) => Err(error),
    }
}
