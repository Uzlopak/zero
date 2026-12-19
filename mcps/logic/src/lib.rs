pub mod logic;
pub mod problem;
pub mod schedule;
pub mod smt;
use problem::{Problem, Result, failure};
use serde::Deserialize;
#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct SmtInput {
    smtlib: String,
    timeout_ms: Option<u64>,
}
pub fn prepare(tool: &str, v: serde_json::Value) -> Result<Problem> {
    match tool {
        "check_logic" => logic::parse(v),
        "solve_schedule" => schedule::parse(v),
        "solve_smtlib" => {
            let i: SmtInput =
                serde_json::from_value(v).map_err(|_| failure("input", "Invalid arguments"))?;
            let mut p = smt::parse(&i.smtlib)?;
            p.timeout_ms = i.timeout_ms.unwrap_or(5000);
            if !(1..=30000).contains(&p.timeout_ms) {
                return Err(failure("input", "timeout_ms must be 1 to 30000"));
            }
            Ok(p)
        }
        _ => Err(failure("input", "Unknown tool")),
    }
}
pub mod service;
pub mod solver;
