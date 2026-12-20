//! Plan searches, collect evidence, and synthesize a source-grounded report.
pub use crate::citations::grounding;
pub use crate::model::{Model, complete, synthesize};
pub use crate::model_json::parse_model_json;
use crate::search::Source;
use serde_json::{Value, json};
use std::collections::{HashMap, HashSet};
pub fn research_breadth(args: &Value) -> Result<usize, String> {
    let effort = args
        .get("effort")
        .and_then(Value::as_str)
        .unwrap_or_else(|| match args["model"].as_str() {
            Some("research-pro") => "high",
            Some("research") => "medium",
            _ if args["type"] == "deep-reasoning" => "high",
            _ => "low",
        });
    match effort {
        "minimal" => Ok(1),
        "low" => Ok(2),
        "medium" | "auto" => Ok(3),
        "high" => Ok(4),
        "xhigh" => Ok(5),
        "ultra" => Ok(6),
        _ => Err("Invalid research effort".into()),
    }
}

pub fn previous_context(state: &Value) -> Result<Value, String> {
    if state["outputReady"] != true {
        return Err("previousRunId must be complete".into());
    }
    let output = &state["output"];
    let mut context = json!({});
    let report = output["text"].as_str().filter(|s| !s.trim().is_empty());
    if let Some(report) = report {
        context["previousReport"] = json!(report);
    }
    if let Some(value) = output.get("structured").filter(|v| !v.is_null()) {
        context["previousStructured"] = value.clone();
    }
    let mut hints = Vec::new();
    let mut seen = HashSet::new();
    if let Some(sources) = output["grounding"].as_array() {
        for source in sources {
            let Some(id) = source["id"].as_u64().filter(|n| *n > 0) else {
                continue;
            };
            let Some(raw) = source["url"].as_str() else {
                continue;
            };
            let Ok(link) = crate::destination::public_url(raw, None) else {
                continue;
            };
            if !seen.insert(id) {
                continue;
            }
            let host = link.target.host_str().unwrap_or("");
            let title = source["title"]
                .as_str()
                .unwrap_or("")
                .split_whitespace()
                .collect::<Vec<_>>()
                .join(" ");
            hints.push(json!({"id":id,"title":if title.is_empty(){host.to_owned()}else{title.chars().take(512).collect()},"host":host}));
        }
    }
    if !hints.is_empty() {
        context["previousSources"] = json!(hints);
    }
    if context.as_object().is_none_or(|o| o.is_empty()) {
        return Err("previousRunId has no report or sources to continue".into());
    }
    Ok(context)
}

