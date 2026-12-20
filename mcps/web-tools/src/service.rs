#[cfg(feature = "http")]
pub use crate::service_http::HttpState;
use crate::{fetch::PublicClient, jobs::Jobs, research::Model, search_tools, tools, validation};
use rmcp::{ErrorData, RoleServer, ServerHandler, model::*, service::RequestContext};
use serde_json::Value;
use std::sync::Arc;

#[derive(Clone)]
pub struct WebServer {
    pub tools: Vec<&'static str>,
    pub owner: String,
    pub jobs: Jobs,
    pub endpoint: Option<String>,
    pub client: Arc<PublicClient>,
    pub model: Option<Model>,
    #[cfg(feature = "http")]
    pub http: Option<Arc<HttpState>>,
}

fn response(text: String, error: bool) -> CallToolResponse {
    let content = vec![ContentBlock::text(text)];
    if error {
        CallToolResult::error(content)
    } else {
        CallToolResult::success(content)
    }
    .into()
}

fn research_response(value: Value, structured: bool) -> CallToolResponse {
    let failed = value.get("status").is_some_and(|status| status == "failed");
    let mut result = if failed {
        CallToolResult::error(vec![ContentBlock::text(value.to_string())])
    } else {
        CallToolResult::success(vec![ContentBlock::text(value.to_string())])
    };
    if structured {
        result.structured_content = Some(value);
    }
    result.into()
}

impl WebServer {
    async fn invoke(&self, name: &str, args: Value) -> Result<(String, bool), String> {
        validation::validate_input(name, &args)?;
        match name {
            "web_fetch" | "crawling" => tools::fetch_pages(&self.client, &args).await,
            "web_search"
            | "web_search_advanced"
            | "get_code_context"
            | "company_research"
            | "people_search"
            | "linkedin_search" => {
                let endpoint = self
                    .endpoint
                    .as_ref()
                    .ok_or("Set SEARXNG_URL to the JSON search endpoint")?;
                Ok((
                    search_tools::execute(name, &args, endpoint, &self.client, self.model.as_ref())
                        .await?,
                    false,
                ))
            }
            _ => Err("Unknown tool".into()),
        }
    }
}

impl ServerHandler for WebServer {
    fn get_info(&self) -> ServerConfig {
        ServerConfig::new(
            ServerCapabilities::builder()
                .enable_tools()
                .enable_prompts()
                .enable_resources()
                .build(),
        )
        .with_server_info(Implementation::new(
            "zero-web-tools",
            env!("CARGO_PKG_VERSION"),
        ))
    }
    async fn initialize(
        &self,
        request: InitializeRequestParams,
        context: RequestContext<RoleServer>,
    ) -> Result<InitializeResult, ErrorData> {
        #[cfg(feature = "http")]
        if let Some(http) = &self.http {
            let parts = context
                .extensions
                .get::<axum::http::request::Parts>()
                .ok_or_else(|| ErrorData::invalid_request("Missing HTTP session context", None))?;
            let selected = self.http_session(parts, http)?;
            let mut session = http
                .session
                .lock()
                .map_err(|_| ErrorData::internal_error("Session unavailable", None))?;
            if session.is_some() {
                return Err(ErrorData::invalid_request(
                    "Session already initialized",
                    None,
                ));
            }
            *session = Some(selected);
        }
        context.peer.set_peer_info(request.clone());
        self.negotiate_initialize(&request)
    }
    async fn list_tools(
        &self,
        _: Option<PaginatedRequestParams>,
        ctx: RequestContext<RoleServer>,
    ) -> Result<ListToolsResult, ErrorData> {
        let session = self.with_http_session(&ctx)?;
        let tools = session
            .tools
            .iter()
            .map(|name| {
                let schema: JsonObject =
                    serde_json::from_str(validation::schema_text(name).expect("known tool"))
                        .expect("valid embedded schema");
                let tool = Tool::new(*name, crate::help::description(name), schema)
                    .with_annotations(
                        ToolAnnotations::new()
                            .read_only(!matches!(*name, "agent_run" | "deep_researcher_start"))
                            .destructive(false)
                            .idempotent(!matches!(
                                *name,
                                "agent_run" | "deep_researcher_start" | "deep_search"
                            ))
                            .open_world(!matches!(
                                *name,
                                "agent_run_status" | "deep_researcher_check"
                            )),
                    );
                if matches!(*name, "agent_run" | "agent_run_status") {
                    let output: JsonObject = serde_json::from_str(include_str!(
                        "../schemas/agent_run.output.schema.json"
                    ))
                    .expect("valid output schema");
                    tool.with_raw_output_schema(Arc::new(output))
                } else {
                    tool
                }
            })
            .collect();
        Ok(ListToolsResult::with_all_items(tools))
    }
    async fn list_resources(
        &self,
        _: Option<PaginatedRequestParams>,
        ctx: RequestContext<RoleServer>,
    ) -> Result<ListResourcesResult, ErrorData> {
        let session = self.with_http_session(&ctx)?;
        Ok(crate::help::resources(&session.tools))
    }
    async fn read_resource(
        &self,
        request: ReadResourceRequestParams,
        ctx: RequestContext<RoleServer>,
    ) -> Result<ReadResourceResponse, ErrorData> {
        let session = self.with_http_session(&ctx)?;
        crate::help::resource(&session.tools, request.uri)
    }
    async fn list_prompts(
        &self,
        _: Option<PaginatedRequestParams>,
        ctx: RequestContext<RoleServer>,
    ) -> Result<ListPromptsResult, ErrorData> {
        let session = self.with_http_session(&ctx)?;
        Ok(crate::help::prompts(&session.tools))
    }
    async fn get_prompt(
        &self,
        request: GetPromptRequestParams,
        ctx: RequestContext<RoleServer>,
    ) -> Result<GetPromptResponse, ErrorData> {
        let session = self.with_http_session(&ctx)?;
        crate::help::prompt(&session.tools, request)
    }
    async fn call_tool(
        &self,
        request: CallToolRequestParams,
        ctx: RequestContext<RoleServer>,
    ) -> Result<CallToolResponse, ErrorData> {
        let session = self.with_http_session(&ctx)?;
        if !session.tools.contains(&request.name.as_ref()) {
            return Err(ErrorData::invalid_params("Unknown tool", None));
        }
        let args = Value::Object(request.arguments.unwrap_or_default());
        if let Err(message) = validation::validate_input(&request.name, &args) {
            return Ok(response(message, true));
        }
        if matches!(
            request.name.as_ref(),
            "deep_search"
                | "agent_run"
                | "agent_run_status"
                | "deep_researcher_start"
                | "deep_researcher_check"
        ) {
            let structured = matches!(request.name.as_ref(), "agent_run" | "agent_run_status");
            let result = tokio::select! { biased; _=ctx.ct.cancelled()=>Err("Request cancelled".into()), result=session.research(&request.name,args,&ctx)=>result };
            return Ok(match result {
                Ok(value) => research_response(value, structured),
                Err(message) => response(message, true),
            });
        }
        let result = tokio::select! { biased; _ = ctx.ct.cancelled() => Err("Request cancelled".into()), result = tokio::time::timeout(std::time::Duration::from_secs(45), session.invoke(&request.name,args)) => result.unwrap_or_else(|_| Err("Request timed out".into())) };
        Ok(match result {
            Ok((text, error)) => response(text, error),
            Err(message) => response(message, true),
        })
    }
}
