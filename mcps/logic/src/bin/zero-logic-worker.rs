#[path = "z3/ffi.rs"]
mod ffi;

use std::{
    ffi::{CStr, CString},
    io::{self, Read, Write},
};

const MAX_SCRIPT_BYTES: u64 = 256 * 1024;
const MAX_OUTPUT_BYTES: usize = 32768;

fn run() -> io::Result<()> {
    let mut input = Vec::new();
    io::stdin()
        .take(MAX_SCRIPT_BYTES + 1)
        .read_to_end(&mut input)?;
    if input.len() as u64 > MAX_SCRIPT_BYTES {
        return Err(io::Error::other("solver input exceeds limit"));
    }
    let script = CString::new(input).map_err(|_| io::Error::other("invalid solver input"))?;
    let worker = std::thread::Builder::new()
        .name("z3-solver".into())
        .spawn(move || evaluate(&script))?;
    let output = worker
        .join()
        .map_err(|_| io::Error::other("solver thread stopped"))??;
    io::stdout().write_all(&output)?;
    Ok(())
}

fn evaluate(script: &CStr) -> io::Result<Vec<u8>> {
    // The Z3 context and all its pointers stay on this worker thread. The
    // parent process can terminate this entire process on timeout or cancellation.
    unsafe {
        ffi::Z3_global_param_set(c"smtlib2_compliant".as_ptr(), c"true".as_ptr());
        let config = ffi::Z3_mk_config()
            .ok_or_else(|| io::Error::other("cannot create Z3 configuration"))?;
        let context = ffi::Z3_mk_context(config);
        ffi::Z3_del_config(config);
        let context = context.ok_or_else(|| io::Error::other("cannot create Z3 context"))?;
        ffi::Z3_set_error_handler(context, None);
        let output = ffi::Z3_eval_smtlib2_string(context, script.as_ptr());
        let result = if output.is_null() {
            Err(io::Error::other("Z3 returned no output"))
        } else {
            let bytes = CStr::from_ptr(output).to_bytes();
            Ok(bytes[..bytes.len().min(MAX_OUTPUT_BYTES + 1)].to_vec())
        };
        ffi::Z3_del_context(context);
        result
    }
}

fn main() -> io::Result<()> {
    match std::env::args().nth(1).as_deref() {
        Some("--version") => {
            let (mut major, mut minor, mut build, mut revision) = (0, 0, 0, 0);
            unsafe { ffi::Z3_get_version(&mut major, &mut minor, &mut build, &mut revision) };
            println!("{major}.{minor}.{build}.{revision}");
            Ok(())
        }
        Some("--z3-worker") => run(),
        _ => Err(io::Error::other(
            "This executable is the internal Zero Logic worker",
        )),
    }
}
