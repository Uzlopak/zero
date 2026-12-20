//! Run foreground and retained research calls with owner-scoped progress.
use crate::{research, service::WebServer, tools, validation};
use rmcp::{RoleServer, model::ProgressNotificationParam, service::RequestContext};
use serde_json::Value;
impl WebServer {
    async fn wait_job(
        &self,
        id: &str,
        ctx: &RequestContext<RoleServer>,
        created: bool,
    ) -> Result<Value, String> {
        let current = self.jobs.get_async(&self.owner, id).await?;
        if current["status"] != "running" {
            return Ok(current);
        }
        let tracker = self.jobs.progress_async(&self.owner, id).await?;
        let mut updates = tracker.as_ref().map(|p| p.subscribe());
        let token = ctx.meta.get_progress_token();
        if let Some(token) = token.clone() {
            let message = format!(
                "Research {}. Resume with runId {id}. {}",
                if created { "started" } else { "resumed" },
                tracker.as_ref().map(|p| p.summary()).unwrap_or_default()
            );
            let _ = tokio::time::timeout(
                std::time::Duration::from_millis(250),
                ctx.peer.notify_progress(
                    ProgressNotificationParam::new(token, 0.0).with_message(message),
                ),
            )
            .await;
        }
        let wait = self
            .jobs
            .wait(&self.owner, id, std::time::Duration::from_secs(8));
        tokio::pin!(wait);
        let mut tick = tokio::time::interval_at(
            tokio::time::Instant::now() + std::time::Duration::from_secs(1),
            std::time::Duration::from_secs(1),
        );
        let mut progress = 1.0;
        let start = tokio::time::Instant::now();
        let mut last_sent = start;
        loop {
            tokio::select! {
                result=&mut wait=>return result,
                _=tick.tick(), if token.is_some()=>{
                    let changed=updates.as_mut().is_some_and(|receiver|receiver.has_changed().unwrap_or(false));
                    let heartbeat=last_sent.elapsed()>=std::time::Duration::from_secs(3);
                    if changed || heartbeat {
                        let summary=updates.as_mut().map(|receiver|receiver.borrow_and_update().clone()).unwrap_or_else(||"Research is running".into());
                        let elapsed = tracker.as_ref().map(|p| p.elapsed()).unwrap_or_else(|| start.elapsed());
                        let message=if changed {summary}else{format!("Still working (elapsed {}s). {summary}",elapsed.as_secs())};
                        let _=tokio::time::timeout(std::time::Duration::from_millis(250),ctx.peer.notify_progress(ProgressNotificationParam::new(token.clone().expect("progress token"),progress).with_message(message))).await;
                        last_sent=tokio::time::Instant::now();progress+=1.0;
                    }
                }
            }
        }
    }
    pub(crate) async fn research(
        &self,
        name: &str,
        mut args: Value,
        ctx: &RequestContext<RoleServer>,
    ) -> Result<Value, String> {
        if name == "agent_run_status" {
            return self
                .jobs
                .get_async(&self.owner, args["runId"].as_str().ok_or("Missing runId")?)
                .await;
        }
        if name == "deep_researcher_check" {
            let id = args["researchId"].as_str().ok_or("Missing researchId")?;
            let state = self.jobs.get_async(&self.owner, id).await?;
            let mut answer = serde_json::json!({"researchId":id,"status":state["status"]});
            if let Some(output) = state.get("output") {
                if let Some(text) = output.get("text") {
                    answer["report"] = text.clone();
                }
                if let Some(value) = output.get("structured") {
                    answer["parsedOutput"] = value.clone();
                }
                if let Some(value) = output.get("grounding") {
                    answer["grounding"] = value.clone();
                }
            }
            if let Some(error) = state.get("error") {
                answer["error"] = error.clone();
            }
            return Ok(answer);
        }
        if let Some(id) = args.get("runId").and_then(Value::as_str) {
            if args.as_object().is_none_or(|a| a.len() != 1) {
                return Err("A continuation accepts only runId".into());
            }
            return self.wait_job(id, ctx, false).await;
        }
        let query = args
            .get("query")
            .or_else(|| args.get("objective"))
            .or_else(|| args.get("instructions"))
            .and_then(Value::as_str)
            .ok_or("Missing research objective")?
            .trim()
            .to_owned();
        if query.is_empty() || query.chars().count() > 8000 {
            return Err("research objective must contain 1 to 8000 characters".into());
        }
        if let Some(schema) = args.get("outputSchema") {
            validation::validate_output_schema(schema)?;
        }
        research::research_breadth(&args)?;
        if let Some(queries) = args.get("search_queries").and_then(Value::as_array) {
            if queries.len() > 5 {
                return Err("At most five search_queries".into());
            }
            if queries.iter().any(|q| {
                q.as_str()
                    .is_none_or(|s| s.trim().is_empty() || s.chars().count() > 200)
            }) {
                return Err("Invalid search_queries".into());
            }
        }
        tools::number(args.get("numResults"), 8, 20, "numResults")?;
        tools::number(
            args.get("highlightMaxCharacters"),
            4000,
            10000,
            "highlightMaxCharacters",
        )?;
        if args.pointer("/budget/maxCostDollars").is_some() {
            return Err("This backend cannot enforce maxCostDollars".into());
        }
        if let Some(id) = args.get("previousRunId").and_then(Value::as_str) {
            let prior = self.jobs.get_async(&self.owner, id).await?;
            let context = research::previous_context(&prior)?;
            for (key, value) in context.as_object().expect("context object") {
                args[key] = value.clone();
            }
        }
        if args
            .get("dataSources")
            .and_then(Value::as_array)
            .is_some_and(|s| s.iter().any(|v| v["provider"] != "searxng"))
        {
            return Err("Only the searxng provider is configured".into());
        }
        let model = self
            .model
            .clone()
            .ok_or("Research requires MODEL_URL and SEARXNG_URL")?;
        let endpoint = self
            .endpoint
            .clone()
            .ok_or("Research requires MODEL_URL and SEARXNG_URL")?;
        let duration = tools::number(
            args.pointer("/budget/maxDurationSeconds"),
            120,
            600,
            "maxDurationSeconds",
        )?;
        let client = self.client.clone();
        args["_tool"] = Value::String(name.to_owned());
        if name == "deep_search" {
            let tracker = crate::progress::Progress::new();
            let mut updates = tracker.subscribe();
            let token = ctx.meta.get_progress_token();
            if let Some(token) = token.clone() {
                let _ = tokio::time::timeout(
                    std::time::Duration::from_millis(250),
                    ctx.peer.notify_progress(
                        ProgressNotificationParam::new(token, 0.0).with_message(tracker.summary()),
                    ),
                )
                .await;
            }
            let work = tokio::time::timeout(
                std::time::Duration::from_secs(120),
                research::conduct_with_progress(
                    &model,
                    &endpoint,
                    &client,
                    &query,
                    &args,
                    Some(&tracker),
                ),
            );
            tokio::pin!(work);
            let mut tick = tokio::time::interval_at(
                tokio::time::Instant::now() + std::time::Duration::from_secs(1),
                std::time::Duration::from_secs(1),
            );
            let start = tokio::time::Instant::now();
            let mut last_sent = start;
            let mut step = 1.0;
            loop {
                tokio::select! {
                    result=&mut work=>return result.map_err(|_|"Research timed out")?,
                    _=tick.tick(),if token.is_some()=>{
                        let changed=updates.has_changed().unwrap_or(false);let heartbeat=last_sent.elapsed()>=std::time::Duration::from_secs(3);
                        if changed || heartbeat {
                            let summary=updates.borrow_and_update().clone();
                            let message=if changed {summary}else{format!("Still working (elapsed {}s). {summary}",start.elapsed().as_secs())};
                            let _=tokio::time::timeout(std::time::Duration::from_millis(250),ctx.peer.notify_progress(ProgressNotificationParam::new(token.clone().expect("progress token"),step).with_message(message))).await;
                            last_sent=tokio::time::Instant::now();step+=1.0;
                        }
                    }
                }
            }
        }
        let id = self
            .jobs
            .start_with_progress_async(
                &self.owner,
                std::time::Duration::from_secs(duration as u64),
                move |progress| async move {
                    research::conduct_with_progress(
                        &model,
                        &endpoint,
                        &client,
                        &query,
                        &args,
                        Some(&progress),
                    )
                    .await
                },
            )
            .await?;
        if name == "deep_researcher_start" {
            return Ok(serde_json::json!({"researchId":id,"status":"running"}));
        }
        self.wait_job(&id, ctx, true).await
    }
}
