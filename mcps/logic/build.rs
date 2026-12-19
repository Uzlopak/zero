use std::{env, path::PathBuf};

fn main() {
    println!("cargo:rerun-if-env-changed=Z3_LIBRARY_PATH_OVERRIDE");
    let directory = env::var_os("Z3_LIBRARY_PATH_OVERRIDE")
        .map(PathBuf::from)
        .unwrap_or_else(|| PathBuf::from(env::var_os("CARGO_MANIFEST_DIR").unwrap()).join(".z3"));
    let msvc = env::var("CARGO_CFG_TARGET_ENV").as_deref() == Ok("msvc");
    let library = if msvc { "libz3.lib" } else { "libz3.a" };
    if !directory.join(library).is_file() {
        panic!(
            "Z3 static library is missing. Run scripts/fetch-z3.sh on supported Linux systems, or set Z3_LIBRARY_PATH_OVERRIDE to a directory containing {library}"
        );
    }
    println!(
        "cargo:rerun-if-changed={}",
        directory.join(library).display()
    );
    println!("cargo:rustc-link-search=native={}", directory.display());
}
