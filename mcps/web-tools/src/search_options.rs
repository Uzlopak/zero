//! Validated search options and local result filters.
use crate::{search::Source, tools::number};
use serde_json::Value;

pub struct SearchOptions {
    pub query: String,
    pub queries: Vec<String>,
    pub count: usize,
    pub category: String,
    pub include: Vec<String>,
    pub exclude: Vec<String>,
    pub start: Option<String>,
    pub end: Option<String>,
    pub read_pages: bool,
    pub text_limit: usize,
    pub context_limit: usize,
}
fn domain(value: &str) -> Result<String, String> {
    let value = value.trim_end_matches('.');
    if value.contains(|c: char| c.is_whitespace() || "%/\\?#@:".contains(c)) || !value.contains('.')
    {
        return Err("Invalid domain filter".into());
    }
    let url = url::Url::parse(&format!("https://{value}/")).map_err(|_| "Invalid domain filter")?;
    let host = url.host_str().ok_or("Invalid domain filter")?;
    if host.len() > 253
        || host.split('.').any(|p| {
            p.is_empty()
                || p.len() > 63
                || !p.bytes().next().is_some_and(|c| c.is_ascii_alphanumeric())
                || !p.bytes().last().is_some_and(|c| c.is_ascii_alphanumeric())
                || !p.bytes().all(|c| c.is_ascii_alphanumeric() || c == b'-')
        })
    {
        return Err("Invalid domain filter".into());
    }
    Ok(host.to_owned())
}
fn list(args: &Value, key: &str, max: usize) -> Result<Vec<String>, String> {
    let Some(values) = args.get(key) else {
        return Ok(Vec::new());
    };
    let values = values.as_array().ok_or_else(|| format!("Invalid {key}"))?;
    if values.len() > max {
        return Err(format!("Too many entries in {key}"));
    }
    values
        .iter()
        .map(|v| {
            let s = v.as_str().ok_or_else(|| format!("Invalid {key}"))?.trim();
            if s.is_empty() || s.chars().count() > 500 {
                Err(format!("Invalid {key}"))
            } else {
                Ok(s.to_owned())
            }
        })
        .collect()
}
pub fn date(value: &str) -> bool {
    let bytes = value.as_bytes();
    if bytes.len() != 10
        || bytes[4] != b'-'
        || bytes[7] != b'-'
        || bytes
            .iter()
            .enumerate()
            .any(|(i, b)| i != 4 && i != 7 && !b.is_ascii_digit())
    {
        return false;
    }
    let year = value[..4].parse::<u32>().unwrap_or(0);
    let month = value[5..7].parse::<u32>().unwrap_or(0);
    let day = value[8..].parse::<u32>().unwrap_or(0);
    let days = match month {
        1 | 3 | 5 | 7 | 8 | 10 | 12 => 31,
        4 | 6 | 9 | 11 => 30,
        2 if year % 4 == 0 && (year % 100 != 0 || year % 400 == 0) => 29,
        2 => 28,
        _ => 0,
    };
    day > 0 && day <= days
}
impl SearchOptions {
    pub fn parse(tool: &str, args: &Value) -> Result<Self, String> {
        let raw = args
            .get(if tool == "company_research" {
                "companyName"
            } else {
                "query"
            })
            .and_then(Value::as_str)
            .ok_or("Missing query")?
            .trim();
        if raw.is_empty() || raw.chars().count() > 2000 {
            return Err("query must contain 1 to 2000 characters".into());
        }
        let mut query = raw.to_owned();
        let mut category = args["category"].as_str().unwrap_or("").to_owned();
        if tool == "web_search" {
            static INLINE: std::sync::OnceLock<regex::Regex> = std::sync::OnceLock::new();
            let re = INLINE.get_or_init(|| {
                regex::Regex::new(
                    r"(?i)(^|\s)category:(company|publication|news|personal\s*site|people)(\s|$)",
                )
                .expect("valid pattern")
            });
            if let Some(captures) = re.captures(&query) {
                let full = captures.get(0).expect("full match");
                let value = captures
                    .get(2)
                    .expect("category")
                    .as_str()
                    .to_ascii_lowercase();
                category = if value.starts_with("personal") {
                    "personal site".into()
                } else {
                    value
                };
                query = format!(
                    "{} {}",
                    query[..full.start()].trim(),
                    query[full.end()..].trim()
                )
                .trim()
                .to_owned();
                if query.is_empty() {
                    return Err("query must contain 1 to 2000 characters".into());
                }
            }
        }
        match tool {
            "company_research" => category = "company".into(),
            "people_search" => category = "people".into(),
            "get_code_context" => query.push_str(" documentation code examples"),
            "linkedin_search" => query.push_str(" site:linkedin.com/in"),
            _ => {}
        }
        let default = match tool {
            "company_research" => 3,
            "people_search" | "linkedin_search" => 5,
            "get_code_context" => 8,
            _ => 10,
        };
        let count = number(args.get("numResults"), default, 100, "numResults")?;
        let mut include: Vec<String> = list(args, "includeDomains", 20)?
            .iter()
            .map(|s| domain(s))
            .collect::<Result<_, _>>()?;
        let exclude = list(args, "excludeDomains", 20)?
            .iter()
            .map(|s| domain(s))
            .collect::<Result<_, _>>()?;
        if tool == "linkedin_search" {
            include = vec!["linkedin.com".into()];
        }
        let start = args["startPublishedDate"].as_str().map(str::to_owned);
        let end = args["endPublishedDate"].as_str().map(str::to_owned);
        if args.get("startCrawlDate").is_some() || args.get("endCrawlDate").is_some() {
            return Err("SearXNG does not expose a reliable crawl date".into());
        }
        if start.as_deref().is_some_and(|v| !date(v)) || end.as_deref().is_some_and(|v| !date(v)) {
            return Err("Invalid publication date. Use YYYY-MM-DD".into());
        }
        if start.as_ref().zip(end.as_ref()).is_some_and(|(a, b)| a > b) {
            return Err("Publication date bounds are reversed".into());
        }
        let extra = list(args, "additionalQueries", 5)?;
        let mut queries = vec![query.clone()];
        for q in extra {
            if !queries.contains(&q) {
                queries.push(q)
            }
        }
        for key in ["includeText", "excludeText"] {
            list(args, key, 20)?;
        }
        let target = list(args, "subpageTarget", 20)?;
        if !target.is_empty() && args.get("subpages").is_none() {
            return Err("subpageTarget requires subpages".into());
        }
        if args.get("summaryQuery").is_some() && args["enableSummary"] != true {
            return Err("summaryQuery requires enableSummary".into());
        }
        if args.get("highlightsPerUrl").is_some() {
            return Err("Use highlightsMaxCharacters instead of highlightsPerUrl".into());
        }
        if args["enableHighlights"] != true
            && [
                "highlightsQuery",
                "highlightsNumSentences",
                "highlightsMaxCharacters",
            ]
            .iter()
            .any(|k| args.get(k).is_some())
        {
            return Err("Highlight options require enableHighlights".into());
        }
        if args["maxAgeHours"].as_f64().is_some_and(|n| n < 0.) {
            return Err("maxAgeHours cannot be negative".into());
        }
        let _ = number(
            args.get("livecrawlTimeout"),
            15000,
            30000,
            "livecrawlTimeout",
        )?;
        let _ = number(
            args.get("highlightsMaxCharacters"),
            1200,
            10000,
            "highlightsMaxCharacters",
        )?;
        let _ = number(
            args.get("highlightsNumSentences"),
            1,
            30,
            "highlightsNumSentences",
        )?;
        let subpages = if args.get("subpages").is_some() {
            number(args.get("subpages"), 1, 10, "subpages")?
        } else {
            0
        };
        let retrieval_options: Vec<&str> = [
            "includeText",
            "excludeText",
            "subpages",
            "enableSummary",
            "textMaxCharacters",
            "maxAgeHours",
            "livecrawlTimeout",
            "enableHighlights",
        ]
        .iter()
        .filter(|k| {
            args.get(k)
                .is_some_and(|v| v != false && v.as_array().is_none_or(|a| !a.is_empty()))
        })
        .copied()
        .collect();
        let retrieval = !retrieval_options.is_empty();
        let mode = args["type"].as_str().unwrap_or("auto");
        let short = mode != "auto";
        if short && retrieval {
            return Err(format!(
                "Search type {mode} cannot use {}. Use type auto.",
                retrieval_options.join(", ")
            ));
        }
        let read_pages =
            retrieval || tool == "get_code_context" || (tool == "web_search_advanced" && !short);
        if read_pages && count * (1 + subpages) > 30 {
            return Err("At most 30 page reads per call".into());
        }
        let text_limit = number(
            args.get("textMaxCharacters"),
            3000,
            50000,
            "textMaxCharacters",
        )?;
        let context_limit = number(
            args.get("contextMaxCharacters"),
            100000,
            100000,
            "contextMaxCharacters",
        )?;
        Ok(Self {
            query,
            queries,
            count,
            category,
            include,
            exclude,
            start,
            end,
            read_pages,
            text_limit,
            context_limit,
        })
    }
    pub fn allowed_host(&self, url: &url::Url) -> bool {
        let Some(host) = url.host_str() else {
            return false;
        };
        let host = host.trim_end_matches('.');
        let matches =
            |d: &String| host == d || host.strip_suffix(d).is_some_and(|v| v.ends_with('.'));
        (self.category != "github" || host == "github.com" || host.ends_with(".github.com"))
            && (self.include.is_empty() || self.include.iter().any(matches))
            && !self.exclude.iter().any(matches)
    }
    pub fn allows(&self, source: &Source) -> bool {
        let Ok(url) = url::Url::parse(&source.url) else {
            return false;
        };
        self.allowed_host(&url)
            && (self.category != "pdf"
                || source.pdf_alternative
                || url.path().to_ascii_lowercase().ends_with(".pdf"))
            && self
                .start
                .as_ref()
                .is_none_or(|d| !source.published.is_empty() && &source.published >= d)
            && self
                .end
                .as_ref()
                .is_none_or(|d| !source.published.is_empty() && &source.published <= d)
    }
}

