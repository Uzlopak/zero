//! Optional cross-process request-rate budgets, separate from the job store.
//!
//! Each reservation is committed before an outbound attempt. A cancelled
//! request never refunds a committed permit. This coordinates rates, not
//! in-flight concurrency, and does not guarantee FIFO fairness.
//! One database permits at most 10,000 groups and 100,000 scopes per group.
//! On reaching either cap, reservations fail closed. To switch databases,
//! stop all participants, wait at least the longest configured capacity times
//! refill interval after the last attempt, then configure the new private path.
//! Never delete or replace a live database or its journal to free space.
#[cfg(target_os = "linux")]
mod platform {
    use rusqlite::{Connection, ErrorCode, OpenFlags, OptionalExtension, params};
    use std::{
        ffi::OsStr,
        fs::{self, DirBuilder, OpenOptions},
        os::unix::fs::{DirBuilderExt, MetadataExt, OpenOptionsExt},
        path::{Component, Path, PathBuf},
        sync::{
            Arc,
            atomic::{AtomicBool, Ordering},
        },
        time::Duration,
    };
    use tokio::sync::Semaphore;

    const VERSION: i64 = 1;
    const BUSY_TIMEOUT: Duration = Duration::from_millis(100);
    const BUSY_DELAY: Duration = Duration::from_millis(25);
    const MAX_ACTIVE_WORKERS: usize = 16;
    const MAX_INTERVAL_MS: u64 = 3_600_000;
    const MAX_WAIT: Duration = Duration::from_secs(300);
    const MAX_GROUPS: i64 = 10_000;
    const MAX_SCOPES: i64 = 100_000;

    /// A token bucket: at most `capacity` attempts initially, then one token per
    /// `refill_interval`. Capacity is 1..=10,000, interval is 1 ms..=1 hour in
    /// whole milliseconds, and local max_wait is 0..=5 minutes. Zero performs one
    /// nonblocking SQLite attempt, with a 100 ms worker-scheduling grace.
    #[derive(Clone, Debug)]
    pub struct RatePolicy {
        pub capacity: u32,
        pub refill_interval: Duration,
        pub max_wait: Duration,
    }
    impl RatePolicy {
        pub fn validate(&self) -> Result<(), String> {
            policy_values(self).map(|_| ())
        }
    }

