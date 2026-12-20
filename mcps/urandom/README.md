# Zero Urandom

The `random_int` MCP tool draws a uniformly distributed, cryptographically secure
integer using a Rust random number generator seeded from the operating system.
The lower bound is inclusive and the upper bound is exclusive; omitted `min`
defaults to zero.

For example, `{"min":1,"max":7}` returns a number from 1 through 6 as text and
as structured content, such as `{"result":4}`. Both bounds must be JavaScript
safe integers and `0 < max - min < 2^48`, matching Node.js `crypto.randomInt`.
Invalid arguments return a tool error. Each call draws a new value; repeated
calls can return the same value.

## Run

Build with Rust 1.88 or later. When run from this directory, Cargo uses the
shared [native CPU configuration](../README.md); the binary targets the build
machine.

```sh
cd mcps/urandom
cargo build --release --locked
./target/release/zero-urandom --http
```

With `--http`, the server listens at `http://127.0.0.1:3103/mcp`. Add
`--mcp-origin http://127.0.0.1:3103` to `zero serve`, enable MCP in chat
settings, and add this URL as a server. Select `random_int` under **+ → Tools**.
Set `URANDOM_PORT` to change the port, `URANDOM_ORIGIN` to allow a different
exact browser origin (default `http://127.0.0.1:8080`), and `URANDOM_TOKEN` to
require a bearer token. Enter the same token in the chat MCP settings.

For a stdio client, use `/absolute/path/to/mcps/urandom/target/release/zero-urandom`
as the command with no arguments. Stdio is the default; `--stdio` also selects
it. Stdio ignores HTTP settings.

The default Cargo features include HTTP. To exclude HTTP and its dependencies,
build a stdio-only executable:

```sh
cargo build --release --locked --no-default-features
```

That executable reports an error for `--http`. To re-enable HTTP, rebuild with
the default features or pass `--features http`.

Run `cargo test --locked` and `cargo test --locked --no-default-features` to
verify both configurations.
