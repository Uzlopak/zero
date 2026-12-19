use crate::{
    prepare,
    problem::{Failure, failure},
    solver,
};
use rmcp::{ErrorData, RoleServer, ServerHandler, model::*, service::RequestContext};
use serde_json::{Value, json};
use std::sync::Arc;
use tokio::sync::Semaphore;
use tokio_util::sync::CancellationToken;

#[derive(Clone)]
pub struct LogicServer {
    waiting: Arc<Semaphore>,
    active: Arc<Semaphore>,
    shutdown: CancellationToken,
}
impl Default for LogicServer {
    fn default() -> Self {
        Self {
            waiting: Arc::new(Semaphore::new(9)),
            active: Arc::new(Semaphore::new(1)),
            shutdown: CancellationToken::new(),
        }
    }
}
impl LogicServer {
    pub fn shutdown_token(&self) -> CancellationToken {
        self.shutdown.clone()
    }
}
const TOOLS: [(&str, &str, &str); 3] = [
    (
        "check_logic",
        "Check rules for consistency, prove a claim or compare two claims. Returns witnesses, counterexamples or conflicting rule numbers. Supply rules or claim.",
        include_str!("../schemas/check_logic.schema.json"),
    ),
    (
        "solve_schedule",
        "Find a feasible schedule with start and finish windows, dependencies and shared resources. Reports conflicting constraints when infeasible.",
        include_str!("../schemas/solve_schedule.schema.json"),
    ),
    (
        "solve_smtlib",
        "Solve one local Z3 SMT-LIB 2 problem. Returns a model, conflicting assertion labels or unknown. Use for puzzles and general constraints.",
        include_str!("../schemas/solve_smtlib.schema.json"),
    ),
];
fn tool_error(e: Failure) -> CallToolResponse {
    let val = json!(e);
    let mut result = CallToolResult::error(vec![ContentBlock::text(val.to_string())]);
    result.structured_content = Some(val);
    result.into()
}
fn contains_null(v: &Value) -> bool {
    match v {
        Value::Null => true,
        Value::Array(a) => a.iter().any(contains_null),
        Value::Object(a) => a.values().any(contains_null),
        _ => false,
    }
}
impl ServerHandler for LogicServer {
    fn get_info(&self) -> ServerConfig {
        ServerConfig::new(ServerCapabilities::builder().enable_tools().build())
            .with_server_info(Implementation::new("zero-logic", env!("CARGO_PKG_VERSION")))
    }
    async fn list_tools(
        &self,
        _: Option<PaginatedRequestParams>,
        _: RequestContext<RoleServer>,
    ) -> std::result::Result<ListToolsResult, ErrorData> {
        let output: JsonObject =
            serde_json::from_str(include_str!("../schemas/result.output.schema.json"))
                .expect("valid output schema");
        let output = Arc::new(output);
        let tools = TOOLS
            .iter()
            .map(|(name, desc, schema)| {
                let input: JsonObject = serde_json::from_str(schema).expect("valid input schema");
                Tool::new(*name, *desc, input)
                    .with_raw_output_schema(output.clone())
                    .with_annotations(
                        ToolAnnotations::new()
                            .read_only(true)
                            .destructive(false)
                            .idempotent(true)
                            .open_world(false),
                    )
            })
            .collect();
        Ok(ListToolsResult::with_all_items(tools))
    }
    async fn call_tool(
        &self,
        request: CallToolRequestParams,
        ctx: RequestContext<RoleServer>,
    ) -> std::result::Result<CallToolResponse, ErrorData> {
        if !TOOLS.iter().any(|(name, _, _)| *name == request.name) {
            return Err(ErrorData::invalid_params("Unknown tool", None));
        }
        let args = Value::Object(request.arguments.unwrap_or_default());
        if contains_null(&args) {
            return Ok(tool_error(failure("input", "Null is not a valid argument")));
        }
        let _waiting = match self.waiting.clone().try_acquire_owned() {
            Ok(p) => p,
            Err(_) => return Ok(tool_error(failure("busy", "Solver is busy"))),
        };
        let active = tokio::select! { biased; _=self.shutdown.cancelled()=>return Ok(tool_error(failure("cancelled","Solve cancelled"))), _=ctx.ct.cancelled()=>return Ok(tool_error(failure("cancelled","Solve cancelled"))), permit=self.active.clone().acquire_owned()=>permit };
        let _active = match active {
            Ok(p) => p,
            Err(_) => return Ok(tool_error(failure("engine", "Solver stopped"))),
        };
        let p = match prepare(&request.name, args) {
            Ok(p) => p,
            Err(e) => return Ok(tool_error(e)),
        };
        let result = tokio::select! { biased; _=self.shutdown.cancelled()=>return Ok(tool_error(failure("cancelled","Solve cancelled"))), _=ctx.ct.cancelled()=>return Ok(tool_error(failure("cancelled","Solve cancelled"))), result=solver::solve(&p)=>result };
        match result {
            Err(e) => Ok(tool_error(e)),
            Ok(answer) => {
                let text = answer.to_string();
                if text.encode_utf16().count() > 32768 {
                    return Ok(tool_error(failure(
                        "limit",
                        "Output exceeds 32768 characters",
                    )));
                }
                let mut result = CallToolResult::success(vec![ContentBlock::text(text)]);
                result.structured_content = Some(answer);
                Ok(result.into())
            }
        }
    }
}
