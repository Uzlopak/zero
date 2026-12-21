use crate::CalcError;
use crate::{
    exact::{Rational, bounded},
    parser,
};
use num_bigint::{BigInt, Sign};
use serde::Serialize;

#[derive(Debug, Serialize)]
pub struct BaseAnswer {
    pub result: String,
    pub base: u32,
    pub exact: bool,
}

pub fn convert_base(expression: &str, from: Option<u32>, to: u32) -> Result<BaseAnswer, CalcError> {
    if !(2..=36).contains(&to) || from.is_some_and(|b| !(2..=36).contains(&b)) {
        return Err("Use bases from 2 to 36".into());
    }
    if expression.encode_utf16().count() > 2048 {
        return Err(CalcError::limit(
            "Expression exceeds the 2048 character limit",
        ));
    }
    let value = if let Some(base) = from {
        let input = expression.trim();
        let (negative, digits) = if let Some(s) = input.strip_prefix('-') {
            (true, s)
        } else if let Some(s) = input.strip_prefix('+') {
            (false, s)
        } else {
            (false, input)
        };
        if digits.is_empty() || !digits.bytes().all(|b| b.is_ascii_alphanumeric()) {
            return Err("Expected signed integer digits".into());
        }
        let magnitude = num_bigint::BigUint::parse_bytes(digits.as_bytes(), base)
            .ok_or("Invalid digit for the input base")?;
        bounded(Rational::from_integer(BigInt::from_biguint(
            if negative { Sign::Minus } else { Sign::Plus },
            magnitude,
        )))?
        .to_integer()
    } else {
        let value = parser::parse(expression)?;
        if !value.is_integer() {
            return Err(CalcError::domain("Expected an integer"));
        }
        value.to_integer()
    };
    Ok(BaseAnswer {
        result: value.to_str_radix(to).to_uppercase(),
        base: to,
        exact: true,
    })
}
