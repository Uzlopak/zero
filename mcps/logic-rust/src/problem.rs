use serde::Serialize;
use std::collections::BTreeMap;

#[derive(Debug, Clone, Serialize)]
pub struct Failure {
    pub code: &'static str,
    pub message: String,
    pub hint: &'static str,
}
impl Failure {
    pub fn new(code: &'static str, message: impl Into<String>) -> Self {
        let hint = match code {
            "syntax" => "Check parentheses, declared names and operand types.",
            "unsupported" => {
                "Use declarations and assertions for one query. The server runs the check and fetches the result."
            }
            "limit" => "Reduce the number or size of the constraints.",
            "cancelled" => "Retry if the result is still needed.",
            "busy" => "Retry after pending checks finish.",
            "engine" => "Try a smaller problem or restart the server.",
            _ => "Check the expressions, types and required fields.",
        };
        Self {
            code,
            message: message.into(),
            hint,
        }
    }
}
pub type Result<T> = std::result::Result<T, Failure>;
pub fn failure(code: &'static str, message: impl Into<String>) -> Failure {
    Failure::new(code, message)
}

#[derive(Debug, Clone)]
pub struct Assertion {
    pub term: String,
    pub label: String,
}
#[derive(Debug, Clone, Default)]
pub struct Problem {
    pub declarations: Vec<String>,
    pub assertions: Vec<Assertion>,
    pub variables: BTreeMap<String, String>,
    pub challenge: Option<String>,
    pub equivalent: bool,
    pub timeout_ms: u64,
    pub tasks: Vec<Task>,
    pub smt: bool,
}
#[derive(Debug, Clone, serde::Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Task {
    pub name: String,
    pub duration: i64,
    pub earliest: Option<i64>,
    pub latest: Option<i64>,
    pub resource: Option<String>,
    pub after: Option<Vec<String>>,
}
impl Problem {
    pub fn declare(&mut self, name: &str, sort: &str) {
        self.variables.insert(name.to_owned(), sort.to_owned());
        self.declarations
            .push(format!("(declare-const |{name}| {sort})"));
    }
    pub fn add(&mut self, term: String, label: String) {
        self.assertions.push(Assertion { term, label });
    }
}
pub fn chars(s: &str) -> usize {
    s.chars().count()
}