pub async fn conduct(
    model: &Model,
    endpoint: &str,
    client: &crate::fetch::PublicClient,
    query: &str,
    args: &Value,
) -> Result<Value, String> {
    conduct_with_progress(model, endpoint, client, query, args, None).await
}
pub async fn conduct_with_progress(
    model: &Model,
    endpoint: &str,
    client: &crate::fetch::PublicClient,
    query: &str,
    args: &Value,
    progress: Option<&crate::progress::Progress>,
) -> Result<Value, String> {
    let query = query.trim();
    if query.is_empty() || query.chars().count() > 8000 {
        return Err("research objective must contain 1 to 8000 characters".into());
    }
    if args.pointer("/budget/maxCostDollars").is_some() {
        return Err("This backend cannot enforce maxCostDollars".into());
    }
    if args
        .get("dataSources")
        .and_then(Value::as_array)
        .is_some_and(|s| s.iter().any(|v| v["provider"] != "searxng"))
    {
        return Err("Only the searxng provider is configured".into());
    }
    let supplied = args.get("search_queries").and_then(Value::as_array);
    let breadth = research_breadth(args)?;
    if supplied.is_some_and(|q| q.len() > 5) {
        return Err("At most five search_queries".into());
    }
    let mut queries = Vec::<String>::new();
    if let Some(supplied) = supplied {
        for q in supplied {
            let q = q.as_str().ok_or("Invalid search_queries")?.trim();
            if q.is_empty() || q.chars().count() > 200 {
                return Err("Invalid search_queries".into());
            }
            if !queries.iter().any(|v| v == q) {
                queries.push(q.to_owned());
            }
        }
    }
    if queries.is_empty() {
        let task = format!(
            "Plan web research. Return {{\"queries\":[\"short query\"]}} with up to {breadth} distinct public search terms. Use previousSources to resolve earlier citations by ID, title or host."
        );
        let plan = complete(
            model,
            &task,
            &json!({"query":query,"previousSources":args.get("previousSources")}),
        )
        .await?;
        let planned = plan["queries"]
            .as_array()
            .filter(|v| !v.is_empty())
            .ok_or("Invalid research plan")?;
        for q in planned {
            let q = q.as_str().ok_or("Invalid research plan")?.trim();
            if q.is_empty() || q.chars().count() > 500 {
                return Err("Invalid research plan".into());
            }
            if !queries.iter().any(|v| v == q) {
                queries.push(q.to_owned());
                if queries.len() == breadth {
                    break;
                }
            }
        }
    }
    let default_count = if args["_tool"] == "deep_search" {
        8
    } else {
        breadth * 2
    };
    let n = crate::tools::number(args.get("numResults"), default_count, 20, "numResults")?;
    let limit = crate::tools::number(
        args.get("highlightMaxCharacters"),
        4000,
        10000,
        "highlightMaxCharacters",
    )?;
    let mut sources = Vec::<Source>::new();
    let mut seen = HashMap::<String, usize>::new();
    if let Some(progress) = progress {
        progress.update(crate::progress::Activity::Searching);
    }
    let mut batches = Vec::new();
    let mut incomplete = false;
    for query in &queries {
        let batch =
            crate::search::query_batch(endpoint, query, 30, false, None, None, false).await?;
        incomplete |= batch.incomplete;
        batches.push(batch.sources);
        if let Some(progress) = progress {
            progress.update(crate::progress::Activity::Query);
        }
    }
    for rank in 0..batches.iter().map(Vec::len).max().unwrap_or(0) {
        for batch in &batches {
            if let Some(source) = batch.get(rank) {
                if let Some(index) = seen.get(&source.url).copied() {
                    let prior = &mut sources[index];
                    if prior.text.is_empty() {
                        prior.text = source.text.clone();
                    }
                    if prior.title.is_empty() {
                        prior.title = source.title.clone();
                    }
                    if prior.author.is_empty() {
                        prior.author = source.author.clone();
                    }
                    if prior.published.is_empty() {
                        prior.published = source.published.clone();
                    }
                } else {
                    seen.insert(source.url.clone(), sources.len());
                    sources.push(source.clone());
                }
            }
        }
    }
    let mut enriched = Vec::new();
    let focus: Vec<&str> = std::iter::once(query)
        .chain(queries.iter().map(String::as_str))
        .collect();
    if let Some(progress) = progress {
        progress.update(crate::progress::Activity::Reading);
    }
    for mut source in sources.into_iter().take(30) {
        let page_budget = crate::page_budget::PageBudget::new(std::time::Duration::from_secs(15));
        match page_budget.read(client.read(&source.url)).await {
            Ok(doc) => {
                let page = page_budget.extract(doc, false).await;
                match page {
                    Ok(page) if crate::tools::useful_text(&page.text) => {
                        if let Some(progress) = progress {
                            progress.update(crate::progress::Activity::Page);
                        }
                        source.url = page.url;
                        if source.title.is_empty() {
                            source.title = page.title;
                        }
                        source.text =
                            crate::search_format::evidence_passages(&page.text, &focus, limit);
                        if source.author.is_empty() {
                            source.author = page.author.unwrap_or_default();
                        }
                        if source.published.is_empty() {
                            source.published = page.published.unwrap_or_default();
                        }
                    }
                    _ => {
                        source.notice = Some("[Search excerpt only: page could not be read]".into())
                    }
                }
            }
            Err(error) => {
                if let Some(message) = crate::coordination_config::failure(error.as_ref()) {
                    return Err(message);
                }
                let mut cause: Option<&(dyn std::error::Error + 'static)> = Some(error.as_ref());
                let mut rejected = false;
                while let Some(err) = cause {
                    if err.is::<crate::destination::DestinationError>() {
                        rejected = true;
                        break;
                    }
                    cause = err.source();
                }
                if rejected {
                    continue;
                }
                source.notice = Some("[Search excerpt only: page could not be read]".into());
            }
        }
        if source.notice.is_some() {
            source.text = crate::search_format::evidence_passages(&source.text, &focus, limit);
        }
        if !crate::tools::useful_text(&source.text) {
            continue;
        }
        if source.title.is_empty() {
            source.title = url::Url::parse(&source.url)
                .ok()
                .and_then(|u| u.host_str().map(str::to_owned))
                .unwrap_or_default();
        }
        enriched.push(source);
        if let Some(progress) = progress {
            progress.update(crate::progress::Activity::Source);
        }
        if enriched.len() >= n {
            break;
        }
    }
    if enriched.is_empty() && incomplete {
        return Err(
            "No matching results and some SearXNG engines were unavailable. Try again later."
                .into(),
        );
    }
    if let Some(progress) = progress {
        progress.update(crate::progress::Activity::Writing);
    }
    let default_schema = json!({"type":"object"});
    let schema = args.get("outputSchema").or_else(|| {
        if args["structuredOutput"] == true {
            Some(&default_schema)
        } else {
            None
        }
    });
    synthesize(model,&enriched,&json!({"query":query,"outputSchema":schema,"systemPrompt":args.get("systemPrompt"),"input":args.get("input"),"previousReport":args.get("previousReport"),"previousStructured":args.get("previousStructured"),"previousSources":args.get("previousSources")}),schema).await
}
