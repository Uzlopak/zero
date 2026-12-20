use zero_web_tools::selection::selected;
#[test]
fn defaults_and_aliases_obey_allowlist() {
    assert_eq!(
        selected(None, "all").unwrap(),
        vec!["web_search", "web_fetch"]
    );
    assert_eq!(
        selected(Some("agent_tools"), "all").unwrap(),
        vec!["agent_run", "agent_run_status"]
    );
    assert_eq!(
        selected(Some("all"), "web_fetch,agent_tools").unwrap(),
        vec!["web_fetch", "agent_run", "agent_run_status"]
    );
    assert!(selected(Some("web_search"), "web_fetch").is_err());
    assert!(selected(Some("unknown"), "all").is_err());
    assert!(selected(None, "unknown").is_err());
}
