use crate::CalcError;
use crate::exact::{CalcResult, Rational, bounded};
use crate::functions::root;
use num_bigint::BigInt;
use num_traits::Zero;

fn average(values: &[Rational]) -> CalcResult<Rational> {
    let mut sum = Rational::zero();
    for v in values {
        sum = bounded(sum + v)?;
    }
    bounded(sum / Rational::from_integer(BigInt::from(values.len())))
}

pub fn apply(name: &str, mut values: Vec<Rational>) -> CalcResult<Rational> {
    match name {
        "min" => Ok(values.into_iter().min().unwrap()),
        "max" => Ok(values.into_iter().max().unwrap()),
        "sum" => {
            let mut sum = Rational::zero();
            for v in values {
                sum = bounded(sum + v)?;
            }
            Ok(sum)
        }
        "avg" | "mean" => average(&values),
        "median" => {
            values.sort();
            let mid = values.len() / 2;
            if values.len() % 2 == 1 {
                Ok(values[mid].clone())
            } else {
                average(&values[mid - 1..=mid])
            }
        }
        _ => {
            let sample = matches!(name, "sampleVariance" | "sampleStdev");
            if sample && values.len() < 2 {
                return Err(CalcError::domain(
                    "Sample statistics require at least two observations",
                ));
            }
            let center = average(&values)?;
            let mut sum = Rational::zero();
            for value in &values {
                let delta = bounded(value - &center)?;
                let square = bounded(&delta * &delta)?;
                sum = bounded(sum + square)?;
            }
            let variance = bounded(
                sum / Rational::from_integer(BigInt::from(values.len() - usize::from(sample))),
            )?;
            if matches!(name, "stdev" | "sampleStdev") {
                root(&variance, &2.into())
            } else {
                Ok(variance)
            }
        }
    }
}
