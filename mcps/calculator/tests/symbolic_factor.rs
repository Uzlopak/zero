use zero_calculator::{calculate, factor_polynomial};

#[test]
fn factors_exact_perfect_square_trinomials() {
    for (expression, expected) in [
        ("x^2+2*x+1", "(x + 1)^2"),
        ("x^2-2*x+1", "(x - 1)^2"),
        ("4*x^2+12*x+9", "(2*x + 3)^2"),
        ("x^4-2*x^2+1", "(x^2 - 1)^2"),
    ] {
        assert_eq!(
            factor_polynomial(expression, "x").unwrap(),
            expected,
            "{expression}"
        );
    }
    assert!(factor_polynomial("x^2+2*x+2", "x").is_err());
}

#[test]
fn factors_supported_forms_with_exact_rational_coefficients() {
    for (expression, variable, expected) in [
        ("x^2-1", "x", "(x - 1)*(x + 1)"),
        ("1-x^2", "x", "(-x + 1)*(x + 1)"),
        ("9/4*x^4-25/9", "x", "(3/2*x^2 - 5/3)*(3/2*x^2 + 5/3)"),
        ("x^3-x", "x", "x*(x - 1)*(x + 1)"),
        ("6*x^3+3*x^2", "x", "x^2*(6*x + 3)"),
        ("-2*y^3", "y", "y^2*(-2*y)"),
        ("x^2", "x", "x*(x)"),
    ] {
        let factors = factor_polynomial(expression, variable).unwrap();
        assert_eq!(factors, expected, "{expression}");
        for point in -4..=4 {
            let substitution = format!("({point})");
            assert_eq!(
                calculate(&expression.replace(variable, &substitution))
                    .unwrap()
                    .fraction,
                calculate(&factors.replace(variable, &substitution))
                    .unwrap()
                    .fraction,
                "{expression} at {point}"
            );
        }
    }
}

#[test]
fn independently_generated_difference_of_squares_preserves_values() {
    for a in 1i64..=4 {
        for b in 1i64..=4 {
            let expression = format!("{}*x^4-{}", a * a, b * b);
            let factors = factor_polynomial(&expression, "x").unwrap();
            for point in -3i64..=3 {
                let expected = a * a * point.pow(4) - b * b;
                let actual = calculate(&factors.replace('x', &format!("({point})"))).unwrap();
                assert_eq!(
                    actual.fraction,
                    expected.to_string(),
                    "{expression} at {point}"
                );
            }
        }
    }
}

#[test]
fn unsupported_forms_and_domain_restrictions_fail_explicitly() {
    for expression in [
        "0",
        "1",
        "x",
        "2*x",
        "x^2+1",
        "x^2-2",
        "x^3-2",
        "x^3+4",
        "x^2-4*x+5",
        "x/x",
        "(x^2-1)/(x-1)",
        "0*(1/x)",
        "x^0",
        "0^0",
        "x^-1",
        "sqrt(x)",
        "x+y",
        "x=1",
        "x^65",
        "x/0",
        "x+",
    ] {
        assert!(
            factor_polynomial(expression, "x").is_err(),
            "accepted {expression}"
        );
    }
    for variable in ["", "e", "X", "xy", "π", "1"] {
        assert!(factor_polynomial("x^2-1", variable).is_err());
    }
}

#[test]
fn normalized_constant_expressions_are_not_fabricated_into_factors() {
    for expression in ["x-x", "x^2-x^2+1", "0*x", "x-x+7"] {
        assert!(
            factor_polynomial(expression, "x").is_err(),
            "accepted {expression}"
        );
    }
}

#[test]
fn exact_sum_and_difference_of_cubes() {
    for (expression, variable, expected) in [
        ("x^3-1", "x", "(x - 1)*(x^2 + x + 1)"),
        ("x^3+8", "x", "(x + 2)*(x^2 - 2*x + 4)"),
        ("-x^3-8", "x", "(-x - 2)*(x^2 - 2*x + 4)"),
        ("-x^3+8", "x", "(-x + 2)*(x^2 + 2*x + 4)"),
        (
            "8/27*x^3-125/64",
            "x",
            "(2/3*x - 5/4)*(4/9*x^2 + 5/6*x + 25/16)",
        ),
        ("y^9+8", "y", "(y^3 + 2)*(y^6 - 2*y^3 + 4)"),
        ("x^4-x", "x", "x*(x - 1)*(x^2 + x + 1)"),
    ] {
        let factors = factor_polynomial(expression, variable).unwrap();
        assert_eq!(factors, expected, "{expression}");
        for point in -3..=3 {
            let substitution = format!("({point})");
            assert_eq!(
                calculate(&expression.replace(variable, &substitution))
                    .unwrap()
                    .fraction,
                calculate(&factors.replace(variable, &substitution))
                    .unwrap()
                    .fraction,
                "{expression} at {point}"
            );
        }
    }
}

#[test]
fn cube_identities_match_independent_integer_values() {
    for a in -3i64..=3 {
        for b in -3i64..=3 {
            if a == 0 || b == 0 {
                continue;
            }
            let expression = format!("({})*x^9+({})", a.pow(3), b.pow(3));
            let factors = factor_polynomial(&expression, "x").unwrap();
            for point in -2i64..=2 {
                let expected = a.pow(3) * point.pow(9) + b.pow(3);
                assert_eq!(
                    calculate(&factors.replace('x', &format!("({point})")))
                        .unwrap()
                        .fraction,
                    expected.to_string(),
                    "{expression} at {point}"
                );
            }
        }
    }
}
