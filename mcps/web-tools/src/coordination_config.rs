//! Opt-in per-process configuration for shared cross-process rate budgets.
use crate::coordination::{CoordinationError, Coordinator, RatePolicy};
use serde_json::Value;
use std::{
    path::{Component, Path, PathBuf},
    sync::OnceLock,
    time::Duration,
};
use url::Url;

#[derive(Clone, Debug)]
struct ProviderRule {
    scope: String,
    policy: RatePolicy,
}
#[derive(Clone, Debug, Default)]
struct Rules {
    search: Option<ProviderRule>,
    model: Option<ProviderRule>,
    page: Option<RatePolicy>,
}
struct Settings {
    coordinator: Coordinator,
    rules: Rules,
}
static SETTINGS: OnceLock<Settings> = OnceLock::new();

fn invalid(message: &str) -> String {
    format!("Invalid WEB_TOOLS_RATE_LIMITS: {message}")
}
fn parse_policy(value: &Value, provider: bool) -> Result<(RatePolicy, Option<String>), String> {
    let object = value
        .as_object()
        .ok_or_else(|| invalid("each rule must be an object"))?;
    for key in object.keys() {
        if !matches!(key.as_str(), "capacity" | "refill_ms" | "max_wait_ms")
            && !(provider && key == "scope")
        {
            return Err(invalid("unknown rule field"));
        }
    }
    let capacity = object
        .get("capacity")
        .and_then(Value::as_u64)
        .filter(|value| (1..=10_000).contains(value))
        .ok_or_else(|| invalid("capacity must be an integer from 1 to 10000"))?;
    let refill = object
        .get("refill_ms")
        .and_then(Value::as_u64)
        .filter(|value| (1..=3_600_000).contains(value))
        .ok_or_else(|| invalid("refill_ms must be an integer from 1 to 3600000"))?;
    let wait = object
        .get("max_wait_ms")
        .and_then(Value::as_u64)
        .filter(|value| *value <= 300_000)
        .ok_or_else(|| invalid("max_wait_ms must be an integer from 0 to 300000"))?;
    let scope = if provider {
        let label = object
            .get("scope")
            .and_then(Value::as_str)
            .filter(|value| {
                !value.is_empty()
                    && value.len() <= 64
                    && value.bytes().all(|byte| {
                        byte.is_ascii_alphanumeric() || matches!(byte, b'-' | b'_' | b'.')
                    })
            })
            .ok_or_else(|| invalid("provider scope must be a short ASCII label"))?;
        Some(format!("provider:{label}"))
    } else {
        None
    };
    Ok((
        RatePolicy {
            capacity: capacity as u32,
            refill_interval: Duration::from_millis(refill),
            max_wait: Duration::from_millis(wait),
        },
        scope,
    ))
}
fn parse_rules(raw: &str) -> Result<Rules, String> {
    if raw.len() > 8192 {
        return Err(invalid("configuration exceeds 8192 bytes"));
    }
    let value = crate::model_json::parse_json(raw, false)
        .map_err(|_| invalid("expected a unique-key JSON object"))?;
    let object = value
        .as_object()
        .ok_or_else(|| invalid("expected an object"))?;
    if object.is_empty() {
        return Err(invalid("at least one rule is required"));
    }
    let mut rules = Rules::default();
    for (name, value) in object {
        match name.as_str() {
            "search" | "model" => {
                let (policy, scope) = parse_policy(value, true)?;
                let rule = Some(ProviderRule {
                    scope: scope.expect("provider scope validated"),
                    policy,
                });
                if name == "search" {
                    rules.search = rule;
                } else {
                    rules.model = rule;
                }
            }
            "page" => rules.page = Some(parse_policy(value, false)?.0),
            _ => return Err(invalid("unknown traffic type")),
        }
    }
    if let (Some(search), Some(model)) = (&rules.search, &rules.model) {
        if search.scope == model.scope
            && (search.policy.capacity != model.policy.capacity
                || search.policy.refill_interval != model.policy.refill_interval)
        {
            return Err(invalid(
                "rules sharing a scope must use the same capacity and refill interval",
            ));
        }
    }
    Ok(rules)
}
fn env_value(name: &str) -> Result<Option<String>, String> {
    match std::env::var(name) {
        Ok(value) if !value.is_empty() => Ok(Some(value)),
        Ok(_) => Err(format!("{name} must not be empty")),
        Err(std::env::VarError::NotPresent) => Ok(None),
        Err(_) => Err(format!("{name} must be valid Unicode")),
    }
}

fn comparable_path(path: &Path) -> Result<PathBuf, String> {
    if let Ok(resolved) = path.canonicalize() {
        return Ok(resolved);
    }
    // Resolve an existing parent before normalizing `..`: a jobs path may
    // traverse a symlink, and lexical normalization would compare it wrongly.
    if let (Some(parent), Some(name)) = (path.parent(), path.file_name()) {
        if let Ok(mut resolved) = parent.canonicalize() {
            resolved.push(name);
            return Ok(resolved);
        }
    }
    let absolute = std::path::absolute(path).map_err(|_| "Cannot resolve database path")?;
    let mut normalized = PathBuf::new();
    for part in absolute.components() {
        match part {
            Component::ParentDir => {
                normalized.pop();
            }
            Component::CurDir => {}
            other => normalized.push(other.as_os_str()),
        }
    }
    let mut ancestor = normalized.as_path();
    while !ancestor.exists() {
        ancestor = ancestor.parent().ok_or("Cannot resolve database path")?;
    }
    let mut resolved = ancestor
        .canonicalize()
        .map_err(|_| "Cannot resolve database path")?;
    resolved.push(
        normalized
            .strip_prefix(ancestor)
            .map_err(|_| "Cannot resolve database path")?,
    );
    Ok(resolved)
}

