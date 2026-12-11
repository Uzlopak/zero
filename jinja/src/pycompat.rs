//! The Python string and dict methods that model chat templates call. Others stay errors.
use minijinja::value::from_args;
use minijinja::value::ValueKind;
use minijinja::{Error, ErrorKind, State, Value};

pub fn method(_: &State, value: &Value, name: &str, args: &[Value]) -> Result<Value, Error> {
    if name == "get" && value.kind() == ValueKind::Map {
        // dict.get(key[, default]): a missing key is none, or the default.
        let (key, default): (Value, Option<Value>) = from_args(args)?;
        return Ok(match value.get_item(&key) {
            Ok(found) if !found.is_undefined() => found,
            _ => default.unwrap_or_else(|| Value::from(())),
        });
    }
    let Some(text) = value.as_str() else {
        return Err(Error::from(ErrorKind::UnknownMethod));
    };
    match name {
        "startswith" | "endswith" => {
            let (affix,): (&str,) = from_args(args)?;
            let found = if name == "startswith" { text.starts_with(affix) } else { text.ends_with(affix) };
            Ok(Value::from(found))
        }
        "strip" | "lstrip" | "rstrip" => {
            let (set,): (Option<&str>,) = from_args(args)?;
            let strip = |c: char| set.map_or_else(|| c.is_whitespace(), |s| s.contains(c));
            Ok(Value::from(match name {
                "lstrip" => text.trim_start_matches(strip),
                "rstrip" => text.trim_end_matches(strip),
                _ => text.trim_matches(strip),
            }))
        }
        "split" => {
            let (separator,): (Option<&str>,) = from_args(args)?;
            let parts: Vec<Value> = match separator {
                None => text.split_whitespace().map(Value::from).collect(),
                Some("") => return Err(Error::new(ErrorKind::InvalidOperation, "empty separator")),
                Some(separator) => text.split(separator).map(Value::from).collect(),
            };
            Ok(Value::from(parts))
        }
        _ => Err(Error::from(ErrorKind::UnknownMethod)),
    }
}
