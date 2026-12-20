//! Decode document bytes with BOM and transport charset taking precedence over
//! the HTML meta prescan. Plain text does not interpret HTML declarations.
use dom_smoothie::dom_query::Document;
use encoding_rs::{Encoding, UTF_8, UTF_16BE, UTF_16LE, WINDOWS_1252};

fn label(label: &str) -> Option<&'static Encoding> {
    Encoding::for_label(label.trim().as_bytes())
}
fn charset(content_type: &str) -> Option<&'static Encoding> {
    content_type
        .parse::<mime::Mime>()
        .ok()?
        .get_param(mime::CHARSET)
        .and_then(|v| label(v.as_str()))
}

pub fn decode(bytes: &[u8], content_type: &str) -> String {
    if let Some((encoding, skip)) = Encoding::for_bom(bytes) {
        return encoding.decode(&bytes[skip..]).0.into_owned();
    }
    let mime = content_type
        .split(';')
        .next()
        .unwrap_or("")
        .trim()
        .to_ascii_lowercase();
    let mut encoding = charset(content_type);
    if encoding.is_none() && matches!(mime.as_str(), "text/html" | "application/xhtml+xml") {
        if bytes.starts_with(b"<\0?\0x\0") {
            encoding = Some(UTF_16LE);
        } else if bytes.starts_with(b"\0<\0?\0x") {
            encoding = Some(UTF_16BE);
        }
    }
    if encoding.is_none() && mime == "text/html" {
        let sample = String::from_utf8_lossy(&bytes[..bytes.len().min(1024)]);
        let doc = Document::from(sample.as_ref());
        for meta in doc.select("meta").nodes() {
            let direct = meta.attr("charset").and_then(|s| label(&s));
            let content = if meta
                .attr("http-equiv")
                .is_some_and(|s| s.eq_ignore_ascii_case("content-type"))
            {
                meta.attr("content").and_then(|s| charset(&s))
            } else {
                None
            };
            if let Some(found) = direct.or(content) {
                encoding = Some(if found == UTF_16LE || found == UTF_16BE {
                    UTF_8
                } else if found.name() == "x-user-defined" {
                    WINDOWS_1252
                } else {
                    found
                });
                break;
            }
        }
    }
    if encoding.is_none()
        && matches!(mime.as_str(), "text/html" | "application/xhtml+xml")
        && bytes.starts_with(b"<?xml")
    {
        if let Some(end) = bytes.windows(2).position(|w| w == b"?>") {
            let declaration = String::from_utf8_lossy(&bytes[..end]);
            static XML_ENCODING: std::sync::OnceLock<regex::Regex> = std::sync::OnceLock::new();
            let regex = XML_ENCODING.get_or_init(|| {
                regex::Regex::new(r#"\sencoding\s*=\s*(?:\"([^\"]+)\"|'([^']+)')"#)
                    .expect("valid regex")
            });
            if let Some(matches) = regex.captures(&declaration) {
                encoding = matches
                    .get(1)
                    .or_else(|| matches.get(2))
                    .and_then(|v| label(v.as_str()));
            }
        }
    }
    encoding.unwrap_or(UTF_8).decode(bytes).0.into_owned()
}
