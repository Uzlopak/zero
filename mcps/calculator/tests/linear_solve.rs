use zero_calculator::{LinearSolution, calculate, solve_linear};

#[test]
fn exact_unique_roots_satisfy_both_sides() {
    for (equation, variable, expected) in [
        ("2*x+3=7", "x", "2"),
        ("(2*x-5)/3=(x+1)/2", "x", "13"),
        ("0.1*x+1/3=0", "x", "-10/3"),
        ("3-y=2*y+1", "y", "2/3"),
        ("x=x/2", "x", "0"),
        ("-6*x=4", "x", "-2/3"),
        (
            "x=1000000000000000000000000000000000001/3",
            "x",
            "1000000000000000000000000000000000001/3",
        ),
    ] {
        let root = solve_linear(equation, variable).unwrap();
        assert_eq!(root, LinearSolution::Unique(expected.into()), "{equation}");
        let (left, right) = equation.split_once('=').unwrap();
        let substitution = format!("({expected})");
        assert_eq!(
            calculate(&left.replace(variable, &substitution))
                .unwrap()
                .fraction,
            calculate(&right.replace(variable, &substitution))
                .unwrap()
                .fraction,
            "root fails equation {equation}"
        );
    }
}

#[test]
fn identities_and_inconsistent_equations_are_distinct() {
    for equation in ["1=1", "x=x", "2*(x+1)=2*x+2", "x-x=0"] {
        assert_eq!(
            solve_linear(equation, "x").unwrap(),
            LinearSolution::InfiniteSolutions,
            "{equation}"
        );
    }
    for equation in ["1=2", "x=x+1", "2*x+1=2*x-1", "x-x=3"] {
        assert_eq!(
            solve_linear(equation, "x").unwrap(),
            LinearSolution::NoSolution,
            "{equation}"
        );
    }
}

#[test]
fn reject_unsupported_or_domain_restricted_equations() {
    for equation in [
        "=1",
        "1=",
        "x=1=2",
        "x==1",
        "x^2=1",
        "x^2=x^2",
        "x=x^2",
        "x/x=1",
        "1/(x-1)=0",
        "x^-1=1",
        "x^0=1",
        "0^0=1",
        "sqrt(x)=1",
        "x+y=1",
        "x/0=1",
        "x^65=1",
        "x^(1/2)=1",
        "x + = 1",
        "(x+1=2",
    ] {
        assert!(solve_linear(equation, "x").is_err(), "accepted {equation}");
    }
    for variable in ["", "e", "X", "xy", "π", "1"] {
        assert!(
            solve_linear("x=1", variable).is_err(),
            "accepted variable {variable:?}"
        );
    }
}

#[test]
fn normalization_does_not_introduce_restricted_points() {
    for equation in [
        "(x-1)/(x-1)=1",
        "0*(1/x)=0",
        "(x^2-1)/(x-1)=x+1",
        "0*(x^0)=0",
    ] {
        assert!(solve_linear(equation, "x").is_err(), "accepted {equation}");
    }
    assert_eq!(
        solve_linear("(x-x)*x+2=2", "x").unwrap(),
        LinearSolution::InfiniteSolutions
    );
}

#[test]
fn expressions_without_equals_are_solved_against_zero() {
    assert_eq!(
        solve_linear("3*x-2", "x").unwrap(),
        LinearSolution::Unique("2/3".into())
    );
    assert_eq!(
        solve_linear("x-x", "x").unwrap(),
        LinearSolution::InfiniteSolutions
    );
    assert_eq!(solve_linear("7", "x").unwrap(), LinearSolution::NoSolution);
    assert!(solve_linear("1/x", "x").is_err());
}

#[test]
fn equation_and_result_limits_apply_across_both_sides() {
    let huge = format!("{}=1", " ".repeat(2048));
    assert_eq!(solve_linear(&huge, "x").unwrap_err().code(), "limit");
    let left = std::iter::repeat_n("1", 65).collect::<Vec<_>>().join("+");
    let equation = format!("{left}={left}");
    assert_eq!(solve_linear(&equation, "x").unwrap_err().code(), "limit");
    assert_eq!(
        solve_linear("1e1000*x=1e-1000", "x").unwrap_err().code(),
        "limit"
    );
}
