use crate::CalcError;
use crate::exact::{CalcResult, Rational, bounded};
use crate::statistics;
use num_bigint::{BigInt, Sign};
use num_integer::Integer;
use num_traits::{One, Signed, ToPrimitive, Zero};

fn integer(value: &Rational) -> CalcResult<BigInt> {
    if !value.is_integer() {
        return Err(CalcError::domain("Expected an integer"));
    }
    Ok(value.to_integer())
}

fn exact_root(value: &BigInt, degree: &BigInt) -> CalcResult<BigInt> {
    if degree <= &BigInt::zero() {
        return Err(CalcError::domain("Root degree must be positive"));
    }
    if value.is_negative() && degree.is_even() {
        return Err(CalcError::domain("Even root of a negative number"));
    }
    let magnitude = value.magnitude();
    if magnitude <= &1u8.into() {
        return Ok(value.clone());
    }
    let n = degree
        .to_u32()
        .filter(|n| u64::from(*n) <= magnitude.bits())
        .ok_or_else(|| CalcError::irrational("Root has no exact rational result"))?;
    let root = magnitude.nth_root(n);
    if root.pow(n) != *magnitude {
        return Err(CalcError::irrational("Root has no exact rational result"));
    }
    Ok(BigInt::from_biguint(
        if value.is_negative() {
            Sign::Minus
        } else {
            Sign::Plus
        },
        root,
    ))
}

pub fn root(value: &Rational, degree: &BigInt) -> CalcResult<Rational> {
    bounded(Rational::new(
        exact_root(value.numer(), degree)?,
        exact_root(value.denom(), degree)?,
    ))
}

fn combinatorial(n: BigInt, k: Option<BigInt>) -> CalcResult<Rational> {
    let n = n
        .to_u32()
        .filter(|n| *n <= 10000)
        .ok_or_else(|| CalcError::limit("Integer outside range 0 to 10000"))?;
    let count = if let Some(k) = k {
        let k = k
            .to_u32()
            .filter(|k| *k <= n)
            .ok_or_else(|| CalcError::domain("Use choose(n,k) with 0 <= k <= n"))?;
        Some(k.min(n - k))
    } else {
        None
    };
    let mut value = BigInt::one();
    let limit = BigInt::from(10u8).pow(1000);
    for i in 1..=count.unwrap_or(n) {
        if count.is_some() {
            value = value * (n - i + 1) / i;
        } else {
            value *= i;
        }
        if value > limit {
            return Err(CalcError::limit("Result exceeds the 10^1000 limit"));
        }
    }
    Ok(Rational::from_integer(value))
}

pub fn apply(name: &str, args: Vec<Rational>) -> CalcResult<Rational> {
    if args.is_empty() {
        return Err("Expected an argument".into());
    }
    if matches!(
        name,
        "sin" | "cos" | "tan" | "asin" | "acos" | "atan" | "ln" | "exp" | "log" | "log2" | "log10"
    ) {
        return Err(CalcError::scientific());
    }
    if matches!(
        name,
        "min"
            | "max"
            | "sum"
            | "avg"
            | "mean"
            | "median"
            | "variance"
            | "sampleVariance"
            | "stdev"
            | "sampleStdev"
    ) {
        return statistics::apply(name, args);
    }
    let count = match name {
        "round" if (1..=2).contains(&args.len()) => args.len(),
        "mod" | "root" | "choose" | "gcd" | "lcm" | "bitAnd" | "bitOr" | "bitXor" | "idiv"
        | "shl" | "shr" => 2,
        _ => 1,
    };
    if args.len() != count {
        return Err("Wrong number of function arguments".into());
    }
    let x = &args[0];
    let y = args.get(1);
    let result = match name {
        "abs" => x.abs(),
        "floor" => Rational::from_integer(x.numer().div_floor(x.denom())),
        "ceil" => Rational::from_integer(x.numer().div_ceil(x.denom())),
        "sqrt" => return root(x, &2.into()),
        "root" => return root(x, &integer(y.unwrap())?),
        "factorial" => return combinatorial(integer(x)?, None),
        "choose" => return combinatorial(integer(x)?, Some(integer(y.unwrap())?)),
        "round" => {
            let places = y
                .map(integer)
                .transpose()?
                .unwrap_or_default()
                .to_u32()
                .filter(|n| *n <= 50)
                .ok_or("Rounding places must be between 0 and 50")?;
            let scale = BigInt::from(10u8).pow(places);
            let magnitude = (x.numer().abs() * &scale * 2u8 + x.denom()) / (x.denom() * 2u8);
            Rational::new(
                if x.is_negative() {
                    -magnitude
                } else {
                    magnitude
                },
                scale,
            )
        }
        "mod" => {
            let y = y.unwrap();
            if y.is_zero() {
                return Err(CalcError::division());
            }
            Rational::new(
                (x.numer() * y.denom()) % (y.numer() * x.denom()),
                x.denom() * y.denom(),
            )
        }
        "gcd" | "lcm" => {
            let (a, b) = (integer(x)?, integer(y.unwrap())?);
            Rational::from_integer(if name == "gcd" { a.gcd(&b) } else { a.lcm(&b) }.abs())
        }
        "bitNot" => Rational::from_integer(!integer(x)?),
        "bitAnd" | "bitOr" | "bitXor" | "idiv" | "shl" | "shr" => {
            let (a, b) = (integer(x)?, integer(y.unwrap())?);
            let value = match name {
                "bitAnd" => a & b,
                "bitOr" => a | b,
                "bitXor" => a ^ b,
                "idiv" => {
                    if b.is_zero() {
                        return Err(CalcError::division());
                    }
                    a / b
                }
                _ => {
                    let shift = b
                        .to_usize()
                        .filter(|v| *v <= 3322)
                        .ok_or_else(|| CalcError::limit("Shift count outside range 0 to 3322"))?;
                    if name == "shl" {
                        a << shift
                    } else {
                        a >> shift
                    }
                }
            };
            Rational::from_integer(value)
        }
        _ => return Err("Unknown function".into()),
    };
    bounded(result)
}
