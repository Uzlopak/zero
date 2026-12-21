use zero_calculator::convert_units;

#[test]
fn converts_exact_values_and_compound_dimensions() {
    for (expression, from, to, result, fraction) in [
        ("72", "km/h", "m/s", "20 m/s", "20"),
        ("1", "in", "cm", "2.54 cm", "127/50"),
        ("1/3", "m", "cm", "100/3 cm", "100/3"),
        (
            "9007199254740993",
            "m",
            "cm",
            "900719925474099300 cm",
            "900719925474099300",
        ),
        ("1", "m", "ft", "1250/381 ft", "1250/381"),
        ("1", "m^2", "cm^2", "10000 cm^2", "10000"),
        ("2", "kg*m/s^2", "g*cm/s^2", "200000 g*cm/s^2", "200000"),
        ("1", "m/s*h", "km", "3.6 km", "18/5"),
    ] {
        let answer = convert_units(expression, from, to).unwrap();
        assert_eq!(
            (
                answer.result.as_str(),
                answer.fraction.as_str(),
                answer.exact
            ),
            (result, fraction, true),
            "{expression} {from} -> {to}"
        );
    }
}

#[test]
fn affine_temperatures_are_exact_for_signed_values() {
    for (expression, from, to, result) in [
        ("32", "degF", "degC", "0 degC"),
        ("-40", "°C", "°F", "-40 °F"),
        ("-459.67", "degF", "K", "0 K"),
        ("0", "K", "degC", "-273.15 degC"),
        ("1/3", "degC", "degF", "32.6 degF"),
    ] {
        assert_eq!(convert_units(expression, from, to).unwrap().result, result);
    }
}

#[test]
fn rejects_unknown_malformed_incompatible_and_affine_compound_units() {
    for (from, to) in [
        ("m", "s"),
        ("fake", "fake"),
        ("m", "m;exit"),
        ("m^0", "m"),
        ("m^10", "m"),
        ("/m", "m"),
        ("m//s", "m/s"),
        ("m/", "m"),
        ("degC/s", "K/s"),
        ("degF^2", "K^2"),
        ("degree", "rad"),
    ] {
        let error = convert_units("1", from, to).unwrap_err();
        assert_eq!(error.code(), "units", "{from} -> {to}: {error}");
    }
    assert!(convert_units("1/0", "m", "cm").is_err());
    assert!(convert_units("1", &"m".repeat(33), "m").is_err());
}
