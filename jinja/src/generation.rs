use minijinja::value::Kwargs;
use minijinja::{Environment, Error, ErrorKind, State, Value};
use std::collections::hash_map::RandomState;
use std::hash::BuildHasher;
use std::io::{self, Write};
use std::sync::{Arc, Mutex};

pub fn body(state: &State, kwargs: Kwargs) -> Result<Value, Error> {
    let caller: Value = kwargs.get("caller")?;
    kwargs.assert_all_used()?;
    caller.call(state, &[])
}

pub struct Rendered {
    pub text: String,
    pub spans: Vec<(usize, usize)>,
}

pub fn render(env: &Environment, context: Value, masked: bool) -> Result<Rendered, Error> {
    if !masked {
        return Ok(Rendered { text: env.get_template("chat")?.render(context)?, spans: Vec::new() });
    }

    // Observe the unmodified output and record each call block at the current
    // write position, as Transformers' AssistantTracker does.
    #[derive(Default)]
    struct Capture { bytes: Vec<u8>, blocks: Vec<(usize, String)> }
    struct Writer(Arc<Mutex<Capture>>);
    impl Write for Writer {
        fn write(&mut self, data: &[u8]) -> io::Result<usize> {
            self.0.lock().unwrap().bytes.extend_from_slice(data);
            Ok(data.len())
        }
        fn flush(&mut self) -> io::Result<()> { Ok(()) }
    }
    let capture = Arc::new(Mutex::new(Capture::default()));
    let record = capture.clone();
    let mut observer = env.clone();
    observer.add_function("__zero_generation", move |state: &State, kwargs: Kwargs| {
        let value = body(state, kwargs)?;
        let mut output = record.lock().unwrap();
        let start = output.bytes.len();
        output.blocks.push((start, value.to_string()));
        Ok(value)
    });
    observer.get_template("chat")?.render_captured_to(context.clone(), Writer(capture.clone()))?;
    let Capture { bytes, blocks } = std::mem::take(&mut *capture.lock().unwrap());
    let text = String::from_utf8(bytes)
        .map_err(|e| Error::new(ErrorKind::InvalidOperation, "invalid render output").with_source(e))?;
    let mut spans = Vec::new();
    let mut buffered = false;
    for (start, block) in blocks {
        if block.is_empty() { continue; }
        let tail = &text[start..];
        let len = if tail.starts_with(&block) {
            block.len()
        } else {
            buffered = true;
            // Transformers records character offsets. Convert its end position
            // to a UTF-8 byte offset in the actual output.
            tail.char_indices().nth(block.chars().count()).map_or(tail.len(), |(i, _)| i)
        };
        if len > 0 { spans.push((start, start + len)); }
    }
    // A capture or macro may buffer a prefix before the generation block. Replay
    // with boundaries to locate emitted bytes in that case. The first render owns
    // the tokenized text even if a template computes a value from captured text.
    if buffered {
        if let Ok(located) = locate_buffered(env, context) {
            if located.text == text { return Ok(located); }
        }
    }
    Ok(Rendered { text, spans })
}

fn locate_buffered(env: &Environment, context: Value) -> Result<Rendered, Error> {
    // A render-local delimiter follows output through macro captures and includes.
    // Request strings can contain arbitrary Unicode, including NUL and control-token text.
    let delimiter = format!("\0[{}]\0", RandomState::new().hash_one(0u8));
    let mark = delimiter.clone();
    let mut tracked = env.clone();
    tracked.add_function("__zero_generation", move |state: &State, kwargs: Kwargs| {
        let value = body(state, kwargs)?;
        Ok(format!("{mark}+{value}{mark}-"))
    });
    let output = tracked.get_template("chat")?.render(context)?;
    let mut text = String::with_capacity(output.len());
    let mut spans = Vec::new();
    let mut rest = output.as_str();
    let mut depth = 0usize;
    let mut start = 0;
    while let Some((before, after)) = rest.split_once(&delimiter) {
        text.push_str(before);
        if let Some(tail) = after.strip_prefix('+') {
            if depth == 0 { start = text.len(); }
            depth += 1;
            rest = tail;
        } else if let Some(tail) = after.strip_prefix('-').filter(|_| depth > 0) {
            depth -= 1;
            if depth == 0 && start < text.len() { spans.push((start, text.len())); }
            rest = tail;
        } else {
            return Err(Error::new(ErrorKind::InvalidOperation, "invalid generation boundary"));
        }
    }
    if depth != 0 {
        return Err(Error::new(ErrorKind::InvalidOperation, "unclosed generation boundary"));
    }
    text.push_str(rest);
    Ok(Rendered { text, spans })
}
