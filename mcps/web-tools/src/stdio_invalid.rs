//! Recognize a narrow, correlatable class of otherwise invalid stdio requests.
use rmcp::model::{ClientJsonRpcMessage, ClientRequest, JsonRpcMessage, RequestId};
use serde::de::{IgnoredAny, MapAccess, Visitor};
use std::fmt;

// Match rmcp's default newline-delimited frame limit. Larger frames are left
// to the transport's own bounded oversized-message handling.
const MAX_FRAME: usize = 16 * 1024 * 1024;

struct OriginalId;
impl<'de> Visitor<'de> for OriginalId {
    type Value = (Option<RequestId>, usize);

    fn expecting(&self, formatter: &mut fmt::Formatter<'_>) -> fmt::Result {
        formatter.write_str("a JSON-RPC request object")
    }

    fn visit_map<A: MapAccess<'de>>(self, mut map: A) -> Result<Self::Value, A::Error> {
        let mut keys = 0;
        let mut id = None;
        while let Some(key) = map.next_key::<String>()? {
            keys += 1;
            if key == "id" {
                id = Some(map.next_value::<RequestId>()?);
            } else {
                map.next_value::<IgnoredAny>()?;
            }
        }
        Ok((id, keys))
    }
}

/// Return an ID only for a valid tools/call envelope whose sole decoding
/// obstacle is one or more JSON numbers outside serde_json's numeric range.
pub(crate) fn invalid_numeric_request(line: &[u8]) -> Option<RequestId> {
    use serde::de::Deserializer as _;

    if line.len() > MAX_FRAME {
        return None;
    }
    let line = line.strip_prefix(b"\xef\xbb\xbf").unwrap_or(line);

    // Only tokens outside strings are examined; the full sanitized parse
    // below rejects malformed syntax, UTF-8 and unpaired surrogate escapes.
    let mut sanitized: Option<Vec<u8>> = None;
    let mut i = 0;
    let mut in_string = false;
    let mut escaped = false;
    while i < line.len() {
        let byte = line[i];
        if in_string {
            if let Some(output) = &mut sanitized {
                output.push(byte);
            }
            if escaped {
                escaped = false;
            } else if byte == b'\\' {
                escaped = true;
            } else if byte == b'"' {
                in_string = false;
            }
            i += 1;
        } else if byte == b'"' {
            in_string = true;
            if let Some(output) = &mut sanitized {
                output.push(byte);
            }
            i += 1;
        } else if byte == b'-' || byte.is_ascii_digit() {
            let start = i;
            i += 1;
            while i < line.len()
                && (line[i].is_ascii_digit() || matches!(line[i], b'.' | b'e' | b'E' | b'+' | b'-'))
            {
                i += 1;
            }
            let token = &line[start..i];
            // Only exponents or very long mantissas can exceed f64's range.
            // Ask serde_json itself for those rare tokens: its rounding near
            // f64::MAX can differ from Rust's `str::parse::<f64>()`.
            let suspect = token.len() >= 309 || token.contains(&b'e') || token.contains(&b'E');
            let overflow = suspect
                && serde_json::from_slice::<serde_json::Number>(token)
                    .is_err_and(|error| error.to_string().starts_with("number out of range"));
            if overflow {
                let output = sanitized.get_or_insert_with(|| {
                    let mut output = Vec::with_capacity(line.len());
                    output.extend_from_slice(&line[..start]);
                    output
                });
                output.push(b'0');
            } else if let Some(output) = &mut sanitized {
                output.extend_from_slice(token);
            }
        } else {
            if let Some(output) = &mut sanitized {
                output.push(byte);
            }
            i += 1;
        }
    }
    let sanitized = sanitized?;
    let error = serde_json::from_slice::<serde_json::Value>(line).err()?;
    if !error.to_string().starts_with("number out of range") {
        return None;
    }
    // The SDK may ignore unknown fields. Only diagnose frames its actual
    // decoder will drop, so a valid request cannot also receive this error.
    let error = serde_json::from_slice::<ClientJsonRpcMessage>(line).err()?;
    if !error.is_syntax() || !error.to_string().starts_with("number out of range") {
        return None;
    }
    let value: serde_json::Value = serde_json::from_slice(&sanitized).ok()?;
    let object = value.as_object()?;
    if object.contains_key("result") || object.contains_key("error") {
        return None;
    }
    let distinct_keys = object.len();
    drop(value);
    let mut original = serde_json::Deserializer::from_slice(line);
    let (id, keys) = original.deserialize_map(OriginalId).ok()?;
    original.end().ok()?;
    if keys != distinct_keys {
        return None;
    }
    let id = id?;
    let message: ClientJsonRpcMessage = serde_json::from_slice(&sanitized).ok()?;
    match message {
        JsonRpcMessage::Request(request)
            if request.id == id && matches!(request.request, ClientRequest::CallToolRequest(_)) =>
        {
            Some(id)
        }
        _ => None,
    }
}