#[cfg(test)]
mod tests {
    use super::SearchOptions;
    use serde_json::json;

    #[test]
    fn snippet_mode_error_names_all_incompatible_options() {
        for mode in ["fast", "lite", "instant"] {
            let args = json!({"query":"birds","type":mode,"includeText":["feathers"],"enableSummary":true,"maxAgeHours":0});
            let error = SearchOptions::parse("web_search_advanced", &args)
                .err()
                .unwrap();
            for name in [mode, "includeText", "enableSummary", "maxAgeHours", "auto"] {
                assert!(error.contains(name), "{error}");
            }
        }
        for (name, value) in [
            ("includeText", json!(["birds"])),
            ("excludeText", json!(["fish"])),
            ("subpages", json!(1)),
            ("enableSummary", json!(true)),
            ("textMaxCharacters", json!(100)),
            ("maxAgeHours", json!(0)),
            ("livecrawlTimeout", json!(500)),
            ("enableHighlights", json!(true)),
        ] {
            let mut args = json!({"query":"birds", "type":"lite"});
            args[name] = value;
            let error = SearchOptions::parse("web_search_advanced", &args)
                .err()
                .unwrap();
            assert!(
                error.contains("lite") && error.contains(name) && error.contains("auto"),
                "{error}"
            );
        }
    }
}
