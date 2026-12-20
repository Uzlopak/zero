# Zero Logic (Rust)

This is the Rust implementation of the Logic MCP server. It provides
`check_logic`, `solve_schedule`, and `solve_smtlib` with the input and output
schemas in `schemas/`. The earlier TypeScript implementation is available in
Git history.

## Requirements and build

Install Rust 1.88 or newer and obtain a **static** Z3 5.5.0 library for the
build. The package builds two executables: `zero-logic` and
`zero-logic-worker`. The worker statically links Z3, so neither a system `z3`
executable nor `libz3.so` is needed at runtime. Keep both executables in the
same directory. They still use the platform C and C++ runtime libraries.
Z3 5.5.0 is the version used by the TypeScript server. Include
[`Z3-LICENSE.txt`](Z3-LICENSE.txt) when distributing the worker.

On Linux x86-64 with glibc 2.43 or newer, the helper downloads the official
Z3 5.5.0 release archive, verifies its SHA-256 digest and extracts `libz3.a`.
It requires `curl`, `sha256sum` and `unzip`.

```sh
cd mcps/logic
./scripts/fetch-z3.sh
CARGO_BUILD_JOBS=1 cargo build --release --locked
./target/release/zero-logic
```

For other platforms or older glibc versions, provide a compatible Z3 5.5.0
static library and set `Z3_LIBRARY_PATH_OVERRIDE` to the directory containing
`libz3.a` (or `libz3.lib` on MSVC) for all builds and tests. The helper's
prebuilt archive targets glibc 2.43; it is not portable to older glibc systems.
It also contains AVX instructions, so verify CPU compatibility for other
machines. Building Z3 from source may require substantial CPU time.

The default transport is **stdio**. For an MCP client, use the absolute path
of `target/release/zero-logic` as the command with no arguments. `--stdio` is
also accepted. HTTP settings are ignored in stdio mode.

The default build includes HTTP, selected at runtime with:

```sh
./target/release/zero-logic --http
```

It binds to `127.0.0.1:3102`. Set `LOGIC_PORT`, `LOGIC_ORIGIN` and optionally
`LOGIC_TOKEN` to configure the port, allowed browser origin and bearer token.
For Zero chat, allow `http://127.0.0.1:3102` with `--mcp-origin` and add
`http://127.0.0.1:3102/mcp` in the MCP settings. The HTTP transport validates
hosts and origins and limits request bodies to 64 KiB.

For a smaller stdio-only build with no HTTP dependencies:

```sh
CARGO_BUILD_JOBS=1 cargo build --release --locked --no-default-features
```

This build reports an error for `--http`. Rebuild with default features or
`--features http` to restore it.

When Cargo is run from this directory it uses the shared
[native CPU configuration](../README.md), so the Rust code targets the build
machine. The following explicit override is equivalent:

```sh
RUSTFLAGS='-C target-cpu=native' CARGO_BUILD_JOBS=1 cargo build --release --locked --no-default-features
```

Omit `--no-default-features` if HTTP support is needed. A native build may use
instructions unavailable on other CPUs. The supplied prebuilt Z3 library is
unchanged by this flag; optimizing Z3 itself requires rebuilding it from source.

To build Z3 itself for the current CPU on Linux, first obtain and verify its
5.5.0 source archive, then build only the static library:

```sh
mkdir -p .z3/native
curl -fsSL https://codeload.github.com/Z3Prover/z3/tar.gz/refs/tags/z3-5.5.0 -o .z3/native/z3.tar.gz
printf '%s  %s\n' 9de78863789c12a2ff50e6498634aee51590b022593cddbf03c5b645c53c9ff2 .z3/native/z3.tar.gz | sha256sum --check
tar -xzf .z3/native/z3.tar.gz -C .z3/native
cmake -S .z3/native/z3-z3-5.5.0 -B .z3/native/build -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DBUILD_SHARED_LIBS=OFF -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
  -DZ3_INCLUDE_GIT_HASH=OFF -DZ3_INCLUDE_GIT_DESCRIBE=OFF \
  -DZ3_BUILD_PYTHON_BINDINGS=OFF -DZ3_ENABLE_EXAMPLE_TARGETS=OFF \
  '-DCMAKE_CXX_FLAGS_RELEASE=-O3 -DNDEBUG -march=native'
cmake --build .z3/native/build --target libz3 --parallel 1
Z3_LIBRARY_PATH_OVERRIDE="$PWD/.z3/native/build" RUSTFLAGS='-C target-cpu=native' \
  CARGO_BUILD_JOBS=1 cargo build --release --locked --no-default-features
```

Z3 compilation can take a long time. On systems with a user systemd instance,
replace the CMake build command above with the following to limit it to one
logical CPU and lower its priority:

```sh
systemd-run --user --scope -p CPUQuota=100% -p CPUWeight=10 nice -n 19 \
  cmake --build .z3/native/build --target libz3 --parallel 1
```

The resulting worker depends on the build CPU's supported instructions; a
native build is not suitable for arbitrary other machines.

## Solver behavior and limits

The server starts its bundled worker executable on demand and runs the linked
Z3 library on a worker thread in that child. It uses strict SMT-LIB sorts and
performs one solver operation at a time. Z3 is configured with one SMT thread and
parallel solving disabled. There can be eight waiting calls; further calls
return a `busy` error. Timeout or cancellation terminates the active child, and
subsequent calls start a fresh process. The default budget is 5,000 ms and
`timeout_ms` accepts 1–30,000 ms. Queue time is separate from the solver budget.
Z3 uses CPU during a solve; a limit of one active solver is not a CPU usage cap.

Expressions, task counts, SMT-LIB commands, numeric indices and output are
bounded. The input and result formats are documented in the existing
[Logic server README](../logic/README.md). Models and unsat cores are not
necessarily unique, and may vary across Z3 versions or runs.

## Tests

After preparing the static library, run both transport configurations:

```sh
CARGO_BUILD_JOBS=1 RUST_TEST_THREADS=1 cargo test --locked
CARGO_BUILD_JOBS=1 RUST_TEST_THREADS=1 cargo test --locked --no-default-features
cargo fmt --check
```

Tests cover independent truth tables and witnesses, scheduling, SMT input
validation, models and cores, strict sorts, queue limits, cancellation,
process termination and restart, stdio and optional HTTP security.

## Memory observation

On the development machine, three stdio runs of ten sequential checks of
`rain -> wet` and `rain` against `wet` used these median proportional set
sizes (PSS), including the solver worker when it was alive:

| State | TypeScript and Z3 WASM 5.5.0 | Rust release and native Z3 5.5.0 |
| --- | ---: | ---: |
| Idle before the first call | 82.5 MiB | 1.7 MiB |
| After ten calls | 213.4 MiB | 2.5 MiB |

The TypeScript worker stays resident; the Rust worker exits after each solver
operation. The Rust process tree reached a median sampled maximum of about
50 MiB PSS while solving, using roughly 5 ms samples. Short-lived peaks can
be missed, and harder problems, other platforms and concurrent applications
can produce different results. These figures do not represent a memory limit.
