use zero_calculator::approximate::approximate;

#[test]
fn precision_constants_and_exact_subexpressions() {
    for (expression, precision, expected) in [
        (
            "sqrt(2)",
            50,
            "1.4142135623730950488016887242096980785696718753769",
        ),
        ("pi", 25, "3.141592653589793238462643"),
        ("π", 6, "3.14159"),
        ("1/3", 8, "0.33333333"),
        ("10^900 + 1 - 10^900 + sqrt(2)", 10, "2.414213562"),
        ("stdev(1,2,3)", 10, "0.8164965809"),
        ("sampleStdev(1,2)", 10, "0.7071067812"),
        ("1e-50", 30, "1e-50"),
        ("sin(pi/3)", 30, "0.866025403784438646763723170753"),
        (
            "pi",
            100,
            "3.141592653589793238462643383279502884197169399375105820974944592307816406286208998628034825342117068",
        ),
    ] {
        let answer = approximate(expression, precision, false)
            .unwrap_or_else(|e| panic!("{expression}: {e}"));
        assert_eq!(answer.result, expected, "{expression}");
        assert!(!answer.exact);
        assert_eq!(answer.precision, precision);
    }
}

#[test]
fn scientific_and_degree_functions() {
    for (expression, expected) in [
        ("sin(pi/2)", "1"),
        ("cos(π)", "-1"),
        ("tan(0)", "0"),
        ("ln(e)", "1"),
        ("log(8,2)", "3"),
        ("log(100)", "2"),
        ("log(1)", "0"),
        ("log10(100)", "2"),
        ("log2(16)", "4"),
        ("exp(0)", "1"),
        ("root(-8,3)", "-2"),
        ("2^(1/2)", "1.41421356237"),
    ] {
        assert_eq!(
            approximate(expression, 12, false).unwrap().result,
            expected,
            "{expression}"
        );
    }
    assert_eq!(approximate("sin(30)", 12, true).unwrap().result, "0.5");
    assert_eq!(approximate("asin(1)", 12, true).unwrap().result, "90");
    assert_eq!(approximate("tan(45)", 12, true).unwrap().result, "1");
}

#[test]
fn rejects_undefined_unstable_and_out_of_budget_expressions() {
    for expression in [
        "sin()",
        "foo(1)",
        "tan(pi/2)",
        "sqrt(-1)",
        "ln(0)",
        "log(0)",
        "1/0",
        "log(5,1)",
        "0^0",
        "x+2",
        "10^10000000",
        "process.exit()",
        "1;2",
        "asin(2)",
        "1e9999",
        "sin(10^500)",
        "exp(10^500)",
        "root(2,10^500)",
        "pi^100000",
        "pi/0",
    ] {
        assert!(approximate(expression, 12, false).is_err(), "{expression}");
    }
    assert!(approximate("2", 0, false).is_err());
    assert!(approximate("2", 101, false).is_err());
}

#[test]
fn decimal_rounding_uses_nearest_even_for_exact_binary_ties() {
    assert_eq!(approximate("1.25", 2, false).unwrap().result, "1.2");
    assert_eq!(approximate("1.75", 2, false).unwrap().result, "1.8");
    assert_eq!(approximate("-1.25", 2, false).unwrap().result, "-1.2");
    assert_eq!(approximate("1.35", 2, false).unwrap().result, "1.4");
    assert_eq!(approximate("49/20", 2, false).unwrap().result, "2.4");
    assert_eq!(approximate("-49/20", 2, false).unwrap().result, "-2.4");
}

#[test]
fn decimal_half_ties_are_rounded_from_exact_rationals() {
    for n in (105..1000).step_by(10) {
        let quotient = n / 10;
        let rounded = quotient + u32::from(quotient % 2 == 1);
        let expected = if rounded == 100 {
            "10".to_owned()
        } else if rounded % 10 == 0 {
            format!("{}", rounded / 10)
        } else {
            format!("{}.{}", rounded / 10, rounded % 10)
        };
        let expression = format!("{n}/100");
        assert_eq!(
            approximate(&expression, 2, false).unwrap().result,
            expected,
            "{expression}"
        );
    }
}

#[test]
fn rational_rounding_handles_decimal_scale_and_carry_boundaries() {
    for (expression, precision, expected) in [
        ("999/100", 2, "10"),
        ("999/10000000", 2, "0.0001"),
        ("1/10000000", 5, "1e-7"),
        ("10^1000", 1, "1e1000"),
        ("1/10^1000", 1, "1e-1000"),
        ("1/8", 2, "0.12"),
        ("3/8", 2, "0.38"),
        ("-999/100", 2, "-10"),
    ] {
        assert_eq!(
            approximate(expression, precision, false).unwrap().result,
            expected,
            "{expression}"
        );
    }
}

#[test]
fn rejects_precision_losing_cancellation_instead_of_claiming_zero() {
    // Digits are an independently published decimal prefix of sqrt(2).
    let prefix = "1.4142135623730950488016887242096980785696718753769480731766797379907324784621070388503875343276415727";
    assert!(approximate(&format!("sqrt(2)-{prefix}"), 12, false).is_err());
    // exp(x)-1 is approximately 1.00000000000000000000000000000000000000005e-40;
    // at this budget the implementation must refuse cancellation it cannot substantiate.
    assert!(approximate("exp(1e-40)-1", 12, false).is_err());
    assert_eq!(approximate("ln(1)", 12, false).unwrap().result, "0");
    assert_eq!(approximate("sin(0)", 12, false).unwrap().result, "0");
}