    /// A coordination failure must not be mistaken for an ordinary failed page
    /// read or converted into a successful search excerpt.
    #[derive(Debug)]
    enum CoordinationErrorKind {
        RateDenied,
        Operational,
    }
    #[derive(Debug)]
    pub struct CoordinationError {
        message: String,
        kind: CoordinationErrorKind,
    }
    impl CoordinationError {
        fn denied(message: &str) -> Self {
            Self {
                message: message.into(),
                kind: CoordinationErrorKind::RateDenied,
            }
        }
        pub(crate) fn is_rate_denied(&self) -> bool {
            matches!(self.kind, CoordinationErrorKind::RateDenied)
        }
    }
    impl From<String> for CoordinationError {
        fn from(message: String) -> Self {
            Self {
                message,
                kind: CoordinationErrorKind::Operational,
            }
        }
    }
    impl From<&str> for CoordinationError {
        fn from(message: &str) -> Self {
            message.to_owned().into()
        }
    }
    impl std::fmt::Display for CoordinationError {
        fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
            formatter.write_str(&self.message)
        }
    }
    impl std::error::Error for CoordinationError {}

    struct Inner {
        path: PathBuf,
        group: String,
        workers: Arc<Semaphore>,
    }
    #[derive(Clone)]
    pub struct Coordinator {
        inner: Arc<Inner>,
    }

    fn policy_values(policy: &RatePolicy) -> Result<(i64, i64), String> {
        let ms = policy.refill_interval.as_millis();
        if policy.capacity == 0
            || policy.capacity > 10_000
            || ms == 0
            || ms > u128::from(MAX_INTERVAL_MS)
            || policy.refill_interval.subsec_nanos() % 1_000_000 != 0
            || policy.max_wait > MAX_WAIT
        {
            return Err(
                "Invalid coordination policy: capacity, interval, or wait is out of range".into(),
            );
        }
        Ok((i64::from(policy.capacity), ms as i64))
    }

    fn valid_label(value: &str) -> bool {
        !value.is_empty()
            && value.len() <= 100
            && value
                .bytes()
                .all(|c| c.is_ascii_alphanumeric() || matches!(c, b'_' | b'-' | b'.'))
    }
    fn validate_scope(scope: &str) -> Result<(), String> {
        if scope.len() > 512 {
            return Err("Coordination scope exceeds its size limit".into());
        }
        if let Some(label) = scope.strip_prefix("provider:") {
            return if valid_label(label) {
                Ok(())
            } else {
                Err("Invalid coordination provider label".into())
            };
        }
        if let Some(origin) = scope.strip_prefix("page:") {
            let url = url::Url::parse(origin).map_err(|_| "Invalid coordination page origin")?;
            if matches!(url.scheme(), "http" | "https")
                && url.username().is_empty()
                && url.password().is_none()
                && url.query().is_none()
                && url.fragment().is_none()
                && url.path() == "/"
                && url.origin().ascii_serialization() == origin
                && crate::destination::public_url(origin, None).is_ok()
            {
                return Ok(());
            }
        }
        Err("Coordination scope must be a provider label or normalized page origin".into())
    }

    fn effective_uid() -> Result<u32, String> {
        let status = fs::read_to_string("/proc/self/status")
            .map_err(|_| "Cannot verify coordination owner")?;
        status
            .lines()
            .find(|line| line.starts_with("Uid:"))
            .and_then(|line| line.split_whitespace().nth(2))
            .and_then(|id| id.parse().ok())
            .ok_or_else(|| "Cannot verify coordination owner".into())
    }

    fn mount_path(raw: &str) -> Result<PathBuf, String> {
        let mut bytes = Vec::with_capacity(raw.len());
        let input = raw.as_bytes();
        let mut i = 0;
        while i < input.len() {
            if input[i] == b'\\' {
                let digits = input.get(i + 1..i + 4).ok_or("Invalid mount information")?;
                if !digits.iter().all(|b| (b'0'..=b'7').contains(b)) {
                    return Err("Invalid mount information".into());
                }
                let value = u16::from(digits[0] - b'0') * 64
                    + u16::from(digits[1] - b'0') * 8
                    + u16::from(digits[2] - b'0');
                bytes.push(u8::try_from(value).map_err(|_| "Invalid mount information")?);
                i += 4;
            } else {
                bytes.push(input[i]);
                i += 1;
            }
        }
        use std::os::unix::ffi::OsStringExt;
        Ok(PathBuf::from(std::ffi::OsString::from_vec(bytes)))
    }
    fn check_disk(path: &Path) -> Result<(), String> {
        let mounts = fs::read_to_string("/proc/self/mountinfo")
            .map_err(|_| "Cannot verify coordination filesystem")?;
        let mut best: Option<(usize, String)> = None;
        for line in mounts.lines() {
            let Some((before, after)) = line.split_once(" - ") else {
                continue;
            };
            let Some(raw) = before.split_whitespace().nth(4) else {
                continue;
            };
            let mount = mount_path(raw)?;
            if path.starts_with(&mount) {
                let depth = mount.components().count();
                if best.as_ref().is_none_or(|(old, _)| depth > *old) {
                    let kind = after.split_whitespace().next().unwrap_or("").to_owned();
                    best = Some((depth, kind));
                }
            }
        }
        match best.as_ref().map(|(_, kind)| kind.as_str()) {
        Some("ext4" | "ext3" | "xfs" | "btrfs" | "f2fs" | "zfs") => Ok(()),
        _ => Err("Coordination database must be on a verified local disk filesystem (not tmpfs or network storage)".into()),
    }
    }

    fn verify_ancestors(path: &Path, uid: u32) -> Result<(), String> {
        let mut part = PathBuf::from("/");
        for component in path.components() {
            match component {
                Component::RootDir => continue,
                Component::Normal(name) => part.push(name),
                _ => return Err("Coordination path must be absolute and contain no . or ..".into()),
            }
            let meta = fs::symlink_metadata(&part)
                .map_err(|_| "Coordination parent directory does not exist")?;
            if !meta.file_type().is_dir()
                || (meta.uid() != uid && meta.uid() != 0)
                || meta.mode() & 0o022 != 0
            {
                return Err("Coordination path contains an unsafe directory or symlink".into());
            }
        }
        Ok(())
    }

    fn secure_path(path: &Path) -> Result<(), String> {
        if !path.is_absolute() || path.file_name().is_none() {
            return Err("Coordination path must be an absolute database filename".into());
        }
        if path
            .components()
            .any(|c| matches!(c, Component::CurDir | Component::ParentDir))
        {
            return Err("Coordination path must not contain . or ..".into());
        }
        let uid = effective_uid()?;
        let dir = path.parent().ok_or("Invalid coordination path")?;
        let ancestor = dir.parent().ok_or("Invalid coordination directory")?;
        verify_ancestors(ancestor, uid)?;
        if !dir.exists() {
            match DirBuilder::new().mode(0o700).create(dir) {
                Ok(()) => {}
                Err(error) if error.kind() == std::io::ErrorKind::AlreadyExists => {}
                Err(_) => return Err("Cannot create private coordination directory".into()),
            }
        }
        verify_ancestors(dir, uid)?;
        let meta =
            fs::symlink_metadata(dir).map_err(|_| "Cannot inspect coordination directory")?;
        if meta.uid() != uid || meta.mode() & 0o077 != 0 {
            return Err(
                "Coordination directory must be owned by this user and private (0700)".into(),
            );
        }
        check_disk(&fs::canonicalize(dir).map_err(|_| "Cannot verify coordination directory")?)?;
        let mut open = OpenOptions::new();
        // O_NOFOLLOW is Linux's final-component symlink guard; create_new also
        // makes initial creation atomic between cooperating processes.
        match open
            .write(true)
            .create_new(true)
            .mode(0o600)
            .custom_flags(0x20000)
            .open(path)
        {
            Ok(_) => {}
            Err(error) if error.kind() == std::io::ErrorKind::AlreadyExists => {}
            Err(_) => return Err("Cannot create coordination database".into()),
        }
        for suffix in ["", "-journal", "-wal", "-shm"] {
            let mut name = path.as_os_str().to_os_string();
            name.push(OsStr::new(suffix));
            match fs::symlink_metadata(&name) {
            Ok(meta) if meta.file_type().is_file() && meta.uid() == uid && meta.mode() & 0o077 == 0 && meta.nlink() == 1 => {},
            Err(error) if error.kind() == std::io::ErrorKind::NotFound && !suffix.is_empty() => {},
            _ => return Err("Coordination database or journal is unsafe; require private regular files without links".into()),
        }
        }
        Ok(())
    }

    fn connection(path: &Path, timeout: Duration) -> Result<Connection, rusqlite::Error> {
        let db = Connection::open_with_flags(
            path,
            OpenFlags::SQLITE_OPEN_READ_WRITE | OpenFlags::SQLITE_OPEN_NOFOLLOW,
        )?;
        db.busy_timeout(timeout)?;
        // This coordinator uses SQLite's rollback journal. Reject a database
        // switched to WAL rather than changing journal mode under live peers.
        let journal: String = db.pragma_query_value(None, "journal_mode", |row| row.get(0))?;
        if !journal.eq_ignore_ascii_case("delete") {
            return Err(rusqlite::Error::InvalidQuery);
        }
        Ok(db)
    }
    fn busy(error: &rusqlite::Error) -> bool {
        matches!(
            error.sqlite_error_code(),
            Some(ErrorCode::DatabaseBusy | ErrorCode::DatabaseLocked)
        )
    }
    fn validate_schema(tx: &rusqlite::Transaction<'_>) -> Result<(), rusqlite::Error> {
        let mut statement = tx.prepare(
            "SELECT type,name FROM sqlite_master WHERE name NOT LIKE 'sqlite_%' ORDER BY type,name",
        )?;
        let objects = statement
            .query_map([], |row| {
                Ok((row.get::<_, String>(0)?, row.get::<_, String>(1)?))
            })?
            .collect::<Result<Vec<_>, _>>()?;
        if objects
            != [
                ("table".into(), "budgets".into()),
                ("table".into(), "groups".into()),
            ]
        {
            return Err(rusqlite::Error::InvalidQuery);
        }
        for (table, expected) in [
            (
                "groups",
                vec![
                    ("group_name", "TEXT", 1, 1),
                    ("boot", "TEXT", 1, 0),
                    ("time_ns", "TEXT", 1, 0),
                    ("scope_count", "INTEGER", 1, 0),
                ],
            ),
            (
                "budgets",
                vec![
                    ("group_name", "TEXT", 1, 1),
                    ("scope", "TEXT", 1, 2),
                    ("capacity", "INTEGER", 1, 0),
                    ("interval_ms", "INTEGER", 1, 0),
                    ("boot", "TEXT", 1, 0),
                    ("time_ns", "TEXT", 1, 0),
                    ("last_ms", "INTEGER", 1, 0),
                    ("credits", "INTEGER", 1, 0),
                ],
            ),
        ] {
            let mut statement = tx.prepare(
                "SELECT name,type,\"notnull\",pk FROM pragma_table_info(?1) ORDER BY cid",
            )?;
            let actual = statement
                .query_map([table], |row| {
                    Ok((
                        row.get::<_, String>(0)?,
                        row.get::<_, String>(1)?,
                        row.get::<_, i64>(2)?,
                        row.get::<_, i64>(3)?,
                    ))
                })?
                .collect::<Result<Vec<_>, _>>()?;
            let expected: Vec<_> = expected
                .into_iter()
                .map(|(name, kind, required, key)| {
                    (name.to_owned(), kind.to_owned(), required, key)
                })
                .collect();
            if actual != expected {
                return Err(rusqlite::Error::InvalidQuery);
            }
        }
        Ok(())
    }
    fn initialize(path: &Path) -> Result<(), rusqlite::Error> {
        let mut db = connection(path, BUSY_TIMEOUT)?;
        let tx = db.transaction_with_behavior(rusqlite::TransactionBehavior::Immediate)?;
        let version: i64 = tx.pragma_query_value(None, "user_version", |r| r.get(0))?;
        if version == 0 {
            let count: i64 = tx.query_row(
                "SELECT count(*) FROM sqlite_master WHERE name NOT LIKE 'sqlite_%'",
                [],
                |r| r.get(0),
            )?;
            if count != 0 {
                return Err(rusqlite::Error::InvalidQuery);
            }
            tx.execute_batch("CREATE TABLE groups(group_name TEXT PRIMARY KEY, boot TEXT NOT NULL, time_ns TEXT NOT NULL, scope_count INTEGER NOT NULL) WITHOUT ROWID; CREATE TABLE budgets(group_name TEXT NOT NULL, scope TEXT NOT NULL, capacity INTEGER NOT NULL, interval_ms INTEGER NOT NULL, boot TEXT NOT NULL, time_ns TEXT NOT NULL, last_ms INTEGER NOT NULL, credits INTEGER NOT NULL, PRIMARY KEY(group_name, scope)) WITHOUT ROWID; PRAGMA user_version=1;")?;
        } else if version != VERSION {
            return Err(rusqlite::Error::InvalidQuery);
        }
        validate_schema(&tx)?;
        tx.commit()
    }

    struct Clock {
        boot: String,
        namespace: String,
        millis: i64,
    }
    fn clock() -> Result<Clock, String> {
        let boot = fs::read_to_string("/proc/sys/kernel/random/boot_id")
            .map_err(|_| "Cannot read coordination boot clock")?
            .trim()
            .to_owned();
        if boot.len() != 36 || !boot.bytes().all(|c| c.is_ascii_hexdigit() || c == b'-') {
            return Err("Invalid coordination boot identifier".into());
        }
        let namespace = fs::read_link("/proc/self/ns/time")
            .map_err(|_| "Cannot identify coordination time namespace")?
            .to_string_lossy()
            .into_owned();
        if !namespace.starts_with("time:[") || !namespace.ends_with(']') {
            return Err("Invalid coordination time namespace".into());
        }
        let uptime = fs::read_to_string("/proc/uptime")
            .map_err(|_| "Cannot read coordination monotonic clock")?;
        let value = uptime
            .split_whitespace()
            .next()
            .ok_or("Invalid coordination monotonic clock")?;
        let (seconds, fraction) = value.split_once('.').unwrap_or((value, ""));
        if !fraction.bytes().all(|c| c.is_ascii_digit()) {
            return Err("Invalid coordination monotonic clock".into());
        }
        let seconds = seconds
            .parse::<i64>()
            .map_err(|_| "Invalid coordination monotonic clock")?;
        let frac = fraction
            .bytes()
            .take(3)
            .fold((0i64, 0usize), |(n, count), b| {
                (n * 10 + i64::from(b - b'0'), count + 1)
            });
        let millis = seconds
            .checked_mul(1000)
            .and_then(|n| n.checked_add(frac.0 * 10i64.pow(3 - frac.1 as u32)))
            .ok_or("Invalid coordination monotonic clock")?;
        Ok(Clock {
            boot,
            namespace,
            millis,
        })
    }

    #[derive(Debug)]
    enum Attempt {
        Granted,
        Wait(Duration),
        Busy,
    }
    fn attempt(
        path: &Path,
        group: &str,
        scope: &str,
        capacity: i64,
        interval: i64,
        busy_timeout: Duration,
        cancelled: &AtomicBool,
    ) -> Result<Attempt, String> {
        if cancelled.load(Ordering::Acquire) {
            return Err("Coordination request cancelled".into());
        }
        let time = clock()?;
        let mut db = match connection(path, busy_timeout) {
            Ok(db) => db,
            Err(error) if busy(&error) => return Ok(Attempt::Busy),
            Err(_) => return Err("Cannot open coordination database".into()),
        };
        let tx =
            match db.transaction_with_behavior(rusqlite::TransactionBehavior::Immediate) {
                Ok(tx) => tx,
                Err(error) if busy(&error) => return Ok(Attempt::Busy),
                Err(_) => return Err(
                    "Cannot begin coordination transaction; check database permissions and storage"
                        .into(),
                ),
            };
        if cancelled.load(Ordering::Acquire) {
            return Err("Coordination request cancelled".into());
        }
        let inserted_group = tx
            .execute(
                "INSERT OR IGNORE INTO groups VALUES (?1,?2,?3,0)",
                params![group, time.boot, time.namespace],
            )
            .map_err(|_| "Cannot write coordination database")?;
        if inserted_group == 1 {
            let count: i64 = tx
                .query_row("SELECT count(*) FROM groups", [], |row| row.get(0))
                .map_err(|_| "Cannot count coordination groups")?;
            if count > MAX_GROUPS {
                return Err("Coordination group limit reached; stop all participants and wait for every configured bucket to refill before switching to a new private database".into());
            }
        }
        let (group_boot, group_namespace, scope_count): (String, String, i64) = tx
            .query_row(
                "SELECT boot,time_ns,scope_count FROM groups WHERE group_name=?1",
                [group],
                |row| Ok((row.get(0)?, row.get(1)?, row.get(2)?)),
            )
            .map_err(|_| "Cannot read coordination group")?;
        if !(0..=MAX_SCOPES).contains(&scope_count) {
            return Err("Invalid coordination scope count".into());
        }
        if group_boot == time.boot && group_namespace != time.namespace {
            return Err("Coordination processes use different time namespaces".into());
        }
        if group_boot != time.boot {
            let updated = tx
                .execute(
                    "UPDATE groups SET boot=?2,time_ns=?3 WHERE group_name=?1",
                    params![group, time.boot, time.namespace],
                )
                .map_err(|_| "Cannot update coordination group")?;
            if updated != 1 {
                return Err("Cannot update coordination group".into());
            }
        }
        let limit = capacity
            .checked_mul(interval)
            .ok_or("Invalid coordination policy")?;
        let inserted_scope = tx
            .execute(
                "INSERT OR IGNORE INTO budgets VALUES (?1,?2,?3,?4,?5,?6,?7,?8)",
                params![
                    group,
                    scope,
                    capacity,
                    interval,
                    time.boot,
                    time.namespace,
                    time.millis,
                    limit
                ],
            )
            .map_err(|_| "Cannot write coordination database")?;
        if inserted_scope == 1 {
            let updated = tx.execute("UPDATE groups SET scope_count=scope_count+1 WHERE group_name=?1 AND scope_count<?2", params![group,MAX_SCOPES]).map_err(|_| "Cannot update coordination scope count")?;
            if updated != 1 {
                return Err("Coordination scope limit reached; stop all participants and wait for every configured bucket to refill before switching to a new private database".into());
            }
        }
        let row: Option<(i64,i64,String,String,i64,i64)> = tx.query_row("SELECT capacity,interval_ms,boot,time_ns,last_ms,credits FROM budgets WHERE group_name=?1 AND scope=?2", params![group,scope], |r| Ok((r.get(0)?,r.get(1)?,r.get(2)?,r.get(3)?,r.get(4)?,r.get(5)?))).optional().map_err(|_| "Cannot read coordination database")?;
        let (stored_capacity, stored_interval, boot, namespace, mut last, mut credits) =
            row.ok_or("Cannot read coordination budget")?;
        if stored_capacity != capacity || stored_interval != interval {
            return Err("Coordination policy conflict for this group and scope".into());
        }
        if last < 0 || credits < 0 || credits > limit {
            return Err("Invalid coordination database state".into());
        }
        if boot == time.boot && namespace != time.namespace {
            return Err("Coordination processes use different time namespaces".into());
        }
        if boot != time.boot {
            last = time.millis;
            credits = 0;
        }
        if time.millis > last {
            credits = credits.saturating_add(time.millis - last).min(limit);
            last = time.millis;
        }
        let result = if credits >= interval {
            credits -= interval;
            Attempt::Granted
        } else {
            let wait = last
                .saturating_sub(time.millis)
                .saturating_add(interval - credits);
            Attempt::Wait(Duration::from_millis(wait as u64))
        };
        let updated = tx.execute("UPDATE budgets SET boot=?3,time_ns=?4,last_ms=?5,credits=?6 WHERE group_name=?1 AND scope=?2", params![group,scope,time.boot,time.namespace,last,credits]).map_err(|_| "Cannot update coordination database")?;
        if updated != 1 {
            return Err("Cannot update coordination database".into());
        }
        if cancelled.load(Ordering::Acquire) {
            return Err("Coordination request cancelled".into());
        }
        match tx.commit() {
            Ok(()) => Ok(result),
            Err(error) if busy(&error) => Ok(Attempt::Busy),
            Err(_) => Err("Cannot commit coordination reservation".into()),
        }
    }

    struct CancelOnDrop(Arc<AtomicBool>);
    impl Drop for CancelOnDrop {
        fn drop(&mut self) {
            self.0.store(true, Ordering::Release);
        }
    }

    impl Coordinator {
        /// Validate/create the private on-disk database. Call this blocking method
        /// off the async runtime during startup.
        pub fn open(path: PathBuf, group: String) -> Result<Self, String> {
            if !valid_label(&group) {
                return Err("Invalid coordination group".into());
            }
            secure_path(&path)?;
            let start = std::time::Instant::now();
            loop {
                match initialize(&path) {
                Ok(()) => break,
                Err(error) if busy(&error) && start.elapsed() < Duration::from_secs(2) => std::thread::sleep(BUSY_DELAY),
                Err(error) if busy(&error) => return Err("Coordination database is busy; retry when its lock is released".into()),
                Err(_) => return Err("Cannot initialize coordination database; check schema, permissions and storage".into()),
            }
            }
            Ok(Self {
                inner: Arc::new(Inner {
                    path,
                    group,
                    workers: Arc::new(Semaphore::new(MAX_ACTIVE_WORKERS)),
                }),
            })
        }
        /// Reserve one attempt. Waiting is cancellable and never holds a SQLite
        /// transaction open; a committed reservation is deliberately not refunded.
        pub async fn reserve(
            &self,
            scope: &str,
            policy: &RatePolicy,
        ) -> Result<(), CoordinationError> {
            let timer = crate::metrics::Timer::new(
                crate::metrics::DurationMetric::PermitWait,
                crate::metrics::Counter::PermitCancelled,
            );
            let result = self.reserve_inner(scope, policy).await;
            timer.complete();
            if let Err(error) = &result {
                let counter = if error.is_rate_denied() {
                    crate::metrics::Counter::RateDenied
                } else {
                    crate::metrics::Counter::CoordinationFailure
                };
                crate::metrics::global().increment(counter);
            }
            result
        }
        async fn reserve_inner(
            &self,
            scope: &str,
            policy: &RatePolicy,
        ) -> Result<(), CoordinationError> {
            validate_scope(scope)?;
            let (capacity, interval) = policy_values(policy)?;
            let immediate = policy.max_wait.is_zero();
            let deadline = tokio::time::Instant::now()
                + if immediate {
                    Duration::from_millis(100)
                } else {
                    policy.max_wait
                };
            loop {
                let permit = self
                    .inner
                    .workers
                    .clone()
                    .try_acquire_owned()
                    .map_err(|_| "Coordination work queue is full; retry later")?;
                let inner = self.inner.clone();
                let scope = scope.to_owned();
                let cancelled = Arc::new(AtomicBool::new(false));
                let guard = CancelOnDrop(cancelled.clone());
                let lock_wait = if immediate {
                    Duration::ZERO
                } else {
                    BUSY_TIMEOUT
                        .min(deadline.saturating_duration_since(tokio::time::Instant::now()))
                };
                let job = tokio::task::spawn_blocking(move || {
                    let _permit = permit;
                    attempt(
                        &inner.path,
                        &inner.group,
                        &scope,
                        capacity,
                        interval,
                        lock_wait,
                        &cancelled,
                    )
                });
                let result = tokio::time::timeout_at(deadline, job)
                    .await
                    .map_err(|_| "Timed out waiting for shared request-rate permit")?
                    .map_err(|_| "Coordination worker failed")??;
                drop(guard);
                let (delay, exhausted) = match result {
                    Attempt::Granted => return Ok(()),
                    Attempt::Wait(delay) => (delay, true),
                    Attempt::Busy => (BUSY_DELAY, false),
                };
                if immediate {
                    let message = "Shared request-rate permit is not immediately available";
                    return Err(if exhausted {
                        CoordinationError::denied(message)
                    } else {
                        message.into()
                    });
                }
                if tokio::time::Instant::now() + delay >= deadline {
                    let message = "Timed out waiting for shared request-rate permit";
                    return Err(if exhausted {
                        CoordinationError::denied(message)
                    } else {
                        message.into()
                    });
                }
                tokio::time::sleep(delay).await;
            }
        }
    }
}

