use crate::CalcError;
use crate::exact::{CalcResult, Rational, bounded, literal};
use crate::parser::tokenize;
use num_bigint::BigInt;
use num_traits::{One, Signed, ToPrimitive, Zero};

const MAX_DEGREE: usize = 64;
type Poly = Vec<Rational>;

fn normalize(mut p: Poly) -> Poly {
    while p.len() > 1 && p.last().is_some_and(Zero::is_zero) {
        p.pop();
    }
    p
}
fn constant(v: Rational) -> Poly {
    vec![v]
}
fn add(mut a: Poly, b: Poly, subtract: bool) -> CalcResult<Poly> {
    a.resize(a.len().max(b.len()), Rational::zero());
    for (i, v) in b.into_iter().enumerate() {
        a[i] = bounded(if subtract { &a[i] - v } else { &a[i] + v })?;
    }
    Ok(normalize(a))
}
fn multiply(a: &Poly, b: &Poly) -> CalcResult<Poly> {
    if a.len() + b.len() - 2 > MAX_DEGREE {
        return Err(CalcError::limit("Polynomial degree limit exceeded"));
    }
    let mut out = vec![Rational::zero(); a.len() + b.len() - 1];
    for (i, x) in a.iter().enumerate() {
        for (j, y) in b.iter().enumerate() {
            let product = bounded(x * y)?;
            out[i + j] = bounded(&out[i + j] + product)?;
        }
    }
    Ok(normalize(out))
}
struct Parser {
    tokens: Vec<String>,
    index: usize,
    variable: String,
}
impl Parser {
    fn take(&mut self, s: &str) -> bool {
        if self.tokens.get(self.index).is_some_and(|t| t == s) {
            self.index += 1;
            true
        } else {
            false
        }
    }
    fn parse(&mut self, min: u8, depth: usize) -> CalcResult<Poly> {
        if depth > 32 {
            return Err(CalcError::limit("Expression nesting limit exceeded"));
        }
        let mut left = if self.take("-") {
            self.parse(3, depth + 1)?.into_iter().map(|x| -x).collect()
        } else if self.take("+") {
            self.parse(3, depth + 1)?
        } else if self.take("(") {
            let p = self.parse(0, depth + 1)?;
            if !self.take(")") {
                return Err("Expected closing parenthesis".into());
            }
            p
        } else {
            let token = self
                .tokens
                .get(self.index)
                .ok_or("Expected polynomial term")?
                .clone();
            self.index += 1;
            if token == self.variable {
                vec![Rational::zero(), Rational::one()]
            } else if token.as_bytes()[0].is_ascii_alphabetic() {
                return Err("Only the selected variable is supported".into());
            } else {
                constant(literal(&token)?)
            }
        };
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
            let right = self.parse(if prec == 3 { prec } else { prec + 1 }, depth + 1)?;
            left = match op.as_str() {
                "+" => add(left, right, false)?,
                "-" => add(left, right, true)?,
                "*" => multiply(&left, &right)?,
                "/" => {
                    if right.len() == 1 && right[0].is_zero() {
                        return Err(CalcError::division());
                    }
                    if right.len() != 1 {
                        return Err("Division is supported only by a nonzero constant".into());
                    }
                    left.into_iter()
                        .map(|v| bounded(v / &right[0]))
                        .collect::<CalcResult<Poly>>()?
                }
                _ => {
                    if right.len() != 1 || !right[0].is_integer() {
                        return Err("Power must be a nonnegative integer".into());
                    }
                    let n = right[0]
                        .to_integer()
                        .to_usize()
                        .filter(|n| *n <= MAX_DEGREE)
                        .ok_or_else(|| CalcError::limit("Power outside supported range"))?;
                    if n == 0 && (left.len() != 1 || left[0].is_zero()) {
                        return Err("Power zero has an ambiguous domain".into());
                    }
                    let mut out = constant(Rational::one());
                    for _ in 0..n {
                        out = multiply(&out, &left)?;
                    }
                    out
                }
            };
        }
        Ok(left)
    }
}

