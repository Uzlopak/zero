//! Exact calculus of elementary functions with affine rational arguments.
use crate::exact::{CalcResult, Rational, bounded};
use crate::{parser::tokenize, polynomial::symbolic};
use num_traits::One;

fn affine_call(expression: &str, variable: &str) -> CalcResult<(&'static str, String, String)> {
    // Check the whole expression, including the function and parentheses, against
    // the same limits as the arithmetic and polynomial parsers.
    tokenize(expression)?;
    let input = expression.trim();
    let (function, rest) = ["sin", "cos", "exp"]
        .into_iter()
        .find_map(|name| input.strip_prefix(name).map(|rest| (name, rest)))
        .ok_or("Only sin, cos and exp of affine expressions are supported")?;
    let inner = rest
        .trim_start()
        .strip_prefix('(')
        .and_then(|value| value.strip_suffix(')'))
        .ok_or("Expected a single elementary function call")?;
    let argument = symbolic("simplify", inner, variable)?;
    let slope = symbolic("differentiate", inner, variable)?;
    if slope.contains(variable) {
        return Err("Elementary function argument must be affine".into());
    }
    Ok((function, argument, slope))
}

/// Differentiate one sin, cos, or exp call with an affine polynomial argument.
/// Other functions, compositions, and non-polynomial arguments are unsupported.
pub fn differentiate_elementary(expression: &str, variable: &str) -> CalcResult<String> {
    let (function, argument, slope) = affine_call(expression, variable)?;
    if slope == "0" {
        return Ok("0".into());
    }
    let coefficient = if function == "cos" {
        match slope.strip_prefix('-') {
            Some(positive) => positive.to_owned(),
            None => format!("-{slope}"),
        }
    } else {
        slope
    };
    let derivative_function = match function {
        "sin" => "cos",
        "cos" => "sin",
        "exp" => "exp",
        _ => unreachable!(),
    };
    let prefix = match coefficient.as_str() {
        "1" => String::new(),
        "-1" => "-".to_owned(),
        _ => format!("{coefficient}*"),
    };
    Ok(format!("{prefix}{derivative_function}({argument})"))
}

/// Integrate one sin, cos, or exp call with an affine polynomial argument.
pub fn integrate_elementary(expression: &str, variable: &str) -> CalcResult<String> {
    let (function, argument, slope) = affine_call(expression, variable)?;
    if slope == "0" {
        let result = if argument == "0" {
            match function {
                "sin" => "0".to_owned(),
                "cos" | "exp" => variable.to_owned(),
                _ => unreachable!(),
            }
        } else {
            format!("{variable}*{function}({argument})")
        };
        return Ok(format!("{result} + C"));
    }
    let slope = crate::parser::parse(&slope)?;
    let reciprocal = bounded(Rational::one() / slope)?;
    let coefficient = if function == "sin" {
        -reciprocal
    } else {
        reciprocal
    };
    let coefficient = crate::exact::format(coefficient).fraction;
    let prefix = match coefficient.as_str() {
        "1" => String::new(),
        "-1" => "-".to_owned(),
        _ => format!("{coefficient}*"),
    };
    let primitive = match function {
        "sin" => "cos",
        "cos" => "sin",
        "exp" => "exp",
        _ => unreachable!(),
    };
    Ok(format!("{prefix}{primitive}({argument}) + C"))
}
