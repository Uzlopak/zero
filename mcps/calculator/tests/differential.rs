use serde_json::{Value, json};
use zero_calculator::calculate;

// Captured from the TypeScript calculator before its replacement, including
// seeded generated expressions. This test does not require Node.js.
#[test]
fn exact_evaluation_matches_typescript_reference_cases() {
    let cases: Vec<Value> =
        serde_json::from_str(include_str!("fixtures/typescript-exact.json")).unwrap();
    assert_eq!(cases.len(), 253);
    for case in cases {
        let expression = case["expression"].as_str().unwrap();
        let actual = match calculate(expression) {
            Ok(answer) => json!({"expression": expression, "ok": answer}),
            Err(error) => json!({"expression": expression, "error": error.code()}),
        };
        assert_eq!(actual, case, "{expression}");
    }
}
