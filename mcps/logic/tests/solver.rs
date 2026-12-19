use serde_json::json;
use zero_logic::{prepare, solver};

#[test]
fn linked_z3_matches_the_typescript_solver_version() {
    let output = std::process::Command::new(env!("CARGO_BIN_EXE_zero-logic-worker"))
        .arg("--version")
        .output()
        .unwrap();
    assert!(output.status.success());
    assert!(String::from_utf8_lossy(&output.stdout).starts_with("5.5.0."));
}
async fn solve(p: &zero_logic::problem::Problem) -> zero_logic::problem::Result<serde_json::Value> {
    solver::solve_with_worker(
        p,
        std::path::Path::new(env!("CARGO_BIN_EXE_zero-logic-worker")),
    )
    .await
}

#[tokio::test]
async fn proves_and_finds_conflicts_and_exact_models() {
    let p = prepare("check_logic", json!({"rules":["p -> q","p"],"claim":"q"})).unwrap();
    let answer = solve(&p).await.unwrap();
    assert_eq!(answer["verdict"], "valid");
    let p = prepare("check_logic", json!({"rules":["p","not p"],"claim":"q"})).unwrap();
    let answer = solve(&p).await.unwrap();
    assert_eq!(answer["verdict"], "inconsistent");
    assert_eq!(answer["unsat_core"].as_array().unwrap().len(), 2);
    let p = prepare(
        "check_logic",
        json!({"variables":{"x":"Int"},"rules":["x = 9007199254740993"]}),
    )
    .unwrap();
    let answer = solve(&p).await.unwrap();
    assert_eq!(answer["assignments"]["x"], "9007199254740993");
}
#[tokio::test]
async fn solves_smt_and_scheduling() {
    let p=prepare("solve_smtlib",json!({"smtlib":"(declare-const p Bool)(assert (! p :named required))(assert (! (not p) :named forbidden))(check-sat)(get-unsat-core)"})).unwrap();
    let answer = solve(&p).await.unwrap();
    assert_eq!(answer["status"], "unsat");
    assert_eq!(answer["unsat_core"].as_array().unwrap().len(), 2);
    let p=prepare("solve_schedule",json!({"slot_start":0,"slot_end":10,"tasks":[{"name":"a","duration":5},{"name":"b","duration":5,"after":["a"]}]})).unwrap();
    let answer = solve(&p).await.unwrap();
    assert_eq!(answer["verdict"], "feasible");
    assert_eq!(answer["schedule"][0]["start"], 0);
    assert_eq!(answer["schedule"][1]["start"], 5);
}

#[tokio::test]
async fn bounded_deadline_reports_timeout() {
    let p = prepare("check_logic", json!({"claim":"p", "timeout_ms":1})).unwrap();
    let answer = solve(&p).await.unwrap();
    assert!(answer["verdict"] == "unknown" || answer["verdict"] == "counterexample");
    if answer["verdict"] == "unknown" {
        assert_eq!(answer["reason"], "timeout");
    }
}

#[tokio::test]
async fn strict_sorts_reject_boolean_to_integer_coercion() {
    let p = prepare("solve_smtlib", json!({"smtlib": "(assert (= 1 true))"})).unwrap();
    let error = solve(&p).await.unwrap_err();
    assert_eq!(error.code, "syntax");
}

#[tokio::test]
async fn real_solver_covers_models_conflicts_and_schedule_edges() {
    for (input, expected) in [
        (json!({"rules":["a => b"],"claim":"b"}), "counterexample"),
        (
            json!({"claim":"a && b","equivalent_to":"a || b"}),
            "different",
        ),
        (json!({"claim":"a or not a"}), "valid"),
        (json!({"rules":["a xor b","a <-> b"]}), "unsatisfiable"),
    ] {
        let answer = solve(&prepare("check_logic", input).unwrap())
            .await
            .unwrap();
        assert_eq!(answer["verdict"], expected);
    }
    let p=prepare("check_logic",json!({"variables":{"replicas":"Int","price":"Real"},"rules":["replicas >= 1","replicas < 5","fast","fast -> replicas = 3","price * 3 = 1"]})).unwrap();
    let a = solve(&p).await.unwrap();
    assert_eq!(a["assignments"]["replicas"], "3");
    assert_eq!(a["assignments"]["fast"], "true");
    assert!(a["assignments"]["price"].as_str().unwrap().contains('3'));
    for source in [
        "(declare-const a (_ BitVec 8))(assert (= a #xff))",
        "(declare-const |a b| String)(assert (= |a b| \"hi ; \"\" (assert false)\"))",
    ] {
        let a = solve(&prepare("solve_smtlib", json!({"smtlib":source})).unwrap())
            .await
            .unwrap();
        assert_eq!(a["status"], "sat");
    }
    let p=prepare("solve_schedule",json!({"slot_start":0,"slot_end":20,"tasks":[{"name":"a","duration":10,"resource":"R1","after":["b"]},{"name":"b","duration":10,"resource":"R2","after":["a"]}]})).unwrap();
    let a = solve(&p).await.unwrap();
    assert_eq!(a["verdict"], "infeasible");
    assert!(
        a["unsat_core"]
            .as_array()
            .unwrap()
            .iter()
            .any(|x| x.as_str().unwrap().starts_with("before"))
    );
}

#[tokio::test]
async fn truth_tables_verify_equivalence_and_witnesses() {
    type Predicate = fn(bool, bool, bool) -> bool;
    let forms: [(&str, Predicate); 7] = [
        ("a -> b -> c", |a, b, c| !a || !b || c),
        ("!a || !b || c", |a, b, c| !a || !b || c),
        ("a and b or c", |a, b, c| (a && b) || c),
        ("(a xor b) <-> c", |a, b, c| (a != b) == c),
        ("a xor (b and c)", |a, b, c| a != (b && c)),
        ("a or not a", |_, _, _| true),
        ("b and !b", |_, _, _| false),
    ];
    let rows: Vec<_> = (0..8)
        .map(|n| (n & 1 != 0, n & 2 != 0, n & 4 != 0))
        .collect();
    for (left, f) in forms {
        for (right, g) in forms {
            let different = rows.iter().any(|&(a, b, c)| f(a, b, c) != g(a, b, c));
            let result = solve(
                &prepare("check_logic", json!({"claim":left,"equivalent_to":right})).unwrap(),
            )
            .await
            .unwrap();
            assert_eq!(
                result["verdict"],
                if different { "different" } else { "equivalent" },
                "{left} versus {right}"
            );
            if different {
                let values = result["assignments"].as_object().unwrap();
                let valid = rows.iter().any(|&(a, b, c)| {
                    let get = |name: &str, v: bool| {
                        values
                            .get(name)
                            .is_none_or(|x| x.as_str() == Some(if v { "true" } else { "false" }))
                    };
                    get("a", a) && get("b", b) && get("c", c) && f(a, b, c) != g(a, b, c)
                });
                assert!(valid, "invalid witness: {result}");
            }
        }
        let expected = if rows
            .iter()
            .filter(|(a, b, _)| *a && *b)
            .all(|&(a, b, c)| f(a, b, c))
        {
            "valid"
        } else {
            "counterexample"
        };
        let answer =
            solve(&prepare("check_logic", json!({"rules":["a","b"],"claim":left})).unwrap())
                .await
                .unwrap();
        assert_eq!(answer["verdict"], expected, "entailment of {left}");
    }
}
