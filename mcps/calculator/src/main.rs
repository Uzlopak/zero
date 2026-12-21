#[cfg(feature = "http")]
mod http;
mod stdio;

use rmcp::ServiceExt;
use zero_calculator::CalculatorServer;

fn main() -> Result<(), Box<dyn std::error::Error>> {
    let runtime = tokio::runtime::Builder::new_current_thread()
        .enable_all()
        .build()?;
    let result = runtime.block_on(run());
    runtime.shutdown_timeout(std::time::Duration::from_secs(1));
    result
}

async fn run() -> Result<(), Box<dyn std::error::Error>> {
    match std::env::args().skip(1).collect::<Vec<_>>().as_slice() {
        [] => {
            let (server, transport) = stdio::transport(CalculatorServer);
            server.serve(transport).await?.waiting().await?;
        }
        [arg] if arg == "--stdio" => {
            let (server, transport) = stdio::transport(CalculatorServer);
            server.serve(transport).await?.waiting().await?;
        }
        [arg] if arg == "--http" => {
            #[cfg(feature = "http")]
            http::serve_http().await?;
            #[cfg(not(feature = "http"))]
            return Err("HTTP support is disabled; rebuild with the http feature".into());
        }
        _ => return Err("Usage: zero-calculator [--stdio | --http]".into()),
    };
    Ok(())
}
