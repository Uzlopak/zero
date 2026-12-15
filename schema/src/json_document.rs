use crate::{Bytes, Sink};
use serde_json::Value;
use std::ffi::c_void;
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::{ptr, str};

#[no_mangle]
pub unsafe extern "C" fn zero_schema_json_parse(source: Bytes, sink: Sink, output: *mut c_void) -> *mut Value {
    let error = match catch_unwind(|| crate::value::parse(source.get())) {
        Ok(Ok(value)) => return Box::into_raw(Box::new(value)),
        Ok(Err(error)) => error,
        Err(_) => "JSON parsing failed".into(),
    };
    sink(output,error.as_ptr(),error.len()); ptr::null_mut()
}
#[no_mangle]
pub unsafe extern "C" fn zero_schema_json_member(tree: *const Value, pointer: Bytes, sink: Sink, output: *mut c_void) -> i32 {
    let error = match catch_unwind(AssertUnwindSafe(|| {
        let pointer=str::from_utf8(pointer.get()).map_err(|error| error.to_string())?;
        (*tree).pointer(pointer).map(serde_json::to_string).transpose().map_err(|error| error.to_string())
    })) {
        Ok(Ok(Some(text))) => { sink(output,text.as_ptr(),text.len()); return 1; }
        Ok(Ok(None)) => return 0,
        Ok(Err(error)) => error,
        Err(_) => "JSON member lookup failed".into(),
    };
    sink(output,error.as_ptr(),error.len()); -1
}
#[no_mangle]
pub unsafe extern "C" fn zero_schema_json_free(tree: *mut Value) {
    if !tree.is_null() { drop(Box::from_raw(tree)); }
}
