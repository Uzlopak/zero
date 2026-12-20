use std::collections::HashSet;

pub const NAMES: [&str; 13] = [
    "web_search",
    "web_fetch",
    "web_search_advanced",
    "crawling",
    "get_code_context",
    "company_research",
    "people_search",
    "linkedin_search",
    "deep_search",
    "agent_run",
    "agent_run_status",
    "deep_researcher_start",
    "deep_researcher_check",
];

fn expand(value: &str, all: &[&'static str]) -> Result<HashSet<&'static str>, &'static str> {
    let mut result = HashSet::new();
    for name in value.split(',').map(str::trim) {
        match name {
            "all" => result.extend(all.iter().copied()),
            "agent_tools" => {
                result.insert("agent_run");
                result.insert("agent_run_status");
            }
            _ => {
                result.insert(
                    NAMES
                        .iter()
                        .copied()
                        .find(|candidate| *candidate == name)
                        .ok_or("Unknown tool selection")?,
                );
            }
        }
    }
    Ok(result)
}

pub fn selected(value: Option<&str>, enabled: &str) -> Result<Vec<&'static str>, &'static str> {
    let allowed = expand(enabled, &NAMES)?;
    let all: Vec<_> = NAMES
        .iter()
        .copied()
        .filter(|n| allowed.contains(n))
        .collect();
    let wanted = expand(value.unwrap_or("web_search,web_fetch"), &all)?;
    if value.is_some() && !wanted.is_subset(&allowed) {
        return Err("Disabled tool");
    }
    Ok(NAMES
        .iter()
        .copied()
        .filter(|n| wanted.contains(n) && allowed.contains(n))
        .collect())
}
