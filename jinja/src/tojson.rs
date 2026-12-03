use minijinja::value::{ArgType, Kwargs, ValueKind};
use minijinja::{Error, ErrorKind, Value};
use std::ffi::c_void;
use std::ptr::NonNull;
use std::{slice, str};

extern "C" {
    fn zero_json_create() -> *mut c_void;
    fn zero_json_free(writer: *mut c_void);
    fn zero_json_raw(writer: *mut c_void, text: *const u8, size: usize);
    fn zero_json_string(writer: *mut c_void, text: *const u8, size: usize, ensure_ascii: bool);
    fn zero_json_indent(writer: *mut c_void, unit: *const u8, size: usize, count: usize) -> bool;
    fn zero_json_double(writer: *mut c_void, number: f64);
    fn zero_json_view(writer: *const c_void, size: &mut usize) -> *const u8;
}

struct Writer(NonNull<c_void>);

impl Drop for Writer {
    fn drop(&mut self) {
        unsafe { zero_json_free(self.0.as_ptr()) };
    }
}

fn invalid(message: &str) -> Error {
    Error::new(ErrorKind::InvalidOperation, message.to_owned())
}

impl Writer {
    fn raw(&mut self, text: &str) {
        unsafe { zero_json_raw(self.0.as_ptr(), text.as_ptr(), text.len()) };
    }

    fn string(&mut self, text: &str, ensure_ascii: bool) {
        unsafe { zero_json_string(self.0.as_ptr(), text.as_ptr(), text.len(), ensure_ascii) };
    }

    fn finish(&self) -> Result<String, Error> {
        let mut size = 0;
        let ptr = unsafe { zero_json_view(self.0.as_ptr(), &mut size) };
        if ptr.is_null() {
            return Err(invalid("simdjson could not allocate the output buffer"));
        }
        let bytes = unsafe { slice::from_raw_parts(ptr, size) };
        str::from_utf8(bytes)
            .map(str::to_owned)
            .map_err(|_| invalid("invalid UTF-8 in JSON output"))
    }
}

struct Format<'a> {
    sort: bool,
    ensure_ascii: bool,
    indent: Option<(&'a str, usize)>,
    item: &'a str,
    key: &'a str,
}

impl Format<'_> {
    fn newline(&self, out: &mut Writer, depth: usize) -> Result<(), Error> {
        if let Some((unit, width)) = self.indent {
            let count = width.checked_mul(depth);
            if !count.is_some_and(|count| unsafe {
                zero_json_indent(out.0.as_ptr(), unit.as_ptr(), unit.len(), count)
            }) {
                return Err(invalid("tojson indentation is too large"));
            }
        }
        Ok(())
    }

    fn entries(
        &self,
        out: &mut Writer,
        items: impl Iterator<Item = Value>,
        object: Option<&Value>,
        depth: usize,
    ) -> Result<(), Error> {
        let mut first = true;
        for item in items {
            if !first {
                out.raw(self.item);
            }
            first = false;
            self.newline(out, depth + 1)?;
            if let Some(map) = object {
                let key = item
                    .as_str()
                    .ok_or_else(|| invalid("expected a string JSON key"))?;
                out.string(key, self.ensure_ascii);
                out.raw(self.key);
                self.write(out, &map.get_item(&item)?, depth + 1)?;
            } else {
                self.write(out, &item, depth + 1)?;
            }
        }
        if !first {
            self.newline(out, depth)?;
        }
        Ok(())
    }

    fn write(&self, out: &mut Writer, value: &Value, depth: usize) -> Result<(), Error> {
        if depth > 128 {
            return Err(invalid("tojson nesting exceeds 128 levels"));
        }
        match value.kind() {
            ValueKind::None => out.raw("null"),
            ValueKind::Bool => out.raw(if value.is_true() { "true" } else { "false" }),
            ValueKind::String => out.string(
                value
                    .as_str()
                    .ok_or_else(|| invalid("invalid JSON string"))?,
                self.ensure_ascii,
            ),
            ValueKind::Number if value.is_integer() => out.raw(&value.to_string()),
            ValueKind::Number => {
                let number = f64::try_from(value.clone())?;
                if !number.is_finite() {
                    return Err(invalid("non-finite JSON number"));
                }
                unsafe { zero_json_double(out.0.as_ptr(), number) };
            }
            ValueKind::Seq | ValueKind::Iterable => {
                out.raw("[");
                self.entries(out, value.try_iter()?, None, depth)?;
                out.raw("]");
            }
            ValueKind::Map => {
                out.raw("{");
                if self.sort {
                    let mut keys: Vec<_> = value.try_iter()?.collect();
                    keys.sort();
                    self.entries(out, keys.into_iter(), Some(value), depth)?;
                } else {
                    self.entries(out, value.try_iter()?, Some(value), depth)?;
                }
                out.raw("}");
            }
            _ => return Err(invalid("value cannot be encoded as JSON")),
        }
        Ok(())
    }
}

fn option<'a, T: ArgType<'a, Output = T>>(
    positional: &'a [Value],
    args: &'a Kwargs,
    index: usize,
    name: &'static str,
) -> Result<Option<T>, Error> {
    if let Some(value) = positional.get(index) {
        if args.has(name) {
            return Err(Error::new(
                ErrorKind::TooManyArguments,
                format!("duplicate tojson argument '{name}'"),
            ));
        }
        Option::<T>::from_value(Some(value))
    } else if args.has(name) {
        args.get(name)
    } else {
        Ok(None)
    }
}

pub fn tojson(value: Value, positional: &[Value], args: Kwargs) -> Result<String, Error> {
    if positional.len() > 4 {
        return Err(Error::from(ErrorKind::TooManyArguments));
    }
    let ensure_ascii =
        option::<&Value>(positional, &args, 0, "ensure_ascii")?.is_some_and(Value::is_true);
    let indent = match option::<&Value>(positional, &args, 1, "indent")? {
        None => None,
        Some(v) if v.kind() == ValueKind::Bool => Some((" ", usize::from(v.is_true()))),
        Some(v) if v.is_integer() => {
            let count = i128::try_from(v.clone())?.max(0);
            Some((
                " ",
                usize::try_from(count).map_err(|_| invalid("tojson indentation is too large"))?,
            ))
        }
        Some(v) => Some((
            v.as_str()
                .ok_or_else(|| invalid("tojson indent must be an integer or string"))?,
            1,
        )),
    };
    let separators = option::<Vec<String>>(positional, &args, 2, "separators")?;
    let sort = option::<&Value>(positional, &args, 3, "sort_keys")?.is_some_and(Value::is_true);
    let (item, key) = match separators.as_deref() {
        None if indent.is_some() => (",", ": "),
        None => (", ", ": "),
        Some([item, key]) => (item.as_str(), key.as_str()),
        _ => return Err(invalid("tojson expects two separators")),
    };
    args.assert_all_used()?;
    let ptr = NonNull::new(unsafe { zero_json_create() })
        .ok_or_else(|| invalid("could not create simdjson writer"))?;
    let mut out = Writer(ptr);
    Format {
        sort,
        ensure_ascii,
        indent,
        item,
        key,
    }
    .write(&mut out, &value, 0)?;
    out.finish()
}