/// Recognize unpaired escaped surrogates only when the rest of the request
/// is a valid, unambiguous tool-call envelope with a recoverable original ID.
pub(crate) fn invalid_unicode_request(line: &[u8]) -> Option<RequestId> {
    use serde::de::Deserializer as _;

    if line.len() > MAX_FRAME {
        return None;
    }
    let line = line.strip_prefix(b"\xef\xbb\xbf").unwrap_or(line);
    fn escape(bytes: &[u8]) -> Option<u16> {
        if bytes.len() < 6 || &bytes[..2] != br"\u" {
            return None;
        }
        bytes[2..6].iter().try_fold(0u16, |n, b| {
            let digit = (*b as char).to_digit(16)?;
            Some(n * 16 + digit as u16)
        })
    }

    let mut sanitized: Option<Vec<u8>> = None;
    let (mut i, mut in_string) = (0, false);
    while i < line.len() {
        let start = i;
        let mut replacement = false;
        if in_string && line[i] == b'\\' {
            if let Some(unit) = escape(&line[i..]) {
                i += 6;
                if (0xd800..=0xdbff).contains(&unit) {
                    if escape(&line[i..]).is_some_and(|next| (0xdc00..=0xdfff).contains(&next)) {
                        i += 6;
                    } else {
                        replacement = true;
                    }
                } else if (0xdc00..=0xdfff).contains(&unit) {
                    replacement = true;
                }
            } else {
                i = (i + 2).min(line.len());
            }
        } else {
            if line[i] == b'"' {
                in_string = !in_string;
            }
            i += 1;
        }
        if replacement {
            let output = sanitized.get_or_insert_with(|| {
                let mut output = Vec::with_capacity(line.len());
                output.extend_from_slice(&line[..start]);
                output
            });
            output.extend_from_slice(br"\ufffd");
        } else if let Some(output) = &mut sanitized {
            output.extend_from_slice(&line[start..i]);
        }
    }
    let sanitized = sanitized?;
    let error = serde_json::from_slice::<ClientJsonRpcMessage>(line).err()?;
    if !error.is_syntax() {
        return None;
    }
    // Both defects may occur in one request. The numeric recognizer fully
    // validates this Unicode-sanitized frame, including duplicate keys.
    if let Some(id) = invalid_numeric_request(&sanitized) {
        let mut original = serde_json::Deserializer::from_slice(line);
        let (original_id, _) = original.deserialize_map(OriginalId).ok()?;
        original.end().ok()?;
        return (original_id == Some(id.clone())).then_some(id);
    }
    let value: serde_json::Value = serde_json::from_slice(&sanitized).ok()?;
    let object = value.as_object()?;
    if object.contains_key("result") || object.contains_key("error") {
        return None;
    }
    let distinct_keys = object.len();
    drop(value);
    let mut original = serde_json::Deserializer::from_slice(line);
    let (id, keys) = original.deserialize_map(OriginalId).ok()?;
    original.end().ok()?;
    if keys != distinct_keys {
        return None;
    }
    let id = id?;
    let message: ClientJsonRpcMessage = serde_json::from_slice(&sanitized).ok()?;
    match message {
        JsonRpcMessage::Request(request)
            if request.id == id && matches!(request.request, ClientRequest::CallToolRequest(_)) =>
        {
            Some(id)
        }
        _ => None,
    }
}

#[cfg(test)]
mod tests {
    use super::{MAX_FRAME, invalid_numeric_request, invalid_unicode_request};
    use rmcp::model::RequestId;

