pub mod approximate;
mod base;
mod error;
mod exact;
mod functions;
mod parser;
mod polynomial;
mod statistics;
mod symbolic_constants;
mod symbolic_functions;
mod units;
mod worker;
#[cfg(test)]
mod worker_test;

pub use base::{BaseAnswer, convert_base};
pub use error::CalcError;
pub use exact::Answer;
pub use polynomial::{
    LinearSolution, QuadraticSolution, factor_polynomial, solve_linear, solve_quadratic, symbolic,
};
use rmcp::{ErrorData, RoleServer, ServerHandler, model::*, service::RequestContext};
use serde::Deserialize;
use serde_json::{Value, json};
use std::sync::{Arc, OnceLock};
pub use symbolic_constants::simplify_radical;
pub use symbolic_functions::{differentiate_elementary, integrate_elementary};
pub use units::{ConversionAnswer, convert_units};
use worker::Worker;

pub fn calculate(expression: &str) -> Result<Answer, CalcError> {
    parser::parse(expression).map(exact::format)
}

#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Request {
    expression: String,
    #[serde(default = "default_operation")]
    operation: String,
    #[serde(rename = "fromBase")]
    from_base: Option<u32>,
    #[serde(rename = "toBase")]
    to_base: Option<u32>,
    #[serde(rename = "fromUnit")]
    from_unit: Option<String>,
    #[serde(rename = "toUnit")]
    to_unit: Option<String>,
    precision: Option<u32>,
    #[serde(rename = "angleUnit")]
    angle_unit: Option<String>,
    variable: Option<String>,
}

fn default_operation() -> String {
    "evaluate".into()
}

pub fn validate_request(value: Value) -> Result<Request, CalcError> {
    if [
        "fromBase",
        "toBase",
        "fromUnit",
        "toUnit",
        "precision",
        "angleUnit",
        "variable",
    ]
    .iter()
    .any(|key| value.get(key).is_some_and(Value::is_null))
    {
        return Err("Options must not be null".into());
    }
    let request: Request = serde_json::from_value(value).map_err(|_| {
        "Expected an expression and optional evaluate operation, with no extra fields".to_owned()
    })?;
    if request.expression.is_empty() {
        return Err("Expression must not be empty".into());
    }
    if request.expression.encode_utf16().count() > 2048 {
        return Err(CalcError::limit(
            "Expression must contain 1 to 2048 UTF-16 code units",
        ));
    }
    if request.operation != "approximate"
        && (request.precision.is_some() || request.angle_unit.is_some())
    {
        return Err(
            "Precision and angle unit are available only for approximate operations".into(),
        );
    }
    match request.operation.as_str() {
        "evaluate"
            if request.from_base.is_none()
                && request.to_base.is_none()
                && request.from_unit.is_none()
                && request.to_unit.is_none()
                && request.variable.is_none() =>
        {
            ()
        }
        "base"
            if request.variable.is_none()
                && request.from_unit.is_none()
                && request.to_unit.is_none()
                && request.to_base.is_some_and(|b| (2..=36).contains(&b))
                && request.from_base.is_none_or(|b| (2..=36).contains(&b)) =>
        {
            ()
        }
        "convert"
            if request.variable.is_none()
                && request.from_base.is_none()
                && request.to_base.is_none()
                && request
                    .from_unit
                    .as_deref()
                    .is_some_and(|s| !s.is_empty() && s.encode_utf16().count() <= 32)
                && request
                    .to_unit
                    .as_deref()
                    .is_some_and(|s| !s.is_empty() && s.encode_utf16().count() <= 32) =>
        {
            ()
        }
        "approximate"
            if request.variable.is_none()
                && request.from_base.is_none()
                && request.to_base.is_none()
                && request.from_unit.is_none()
                && request.to_unit.is_none()
                && request.precision.is_none_or(|v| (1..=100).contains(&v))
                && request
                    .angle_unit
                    .as_deref()
                    .is_none_or(|v| matches!(v, "degrees" | "radians")) =>
        {
            ()
        }
        "simplify" | "expand" | "factor" | "differentiate" | "integrate" | "solve"
            if request.from_base.is_none()
                && request.to_base.is_none()
                && request.from_unit.is_none()
                && request.to_unit.is_none()
                && request.variable.as_deref().is_none_or(|v| {
                    v.len() == 1 && v.as_bytes()[0].is_ascii_lowercase() && v != "e"
                }) =>
        {
            ()
        }
        _ => return Err("Unsupported operation or invalid options".into()),
    }
    Ok(request)
}

#[derive(Clone, Default)]
pub struct CalculatorServer;

impl ServerHandler for CalculatorServer {
    fn get_info(&self) -> ServerConfig {
        ServerConfig::new(ServerCapabilities::builder().enable_tools().build()).with_server_info(
            Implementation::new("zero-calculator", env!("CARGO_PKG_VERSION")),
        )
    }

