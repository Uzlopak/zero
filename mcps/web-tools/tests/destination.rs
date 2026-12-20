use std::net::IpAddr;
use zero_web_tools::destination::{checked_addresses, public_url};

#[test]
fn rejects_unsafe_urls_and_alternate_ip_notation() {
    for input in [
        "http://127.1",
        "https://0x7f000001",
        "http://[::ffff:7f00:1]",
        "http://[::1]",
        "http://169.254.169.254",
        "file:///etc/hosts",
        "https://a:b@site.org",
        "http://site.org:9090",
        "http://localhost.",
        "http://example.internal",
        "https://example.onion",
        "https://exa\nmple.org",
    ] {
        assert!(public_url(input, None).is_err(), "{input}");
    }
}

#[test]
fn validates_every_dns_answer_and_mapped_ipv4() {
    let ip = |s: &str| s.parse::<IpAddr>().unwrap();
    assert!(checked_addresses(&[]).is_err());
    assert!(checked_addresses(&[ip("8.8.8.8"), ip("192.168.0.1")]).is_err());
    assert!(checked_addresses(&[ip("::ffff:127.0.0.1")]).is_err());
    assert!(checked_addresses(&[ip("2001:db8::1")]).is_err());
    assert!(checked_addresses(&[ip("2002:808:808::1")]).is_err());
    assert!(checked_addresses(&[ip("8.8.8.8"), ip("2606:4700:4700::1111")]).is_ok());
}

#[test]
fn resolves_links_without_sending_fragments_and_enforces_encoded_limit() {
    let base = public_url("https://example.org/dir/index", None).unwrap();
    let next = public_url("../hello#section", Some(&base.href)).unwrap();
    assert_eq!(next.href.as_str(), "https://example.org/hello#section");
    assert_eq!(next.target.as_str(), "https://example.org/hello");
    assert!(public_url(&format!("https://example.org/{}", "é".repeat(1000)), None).is_err());
}
