//! Explicitly invoked libtest-only MCP server for deterministic local fixtures.
//! The fake DNS mapping is unavailable to production binaries.
use super::{Addrs, Name, PublicClient, Resolve, Resolving};
use crate::{config, jobs::Jobs, research::Model, selection::selected, service::WebServer};
use rmcp::ServiceExt;
use std::{
    env, io,
    net::{IpAddr, Ipv4Addr, SocketAddr},
    sync::Arc,
    time::Duration,
};

struct FixtureResolver(SocketAddr);
impl Resolve for FixtureResolver {
    fn resolve(&self, name: Name) -> Resolving {
        let address = self.0;
        let allowed = name.as_str() == "public.test";
        Box::pin(async move {
            if !allowed {
                return Err(io::Error::other("Test fixture refuses external DNS").into());
            }
            Ok(Box::new(std::iter::once(address)) as Addrs)
        })
    }
}

#[tokio::test(flavor = "current_thread")]
#[ignore = "external SDK/browser fixture; run explicitly"]
async fn fixture_mcp_server() -> Result<(), Box<dyn std::error::Error>> {
    if let Some(path) = env::var_os("ZERO_WEB_TEST_WORKER_EXECUTABLE") {
        crate::extraction::worker::enable_for_tests(path.into())?;
    }
    let mode = env::var("ZERO_WEB_TEST_FIXTURE_MODE")?;
    if !matches!(mode.as_str(), "stdio" | "http") {
        return Err("ZERO_WEB_TEST_FIXTURE_MODE must be stdio or http".into());
    }
    let page_port: u16 = env::var("ZERO_WEB_TEST_PAGE_PORT")?.parse()?;
    if page_port == 0 {
        return Err("ZERO_WEB_TEST_PAGE_PORT must be nonzero".into());
    }
    // This local-only mapping exists solely in an ignored libtest function.
    // Production PublicClient still uses CheckedResolver for every destination.
    let ca = reqwest::Certificate::from_pem(include_bytes!("../tests/fixtures/tls/ca.pem"))?;
    let mut builder = reqwest::Client::builder()
        .no_proxy()
        .redirect(reqwest::redirect::Policy::none())
        .connect_timeout(Duration::from_secs(10))
        .add_root_certificate(ca)
        .dns_resolver(Arc::new(FixtureResolver(SocketAddr::new(
            IpAddr::V4(Ipv4Addr::LOCALHOST),
            page_port,
        ))));
    let agent = env::var("WEB_TOOLS_USER_AGENT").unwrap_or_default();
    config::user_agent(&agent)?;
    if !agent.trim().is_empty() {
        builder = builder.user_agent(agent.trim());
    }
    let client = Arc::new(PublicClient {
        client: builder.build()?,
        agent: None,
    });
    let enabled = env::var("WEB_TOOLS_ENABLED").unwrap_or_else(|_| "all".into());
    let tools = selected(if mode == "stdio" { Some("all") } else { None }, &enabled)?;
    crate::coordination_config::init_from_env().await?;
    let database = env::var("WEB_TOOLS_DB").unwrap_or_else(|_| ":memory:".into());
    let jobs = Jobs::open(&database)?;
    let endpoint = env::var("SEARXNG_URL")
        .ok()
        .filter(|s| !s.is_empty())
        .map(|url| config::endpoint("SEARXNG_URL", &url))
        .transpose()?;
    let model_url = env::var("MODEL_URL")
        .ok()
        .filter(|s| !s.is_empty())
        .map(|url| config::endpoint("MODEL_URL", &url))
        .transpose()?;
    let key = env::var("MODEL_KEY").ok().filter(|s| !s.is_empty());
    if model_url.is_some() {
        if let Some(key) = &key {
            config::bearer("MODEL_KEY", key)?;
        }
    }
    let model = model_url.map(|url| Model {
        url,
        name: env::var("MODEL_NAME")
            .ok()
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| "fixture".into()),
        key,
    });
    let server = WebServer {
        tools,
        owner: "stdio".into(),
        jobs: jobs.clone(),
        endpoint,
        client,
        model,
        #[cfg(feature = "http")]
        http: None,
    };
    if mode == "http" {
        #[cfg(feature = "http")]
        return crate::http::serve(server, enabled).await;
        #[cfg(not(feature = "http"))]
        return Err("fixture HTTP mode requires the http Cargo feature".into());
    }
    let admission = Arc::new(crate::stdio_admission::Admission::default());
    let transport = crate::stdio::transport(jobs.clone(), admission.clone());
    let server = crate::stdio_admission::BoundedService {
        inner: server,
        admission,
    };
    let result = match server.serve(transport).await {
        Ok(service) => service.waiting().await,
        Err(error) => {
            jobs.close_async().await?;
            return Err(error.into());
        }
    };
    jobs.close_async().await?;
    result?;
    Ok(())
}