fn render(p: &Poly, var: &str) -> String {
    let mut out = String::new();
    for (i, coefficient) in p.iter().enumerate().rev() {
        if coefficient.is_zero() {
            continue;
        }
        let negative = coefficient.is_negative();
        if out.is_empty() {
            if negative {
                out.push('-');
            }
        } else {
            out.push_str(if negative { " - " } else { " + " });
        }
        let c = coefficient.abs();
        if i == 0 || !c.is_one() {
            out.push_str(&if c.is_integer() {
                c.to_integer().to_string()
            } else {
                format!("{}/{}", c.numer(), c.denom())
            });
            if i != 0 {
                out.push('*');
            }
        }
        if i != 0 {
            out.push_str(var);
            if i != 1 {
                out.push('^');
                out.push_str(&i.to_string());
            }
        }
    }
    if out.is_empty() {
        out.push('0');
    }
    out
}

fn validate_variable(variable: &str) -> CalcResult<()> {
    if variable.len() != 1 || !variable.as_bytes()[0].is_ascii_lowercase() || variable == "e" {
        return Err("Variable must be a lowercase letter other than e".into());
    }
    Ok(())
}

fn parse_polynomial(tokens: Vec<String>, variable: &str) -> CalcResult<Poly> {
    let mut parser = Parser {
        tokens,
        index: 0,
        variable: variable.into(),
    };
    let p = parser.parse(0, 0)?;
    if parser.index != parser.tokens.len() {
        return Err("Unsupported polynomial expression".into());
    }
    Ok(normalize(p))
}

/// The exact solution set of a supported univariate linear equation.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum LinearSolution {
    /// A reduced rational, formatted as an integer or numerator/denominator.
    Unique(String),
    NoSolution,
    InfiniteSolutions,
}

fn equation_difference(expression: &str, variable: &str, max_degree: usize) -> CalcResult<Poly> {
    validate_variable(variable)?;
    if expression.encode_utf16().count() > 2048 {
        return Err(CalcError::limit(
            "Expression exceeds the 2048 character limit",
        ));
    }
    let (left, right) = match expression.split_once('=') {
        Some((left, right)) if !right.contains('=') => (left, Some(right)),
        Some(_) => return Err("Equation must contain at most one equals sign".into()),
        None => (expression, None),
    };
    let left = tokenize(left)?;
    let right = right.map(tokenize).transpose()?;
    if left.len() + right.as_ref().map_or(0, |tokens| tokens.len() + 1) > 256 {
        return Err(CalcError::limit("Expression exceeds the 256 token limit"));
    }
    let left = parse_polynomial(left, variable)?;
    let right = match right {
        Some(tokens) => parse_polynomial(tokens, variable)?,
        None => constant(Rational::zero()),
    };
    if left.len() > max_degree + 1 || right.len() > max_degree + 1 {
        return Err(if max_degree == 1 {
            "Only linear equations are supported"
        } else {
            "Only equations of degree at most two are supported"
        }
        .into());
    }
    add(left, right, true)
}

fn rational_text(value: &Rational) -> String {
    if value.is_integer() {
        value.to_integer().to_string()
    } else {
        format!("{}/{}", value.numer(), value.denom())
    }
}

/// Solve an equation, or an expression implicitly equated to zero.
pub fn solve_linear(expression: &str, variable: &str) -> CalcResult<LinearSolution> {
    let difference = equation_difference(expression, variable, 1)?;
    if difference.len() == 1 {
        return Ok(if difference[0].is_zero() {
            LinearSolution::InfiniteSolutions
        } else {
            LinearSolution::NoSolution
        });
    }
    let root = bounded(-(&difference[0] / &difference[1]))?;
    Ok(LinearSolution::Unique(rational_text(&root)))
}

/// Exact real solutions, ordered numerically and without duplicates.
#[derive(Debug, Clone, PartialEq, Eq)]
pub enum QuadraticSolution {
    Roots(Vec<String>),
    NoSolution,
    InfiniteSolutions,
}

