use zero_calculator::{calculate, symbolic};

fn at(expression: &str, variable: char, point: i64) -> String {
    let substituted = expression.replace(variable, &format!("({point})"));
    calculate(&substituted).unwrap().fraction
}

#[test]
fn products_and_derivatives_match_independent_coefficient_arithmetic() {
    // (a*x + b)*(c*x^2 + d*x + e)/6, checked against separately
    // calculated coefficients rather than another symbolic transformation.
    for (a, b, c, d, e) in [(2, -3, 4, 1, -2), (-1, 5, -2, 3, 4), (0, -2, 3, 0, 1)] {
        let expression = format!("(({a})*x+({b}))*(({c})*x^2+({d})*x+({e}))/6");
        let expanded = symbolic("expand", &expression, "x").unwrap();
        let derivative = symbolic("differentiate", &expression, "x").unwrap();
        let coefficients = [b * e, a * e + b * d, a * d + b * c, a * c];
        for point in -3i64..=3 {
            let value = coefficients
                .iter()
                .enumerate()
                .map(|(i, v)| v * point.pow(i as u32))
                .sum::<i64>();
            let slope = coefficients
                .iter()
                .enumerate()
                .skip(1)
                .map(|(i, v)| (i as i64) * v * point.pow(i as u32 - 1))
                .sum::<i64>();
            assert_eq!(
                at(&expanded, 'x', point),
                calculate(&format!("({value})/6")).unwrap().fraction,
                "{expression} at {point}"
            );
            assert_eq!(
                at(&derivative, 'x', point),
                calculate(&format!("({slope})/6")).unwrap().fraction,
                "derivative of {expression} at {point}"
            );
        }
    }
}

#[test]
fn integral_recovers_original_with_exact_rational_coefficients() {
    for expression in ["0", "-3/7", "(2*y^3-3*y^2+5*y-7)/12", "(y-2)*(y+3)*(y-1)"] {
        let integral = symbolic("integrate", expression, "y").unwrap();
        let polynomial = integral.strip_suffix(" + C").expect("integration constant");
        let derivative = symbolic("differentiate", polynomial, "y").unwrap();
        for point in -4..=4 {
            assert_eq!(
                at(&derivative, 'y', point),
                at(expression, 'y', point),
                "{expression} at {point}"
            );
        }
    }
}

#[test]
fn precedence_normalization_and_degree_boundaries() {
    for (input, expected) in [
        ("-x^2", "-x^2"),
        ("(-x)^2", "x^2"),
        ("x^2^3", "x^8"),
        ("(x^3-x^3)+(x-x)+0", "0"),
        ("x/(x-x+2)", "1/2*x"),
        ("(x-x)^64", "0"),
        ("x^64", "x^64"),
        ("(x^32)*(x^32)", "x^64"),
    ] {
        assert_eq!(
            symbolic("simplify", input, "x").unwrap(),
            expected,
            "{input}"
        );
    }
    assert_eq!(symbolic("integrate", "x^63", "x").unwrap(), "1/64*x^64 + C");
    for (operation, input) in [
        ("expand", "x^65"),
        ("expand", "x^32*x^33"),
        ("integrate", "x^64"),
    ] {
        assert!(
            symbolic(operation, input, "x").is_err(),
            "accepted {operation} {input}"
        );
    }
}

#[test]
fn restricted_domain_and_invalid_variables_are_rejected() {
    for expression in [
        "x/(x-x)",
        "1/(x+1)",
        "(x^2-1)/(x-1)",
        "x^(1/2)",
        "x^(1-2)",
        "x^x",
        "x^0",
        "(x-x)^0",
        "0^0",
        "sin(x)",
        "x+y",
        "x 2",
        "(x+1",
        "x+",
    ] {
        assert!(
            symbolic("simplify", expression, "x").is_err(),
            "accepted {expression}"
        );
    }
    for variable in ["", "e", "X", "xy", "π", "1"] {
        assert!(
            symbolic("expand", "1", variable).is_err(),
            "accepted variable {variable:?}"
        );
    }
    assert!(symbolic("factor", "x^2-1", "x").is_err());
    assert_eq!(symbolic("expand", "2^0", "x").unwrap(), "1");
}