    #[test]
    fn unicode_only_correlates_unambiguous_invalid_tool_calls() {
        for value in [
            r#""\ud800""#,
            r#""\udc00""#,
            r#""\ud800x""#,
            r#"{"\udfff":1}"#,
            r#"["\ud800"]"#,
        ] {
            let input = format!(
                r#"{{"jsonrpc":"2.0","id":7,"method":"tools/call","params":{{"name":"x","arguments":{{"value":{value}}}}}}}"#
            );
            assert_eq!(
                invalid_unicode_request(input.as_bytes()),
                Some(RequestId::Number(7)),
                "{input}"
            );
        }
        for input in [
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud83d\ude00"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"s":"\\ud800"}}}"#,
            r#"{"jsonrpc":"2.0","method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800"}}}"#,
            r#"{"jsonrpc":"2.0","id":"\ud800","method":"tools/call","params":{"name":"x"}}"#,
            r#"{"jsonrpc":"2.0","id":1,"id":1,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"extra":1,"ex\u0074ra":2,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"result":{},"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{"s":"\ud800"}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800","bad":"\q"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud80X"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800"}}} trailing"#,
        ] {
            assert_eq!(invalid_unicode_request(input.as_bytes()), None, "{input}");
        }
        let mixed = br#"{"jsonrpc":"2.0","id":7,"method":"tools/call","params":{"name":"x","arguments":{"s":"\ud800","n":1e400}}}"#;
        assert_eq!(invalid_unicode_request(mixed), Some(RequestId::Number(7)));
        assert_eq!(invalid_unicode_request(&vec![b' '; MAX_FRAME + 1]), None);
    }

    #[test]
    fn identifies_only_correlatable_tool_calls_with_overflowing_numbers() {
        let cases = [
            (
                r#"{"jsonrpc":"2.0","id":100,"method":"tools/call","params":{"name":"agent_run","arguments":{"input":{"score":1e400}}}}"#,
                RequestId::Number(100),
            ),
            (
                r#"{"params":{"name":"agent_run","arguments":{"a":-1E+400,"b":[1e999,2]}},"method":"tools/call","id":"job-1","jsonrpc":"2.0"}"#,
                RequestId::String("job-1".into()),
            ),
            (
                r#"{"jsonrpc":"2.0","method":"tools/call","params":{"name":"agent_run","arguments":{"query":"literal \\\"1e400\\\"","n":1e400}},"id":-1}"#,
                RequestId::Number(-1),
            ),
        ];
        for (input, expected) in &cases {
            assert_eq!(
                invalid_numeric_request(input.as_bytes()),
                Some(expected.clone()),
                "{input}"
            );
        }
        let bom = format!("\u{feff}{}", cases[0].0);
        assert_eq!(
            invalid_numeric_request(bom.as_bytes()),
            Some(RequestId::Number(100))
        );
    }

    #[test]
    fn rejects_notifications_responses_invalid_ids_and_ambiguous_envelopes() {
        for input in [
            r#"{"jsonrpc":"2.0","method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"[{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}]"#,
            r#"{"jsonrpc":"2.0","id":1,"result":{"n":1e400}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","result":{"n":1e400},"params":{"name":"x"}}"#,
            r#"{"jsonrpc":"2.0","id":1e400,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":null,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":true,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"id":2,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"\u0069d":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","method":"tools/list","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"1.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/list","params":{"n":1e400}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":123,"arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":1e400}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","name":"y","arguments":{"n":1e400}}}"#,
        ] {
            assert_eq!(invalid_numeric_request(input.as_bytes()), None, "{input}");
        }
    }

    #[test]
    fn rejects_malformed_input_and_does_not_touch_quoted_or_finite_numbers() {
        for input in [
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e308}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":"1e400"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400,"s":"\ud800"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400,"s":"\udc00"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400,"s":"\q"}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400,"bad":true,}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}} trailing"#,
        ] {
            assert_eq!(invalid_numeric_request(input.as_bytes()), None, "{input}");
        }
        let mut bad = br#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400,"s":""#.to_vec();
        bad.push(0xff);
        bad.extend_from_slice(br#""}}}"#);
        assert_eq!(invalid_numeric_request(&bad), None);
        assert_eq!(invalid_numeric_request(&vec![b' '; MAX_FRAME + 1]), None);
    }

