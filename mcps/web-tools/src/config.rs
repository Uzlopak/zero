//! Validate settings before starting transports or accepting work.
pub fn endpoint(name: &str, value: &str) -> Result<String, String> {
    let url = url::Url::parse(value)
        .map_err(|_| format!("{name} requires an HTTP(S) URL without credentials or fragments"))?;
    if !matches!(url.scheme(), "http" | "https")
        || !url.username().is_empty()
        || url.password().is_some()
        || url.fragment().is_some()
    {
        return Err(format!(
            "{name} requires an HTTP(S) URL without credentials or fragments"
        ));
    }
    Ok(url.to_string())
}
pub fn bearer(name: &str, value: &str) -> Result<(), String> {
    if !value.bytes().all(|b| (b'!'..=b'~').contains(&b)) {
        return Err(format!(
            "Invalid {name}. Use a printable ASCII token without whitespace."
        ));
    }
    Ok(())
}
pub fn user_agent(value: &str) -> Result<(), String> {
    if value.len() > 1024 || !value.bytes().all(|b| (b' '..=b'~').contains(&b)) {
        return Err("Invalid WEB_TOOLS_USER_AGENT".into());
    }
    Ok(())
}

/// The default job database has a random path and is private to this process.
/// A caller-supplied WEB_TOOLS_DB is never removed by this guard.
pub struct TemporaryDatabase {
    path: std::path::PathBuf,
}
impl TemporaryDatabase {
    /// Create a private, per-process database in the user's cache directory.
    pub fn in_user_cache() -> Result<Self, String> {
        use std::{env, fs, path::PathBuf};
        let cache = env::var_os("XDG_CACHE_HOME")
            .filter(|value| !value.is_empty())
            .map(PathBuf::from)
            .filter(|path| path.is_absolute())
            .or_else(|| {
                env::var_os("HOME")
                    .filter(|value| !value.is_empty())
                    .map(PathBuf::from)
                    .filter(|path| path.is_absolute())
                    .map(|path| path.join(".cache"))
            })
            .ok_or("Set an absolute XDG_CACHE_HOME or HOME, or configure WEB_TOOLS_DB")?;
        let directory = cache.join("zero").join("web-tools");
        let mut builder = fs::DirBuilder::new();
        builder.recursive(true);
        #[cfg(unix)]
        {
            use std::os::unix::fs::DirBuilderExt;
            builder.mode(0o700);
        }
        builder
            .create(&directory)
            .map_err(|_| "Could not create Web Tools cache directory")?;
        let metadata = fs::symlink_metadata(&directory)
            .map_err(|_| "Could not inspect Web Tools cache directory")?;
        if !metadata.file_type().is_dir() {
            return Err("Web Tools cache directory must be a directory, not a symlink".into());
        }
        #[cfg(unix)]
        {
            use std::os::unix::fs::PermissionsExt;
            if metadata.permissions().mode() & 0o077 != 0 {
                return Err("Web Tools cache directory must be private (mode 0700)".into());
            }
        }
        Self::new(&directory)
    }

    pub fn new(directory: &std::path::Path) -> Result<Self, String> {
        use std::{fs::OpenOptions, io::ErrorKind};
        for _ in 0..10 {
            let path = directory.join(format!("zero-web-tools-{}.sqlite3", uuid::Uuid::new_v4()));
            let mut options = OpenOptions::new();
            options.write(true).create_new(true);
            #[cfg(unix)]
            {
                use std::os::unix::fs::OpenOptionsExt;
                options.mode(0o600);
            }
            match options.open(&path) {
                Ok(_) => return Ok(Self { path }),
                Err(error) if error.kind() == ErrorKind::AlreadyExists => continue,
                Err(_) => return Err("Could not create temporary research database".into()),
            }
        }
        Err("Could not create temporary research database".into())
    }
    pub fn path(&self) -> &std::path::Path {
        &self.path
    }
}
impl Drop for TemporaryDatabase {
    fn drop(&mut self) {
        let _ = std::fs::remove_file(&self.path);
        for suffix in ["-journal", "-wal", "-shm"] {
            let mut path = self.path.as_os_str().to_os_string();
            path.push(suffix);
            let _ = std::fs::remove_file(path);
        }
    }
}