/// Solve a polynomial equation of degree at most two with rational coefficients.
/// Real roots are exact; complex roots are reported as unsupported errors.
pub fn solve_quadratic(expression: &str, variable: &str) -> CalcResult<QuadraticSolution> {
    let difference = equation_difference(expression, variable, 2)?;
    if difference.len() == 1 {
        return Ok(if difference[0].is_zero() {
            QuadraticSolution::InfiniteSolutions
        } else {
            QuadraticSolution::NoSolution
        });
    }
    if difference.len() == 2 {
        let root = bounded(-(&difference[0] / &difference[1]))?;
        return Ok(QuadraticSolution::Roots(vec![rational_text(&root)]));
    }
    let (c, b, a) = (&difference[0], &difference[1], &difference[2]);
    let four = Rational::from_integer(BigInt::from(4));
    let two = Rational::from_integer(BigInt::from(2));
    let b_squared = bounded(b * b)?;
    let ac = bounded(a * c)?;
    let four_ac = bounded(four * ac)?;
    let discriminant = bounded(b_squared - four_ac)?;
    if discriminant.is_negative() {
        return Err(CalcError::domain("Complex roots are unsupported"));
    }
    let sqrt = match crate::functions::root(&discriminant, &BigInt::from(2)) {
        Ok(root) => root,
        Err(error) if error.code() == "irrational" => {
            // A positive denominator keeps the minus and plus roots ordered,
            // including when the original leading coefficient is negative.
            let center = if a.is_negative() { b.clone() } else { -b };
            let denominator = bounded(&two * a.abs())?;
            let center = rational_text(&center);
            let discriminant = rational_text(&discriminant);
            let denominator = rational_text(&denominator);
            return Ok(QuadraticSolution::Roots(vec![
                format!("({center} - sqrt({discriminant}))/({denominator})"),
                format!("({center} + sqrt({discriminant}))/({denominator})"),
            ]));
        }
        Err(error) => return Err(error),
    };
    let denominator = bounded(two * a)?;
    let first = bounded(bounded(-b - &sqrt)? / &denominator)?;
    let second = bounded(bounded(-b + &sqrt)? / &denominator)?;
    let mut roots = vec![first, second];
    roots.sort();
    roots.dedup();
    Ok(QuadraticSolution::Roots(
        roots.iter().map(rational_text).collect(),
    ))
}

fn rational_square_root(value: &Rational) -> CalcResult<Option<Rational>> {
    match crate::functions::root(value, &BigInt::from(2)) {
        Ok(root) => Ok(Some(root)),
        Err(error) if error.code() == "irrational" => Ok(None),
        Err(error) => Err(error),
    }
}

fn rational_cube_root(value: &Rational) -> CalcResult<Option<Rational>> {
    match crate::functions::root(value, &BigInt::from(3)) {
        Ok(root) => Ok(Some(root)),
        Err(error) if error.code() == "irrational" => Ok(None),
        Err(error) => Err(error),
    }
}

