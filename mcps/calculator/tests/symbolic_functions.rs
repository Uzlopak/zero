use zero_calculator::{calculate, differentiate_elementary};

#[test]
fn exact_chain_rule_and_canonical_signs() {
    for (input, variable, expected) in [
        ("sin(x)", "x", "cos(x)"),
        ("cos(x)", "x", "-sin(x)"),
        ("exp(x)", "x", "exp(x)"),
        ("sin(2*x+3)", "x", "2*cos(2*x + 3)"),
        ("cos(-2*x+3)", "x", "2*sin(-2*x + 3)"),
        ("exp((3*y-1)/2)", "y", "3/2*exp(3/2*y - 1/2)"),
        ("sin(-x)", "x", "-cos(-x)"),
        ("cos(-x)", "x", "sin(-x)"),
        ("cos((x+1)/2)", "x", "-1/2*sin(1/2*x + 1/2)"),
        ("exp(3-x+x)", "x", "0"),
        ("sin(0)", "x", "0"),
    ] {
        assert_eq!(
            differentiate_elementary(input, variable).unwrap(),
            expected,
            "{input}"
        );
    }
}

#[test]
fn independent_rational_affine_slopes_control_chain_coefficient() {
    for numerator in -3i64..=3 {
        for denominator in 1i64..=4 {
            let arg = format!("({numerator}*x+5)/{denominator}");
            let left = calculate(&arg.replace('x', "(0)")).unwrap().fraction;
            let right = calculate(&arg.replace('x', "(1)")).unwrap().fraction;
            let slope = calculate(&format!("({right})-({left})")).unwrap().fraction;
            let actual = differentiate_elementary(&format!("sin({arg})"), "x").unwrap();
            if numerator == 0 {
                assert_eq!(actual, "0");
            } else {
                let expected_prefix = match slope.as_str() {
                    "1" => "".into(),
                    "-1" => "-".into(),
                    _ => format!("{slope}*"),
                };
                assert!(
                    actual.starts_with(&format!("{expected_prefix}cos(")),
                    "{arg}: {actual}"
                );
            }
        }
    }
}

#[test]
fn unsupported_expressions_and_restricted_domains_are_errors() {
    for expression in [
        "x",
        "sin(x)+cos(x)",
        "sin(x)*2",
        "sin(x^2)",
        "cos(x^3-x)",
        "exp(sin(x))",
        "sin(x/x)",
        "sin(0*(1/x))",
        "sin(x^0)",
        "sin(0^0)",
        "sin(1/x)",
        "sin(x^-1)",
        "sin(sqrt(x))",
        "sin(x+y)",
        "sin()",
        "sin(x",
        "sin(x))",
        "tan(x)",
        "ln(x)",
        "asin(x)",
        "Sin(x)",
        "sin(x)=0",
        "sin(x);",
    ] {
        assert!(
            differentiate_elementary(expression, "x").is_err(),
            "accepted {expression}"
        );
    }
    for variable in ["", "e", "X", "xy", "π", "1"] {
        assert!(
            differentiate_elementary("sin(x)", variable).is_err(),
            "accepted {variable:?}"
        );
    }
}

#[test]
fn full_expression_obeys_input_limits() {
    let input = format!("sin({}x)", " ".repeat(2048));
    assert_eq!(
        differentiate_elementary(&input, "x").unwrap_err().code(),
        "limit"
    );
    let terms = std::iter::repeat_n("1", 128).collect::<Vec<_>>().join("+");
    assert_eq!(
        differentiate_elementary(&format!("sin({terms})"), "x")
            .unwrap_err()
            .code(),
        "limit"
    );
}

#[test]
fn exact_antiderivatives_apply_inverse_chain_rule() {
    use zero_calculator::integrate_elementary;
    for (input, variable, expected) in [
        ("sin(x)", "x", "-cos(x) + C"),
        ("cos(x)", "x", "sin(x) + C"),
        ("exp(x)", "x", "exp(x) + C"),
        ("sin(2*x+3)", "x", "-1/2*cos(2*x + 3) + C"),
        ("cos(-2*x+3)", "x", "-1/2*sin(-2*x + 3) + C"),
        ("exp((3*y-1)/2)", "y", "2/3*exp(3/2*y - 1/2) + C"),
        ("sin(-x)", "x", "cos(-x) + C"),
        ("cos(-x)", "x", "-sin(-x) + C"),
        ("exp((x+1)/2)", "x", "2*exp(1/2*x + 1/2) + C"),
        ("sin(0)", "x", "0 + C"),
        ("cos(0)", "x", "x + C"),
        ("exp(3-x+x)", "x", "x*exp(3) + C"),
        ("sin(y-y+2)", "y", "y*sin(2) + C"),
    ] {
        assert_eq!(
            integrate_elementary(input, variable).unwrap(),
            expected,
            "{input}"
        );
    }
}

#[test]
fn antiderivative_coefficients_invert_independent_rational_slopes() {
    use zero_calculator::integrate_elementary;
    for numerator in [-4i64, -3, -1, 1, 2, 3, 4] {
        for denominator in 1i64..=4 {
            let arg = format!("({numerator}*x+5)/{denominator}");
            let inverse = calculate(&format!("({denominator})/({numerator})"))
                .unwrap()
                .fraction;
            let expected_prefix = match inverse.as_str() {
                "1" => "".into(),
                "-1" => "-".into(),
                _ => format!("{inverse}*"),
            };
            let result = integrate_elementary(&format!("exp({arg})"), "x").unwrap();
            assert!(
                result.starts_with(&format!("{expected_prefix}exp(")) && result.ends_with(" + C"),
                "{arg}: {result}"
            );
        }
    }
}

#[test]
fn antiderivatives_reject_unsupported_and_domain_restricted_forms() {
    use zero_calculator::integrate_elementary;
    for expression in [
        "x",
        "sin(x)+cos(x)",
        "sin(x^2)",
        "exp(sin(x))",
        "cos(x/x)",
        "exp(0*(1/x))",
        "sin(x^0)",
        "sin(0^0)",
        "cos(x^-1)",
        "tan(x)",
        "ln(x)",
        "sin(x)=0",
    ] {
        assert!(
            integrate_elementary(expression, "x").is_err(),
            "accepted {expression}"
        );
    }
    assert!(integrate_elementary("sin(x)", "e").is_err());
}
