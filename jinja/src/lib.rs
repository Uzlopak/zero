mod template;
mod generation;
mod request;
mod tojson;

use std::ffi::c_void;
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::{ptr, slice, str};
use template::Chat;

#[repr(C)]
pub struct Bytes {
    data: *const u8,
    size: usize,
}

impl Bytes {
    // The C++ caller owns each input and keeps it alive for this call.
    unsafe fn get(&self) -> &[u8] {
        if self.size == 0 {
            &[]
        } else {
            slice::from_raw_parts(self.data, self.size)
        }
    }
}

type Sink = extern "C" fn(*mut c_void, *const u8, usize);

extern "C" {
    fn zero_jinja_strftime_now(format: Bytes, sink: Sink, output: *mut c_void) -> bool;
}

fn strftime_now(
    positional: &[minijinja::Value],
    kwargs: minijinja::value::Kwargs,
) -> Result<String, minijinja::Error> {
    use minijinja::{Error, ErrorKind};
    let format = if positional.is_empty() {
        kwargs.get::<&str>("format")?
    } else {
        minijinja::value::from_args::<(&str,)>(positional)?.0
    };
    kwargs.assert_all_used()?;
    extern "C" fn receive(output: *mut c_void, data: *const u8, size: usize) {
        unsafe { (*output.cast::<Vec<u8>>()).extend_from_slice(slice::from_raw_parts(data, size)) };
    }
    let input = Bytes {
        data: format.as_ptr(),
        size: format.len(),
    };
    let mut bytes = Vec::<u8>::new();
    let ok = unsafe { zero_jinja_strftime_now(input, receive, ptr::from_mut(&mut bytes).cast()) };
    let text = String::from_utf8(bytes).map_err(|_| {
        Error::new(ErrorKind::InvalidOperation, "strftime_now: invalid UTF-8 output")
    })?;
    if ok {
        Ok(text)
    } else {
        Err(Error::new(ErrorKind::InvalidOperation, text))
    }
}

fn report(sink: Sink, output: *mut c_void, text: &str) {
    sink(output, text.as_ptr(), text.len());
}

#[no_mangle]
pub unsafe extern "C" fn zero_jinja_compile(
    source: Bytes,
    directory: Bytes,
    globals: *const Bytes,
    count: usize,
    sink: Sink,
    output: *mut c_void,
) -> *mut Chat {
    let result = catch_unwind(|| {
        let source = str::from_utf8(source.get()).map_err(|e| e.to_string())?;
        let directory = str::from_utf8(directory.get()).map_err(|e| e.to_string())?;
        let mut env = template::compile(source, directory).map_err(|e| e.to_string())?;
        if count > 0 {
            for binding in slice::from_raw_parts(globals, count).chunks_exact(2) {
                let name = str::from_utf8(binding[0].get()).map_err(|e| e.to_string())?;
                let value = str::from_utf8(binding[1].get()).map_err(|e| e.to_string())?;
                env.add_global(name.to_owned(), value.to_owned());
            }
        }
        Ok::<Chat, String>(env)
    });
    let error = match result {
        Ok(Ok(env)) => return Box::into_raw(Box::new(env)),
        Ok(Err(err)) => err,
        Err(_) => "MiniJinja failed while compiling the chat template".into(),
    };
    report(sink, output, &error);
    ptr::null_mut()
}

#[no_mangle]
pub unsafe extern "C" fn zero_jinja_render(
    env: &Chat,
    user: Bytes,
    system: Bytes,
    has_system: bool,
    first: bool,
    effort: f64,
    sink: Sink,
    output: *mut c_void,
) -> bool {
    let result = catch_unwind(AssertUnwindSafe(|| {
        template::render(
            env,
            user.get(),
            has_system.then(|| system.get()),
            first,
            effort,
        )
    }));
    match result {
        Ok(Ok(text)) => {
            report(sink, output, &text);
            true
        }
        Ok(Err(err)) => {
            report(sink, output, &err.to_string());
            false
        }
        Err(_) => {
            report(
                sink,
                output,
                "MiniJinja failed while rendering the chat template",
            );
            false
        }
    }
}

#[no_mangle]
pub unsafe extern "C" fn zero_jinja_free(env: *mut Chat) {
    if !env.is_null() {
        drop(Box::from_raw(env));
    }
}
