use zero_calculator::{calculate, symbolic};

#[test]
fn exact_polynomial_operations() {
    for (operation, input, variable, expected) in [
        ("expand", "(x+1)^2", "x", "x^2 + 2*x + 1"),
        ("differentiate", "x^3+2*x-5", "x", "3*x^2 + 2"),
        ("integrate", "3*x^2+2", "x", "x^3 + 2*x + C"),
        ("differentiate", "(y+1/3)^2", "y", "2*y + 2/3"),
        ("expand", "(x-1)*(x+1)", "x", "x^2 - 1"),
        ("simplify", "x-x+1/3+1/6", "x", "1/2"),
        ("differentiate", "3", "x", "0"),
    ] {
        assert_eq!(
            symbolic(operation, input, variable).unwrap(),
            expected,
            "{input}"
        );
    }
}

#[test]
fn derivatives_match_independent_exact_values() {
    for a in -3i64..=3 {
        for b in -3i64..=3 {
            let expression = format!("({a})*x^3+({b})*x^2+2*x-5");
            let derivative = symbolic("differentiate", &expression, "x").unwrap();
            for point in -2i64..=2 {
                let substituted = derivative.replace('x', &format!("({point})"));
                let actual = calculate(&substituted).unwrap();
                let expected = 3 * a * point * point + 2 * b * point + 2;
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
fn rejects_nonpolynomials_and_ambiguous_domains() {
    for input in [
        "x/x",
        "(x-1)/(x-1)",
        "1/x",
        "x^-1",
        "x^0",
        "0^0",
        "sqrt(x)",
        "x+y",
        "x^65",
        "1/0",
    ] {
        assert!(symbolic("expand", input, "x").is_err(), "accepted {input}");
    }
}