/// Factor common variable powers, rational squares, or sums of rational cubes.
/// Expressions outside these forms are rejected rather than approximated.
pub fn factor_polynomial(expression: &str, variable: &str) -> CalcResult<String> {
    validate_variable(variable)?;
    let mut polynomial = parse_polynomial(tokenize(expression)?, variable)?;
    let degree = polynomial.len() - 1;
    let Some(lowest) = polynomial
        .iter()
        .position(|coefficient| !coefficient.is_zero())
    else {
        return Err("No supported nontrivial polynomial factorization".into());
    };
    // For a single monomial retain one variable in the second factor.
    let common = if lowest == degree {
        lowest.saturating_sub(1)
    } else {
        lowest
    };
    if common > 0 {
        polynomial.drain(..common);
    }
    let degree = polynomial.len() - 1;
    let mut factors = Vec::new();
    if common > 0 {
        factors.push(if common == 1 {
            variable.to_owned()
        } else {
            format!("{variable}^{common}")
        });
    }
    let is_difference = degree > 0
        && degree % 2 == 0
        && !polynomial[0].is_zero()
        && polynomial[0].is_negative() != polynomial[degree].is_negative()
        && polynomial[1..degree].iter().all(Zero::is_zero);
    if is_difference {
        let constant = rational_square_root(&polynomial[0].abs())?;
        let leading = rational_square_root(&polynomial[degree].abs())?;
        if let (Some(constant), Some(leading)) = (constant, leading) {
            let mut first = vec![Rational::zero(); degree / 2 + 1];
            let mut second = first.clone();
            first[0] = if polynomial[0].is_negative() {
                -&constant
            } else {
                constant.clone()
            };
            second[0] = constant;
            first[degree / 2] = if polynomial[degree].is_negative() {
                -&leading
            } else {
                leading.clone()
            };
            second[degree / 2] = leading;
            factors.push(format!("({})", render(&first, variable)));
            factors.push(format!("({})", render(&second, variable)));
            return Ok(factors.join("*"));
        }
    }
    // Detect (a*x^n ± b)^2 without factoring integer coefficients.
    if degree > 0
        && degree % 2 == 0
        && polynomial[0].is_positive()
        && polynomial[degree].is_positive()
    {
        let middle = degree / 2;
        if polynomial
            .iter()
            .enumerate()
            .all(|(i, c)| i == 0 || i == middle || i == degree || c.is_zero())
        {
            let constant = rational_square_root(&polynomial[0])?;
            let leading = rational_square_root(&polynomial[degree])?;
            if let (Some(constant), Some(leading)) = (constant, leading) {
                let twice = &constant * &leading * Rational::from_integer(2.into());
                if polynomial[middle] == twice || polynomial[middle] == -&twice {
                    let mut factor = vec![Rational::zero(); middle + 1];
                    factor[0] = if polynomial[middle].is_negative() {
                        -constant
                    } else {
                        constant
                    };
                    factor[middle] = leading;
                    factors.push(format!("({})^2", render(&factor, variable)));
                    return Ok(factors.join("*"));
                }
            }
        }
    }
    // Signed cube roots cover both A^3 + B^3 and A^3 - B^3.
    if degree > 0
        && degree % 3 == 0
        && !polynomial[0].is_zero()
        && polynomial[1..degree].iter().all(Zero::is_zero)
    {
        let constant = rational_cube_root(&polynomial[0])?;
        let leading = rational_cube_root(&polynomial[degree])?;
        if let (Some(constant), Some(leading)) = (constant, leading) {
            let power = degree / 3;
            let mut first = vec![Rational::zero(); power + 1];
            first[0] = constant.clone();
            first[power] = leading.clone();
            let mut second = vec![Rational::zero(); 2 * power + 1];
            second[0] = bounded(&constant * &constant)?;
            second[power] = bounded(-(&leading * &constant))?;
            second[2 * power] = bounded(&leading * &leading)?;
            factors.push(format!("({})", render(&first, variable)));
            factors.push(format!("({})", render(&second, variable)));
            return Ok(factors.join("*"));
        }
    }
    if common > 0 {
        factors.push(format!("({})", render(&polynomial, variable)));
        return Ok(factors.join("*"));
    }
    Err("No supported nontrivial polynomial factorization".into())
}

pub fn symbolic(operation: &str, expression: &str, variable: &str) -> CalcResult<String> {
    validate_variable(variable)?;
    let mut p = parse_polynomial(tokenize(expression)?, variable)?;
    match operation {
        "expand" | "simplify" => (),
        "differentiate" => {
            p = if p.len() == 1 {
                constant(Rational::zero())
            } else {
                p.into_iter()
                    .enumerate()
                    .skip(1)
                    .map(|(i, v)| bounded(v * Rational::from_integer(BigInt::from(i))))
                    .collect::<CalcResult<Poly>>()?
            };
        }
        "integrate" => {
            if p.len() > MAX_DEGREE {
                return Err(CalcError::limit("Polynomial degree limit exceeded"));
            }
            let mut integral = vec![Rational::zero()];
            for (i, v) in p.into_iter().enumerate() {
                integral.push(bounded(v / Rational::from_integer(BigInt::from(i + 1)))?);
            }
            p = integral;
        }
        _ => return Err("Unsupported symbolic operation".into()),
    }
    let result = render(&p, variable);
    Ok(if operation == "integrate" {
        format!("{result} + C")
    } else {
        result
    })
}
