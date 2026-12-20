use zero_web_tools::fetch::FetchPolicy;

#[test]
fn redirects_are_checked_and_cycles_ignore_fragments() {
    let mut policy = FetchPolicy::new("https://example.org/start#one").unwrap();
    assert_eq!(policy.current().as_str(), "https://example.org/start");
    assert!(policy.redirect("http://127.0.0.1/private").is_err());
    policy.redirect("/next").unwrap();
    assert!(policy.redirect("/start#other").is_err());
}

#[test]
fn permits_five_redirects_but_not_six() {
    let mut policy = FetchPolicy::new("https://example.org/0").unwrap();
    for i in 1..=5 {
        policy.redirect(&format!("/{i}")).unwrap();
    }
    assert!(policy.redirect("/6").is_err());
}
