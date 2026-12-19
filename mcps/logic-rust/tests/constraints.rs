use serde_json::json;
use zero_logic::{prepare, smt};

#[test]
fn logical_constraints_check_types_and_precedence() {
    let p = prepare("check_logic", json!({"rules":["p -> q", "p"], "claim":"q"})).unwrap();
    assert_eq!(p.assertions.len(), 2);
    assert_eq!(p.challenge.as_deref(), Some("(not |q|)"));
    assert!(p.assertions[0].term.contains("(=> |p| |q|)"));
    for input in [
        json!({}),
        json!({"rules":["a && 2"]}),
        json!({"claim":"a; (assert false)"}),
        json!({"equivalent_to":"p"}),
        json!({"claim":"a","extra":true}),
        json!({"rules":["true"],"timeout_ms":0}),
    ] {
        assert!(prepare("check_logic", input).is_err());
    }
}

#[test]
fn smt_rejects_unsafe_commands_and_limits() {
    for input in [
        "(assert true)(exit)",
        "(assert true)(pop)",
        "(assert true)(echo \"bad\")",
        "(assert false",
        "(declare-const x (_ BitVec 4097))(assert true)",
        "(assert (! true :named a))(assert (! false :named a))",
    ] {
        assert!(smt::parse(input).is_err(), "{input}");
    }
    let p = smt::parse("(declare-const p Bool)(assert (! p :named required))(assert (! (not p) :named forbidden))(check-sat)(get-unsat-core)").unwrap();
    assert_eq!(p.assertions[0].label, "required");
    assert_eq!(p.assertions[1].label, "forbidden");
}

#[test]
fn schedule_constraints_reject_invalid_predecessors() {
    let valid = json!({"slot_start":0,"slot_end":10,"tasks":[{"name":"a","duration":5},{"name":"b","duration":5,"after":["a"]}]});
    assert!(prepare("solve_schedule", valid).is_ok());
    let invalid = json!({"slot_start":0,"slot_end":10,"tasks":[{"name":"a","duration":5,"after":["missing"]}]});
    assert!(prepare("solve_schedule", invalid).is_err());
}

#[test]
fn rejects_typescript_suite_invalid_smt_inputs() {
    let bad = vec![
        "".to_string(),
        ";none".into(),
        "(include \"anything\")".into(),
        "(reset)".into(),
        "(push 1)".into(),
        "(check-sat)(assert false)".into(),
        "(assert true)(exit)(assert false)".into(),
        "(assert true) extra".into(),
        "(assert false".into(),
        "(assert \"bad)".into(),
        "(set-option :timeout 0)(assert false)".into(),
        "(assert (! true :named a))(assert (! false :named a))".into(),
        "(assert (= 1 1)))".into(),
        "(assert true)(check-sat)(check-sat)".into(),
        "(assert true)(get-model)".into(),
        "(assert true)(pop)".into(),
        "(assert true)(echo \"bad\")".into(),
        "(assert true)(set-option :produce-proofs true)".into(),
        "(assert (= (_ bv0 5000) (_ bv1 5000)))".into(),
        "(assert true)(check-sat)(get-model)(get-model)".into(),
        "(assert true)".repeat(513),
        format!("(assert {}false{}", "(not ".repeat(65), ")".repeat(66)),
        format!("(assert (= #b{} #b0))", "0".repeat(4097)),
    ];
    for input in bad {
        assert!(smt::parse(&input).is_err(), "{input:.100}");
    }
}

#[test]
fn rejects_invalid_infix_and_schedule_inputs() {
    for input in [
        "p; (assert false)",
        "a b",
        "a ->",
        "((a)",
        "a && 2",
        "x(1)",
        "(a and b))",
        "a + 3 > 4",
        "x = 2; exit",
    ] {
        assert!(
            prepare("check_logic", json!({"rules":[input]})).is_err(),
            "{input}"
        );
    }
    for tasks in [
        json!([{"name":"a","duration":1,"after":["missing"]}]),
        json!([{"name":"a","duration":2},{"name":"a","duration":3}]),
        json!([{"name":"a","duration":-3}]),
        json!([{"name":"a","duration":1,"ignored":true}]),
        json!([{"name":"a","duration":1,"after":["a"]}]),
        json!([{"name":"a","duration":1,"after":["b","b"]},{"name":"b","duration":1}]),
    ] {
        assert!(
            prepare(
                "solve_schedule",
                json!({"slot_start":0,"slot_end":10,"tasks":tasks})
            )
            .is_err()
        );
    }
}