    #[test]
    fn arbitrary_distinct_extensions_are_allowed_but_duplicate_extensions_are_not() {
        let extensions = (0..256)
            .map(|i| format!("\"extra{i}\":null,"))
            .collect::<String>();
        let prefix = format!(
            "{{{extensions}\"jsonrpc\":\"2.0\",\"id\":7,\"method\":\"tools/call\",\"params\":{{\"name\":\"x\",\"arguments\":{{\"n\":1e400}}}}"
        );
        assert_eq!(
            invalid_numeric_request(format!("{prefix}}}").as_bytes()),
            Some(RequestId::Number(7))
        );
        assert_eq!(
            invalid_numeric_request(format!("{prefix},\"extra1\":0}}").as_bytes()),
            None
        );
        assert_eq!(
            invalid_numeric_request(format!("{prefix},\"extra\\u0031\":0}}").as_bytes()),
            None
        );
    }

    #[test]
    fn numeric_range_matches_serde_for_extremes_and_zero() {
        fn request(value: &str) -> String {
            format!(
                r#"{{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{{"name":"x","arguments":{{"n":{value}}}}}}}"#
            )
        }
        for value in [
            "1e+2147483648",
            "1e999999999999999999999999999",
            &"9".repeat(310),
        ] {
            assert!(
                serde_json::from_str::<serde_json::Number>(value).is_err(),
                "{value}"
            );
            assert_eq!(
                invalid_numeric_request(request(value).as_bytes()),
                Some(RequestId::Number(1)),
                "{value}"
            );
        }
        // serde_json's optional float_roundtrip feature changes its behavior
        // at the rounding boundary; the recognizer must follow the actual build.
        for value in [
            "1.7976931348623158e308",
            "17976931348623158e292",
            "-1.7976931348623158e308",
        ] {
            let expected = serde_json::from_str::<serde_json::Value>(value)
                .is_err()
                .then_some(RequestId::Number(1));
            assert_eq!(
                invalid_numeric_request(request(value).as_bytes()),
                expected,
                "{value}"
            );
        }
        for value in [
            "0e999999999999999999999999999",
            "-0e999999999999999999999999999",
            "0e-999999999999999999999999999",
            "1e-2147483649",
            "4e-324",
            "5e-324",
            "1.7976931348623157e308",
        ] {
            assert!(
                serde_json::from_str::<serde_json::Number>(value).is_ok(),
                "{value}"
            );
            assert_eq!(
                invalid_numeric_request(request(value).as_bytes()),
                None,
                "{value}"
            );
        }
        for id in ["1e400", "9223372036854775808", "1.5"] {
            let input = format!(
                r#"{{"jsonrpc":"2.0","id":{id},"method":"tools/call","params":{{"name":"x","arguments":{{"n":1e400}}}}}}"#
            );
            assert_eq!(invalid_numeric_request(input.as_bytes()), None, "{id}");
        }
    }

    #[test]
    fn recognized_frames_are_also_rejected_by_rmcp_decoder() {
        use rmcp::model::ClientJsonRpcMessage;
        for input in [
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{"n":1e400}}}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{}},"extra":1e400}"#,
            r#"{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"x","arguments":{},"extra":1e400}}"#,
        ] {
            if invalid_numeric_request(input.as_bytes()).is_some() {
                let error = serde_json::from_str::<ClientJsonRpcMessage>(input)
                    .expect_err("rmcp would process an extra diagnostic");
                assert!(
                    error.is_syntax() && error.to_string().starts_with("number out of range"),
                    "{error}: {input}"
                );
            }
        }
    }
}

