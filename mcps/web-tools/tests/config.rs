use zero_web_tools::config::{TemporaryDatabase, bearer, endpoint, user_agent};
#[test]
fn validates_provider_urls_and_header_values() {
    assert!(endpoint("MODEL_URL", "http://127.0.0.1:8000/v1/chat/completions").is_ok());
    for value in [
        "file:///secret",
        "https://user:pass@example.org/",
        "https://example.org/#fragment",
        "not a url",
    ] {
        assert!(endpoint("MODEL_URL", value).is_err(), "{value}");
    }
    assert!(bearer("MODEL_KEY", "valid-token").is_ok());
    assert!(bearer("MODEL_KEY", "bad token").is_err());
    assert!(user_agent("valid agent").is_ok());
    assert!(user_agent("bad\nagent").is_err());
}

#[test]
fn temporary_database_is_unique_private_and_removed_on_drop() {
    let root = std::env::temp_dir().join(format!("zero-web-state-{}", uuid::Uuid::new_v4()));
    std::fs::create_dir(&root).unwrap();
    let database = TemporaryDatabase::new(&root).unwrap();
    let path = database.path().to_owned();
    let other = TemporaryDatabase::new(&root).unwrap();
    assert_ne!(path, other.path());
    assert!(path.is_file());
    #[cfg(unix)]
    {
        use std::os::unix::fs::PermissionsExt;
        assert_eq!(
            std::fs::metadata(&path).unwrap().permissions().mode() & 0o777,
            0o600
        );
    }
    let jobs = zero_web_tools::jobs::Jobs::open(path.to_str().unwrap()).unwrap();
    drop(jobs);
    drop(database);
    assert!(!path.exists());
    drop(other);
    std::fs::remove_dir(root).unwrap();
}
