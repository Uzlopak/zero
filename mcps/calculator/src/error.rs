use serde::Serialize;
use std::fmt;

#[derive(Debug, Clone, Serialize)]
pub struct CalcError {
    code: &'static str,
    message: String,
    hint: &'static str,
}

impl CalcError {
    pub fn code(&self) -> &'static str {
        self.code
    }
    pub fn hint(&self) -> &'static str {
        self.hint
    }
    fn new(code: &'static str, message: impl Into<String>, hint: &'static str) -> Self {
        Self {
            code,
            message: message.into(),
            hint,
        }
    }
    pub(crate) fn limit(message: impl Into<String>) -> Self {
        Self::new(
            "limit",
            message,
            "Reduce the size or nesting of the expression.",
        )
    }
    pub(crate) fn domain(message: impl Into<String>) -> Self {
        Self::new(
            "domain",
            message,
            "Check signs, function domains and denominators.",
        )
    }
    pub(crate) fn irrational(message: impl Into<String>) -> Self {
        Self::new(
            "irrational",
            message,
            "Use operation approximate for decimal digits, or an exact symbolic operation when supported.",
        )
    }
    pub(crate) fn division() -> Self {
        Self::new(
            "division_by_zero",
            "Division by zero",
            "Use a nonzero divisor.",
        )
    }
    pub(crate) fn units(message: impl Into<String>) -> Self {
        Self::new(
            "units",
            message,
            "Supply known compatible units, such as km/h and m/s.",
        )
    }
    pub(crate) fn scientific() -> Self {
        Self::new(
            "needs_scientific",
            "Scientific function requires an advanced operation",
            "Use operation approximate for decimal digits.",
        )
    }
    pub(crate) fn busy() -> Self {
        Self::new(
            "busy",
            "Calculator is busy",
            "Retry after pending calculations finish.",
        )
    }
    pub(crate) fn cancelled() -> Self {
        Self::new(
            "cancelled",
            "Calculation cancelled",
            "Retry if the result is still needed.",
        )
    }
    pub(crate) fn engine(message: impl Into<String>) -> Self {
        Self::new(
            "engine",
            message,
            "Try a smaller expression using supported functions.",
        )
    }
}
impl From<&str> for CalcError {
    fn from(message: &str) -> Self {
        Self::new(
            "invalid_expression",
            message,
            "Check the expression, argument counts and options for this operation.",
        )
    }
}
impl From<String> for CalcError {
    fn from(message: String) -> Self {
        Self::new(
            "invalid_expression",
            message,
            "Check the expression, argument counts and options for this operation.",
        )
    }
}
impl fmt::Display for CalcError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        self.message.fmt(f)
    }
}
impl std::error::Error for CalcError {}
