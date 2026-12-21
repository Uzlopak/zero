use crate::{
    CalcError,
    exact::{self, CalcResult, Rational},
    parser,
};
use num_bigint::BigInt;
use num_traits::{One, Zero};
use serde::Serialize;

#[derive(Debug, Serialize)]
pub struct ConversionAnswer {
    pub result: String,
    pub fraction: String,
    pub exact: bool,
}

// Dimensions are length, mass, time and absolute temperature, in that order.
struct Unit {
    dimensions: [i16; 4],
    scale: Rational,
    offset: Option<Rational>,
}

fn ratio(numerator: i64, denominator: i64) -> Rational {
    Rational::new(BigInt::from(numerator), BigInt::from(denominator))
}

fn simple(name: &str) -> CalcResult<Unit> {
    let (dimensions, numerator, denominator, offset) = match name {
        "m" => ([1, 0, 0, 0], 1, 1, None),
        "km" => ([1, 0, 0, 0], 1000, 1, None),
        "cm" => ([1, 0, 0, 0], 1, 100, None),
        "mm" => ([1, 0, 0, 0], 1, 1000, None),
        "µm" => ([1, 0, 0, 0], 1, 1_000_000, None),
        "in" => ([1, 0, 0, 0], 127, 5000, None),
        "ft" => ([1, 0, 0, 0], 381, 1250, None),
        "yd" => ([1, 0, 0, 0], 1143, 1250, None),
        "mi" => ([1, 0, 0, 0], 201168, 125, None),
        "kg" => ([0, 1, 0, 0], 1, 1, None),
        "g" => ([0, 1, 0, 0], 1, 1000, None),
        "mg" => ([0, 1, 0, 0], 1, 1_000_000, None),
        "lb" => ([0, 1, 0, 0], 45_359_237, 100_000_000, None),
        "oz" => ([0, 1, 0, 0], 45_359_237, 1_600_000_000, None),
        "s" => ([0, 0, 1, 0], 1, 1, None),
        "ms" => ([0, 0, 1, 0], 1, 1000, None),
        "min" => ([0, 0, 1, 0], 60, 1, None),
        "h" => ([0, 0, 1, 0], 3600, 1, None),
        "d" => ([0, 0, 1, 0], 86400, 1, None),
        "K" => ([0, 0, 0, 1], 1, 1, None),
        "degC" | "°C" => ([0, 0, 0, 1], 1, 1, Some((27315, 100))),
        "degF" | "°F" => ([0, 0, 0, 1], 5, 9, Some((45967, 180))),
        "L" | "l" => ([3, 0, 0, 0], 1, 1000, None),
        "mL" => ([3, 0, 0, 0], 1, 1_000_000, None),
        "Hz" => ([0, 0, -1, 0], 1, 1, None),
        "N" => ([1, 1, -2, 0], 1, 1, None),
        "Pa" => ([-1, 1, -2, 0], 1, 1, None),
        "J" => ([2, 1, -2, 0], 1, 1, None),
        "W" => ([2, 1, -3, 0], 1, 1, None),
        _ => return Err(CalcError::units("Unknown or unsupported unit")),
    };
    Ok(Unit {
        dimensions,
        scale: ratio(numerator, denominator),
        offset: offset.map(|(n, d)| ratio(n, d)),
    })
}

fn unit_name_char(c: char) -> bool {
    c.is_ascii_alphabetic() || matches!(c, 'µ' | '°')
}

fn parse_unit(text: &str) -> CalcResult<Unit> {
    if text.is_empty() || text.encode_utf16().count() > 32 {
        return Err(CalcError::units("Invalid unit syntax"));
    }
    let mut result = Unit {
        dimensions: [0; 4],
        scale: Rational::one(),
        offset: None,
    };
    let mut index = 0;
    let mut sign = 1i16;
    let mut terms = 0;
    while index < text.len() {
        let start = index;
        while let Some(c) = text[index..].chars().next() {
            if !unit_name_char(c) {
                break;
            }
            index += c.len_utf8();
        }
        if start == index {
            return Err(CalcError::units("Invalid unit syntax"));
        }
        let item = simple(&text[start..index])?;
        let mut exponent = 1i16;
        let mut explicit_power = false;
        if text.as_bytes().get(index) == Some(&b'^') {
            explicit_power = true;
            index += 1;
            let Some(digit @ b'1'..=b'9') = text.as_bytes().get(index).copied() else {
                return Err(CalcError::units("Invalid unit exponent"));
            };
            exponent = i16::from(digit - b'0');
            index += 1;
        }
        terms += 1;
        if item.offset.is_some() && (terms != 1 || explicit_power || index != text.len()) {
            return Err(CalcError::units(
                "Affine temperature units must stand alone",
            ));
        }
        if result.offset.is_some() {
            return Err(CalcError::units(
                "Affine temperature units must stand alone",
            ));
        }
        for (total, dimension) in result.dimensions.iter_mut().zip(item.dimensions) {
            *total += dimension * exponent * sign;
        }
        let factor = item.scale.pow(i32::from(exponent));
        result.scale = if sign == 1 {
            result.scale * factor
        } else {
            result.scale / factor
        };
        result.offset = item.offset;
        if index < text.len() {
            sign = match text.as_bytes()[index] {
                b'*' => 1,
                b'/' => -1,
                _ => return Err(CalcError::units("Invalid unit syntax")),
            };
            index += 1;
            if index == text.len() {
                return Err(CalcError::units("Invalid unit syntax"));
            }
        }
    }
    Ok(result)
}

/// Convert supported units using rational scale and offset coefficients only.
pub fn convert_units(
    expression: &str,
    from_unit: &str,
    to_unit: &str,
) -> CalcResult<ConversionAnswer> {
    let value = parser::parse(expression)?;
    let from = parse_unit(from_unit)?;
    let to = parse_unit(to_unit)?;
    if from.dimensions != to.dimensions {
        return Err(CalcError::units("Incompatible unit dimensions"));
    }
    let base = value * from.scale + from.offset.unwrap_or_else(Rational::zero);
    let converted = exact::bounded((base - to.offset.unwrap_or_else(Rational::zero)) / to.scale)?;
    let answer = exact::format(converted);
    Ok(ConversionAnswer {
        result: format!("{} {to_unit}", answer.result),
        fraction: answer.fraction,
        exact: true,
    })
}
