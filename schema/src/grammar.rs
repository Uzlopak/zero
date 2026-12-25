use crate::dfa::{Dfa, Op};
use crate::grammar_shape::{expand, Shape};
use serde_json::{json, Value};

pub struct Compiler { operations: usize }
impl Compiler {
    pub fn new() -> Self { Self { operations: 0 } }
    fn finite(&mut self, schema: &Value) -> Result<Option<Dfa>, String> {
        let values = if let Some(value) = schema.get("const") { vec![value] }
            else if let Some(values) = schema.get("enum").and_then(Value::as_array) { values.iter().collect() }
            else { return Ok(None); };
        let validator = crate::compile(serde_json::to_string(schema).unwrap().as_bytes())?;
        let mut out = Dfa::none();
        for value in values { if validator.is_valid(value) {
            out = out.product(&Dfa::literal(crate::grammar_number::canonical(value)?.as_bytes()), Op::Or)?;
        } }
        Ok(Some(out))
    }
    pub fn entry(&mut self, schema: &Value) -> Result<Dfa, String> {
        if let Some(finite) = self.finite(schema)? { return Ok(finite); }
        // Each union branch has its own typed property universe. Other branches are
        // evaluated in that universe before excluding overlapping oneOf matches.
        for key in ["anyOf", "oneOf"] {
            if let Some(branches) = schema.get(key).and_then(Value::as_array) {
                if branches.len() > 32 { return Err("GPU union exceeds 32 schema branches".into()); }
                let mut base = schema.clone(); base.as_object_mut().unwrap().remove(key);
                let mut out = Dfa::none();
                let subtract = key == "oneOf" && !crate::grammar_leaves::disjoint(branches);
                for (i, branch) in branches.iter().enumerate() {
                    let combined = json!({"allOf":[base,branch]});
                    let shape = Shape::infer(&[&combined], 0)?;
                    let mut language = self.value(&combined, &shape)?;
                    if subtract { for (j, other) in branches.iter().enumerate() { if i != j {
                        language = language.product(&self.value(other, &shape)?, Op::Minus)?;
                    } } }
                    out = out.product(&language, Op::Or)?;
                }
                return Ok(out);
            }
        }
        let shape = Shape::infer(&[schema], 0)?;
        self.value(schema, &shape)
    }
    pub fn kind(&mut self, shape: &Shape, kind: &str) -> Result<Dfa, String> {
        let present = shape.types.contains(kind);
        let mut out = match kind {
            slot if present && slot.starts_with('@') => {
                let index = slot[1..].parse::<u8>().map_err(|_| "invalid internal grammar value")?;
                Dfa::literal(&[255, index])
            }
            "null" if present => Dfa::literal(b"null"),
            "boolean" if present => Dfa::literal(b"false").product(&Dfa::literal(b"true"), Op::Or)?,
            "string" if present => crate::grammar_string::language(&Value::Bool(true))?,
            "integer" if present || shape.types.contains("number") => crate::grammar_number::integer()?,
            "number" if present => crate::grammar_number::number()?,
            "number" if shape.types.contains("integer") => crate::grammar_number::integer()?,
            "object" if present => crate::grammar_object::language(self, shape, &Value::Bool(true))?,
            "array" if present => crate::grammar_array::language(self, shape, &Value::Bool(true))?,
            _ => Dfa::none(),
        };
        if !shape.constants.is_empty() {
            let validator = crate::compile(serde_json::to_string(&json!({"type":kind})).unwrap().as_bytes())?;
            for value in &shape.constants { if validator.is_valid(value) {
                let literal = crate::grammar_number::canonical(value)?;
                if !out.accepts(literal.as_bytes()) { out = out.product(&Dfa::literal(literal.as_bytes()), Op::Or)?; }
            } }
        }
        Ok(out)
    }
    pub fn universe(&mut self, shape: &Shape) -> Result<Dfa, String> {
        if let Some(cached) = shape.universe.get() { return Ok(cached.clone()); }
        let mut out = Dfa::none();
        for kind in &shape.types {
            if kind == "integer" && shape.types.contains("number") { continue; }
            out = out.product(&self.kind(shape, kind)?, Op::Or)?;
        }
        let _ = shape.universe.set(out.clone());
        Ok(out)
    }
    fn applicable(&mut self, shape: &Shape, kind: &str, language: Dfa) -> Result<Dfa, String> {
        self.universe(shape)?.product(&self.kind(shape, kind)?, Op::Minus)?.product(&language, Op::Or)
    }
    pub fn value(&mut self, schema: &Value, shape: &Shape) -> Result<Dfa, String> {
        self.operations += 1;
        if self.operations > 2048 { return Err("GPU schema compilation exceeds the operation budget".into()); }
        if schema.as_bool() == Some(false) { return Ok(Dfa::none()); }
        if schema.as_bool() == Some(true) { return self.universe(shape); }
        if let Some(finite) = self.finite(schema)? { return Ok(finite); }
        let object = schema.as_object().ok_or("invalid schema object")?;
        for key in object.keys() {
            if !["type","properties","required","additionalProperties","patternProperties","propertyNames",
                "minProperties","maxProperties","dependentRequired","dependentSchemas","items","prefixItems",
                "minItems","maxItems","contains","minContains","maxContains","uniqueItems",
                "minLength","maxLength","pattern","minimum","maximum","exclusiveMinimum","exclusiveMaximum",
                "allOf","anyOf","oneOf","not","if","then","else","$schema","$id","$comment",
                "title","description","default","examples","deprecated","readOnly","writeOnly"].contains(&key.as_str()) {
                return Err(format!("GPU schema keyword '{key}' is not supported by this generation profile"));
            }
        }
        let base = self.universe(shape)?;
        let mut out = base.clone();
        if let Some(types) = schema.get("type") {
            let types: Vec<&str> = if let Some(kind) = types.as_str() { vec![kind] }
                else { types.as_array().unwrap().iter().filter_map(Value::as_str).collect() };
            let mut allowed = Dfa::none();
            for kind in types { allowed = allowed.product(&self.kind(shape, kind)?, Op::Or)?; }
            out = out.product(&allowed, Op::And)?;
        }
        if ["properties","required","additionalProperties","patternProperties","propertyNames","minProperties","maxProperties"].iter().any(|key| schema.get(key).is_some()) {
            let language = crate::grammar_object::language(self, shape, schema)?;
            out = out.product(&self.applicable(shape, "object", language)?, Op::And)?;
        }
        if let Some(dependencies) = schema.get("dependentRequired").and_then(Value::as_object) {
            for (name, required) in dependencies {
                let condition = self.value(&json!({"type":"object","required":[name]}), shape)?;
                let requirement = self.value(&json!({"required":required}), shape)?;
                let predicate = base.product(&condition, Op::Minus)?.product(&requirement, Op::Or)?;
                out = out.product(&predicate, Op::And)?;
            }
        }
        if let Some(dependencies) = schema.get("dependentSchemas").and_then(Value::as_object) {
            for (name, dependency) in dependencies {
                let condition = self.value(&json!({"type":"object","required":[name]}), shape)?;
                let requirement = self.value(dependency, shape)?;
                let predicate = base.product(&condition, Op::Minus)?.product(&requirement, Op::Or)?;
                out = out.product(&predicate, Op::And)?;
            }
        }
        if ["items","prefixItems","minItems","maxItems","contains","uniqueItems"].iter().any(|key| schema.get(key).is_some()) {
            let language = crate::grammar_array::language(self, shape, schema)?;
            out = out.product(&self.applicable(shape, "array", language)?, Op::And)?;
        }
        if ["minLength","maxLength","pattern"].iter().any(|key| schema.get(key).is_some()) {
            let language = crate::grammar_string::language(schema)?;
            out = out.product(&self.applicable(shape, "string", language)?, Op::And)?;
        }
        for (key, less, inclusive) in [("minimum",false,true),("maximum",true,true),("exclusiveMinimum",false,false),("exclusiveMaximum",true,false)] {
            if let Some(bound) = schema.get(key) {
                let number = self.kind(shape, "number")?;
                let language = number.product(&crate::grammar_number::comparison(bound, less, inclusive)?, Op::And)?;
                out = out.product(&self.applicable(shape, "number", language)?, Op::And)?;
            }
        }
        for key in ["allOf","anyOf","oneOf"] { if let Some(parts) = schema.get(key).and_then(Value::as_array) {
            let mut language = if key == "allOf" { base.clone() } else { Dfa::none() };
            let mut seen = Dfa::none();
            for part in parts {
                let current = self.value(part, shape)?;
                language = if key == "oneOf" {
                    language.product(&current, Op::Minus)?.product(&current.product(&seen, Op::Minus)?, Op::Or)?
                } else { language.product(&current, if key == "allOf" { Op::And } else { Op::Or })? };
                if key == "oneOf" { seen = seen.product(&current, Op::Or)?; }
            }
            out = out.product(&language, Op::And)?;
        } }
        if let Some(negative) = schema.get("not") { out = out.product(&self.value(negative, shape)?, Op::Minus)?; }
        if let Some(condition) = schema.get("if") {
            let condition = self.value(condition, shape)?;
            let yes = self.value(schema.get("then").unwrap_or(&Value::Bool(true)), shape)?;
            let no = self.value(schema.get("else").unwrap_or(&Value::Bool(true)), shape)?;
            let branch = condition.product(&yes, Op::And)?.product(&base.product(&condition, Op::Minus)?.product(&no, Op::And)?, Op::Or)?;
            out = out.product(&branch, Op::And)?;
        }
        Ok(out)
    }
}
pub fn compile(source: &[u8], thinking: bool) -> Result<Dfa, String> {
    crate::compile(source)?;
    let schema = expand(&crate::value::parse(source)?)?;
    // Several short string bounds spelled out together can exceed the compiler's budgets. The counter then bounds
    // them just as exactly.
    build(schema.clone(), thinking, 512).or_else(|error| build(schema, thinking, 1).map_err(|_| error))
}
fn build(mut schema: Value, thinking: bool, counted_from: u64) -> Result<Dfa, String> {
    let mut slots = Vec::new();
    crate::grammar_leaves::lower(&mut schema, &mut slots, counted_from)?;
    let mut grammar = Compiler::new().entry(&schema)?;
    if grammar.start == 0 { return Err("schema has no representable value in the GPU generation profile".into()); }
    if thinking {
        let text=Dfa::regex("(?s:.*)")?;
        let marker=Dfa::regex("(?s:.*)</think>(?s:.*)")?;
        grammar=crate::nfa::concat(&[text.product(&marker,Op::Minus)?,Dfa::literal(b"</think>"),Dfa::regex("[ \\t\\r\\n]*")?,grammar])?;
    }
    crate::grammar_leaves::install(&mut grammar, &slots)?;
    Ok(grammar)
}