/// Configure the optional coordinator once during server startup.
pub async fn init_from_env() -> Result<(), String> {
    let path = env_value("WEB_TOOLS_COORD_DB")?;
    let group = env_value("WEB_TOOLS_COORD_GROUP")?;
    let rules = env_value("WEB_TOOLS_RATE_LIMITS")?;
    let (path, group, rules) =
        match (path, group, rules) {
            (None, None, None) => return Ok(()),
            (Some(path), Some(group), Some(rules)) => {
                (PathBuf::from(path), group, parse_rules(&rules)?)
            }
            _ => return Err(
                "Set WEB_TOOLS_COORD_DB, WEB_TOOLS_COORD_GROUP and WEB_TOOLS_RATE_LIMITS together"
                    .into(),
            ),
        };
    if let Some(jobs_path) = std::env::var_os("WEB_TOOLS_DB") {
        if jobs_path != ":memory:"
            && comparable_path(&path)? == comparable_path(Path::new(&jobs_path))?
        {
            return Err(
                "The coordination and research job databases must use different paths".into(),
            );
        }
    }
    let coordinator = tokio::task::spawn_blocking(move || Coordinator::open(path, group))
        .await
        .map_err(|_| "Could not initialize rate coordinator".to_owned())??;
    SETTINGS
        .set(Settings { coordinator, rules })
        .map_err(|_| "Rate coordinator is already initialized".to_owned())
}
pub(crate) async fn search() -> Result<(), CoordinationError> {
    if let Some(settings) = SETTINGS.get() {
        if let Some(rule) = &settings.rules.search {
            return settings
                .coordinator
                .reserve(&rule.scope, &rule.policy)
                .await;
        }
    }
    Ok(())
}
pub(crate) async fn model() -> Result<(), CoordinationError> {
    if let Some(settings) = SETTINGS.get() {
        if let Some(rule) = &settings.rules.model {
            return settings
                .coordinator
                .reserve(&rule.scope, &rule.policy)
                .await;
        }
    }
    Ok(())
}
pub(crate) async fn page(url: &Url) -> Result<(), CoordinationError> {
    if let Some(settings) = SETTINGS.get() {
        if let Some(policy) = &settings.rules.page {
            return settings
                .coordinator
                .reserve(
                    &format!("page:{}", url.origin().ascii_serialization()),
                    policy,
                )
                .await;
        }
    }
    Ok(())
}

pub(crate) fn failure(error: &(dyn std::error::Error + 'static)) -> Option<String> {
    let mut current = Some(error);
    while let Some(cause) = current {
        if let Some(error) = cause.downcast_ref::<CoordinationError>() {
            return Some(error.to_string());
        }
        current = cause.source();
    }
    None
}

#[cfg(test)]
mod tests {
    use super::*;

    #[cfg(unix)]
    #[test]
    fn resolves_symlinked_parents_before_comparing_database_paths() {
        use std::os::unix::fs::symlink;
        let root = std::env::temp_dir().join(format!("zero-path-test-{}", uuid::Uuid::new_v4()));
        std::fs::create_dir_all(root.join("real/nested")).unwrap();
        symlink(root.join("real/nested"), root.join("link")).unwrap();
        let through_link = root.join("link/../rates.sqlite");
        let direct = root.join("real/rates.sqlite");
        assert_eq!(
            comparable_path(&through_link).unwrap(),
            comparable_path(&direct).unwrap()
        );
        std::fs::remove_dir_all(root).unwrap();
    }

    #[test]
    fn validates_explicit_per_scope_policies() {
        let rules = parse_rules(r#"{"search":{"scope":"account-a","capacity":2,"refill_ms":1000,"max_wait_ms":0},"page":{"capacity":1,"refill_ms":2000,"max_wait_ms":3000}}"#).unwrap();
        assert_eq!(rules.search.unwrap().scope, "provider:account-a");
        assert_eq!(rules.page.unwrap().refill_interval, Duration::from_secs(2));
        for raw in [
            "{}",
            r#"{"page":{"capacity":0,"refill_ms":1,"max_wait_ms":0}}"#,
            r#"{"page":{"capacity":1,"refill_ms":1,"max_wait_ms":0,"scope":"x"}}"#,
            r#"{"search":{"scope":"https://secret","capacity":1,"refill_ms":1,"max_wait_ms":0}}"#,
            r#"{"search":{"scope":"a","capacity":1,"capacity":2,"refill_ms":1,"max_wait_ms":0}}"#,
            r#"{"search":{"scope":"a","capacity":1,"refill_ms":1,"max_wait_ms":0},"model":{"scope":"a","capacity":2,"refill_ms":1,"max_wait_ms":0}}"#,
        ] {
            assert!(parse_rules(raw).is_err(), "{raw}");
        }
    }
}
