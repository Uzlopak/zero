use zero_calculator::convert_base;

#[test]
fn converts_signed_integer_expressions_and_digits() {
    for (input, from, to, result) in [
        ("2^64-1", None, 16, "FFFFFFFFFFFFFFFF"),
        ("-FF", Some(16), 2, "-11111111"),
        ("zz", Some(36), 10, "1295"),
        ("+100", Some(2), 10, "4"),
        ("0", Some(2), 36, "0"),
    ] {
        assert_eq!(convert_base(input, from, to).unwrap().result, result);
    }
    for (input, from, to) in [
        ("1/2", None, 10),
        ("2", Some(2), 10),
        ("0b11", Some(2), 10),
        ("", Some(10), 2),
        ("+", Some(10), 2),
        ("1", Some(1), 2),
        ("1", Some(10), 37),
    ] {
        assert!(convert_base(input, from, to).is_err(), "{input}");
    }
}
