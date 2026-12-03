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
            let bytes = unsafe { slice::from_raw_parts(n.text, n.size) };
            let s = str::from_utf8(bytes).map_err(|e| e.to_string())?;
            // Double literal '<' even in JSON keys. Inkling's JSON filter preserves
            // this spelling, so tokenization can undo it after template evaluation.
            Value::from(s.replace('<', "<<"))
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
    sink: Sink,
    span_sink: extern "C" fn(*mut c_void, usize, usize),
    output: *mut c_void,
) -> bool {
    let result = catch_unwind(AssertUnwindSafe(|| -> Result<generation::Rendered, String> {
        let mut nodes = slice::from_raw_parts(nodes, count).iter();
        let request = value(&mut nodes)?;
        if nodes.next().is_some() {
            return Err("invalid chat request length".into());
        }
        let defaults = context! {
            tools => Value::from(()), documents => Value::from(()),
            add_generation_prompt => false, reasoning_effort => 0,
        };
        let context = minijinja::value::merge_maps([defaults, request]);
        generation::render(env, context, masked).map_err(|e| e.to_string())
    }));
    match result {
        Ok(Ok(render)) => {
            report(sink, output, &render.text);
            for (start, end) in render.spans { span_sink(output, start, end); }
            true
        }
        Ok(Err(err)) => {
            report(sink, output, &err);
            false
        }
        Err(_) => {
            report(sink, output, "failed to render the chat request");
            false
        }
    }
}