/// Reject duplicate object members, including escaped spellings of the same key.
pub(crate) fn has_duplicate_fields(input: &[u8]) -> bool {
    use serde::de::{DeserializeSeed, Error, SeqAccess};
    struct Check;
    impl<'de> DeserializeSeed<'de> for Check {
        type Value = ();
        fn deserialize<D: serde::Deserializer<'de>>(self, d: D) -> Result<(), D::Error> {
            d.deserialize_any(Check)
        }
    }
    impl<'de> Visitor<'de> for Check {
        type Value = ();
        fn expecting(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
            f.write_str("JSON value")
        }
        fn visit_bool<E: Error>(self, _: bool) -> Result<(), E> {
            Ok(())
        }
        fn visit_i64<E: Error>(self, _: i64) -> Result<(), E> {
            Ok(())
        }
        fn visit_u64<E: Error>(self, _: u64) -> Result<(), E> {
            Ok(())
        }
        fn visit_f64<E: Error>(self, _: f64) -> Result<(), E> {
            Ok(())
        }
        fn visit_str<E: Error>(self, _: &str) -> Result<(), E> {
            Ok(())
        }
        fn visit_string<E: Error>(self, _: String) -> Result<(), E> {
            Ok(())
        }
        fn visit_unit<E: Error>(self) -> Result<(), E> {
            Ok(())
        }
        fn visit_none<E: Error>(self) -> Result<(), E> {
            Ok(())
        }
        fn visit_seq<A: SeqAccess<'de>>(self, mut a: A) -> Result<(), A::Error> {
            while a.next_element_seed(Check)?.is_some() {}
            Ok(())
        }
        fn visit_map<A: MapAccess<'de>>(self, mut a: A) -> Result<(), A::Error> {
            let mut keys = std::collections::HashSet::new();
            while let Some(key) = a.next_key::<String>()? {
                if !keys.insert(key) {
                    return Err(A::Error::custom("duplicate field"));
                }
                a.next_value_seed(Check)?;
            }
            Ok(())
        }
    }
    let mut de = serde_json::Deserializer::from_slice(input);
    Check
        .deserialize(&mut de)
        .is_err_and(|e| e.to_string().starts_with("duplicate field"))
}

/// Detect duplicates hidden behind a number outside serde's range or an
/// unpaired surrogate. The sanitized frame is used only to fail closed, never
/// to recover an ID or to dispatch a message.
pub(crate) fn has_sanitized_duplicate_fields(line: &[u8]) -> bool {
    sanitize_unrepresentable(line).is_some_and(|out| has_duplicate_fields(&out))
}

/// Sanitize unrepresentable payload values for envelope classification only.
/// This must never be used to recover an ID or dispatch a message.
pub(crate) fn sanitize_unrepresentable(line: &[u8]) -> Option<Vec<u8>> {
    if line.len() > MAX_FRAME {
        return None;
    }
    fn unit(bytes: &[u8]) -> Option<u16> {
        if bytes.len() < 6 || &bytes[..2] != br"\u" {
            return None;
        }
        bytes[2..6].iter().try_fold(0u16, |n, b| {
            Some(n * 16 + (*b as char).to_digit(16)? as u16)
        })
    }
    let mut out = Vec::with_capacity(line.len());
    let mut i = 0;
    let mut string = false;
    let mut changed = false;
    while i < line.len() {
        if string && line[i] == b'\\' {
            if let Some(value) = unit(&line[i..]) {
                if (0xd800..=0xdbff).contains(&value)
                    && unit(&line[i + 6..]).is_some_and(|u| (0xdc00..=0xdfff).contains(&u))
                {
                    out.extend_from_slice(&line[i..i + 12]);
                    i += 12;
                } else if (0xd800..=0xdfff).contains(&value) {
                    out.extend_from_slice(br"\ufffd");
                    changed = true;
                    i += 6;
                } else {
                    out.extend_from_slice(&line[i..i + 6]);
                    i += 6;
                }
            } else {
                let end = (i + 2).min(line.len());
                out.extend_from_slice(&line[i..end]);
                i = end;
            }
        } else if line[i] == b'"' {
            string = !string;
            out.push(line[i]);
            i += 1;
        } else if !string && (line[i] == b'-' || line[i].is_ascii_digit()) {
            let start = i;
            i += 1;
            while i < line.len()
                && (line[i].is_ascii_digit() || matches!(line[i], b'.' | b'e' | b'E' | b'+' | b'-'))
            {
                i += 1;
            }
            let token = &line[start..i];
            let suspect = token.len() >= 309 || token.contains(&b'e') || token.contains(&b'E');
            if suspect
                && serde_json::from_slice::<serde_json::Number>(token)
                    .is_err_and(|e| e.to_string().starts_with("number out of range"))
            {
                out.push(b'0');
                changed = true;
            } else {
                out.extend_from_slice(token);
            }
        } else {
            out.push(line[i]);
            i += 1;
        }
    }
    changed.then_some(out)
}
