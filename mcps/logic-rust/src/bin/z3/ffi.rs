//! Minimal bindings to the stable Z3 5.5 C API.
use std::{
    ffi::{c_char, c_uint, c_void},
    ptr::NonNull,
};

pub type Handle = NonNull<c_void>;

#[allow(non_snake_case)]
#[cfg_attr(target_env = "msvc", link(name = "libz3", kind = "static"))]
#[cfg_attr(not(target_env = "msvc"), link(name = "z3", kind = "static"))]
unsafe extern "C" {
    pub fn Z3_global_param_set(name: *const c_char, value: *const c_char);
    pub fn Z3_mk_config() -> Option<Handle>;
    pub fn Z3_del_config(config: Handle);
    pub fn Z3_mk_context(config: Handle) -> Option<Handle>;
    pub fn Z3_del_context(context: Handle);
    pub fn Z3_set_error_handler(
        context: Handle,
        handler: Option<unsafe extern "C" fn(Handle, c_uint)>,
    );
    pub fn Z3_eval_smtlib2_string(context: Handle, input: *const c_char) -> *const c_char;
    pub fn Z3_get_version(
        major: *mut c_uint,
        minor: *mut c_uint,
        build: *mut c_uint,
        revision: *mut c_uint,
    );
}

#[cfg(target_os = "linux")]
#[link(name = "stdc++")]
unsafe extern "C" {}
#[cfg(target_os = "macos")]
#[link(name = "c++")]
unsafe extern "C" {}
