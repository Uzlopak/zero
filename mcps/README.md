# MCP builds

Rust MCPs are configured for the build machine's native CPU when Cargo is
started from `mcps/` or one of its subdirectories. The configuration supplies
`-C target-cpu=native` to Rust and `-march=native` to C/C++ dependencies unless
the corresponding environment variables are already set. This optimizes for
the build CPU; it does not increase runtime parallelism or use the GPU.
The C/C++ flags assume a GCC- or Clang-compatible toolchain; override `CFLAGS`
and `CXXFLAGS` when using a compiler that does not accept `-march=native`.

Cargo discovers configuration from the **current working directory**, not from
`--manifest-path`. When building from the repository root, include the shared
configuration explicitly, for example:

```sh
cargo --config mcps/.cargo/config.toml build --release --manifest-path mcps/web-tools/Cargo.toml
```

Native binaries may fail on machines with different CPU features. To build for
the compiler's generic target CPU instead, override all three flags. For
Logic, also provide a Z3 library built for the target machine:

```sh
RUSTFLAGS='-C target-cpu=generic' CFLAGS='' CXXFLAGS='' cargo build --release
```

The flag affects libraries compiled during the build; it cannot recompile an
already-built library. In particular, Logic's static Z3 archive must itself be
built for the desired CPU. See [Logic's instructions](logic/README.md).
