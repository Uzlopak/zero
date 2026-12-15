mod value;
mod dfa;
mod nfa;
mod grammar;
mod grammar_array;
mod grammar_object;
mod grammar_shape;
mod grammar_number;
mod grammar_string;
mod json_document;

use jsonschema::{Draft, PatternOptions, Validator};
use std::ffi::c_void;
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::{ptr, slice};

#[repr(C)]
pub struct Bytes {
    data: *const u8,
    size: usize,
}
impl Bytes {
    // The C++ owner keeps input storage alive throughout each FFI call.
    unsafe fn get(&self) -> &[u8] {
        if self.size == 0 { &[] } else { slice::from_raw_parts(self.data, self.size) }
    }
}
type Sink = extern "C" fn(*mut c_void, *const u8, usize);
type WordsSink = extern "C" fn(*mut c_void, *const u32, usize);

#[no_mangle]
pub unsafe extern "C" fn zero_grammar_compile(
    source: Bytes, thinking: bool, sink: WordsSink, result: *mut c_void, errors: Sink, output: *mut c_void,
) -> bool {
    let error = match catch_unwind(|| grammar::compile(source.get(),thinking)) {
        Ok(Ok(program)) => {
            let words = program.words(); sink(result, words.as_ptr(), words.len()); return true;
        }
        Ok(Err(error)) => error,
        Err(_) => "GPU grammar compilation failed".into(),
    };
    errors(output, error.as_ptr(), error.len()); false
}

#[no_mangle]
pub unsafe extern "C" fn zero_grammar_expand(source: Bytes, sink: Sink, output: *mut c_void) -> bool {
    let error = match catch_unwind(|| {
        compile(source.get())?;
        serde_json::to_string(&grammar_shape::expand(&value::parse(source.get())?)?).map_err(|error| error.to_string())
    }) {
        Ok(Ok(text)) => { sink(output,text.as_ptr(),text.len()); return true; }
        Ok(Err(error)) => error,
        Err(_) => "schema reference expansion failed".into(),
    };
    sink(output,error.as_ptr(),error.len()); false
}

fn compile(bytes: &[u8]) -> Result<Validator, String> {
    let schema = value::parse(bytes)?;
    if let Some(dialect) = schema.get("$schema") {
        if dialect.as_str() != Some("https://json-schema.org/draft/2020-12/schema") {
            return Err("only the JSON Schema Draft 2020-12 dialect is supported".into());
        }
    }
    jsonschema::options()
        .with_draft(Draft::Draft202012)
        .offline()
        .should_validate_formats(true)
        .should_ignore_unknown_formats(false)
        .with_pattern_options(PatternOptions::fancy_regex().backtrack_limit(10_000))
        .build(&schema)
        .map_err(|error| error.to_string())
}

#[no_mangle]
pub unsafe extern "C" fn zero_schema_compile(
    source: Bytes, sink: Sink, output: *mut c_void,
) -> *mut Validator {
    let error = match catch_unwind(|| compile(source.get())) {
        Ok(Ok(program)) => return Box::into_raw(Box::new(program)),
        Ok(Err(error)) => error,
        Err(_) => "JSON Schema compilation failed".into(),
    };
    sink(output, error.as_ptr(), error.len());
    ptr::null_mut()
}

#[no_mangle]
pub unsafe extern "C" fn zero_schema_validate(
    program: *const Validator, input: Bytes, sink: Sink, output: *mut c_void,
) -> bool {
    let error = match catch_unwind(AssertUnwindSafe(|| {
        let instance = value::parse(input.get())?;
        (*program).validate(&instance).map_err(|error| {
            format!("{}: {}", error.instance_path(), error)
        })
    })) {
        Ok(Ok(())) => return true,
        Ok(Err(error)) => error,
        Err(_) => "JSON Schema validation failed".into(),
    };
    sink(output, error.as_ptr(), error.len());
    false
}

#[no_mangle]
pub unsafe extern "C" fn zero_schema_free(program: *mut Validator) {
    if !program.is_null() { drop(Box::from_raw(program)); }
}
