#[cfg(feature = "http")]
mod http;
mod stdio;

use rmcp::ServiceExt;
use std::{env, error::Error};
use zero_logic::service::LogicServer;

#[tokio::main(flavor = "current_thread")]
async fn main() -> Result<(), Box<dyn Error>> {
    let args: Vec<_> = env::args().skip(1).collect();
    let server = LogicServer::default();
    match args.as_slice() {
        [] => {
            let input = stdio::Input::new(server.shutdown_token());
            server
                .serve((input, tokio::io::stdout()))
                .await?
                .waiting()
                .await?;
        }
        [arg] if arg == "--stdio" => {
            let input = stdio::Input::new(server.shutdown_token());
            server
                .serve((input, tokio::io::stdout()))
                .await?
                .waiting()
                .await?;
        }
        [arg] if arg == "--http" => {
            #[cfg(feature = "http")]
            http::serve_http(server).await?;
            #[cfg(not(feature = "http"))]
            return Err("HTTP support is disabled; rebuild with the http feature".into());
        }
        _ => return Err("Usage: zero-logic [--stdio | --http]".into()),
    }
    Ok(())
}
