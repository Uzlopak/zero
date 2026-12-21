use serde_json::json;
use zero_calculator::validate_request;

#[test]
fn validates_arguments_and_rejects_unimplemented_operations() {
    for value in [
        json!({"expression": "1+1"}),
        json!({"expression": "1", "operation": "evaluate"}),
        json!({"expression": "ff", "operation": "base", "fromBase": 16, "toBase": 10}),
        json!({"expression": "x^2", "operation": "differentiate", "variable": "x"}),
        json!({"expression": "x+x", "operation": "simplify"}),
        json!({"expression": "x^2-1", "operation": "factor"}),
        json!({"expression": "72", "operation": "convert", "fromUnit": "km/h", "toUnit": "m/s"}),
        json!({"expression": "sqrt(2)", "operation": "approximate", "precision": 50}),
        json!({"expression": "sin(30)", "operation": "approximate", "angleUnit": "degrees"}),
    ] {
        assert!(validate_request(value).is_ok());
    }
    for value in [
        json!({}),
        json!({"expression": 1}),
        json!({"expression": ""}),
        json!({"expression": "1", "extra": true}),
        json!({"expression": "1", "operation": "convert"}),
        json!({"expression": "1", "operation": "convert", "fromUnit": "m", "toUnit": "s", "variable": "x"}),
        json!({"expression": "1", "operation": "evaluate", "fromUnit": "m"}),
        json!({"expression": "1", "operation": "approximate", "precision": 0}),
        json!({"expression": "1", "operation": "approximate", "precision": 101}),
        json!({"expression": "1", "operation": "approximate", "angleUnit": "gradians"}),
        json!({"expression": "1", "operation": "evaluate", "precision": 20}),
        json!({"expression": "1", "operation": "base"}),
        json!({"expression": "1", "fromBase": 10}),
        json!({"expression": "1", "operation": "base", "toBase": 1}),
        json!({"expression": "1", "operation": "integrate", "variable": "e"}),
        json!({"expression": "1", "operation": "integrate", "variable": null}),
        json!({"expression": "1", "operation": null}),
        json!({"expression": "😀".repeat(1025)}),
    ] {
        assert!(validate_request(value).is_err());
    }
}
