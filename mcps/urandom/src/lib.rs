use rand::{Rng, SeedableRng, rngs::StdRng};
use rmcp::{ErrorData, RoleServer, ServerHandler, model::*, service::RequestContext};
use serde::Deserialize;
use serde_json::{Value, json};
use std::sync::Arc;

const SAFE: i64 = 9_007_199_254_740_991;
const RANGE: i64 = 1_i64 << 48;

#[derive(Debug, Deserialize)]
#[serde(deny_unknown_fields)]
pub struct Request {
    #[serde(default)]
    min: i64,
    max: i64,
}

pub fn parse_request(value: Value) -> Result<Request, &'static str> {
    let r: Request = serde_json::from_value(value)
        .map_err(|_| "Expected integer min and max, with no extra fields.")?;
    if !(-SAFE..=SAFE).contains(&r.min)
        || !(-SAFE..=SAFE).contains(&r.max)
        || r.max <= r.min
        || r.max - r.min >= RANGE
    {
        return Err("Bounds must be safe integers with min < max and max - min < 2^48.");
    }
    Ok(r)
}

pub fn draw(r: &Request) -> Result<i64, &'static str> {
    let mut rng =
        StdRng::try_from_os_rng().map_err(|_| "Could not obtain operating system randomness.")?;
    Ok(rng.random_range(r.min..r.max))
}

#[derive(Clone, Default)]
pub struct RandomServer;

impl ServerHandler for RandomServer {
    fn get_info(&self) -> ServerConfig {
        ServerConfig::new(ServerCapabilities::builder().enable_tools().build()).with_server_info(
            Implementation::new("zero-urandom", env!("CARGO_PKG_VERSION")),
        )
    }

    async fn list_tools(
        &self,
        _: Option<PaginatedRequestParams>,
        _: RequestContext<RoleServer>,
    ) -> Result<ListToolsResult, ErrorData> {
        let input: JsonObject =
            serde_json::from_str(include_str!("../schemas/random_int.schema.json"))
                .expect("valid embedded schema");
        let output: JsonObject =
            serde_json::from_str(include_str!("../schemas/random_int.output.schema.json"))
                .expect("valid embedded schema");
        let tool = Tool::new("random_int", "Generate a uniformly distributed cryptographically secure random integer. Min is inclusive, max is exclusive; the range must be less than 2^48.", input)
            .with_raw_output_schema(Arc::new(output))
            .with_annotations(ToolAnnotations::new().read_only(true).destructive(false).idempotent(false).open_world(false));
        Ok(ListToolsResult::with_all_items(vec![tool]))
    }

    async fn call_tool(
        &self,
        request: CallToolRequestParams,
        _: RequestContext<RoleServer>,
    ) -> Result<CallToolResponse, ErrorData> {
        if request.name != "random_int" {
            return Err(ErrorData::invalid_params("Unknown tool", None));
        }
        let answer = parse_request(Value::Object(request.arguments.unwrap_or_default()))
            .and_then(|r| draw(&r));
        match answer {
            Ok(n) => {
                let mut result = CallToolResult::success(vec![ContentBlock::text(n.to_string())]);
                result.structured_content = Some(json!({"result": n}));
                Ok(result.into())
            }
            Err(error) => Ok(CallToolResult::error(vec![ContentBlock::text(error)]).into()),
        }
    }
}
