use crate::CalcError;
use num_bigint::BigInt;
use num_integer::Integer;
use num_rational::BigRational;
use num_traits::{One, Signed, ToPrimitive, Zero};
use serde::Serialize;

pub type Rational = BigRational;
pub type CalcResult<T> = Result<T, CalcError>;

#[derive(Debug, Serialize)]
pub struct Answer {
    pub result: String,
    pub fraction: String,
}

pub fn bounded(value: Rational) -> CalcResult<Rational> {
    let limit = BigInt::from(10u8).pow(1000);
    if value.numer().abs() > limit || value.denom() > &limit {
        return Err(CalcError::limit("Result exceeds the 10^1000 limit"));
    }
    Ok(value)
}

pub fn literal(token: &str) -> CalcResult<Rational> {
    let (mantissa, exponent) = match token.find(['e', 'E']) {
        Some(i) => (
            &token[..i],
            token[i + 1..]
                .parse::<i32>()
                .map_err(|_| CalcError::limit("Literal exponent outside supported range"))?,
        ),
        None => (token, 0),
    };
    if exponent.unsigned_abs() > 1000 {
        return Err(CalcError::limit("Literal exponent outside supported range"));
    }
    let fraction_len = mantissa.split_once('.').map_or(0, |(_, f)| f.len());
    let digits = mantissa.replace('.', "");
    let value = BigInt::parse_bytes(digits.as_bytes(), 10).ok_or("Invalid number")?;
    let scale = fraction_len as i32 - exponent;
    let ten = BigInt::from(10u8);
    if scale >= 0 {
        bounded(Rational::new(value, ten.pow(scale as u32)))
    } else {
        bounded(Rational::from_integer(value * ten.pow((-scale) as u32)))
    }
}

pub fn power(base: Rational, exponent: Rational) -> CalcResult<Rational> {
    let n = exponent
        .numer()
        .to_i32()
        .ok_or_else(|| CalcError::limit("Power exceeds the exponent limit"))?;
    if n.unsigned_abs() > 10000 {
        return Err(CalcError::limit("Power exceeds the exponent limit"));
    }
    if base.is_zero() && n <= 0 {
        return Err(CalcError::domain("Zero requires a positive exponent"));
    }
    let base = if exponent.is_integer() {
        base
    } else {
        crate::functions::root(&base, exponent.denom())?
    };
    let bits = base.numer().bits().max(base.denom().bits());
    if bits
        .saturating_sub(1)
        .saturating_mul(n.unsigned_abs() as u64)
        > 3322
    {
        return Err(CalcError::limit("Power exceeds the result size limit"));
    }
    bounded(base.pow(n))
}

pub fn format(value: Rational) -> Answer {
    let n = value.numer();
    let d = value.denom();
    let fraction = if d.is_one() {
        n.to_string()
    } else {
        format!("{n}/{d}")
    };
    let mut rest = d.clone();
    let mut twos = 0u32;
    let mut fives = 0u32;
    while rest.is_even() {
        rest >>= 1;
        twos += 1;
    }
    while (&rest % 5u8).is_zero() {
        rest /= 5u8;
        fives += 1;
    }
    let result = if d.is_one() || !rest.is_one() {
        fraction.clone()
    } else {
        let places = twos.max(fives);
        let scaled = n.abs() * BigInt::from(10u8).pow(places) / d;
        let digits = scaled.to_string();
        let padded = format!("{:0>width$}", digits, width = places as usize + 1);
        let index = padded.len() - places as usize;
        format!(
            "{}{}.{}",
            if n.is_negative() { "-" } else { "" },
            &padded[..index],
            &padded[index..]
        )
    };
    Answer { result, fraction }
}
