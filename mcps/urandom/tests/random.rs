use serde_json::json;
use zero_urandom::{draw, parse_request};

#[test]
fn rejects_invalid_arguments_and_ranges() {
    for value in [
        json!({}),
        json!({"max":"5"}),
        json!({"max":1.5}),
        json!({"min":null,"max":2}),
        json!({"max":2,"extra":true}),
        json!({"max":0}),
        json!({"min":3,"max":3}),
        json!({"min":4,"max":3}),
        json!({"max":281474976710656_i64}),
        json!({"max":9007199254740992_i64}),
        json!({"min":-9007199254740992_i64,"max":0}),
    ] {
        assert!(parse_request(value).is_err());
    }
}

#[test]
fn draws_within_bounds_including_safe_integer_edges() {
    for (request, expected) in [
        (json!({"max":1}), 0),
        (json!({"min":-7,"max":-6}), -7),
        (
            json!({"min":9007199254740990_i64,"max":9007199254740991_i64}),
            9007199254740990_i64,
        ),
        (
            json!({"min":-9007199254740991_i64,"max":-9007199254740990_i64}),
            -9007199254740991_i64,
        ),
    ] {
        assert_eq!(draw(&parse_request(request).unwrap()).unwrap(), expected);
    }
    for _ in 0..100 {
        let n = draw(&parse_request(json!({"min":-10,"max":10})).unwrap()).unwrap();
        assert!((-10..10).contains(&n));
    }
    let n = draw(&parse_request(json!({"max":281474976710655_i64})).unwrap()).unwrap();
    assert!((0..281474976710655_i64).contains(&n));
}