#[cfg(target_os = "linux")]
pub use platform::{CoordinationError, Coordinator, RatePolicy};

#[cfg(not(target_os = "linux"))]
mod unsupported {
    use std::{path::PathBuf, time::Duration};
    #[derive(Clone, Debug)]
    pub struct RatePolicy {
        pub capacity: u32,
        pub refill_interval: Duration,
        pub max_wait: Duration,
    }
    impl RatePolicy {
        pub fn validate(&self) -> Result<(), String> {
            Err("Shared request-rate coordination is supported only on Linux".into())
        }
    }
    #[derive(Debug)]
    pub struct CoordinationError;
    impl std::fmt::Display for CoordinationError {
        fn fmt(&self, formatter: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
            formatter.write_str("Shared request-rate coordination is supported only on Linux")
        }
    }
    impl std::error::Error for CoordinationError {}
    #[derive(Clone)]
    pub struct Coordinator;
    impl Coordinator {
        pub fn open(_: PathBuf, _: String) -> Result<Self, String> {
            Err("Shared request-rate coordination is supported only on Linux".into())
        }
        pub async fn reserve(&self, _: &str, _: &RatePolicy) -> Result<(), CoordinationError> {
            Err(CoordinationError)
        }
    }
}
#[cfg(not(target_os = "linux"))]
pub use unsupported::{CoordinationError, Coordinator, RatePolicy};

#[cfg(all(test, target_os = "linux"))]
#[path = "coordination_test.rs"]
mod tests;
