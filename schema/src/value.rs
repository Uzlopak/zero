use serde::de::{self, MapAccess, Visitor};
use serde::{Deserialize, Deserializer};
use serde_json::{value::RawValue, Map, Value};
use std::collections::BTreeSet;
use std::fmt;

struct Members(Vec<(String, Box<RawValue>)>);
impl<'de> Deserialize<'de> for Members {
    fn deserialize<D: Deserializer<'de>>(deserializer: D) -> Result<Self, D::Error> {
        struct ObjectVisitor;
        impl<'de> Visitor<'de> for ObjectVisitor {
            type Value = Members;
            fn expecting(&self, out: &mut fmt::Formatter) -> fmt::Result {
                out.write_str("a JSON object with unique members")
            }
            fn visit_map<A: MapAccess<'de>>(self, mut object: A) -> Result<Members, A::Error> {
                let mut names = BTreeSet::new();
                let mut members = Vec::new();
                while let Some(key) = object.next_key::<String>()? {
                    if !names.insert(key.clone()) {
                        return Err(de::Error::custom(format!("duplicate JSON member: {key}")));
                    }
                    members.push((key, object.next_value()?));
                }
                Ok(Members(members))
            }
        }
        deserializer.deserialize_map(ObjectVisitor)
    }
}

fn build(raw: &RawValue, depth: usize) -> Result<Value, String> {
    if depth >= 128 { return Err("JSON nesting exceeds 128 values".into()); }
    let text = raw.get();
    match text.as_bytes().first() {
        Some(b'{') => {
            let Members(members) = serde_json::from_str(text).map_err(|e| e.to_string())?;
            let mut values = Map::new();
            for (key, value) in members { values.insert(key, build(&value, depth + 1)?); }
            Ok(Value::Object(values))
        }
        Some(b'[') => {
            let members: Vec<Box<RawValue>> = serde_json::from_str(text).map_err(|e| e.to_string())?;
            let mut values = Vec::new();
            for value in members { values.push(build(&value, depth + 1)?); }
            Ok(Value::Array(values))
        }
        _ => serde_json::from_str(text).map_err(|e| e.to_string()),
    }
}

pub fn parse(bytes: &[u8]) -> Result<Value, String> {
    let raw: Box<RawValue> = serde_json::from_slice(bytes).map_err(|e| e.to_string())?;
    build(&raw, 0)
}
