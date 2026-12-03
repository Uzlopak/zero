use minijinja::{Environment, Error, ErrorKind, Value};
use std::cell::RefCell;

enum Tape { Record(Vec<u64>), Replay { path: Vec<u64>, next: usize } }
thread_local! { static TAPE: RefCell<Option<Tape>> = const { RefCell::new(None) }; }

fn mismatch() -> Error {
    Error::new(ErrorKind::InvalidOperation, "cannot align template branches during provenance tracing")
}

// An instrumented predicate evaluates normally on the authoritative render.
// Replays follow the decision made at that exact site, even when a temporary
// tracking marker would have changed a string comparison or its truth value.
pub fn condition(value: Value, id: u64) -> Result<bool, Error> {
    TAPE.with_borrow_mut(|tape| match tape {
        Some(Tape::Record(path)) => {
            let truth = value.is_true();
            path.push((id << 1) | u64::from(truth));
            Ok(truth)
        }
        Some(Tape::Replay { path, next }) => {
            let decision = path.get(*next).ok_or_else(mismatch)?;
            if decision >> 1 != id { return Err(mismatch()); }
            *next += 1;
            Ok(decision & 1 != 0)
        }
        None => Ok(value.is_true()),
    })
}

struct Scope(Option<Tape>);
impl Drop for Scope {
    fn drop(&mut self) { TAPE.set(self.0.take()); }
}

pub fn render(env: &Environment, context: Value, expected: Option<&[u64]>) -> Result<(String, Vec<u64>), Error> {
    let tape = match expected {
        Some(path) => Tape::Replay { path: path.to_vec(), next: 0 },
        None => Tape::Record(Vec::new()),
    };
    let _scope = Scope(TAPE.replace(Some(tape)));
    let text = env.get_template("chat")?.render(context)?;
    match TAPE.take() {
        Some(Tape::Record(path)) => Ok((text, path)),
        Some(Tape::Replay { path, next }) if path.len() == next => Ok((text, Vec::new())),
        _ => Err(mismatch()),
    }
}
