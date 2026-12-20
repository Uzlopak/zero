//! Public-web destination validation. DNS answers must also be checked by the
//! connector that opens the socket; validating a URL alone is insufficient.
use ipnet::{Ipv4Net, Ipv6Net};
use std::net::{IpAddr, Ipv4Addr, Ipv6Addr};
use url::{Host, Url};

#[derive(Debug, Clone, PartialEq, Eq)]
pub struct DestinationError(pub &'static str);

impl std::fmt::Display for DestinationError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        f.write_str(self.0)
    }
}
impl std::error::Error for DestinationError {}

#[derive(Debug, Clone)]
pub struct PublicLink {
    pub href: Url,
    pub target: Url,
}

fn matches_v4(ip: Ipv4Addr, ranges: &[&str]) -> bool {
    ranges.iter().any(|net| {
        net.parse::<Ipv4Net>()
            .expect("valid built-in network")
            .contains(&ip)
    })
}
fn matches_v6(ip: Ipv6Addr, ranges: &[&str]) -> bool {
    ranges.iter().any(|net| {
        net.parse::<Ipv6Net>()
            .expect("valid built-in network")
            .contains(&ip)
    })
}

fn public_address(ip: IpAddr) -> bool {
    match ip {
        IpAddr::V4(ip) => !matches_v4(
            ip,
            &[
                "0.0.0.0/8",
                "10.0.0.0/8",
                "100.64.0.0/10",
                "127.0.0.0/8",
                "169.254.0.0/16",
                "172.16.0.0/12",
                "192.0.0.0/24",
                "192.0.2.0/24",
                "192.31.196.0/24",
                "192.52.193.0/24",
                "192.88.99.0/24",
                "192.168.0.0/16",
                "192.175.48.0/24",
                "198.18.0.0/15",
                "198.51.100.0/24",
                "203.0.113.0/24",
                "224.0.0.0/4",
                "240.0.0.0/4",
            ],
        ),
        IpAddr::V6(ip) => {
            if let Some(v4) = ip.to_ipv4_mapped() {
                return public_address(IpAddr::V4(v4));
            }
            matches_v6(ip, &["2000::/3"])
                && !matches_v6(
                    ip,
                    &[
                        "2001::/23",
                        "2001:db8::/32",
                        "2002::/16",
                        "2620:4f:8000::/48",
                        "3fff::/20",
                    ],
                )
        }
    }
}

pub fn checked_addresses(addresses: &[IpAddr]) -> Result<(), DestinationError> {
    if addresses.is_empty() || addresses.iter().any(|ip| !public_address(*ip)) {
        return Err(DestinationError(
            "Only public network addresses are allowed",
        ));
    }
    Ok(())
}

pub fn public_url(raw: &str, base: Option<&Url>) -> Result<PublicLink, DestinationError> {
    if raw.trim().contains(['\r', '\n', '\t']) {
        return Err(DestinationError("Malformed URL"));
    }
    let mut url = match base {
        Some(base) => base.join(raw),
        None => Url::parse(raw),
    }
    .map_err(|_| DestinationError("Invalid URL"))?;
    if !matches!(url.scheme(), "http" | "https")
        || !url.username().is_empty()
        || url.password().is_some()
        || url.port().is_some()
    {
        return Err(DestinationError(
            "Use a public HTTP(S) URL without credentials or a custom port",
        ));
    }
    match url.host().ok_or(DestinationError("Invalid URL"))? {
        Host::Domain(host) => {
            let host = host.strip_suffix('.').unwrap_or(host);
            if ["localhost", "local", "internal", "onion"]
                .iter()
                .any(|suffix| {
                    host == *suffix || host.strip_suffix(suffix).is_some_and(|p| p.ends_with('.'))
                })
            {
                return Err(DestinationError(
                    "Use a public HTTP(S) URL without credentials or a custom port",
                ));
            }
        }
        Host::Ipv4(ip) => checked_addresses(&[ip.into()])?,
        Host::Ipv6(ip) => checked_addresses(&[ip.into()])?,
    }
    let href = url.clone();
    url.set_fragment(None);
    if url.as_str().len() > 4096 {
        return Err(DestinationError(
            "Request URL exceeds 4096 characters after encoding",
        ));
    }
    Ok(PublicLink { href, target: url })
}
