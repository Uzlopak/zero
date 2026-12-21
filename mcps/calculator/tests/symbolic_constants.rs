use zero_calculator::simplify_radical;

#[test]
fn simplifies_exact_rational_roots_without_approximating_irrationals() {
    for (expression, expected) in [
        ("sqrt(2)", "sqrt(2)"),
        ("sqrt(4/9)", "2/3"),
        ("sqrt(1/2+1/2)", "1"),
        ("root(2,3)", "root(2,3)"),
        ("root(-2,3)", "root(-2,3)"),
        ("root(-8,3)", "-2"),
        ("root(2,2)", "sqrt(2)"),
        ("sqrt(mean(1,3))", "sqrt(2)"),
    ] {
        assert_eq!(
            simplify_radical(expression).unwrap(),
            expected,
            "{expression}"
        );
    }
}

#[test]
fn rejects_domain_errors_unsafe_syntax_and_unbounded_degrees() {
    for expression in [
        "sqrt(-1)",
        "root(-2,2)",
        "root(2,0)",
        "root(2,1/2)",
        "root(2,10001)",
        "sqrt(1/0)",
        "sqrt(x)",
        "sqrt(2)+1",
        "sqrt()",
        "root(2,3,4)",
    ] {
        assert!(simplify_radical(expression).is_err(), "{expression}");
    }
}
