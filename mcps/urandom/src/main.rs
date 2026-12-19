#[cfg(feature = "http")]
mod http;

use rmcp::{ServiceExt, transport::stdio};
use std::{env, error::Error};
use zero_urandom::RandomServer;

#[tokio::main(flavor = "current_thread")]
async fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<_> = env::args().skip(1).collect();
    match args.as_slice() {
        [] => {
            RandomServer.serve(stdio()).await?.waiting().await?;
        }
        [arg] if arg == "--stdio" => {
            RandomServer.serve(stdio()).await?.waiting().await?;
        }
        [arg] if arg == "--http" => {
            #[cfg(feature = "http")]
            http::serve_http().await?;
            #[cfg(not(feature = "http"))]
            return Err("HTTP support is disabled; rebuild with the http feature".into());
        }
        _ => return Err("Usage: zero-urandom [--stdio | --http]".into()),
    }
    Ok(())
}