    async fn list_tools(
        &self,
        _: Option<PaginatedRequestParams>,
        _: RequestContext<RoleServer>,
    ) -> Result<ListToolsResult, ErrorData> {
        let input: JsonObject =
            serde_json::from_str(include_str!("../schemas/calculate.schema.json"))
                .expect("valid embedded input schema");
        let output: JsonObject =
            serde_json::from_str(include_str!("../schemas/calculate.output.schema.json"))
                .expect("valid embedded output schema");
        let tool = Tool::new("calculate", "Evaluate exact rational arithmetic, statistics, unit and base conversion, or request explicitly approximate high-precision numeric results. Simplify, expand, factor, differentiate or integrate supported polynomials and elementary functions, or solve linear and quadratic equations with exact real roots. Unsupported cases return errors.", input)
            .with_raw_output_schema(Arc::new(output))
            .with_annotations(ToolAnnotations::new().read_only(true).destructive(false).idempotent(true).open_world(false));
        Ok(ListToolsResult::with_all_items(vec![tool]))
    }

    async fn call_tool(
        &self,
        request: CallToolRequestParams,
        context: RequestContext<RoleServer>,
    ) -> Result<CallToolResponse, ErrorData> {
        if request.name != "calculate" {
            return Err(ErrorData::invalid_params("Unknown tool", None));
        }
        static WORKER: OnceLock<Worker> = OnceLock::new();
        let answer = match validate_request(Value::Object(request.arguments.unwrap_or_default())) {
            Ok(input) => {
                let admission = match WORKER.get_or_init(|| Worker::new(9)).admit() {
                    Ok(admission) => admission,
                    Err(_) => {
                        return Ok(tool_error(CalcError::busy()).into());
                    }
                };
                let computation = admission.run(move || {
                    if input.operation == "base" {
                        convert_base(
                            &input.expression,
                            input.from_base,
                            input.to_base.expect("validated base"),
                        )
                        .map(|v| json!(v))
                    } else if input.operation == "convert" {
                        convert_units(
                            &input.expression,
                            input.from_unit.as_deref().expect("validated fromUnit"),
                            input.to_unit.as_deref().expect("validated toUnit"),
                        )
                        .map(|v| json!(v))
                    } else if input.operation == "approximate" {
                        approximate::approximate(
                            &input.expression,
                            input.precision.unwrap_or(30),
                            input.angle_unit.as_deref() == Some("degrees"),
                        )
                        .map(|v| json!(v))
                    } else if input.operation == "evaluate" {
                        calculate(&input.expression).map(|v| json!(v))
                    } else if input.operation == "factor" {
                        factor_polynomial(
                            &input.expression,
                            input.variable.as_deref().unwrap_or("x"),
                        )
                        .map(|v| json!({"result": v}))
                    } else if input.operation == "simplify"
                        && ["sqrt", "root"]
                            .iter()
                            .any(|name| input.expression.trim_start().starts_with(name))
                    {
                        simplify_radical(&input.expression).map(|v| json!({"result": v}))
                    } else if matches!(input.operation.as_str(), "differentiate" | "integrate")
                        && ["sin", "cos", "exp"]
                            .iter()
                            .any(|name| input.expression.trim_start().starts_with(name))
                    {
                        let variable = input.variable.as_deref().unwrap_or("x");
                        if input.operation == "differentiate" {
                            differentiate_elementary(&input.expression, variable)
                        } else {
                            integrate_elementary(&input.expression, variable)
                        }
                        .map(|v| json!({"result": v}))
                    } else if input.operation == "solve" {
                        let variable = input.variable.as_deref().unwrap_or("x");
                        solve_quadratic(&input.expression, variable).map(
                            |solution| match solution {
                                QuadraticSolution::Roots(values) => {
                                    let result = values
                                        .iter()
                                        .map(|value| format!("{variable} = {value}"))
                                        .collect::<Vec<_>>()
                                        .join(" or ");
                                    json!({"result": result, "solutions": values})
                                }
                                QuadraticSolution::NoSolution => {
                                    json!({"result": "No solutions", "solutions": []})
                                }
                                QuadraticSolution::InfiniteSolutions => {
                                    json!({"result": format!("All values of {variable}")})
                                }
                            },
                        )
                    } else {
                        symbolic(
                            &input.operation,
                            &input.expression,
                            input.variable.as_deref().unwrap_or("x"),
                        )
                        .map(|v| json!({"result": v}))
                    }
                });
                tokio::select! {
                    biased;
                    _ = context.ct.cancelled() => Err(CalcError::cancelled()),
                    result = computation => result.unwrap_or_else(|error| Err(CalcError::engine(error))),
                }
            }
            Err(error) => Err(error),
        };
        match answer {
            Ok(answer) => {
                let text = answer["result"].as_str().unwrap_or_default();
                let text = if answer.get("exact") == Some(&Value::Bool(false)) {
                    format!("≈ {text}")
                } else {
                    text.to_owned()
                };
                let mut result = CallToolResult::success(vec![ContentBlock::text(text)]);
                result.structured_content = Some(answer);
                Ok(result.into())
            }
            Err(error) => Ok(tool_error(error).into()),
        }
    }
}

fn tool_error(error: CalcError) -> CallToolResult {
    let text = format!("[{}] {}. {}", error.code(), error, error.hint());
    let mut result = CallToolResult::error(vec![ContentBlock::text(text)]);
    result.structured_content = Some(json!(error));
    result
}
