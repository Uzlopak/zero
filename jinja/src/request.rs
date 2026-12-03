use crate::{generation, report, template::Chat, Sink};
use minijinja::{context, Value};
use std::ffi::c_void;
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::{slice, str};

/// A preorder traversal of the simdjson DOM. Strings borrow the parser's storage
/// until render returns. Containers carry their element or field count.
#[repr(C)]
pub struct Node {
    kind: u8,
    number: u64,
    text: *const u8,
    size: usize,
}

fn value(nodes: &mut slice::Iter<'_, Node>) -> Result<Value, String> {
    let n = nodes.next().ok_or("truncated chat request")?;
    Ok(match n.kind {
        b'[' => {
            let items = (0..n.number)
                .map(|_| value(nodes))
                .collect::<Result<Vec<_>, _>>()?;
            Value::from(items)
        }
        b'{' => {
            let pairs = (0..n.number).map(|_| Ok((value(nodes)?, value(nodes)?)));
            pairs.collect::<Result<Value, String>>()?
        }
        b'"' => {
            let bytes = if n.size == 0 { &[] } else { unsafe { slice::from_raw_parts(n.text, n.size) } };
            let s = str::from_utf8(bytes).map_err(|e| e.to_string())?;
            Value::from(s)
        }
        b'l' => Value::from(n.number as i64),
        b'u' => Value::from(n.number),
        b'd' => Value::from(f64::from_bits(n.number)),
        b't' => Value::from(n.number != 0),
        b'n' => Value::from(()),
        _ => return Err("invalid chat request node".into()),
    })
}

#[no_mangle]
pub unsafe extern "C" fn zero_jinja_render_request(
    env: &Chat,
    nodes: *const Node,
    count: usize,
    masked: bool,
    replay: bool,
    path: *const u64,
    path_len: usize,
    sink: Sink,
    span_sink: extern "C" fn(*mut c_void, usize, usize),
    path_sink: extern "C" fn(*mut c_void, *const u64, usize),
    output: *mut c_void,
) -> u8 {
    use minijinja::{Error, ErrorKind, value::merge_maps};
    let result = catch_unwind(AssertUnwindSafe(|| -> Result<generation::Rendered, Error> {
        let mut nodes = slice::from_raw_parts(nodes, count).iter();
        let request = value(&mut nodes).map_err(|e| Error::new(ErrorKind::InvalidOperation, e))?;
        if nodes.next().is_some() {
            return Err(Error::new(ErrorKind::InvalidOperation, "invalid chat request length"));
        }
        let defaults = context! {
            tools => Value::from(()), documents => Value::from(()),
            add_generation_prompt => false, reasoning_effort => 0,
        };
        let mut messages = Vec::new();
        for message in request.get_attr("messages")?.try_iter()? {
            let mut normalized = message.clone();
            for key in ["reasoning_content", "thinking", "reasoning"] {
                let v = message.get_attr(key)?;
                if !v.is_undefined() && !v.is_none() {
                    normalized = merge_maps([context! { thinking => v.clone() }, message.clone(), context! { reasoning_content => v }]);
                    break;
                }
            }
            messages.push(normalized);
        }
        let context = merge_maps([defaults, request, context! { messages => messages }]);
        let expected = replay.then(|| if path_len == 0 { &[][..] } else { slice::from_raw_parts(path, path_len) });
        generation::render(env, context, masked, expected)
    }));
    match result {
        Ok(Ok(render)) => {
            report(sink, output, &render.text);
            for (start, end) in render.spans { span_sink(output, start, end); }
            if !render.decisions.is_empty() { path_sink(output, render.decisions.as_ptr(), render.decisions.len()); }
            0
        }
        Ok(Err(err)) => {
            report(sink, output, &err.to_string());
            let mut cause = std::error::Error::source(&err);
            while let Some(e) = cause {
                if e.is::<crate::template::UserRejection>() { return 2; }
                cause = e.source();
            }
            1
        }
        Err(_) => {
            report(sink, output, "failed to render the chat request");
            1
        }
    }
}
