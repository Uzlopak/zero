use zero_calculator::{QuadraticSolution, calculate, solve_quadratic};

#[test]
fn exact_roots_are_ordered_and_satisfy_both_sides() {
    for (equation, variable, roots) in [
        ("x^2-5*x+6=0", "x", vec!["2", "3"]),
        ("(2*x-1)*(3*x+2)=0", "x", vec!["-2/3", "1/2"]),
        ("-x^2+2*x=3/4", "x", vec!["1/2", "3/2"]),
        ("(x-1/3)^2=0", "x", vec!["1/3"]),
        (
            "(x-100000000000000000000)*(x+2)=0",
            "x",
            vec!["-2", "100000000000000000000"],
        ),
    ] {
        assert_eq!(
            solve_quadratic(equation, variable).unwrap(),
            QuadraticSolution::Roots(roots.iter().map(|s| (*s).into()).collect()),
            "{equation}"
        );
        let (left, right) = equation.split_once('=').unwrap();
        for root in roots {
            let substitution = format!("({root})");
            assert_eq!(
                calculate(&left.replace(variable, &substitution))
                    .unwrap()
                    .fraction,
                calculate(&right.replace(variable, &substitution))
                    .unwrap()
                    .fraction,
                "{equation}, root {root}"
            );
        }
    }
}

#[test]
fn roots_of_independently_constructed_factored_polynomials() {
    for a in -3i64..=3 {
        for b in a..=3 {
            let expression = format!("x^2-({})*x+({})", a + b, a * b);
            let expected = if a == b {
                vec![a.to_string()]
            } else {
                vec![a.to_string(), b.to_string()]
            };
            assert_eq!(
                solve_quadratic(&expression, "x").unwrap(),
                QuadraticSolution::Roots(expected),
                "{expression}"
            );
        }
    }
}

#[test]
fn degenerate_equations_and_unsupported_roots_are_distinct() {
    for (expression, expected) in [
        ("x^2=x^2", QuadraticSolution::InfiniteSolutions),
        ("x^2+1=x^2+2", QuadraticSolution::NoSolution),
        ("x^2+x=x^2+3", QuadraticSolution::Roots(vec!["3".into()])),
        ("(x-2)^2", QuadraticSolution::Roots(vec!["2".into()])),
    ] {
        assert_eq!(
            solve_quadratic(expression, "x").unwrap(),
            expected,
            "{expression}"
        );
    }
    let complex = solve_quadratic("x^2+1=0", "x").unwrap_err();
    assert_eq!(complex.code(), "domain");
    assert!(complex.to_string().to_lowercase().contains("complex"));
}

#[test]
fn higher_degrees_domain_restrictions_and_limits_are_rejected() {
    for expression in [
        "x^3=x^3",
        "x^3=x",
        "x^2/x=x",
        "(x^2-1)/(x-1)=x+1",
        "0*(1/x)=0",
        "x^0=1",
        "0^0=1",
        "x^-1=1",
        "x^(1/2)=1",
        "sqrt(x)=1",
        "x+y=0",
        "x=1=2",
        "=1",
        "x=",
        "x/0=0",
        "x^65=1",
    ] {
        assert!(
            solve_quadratic(expression, "x").is_err(),
            "accepted {expression}"
        );
    }
    for variable in ["", "e", "X", "xy", "π", "1"] {
        assert!(solve_quadratic("x^2=1", variable).is_err());
    }
    assert_eq!(
        solve_quadratic(&format!("{}=1", " ".repeat(2048)), "x")
            .unwrap_err()
            .code(),
        "limit"
    );
    let side = std::iter::repeat_n("1", 65).collect::<Vec<_>>().join("+");
    assert_eq!(
        solve_quadratic(&format!("{side}={side}"), "x")
            .unwrap_err()
            .code(),
        "limit"
    );
}

#[test]
fn irrational_roots_are_exact_ordered_expressions() {
    // Independently verify the coefficients of 1 and sqrt(D) vanish in
    // a*(h ± sqrt(D)/q)^2 + b*(h ± sqrt(D)/q) + c.
    for (equation, a, b, c, center, discriminant, denominator) in [
        ("x^2=2", "1", "0", "-2", "0", "8", "2"),
        ("-x^2+2*x+1=0", "-1", "2", "1", "2", "8", "2"),
        ("2*x^2+3*x-1=0", "2", "3", "-1", "-3", "17", "4"),
        ("x^2/2+x/3=1", "1/2", "1/3", "-1", "-1/3", "19/9", "1"),
    ] {
        let expected = vec![
            format!("({center} - sqrt({discriminant}))/({denominator})"),
            format!("({center} + sqrt({discriminant}))/({denominator})"),
        ];
        assert_eq!(
            solve_quadratic(equation, "x").unwrap(),
            QuadraticSolution::Roots(expected),
            "{equation}"
        );
        let midpoint = format!("({center})/({denominator})");
        let constant = format!(
            "({a})*({midpoint})^2+({b})*({midpoint})+({c})+({a})*({discriminant})/({denominator})^2"
        );
        let radical = format!("(2*({a})*({midpoint})+({b}))/({denominator})");
        assert_eq!(
            calculate(&constant).unwrap().fraction,
            "0",
            "constant coefficient for {equation}"
        );
        assert_eq!(
            calculate(&radical).unwrap().fraction,
            "0",
            "radical coefficient for {equation}"
        );
    }
}
