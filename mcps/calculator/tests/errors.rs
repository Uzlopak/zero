use zero_calculator::calculate;

#[test]
fn arithmetic_errors_have_specific_codes() {
    for (input, code) in [
        ("1/0", "division_by_zero"),
        ("mod(1,0)", "division_by_zero"),
        ("sqrt(2)", "irrational"),
        ("root(9,3)", "irrational"),
        ("sqrt(-1)", "domain"),
        ("root(8,0)", "domain"),
        ("sampleVariance(1)", "domain"),
        ("0^0", "domain"),
        ("2^10000000", "limit"),
        ("1e1001", "limit"),
        ("1e999999999999999999999", "limit"),
        ("shr(1,-1)", "limit"),
        ("1;2", "invalid_expression"),
        ("sin(1)", "needs_scientific"),
        ("pi", "irrational"),
        ("π", "irrational"),
        ("e", "irrational"),
    ] {
        let error = calculate(input).expect_err(input);
        assert_eq!(error.code(), code, "{input}: {error}");
        assert!(!error.hint().is_empty(), "{input}");
    }
}
