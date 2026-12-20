use zero_web_tools::decoding::decode;
use zero_web_tools::extraction::extract;

fn utf16le(text: &str) -> Vec<u8> {
    text.encode_utf16().flat_map(u16::to_le_bytes).collect()
}

#[test]
fn document_charset_precedence_matches_typescript_cases() {
    let cases: Vec<(&str, Vec<u8>)> = vec![
        (
            "text/plain; charset=\"ISO-8859-1\"",
            b"Caf\xe9 M\xfcnchen".to_vec(),
        ),
        ("text/markdown; charset=UTF-16LE", utf16le("Café München")),
        (
            "text/html",
            b"<meta charset=windows-1252><p>Caf\xe9 M\xfcnchen</p>".to_vec(),
        ),
        (
            "text/html;charset=windows-1252",
            b"<meta charset=utf-8><p>Caf\xe9 M\xfcnchen</p>".to_vec(),
        ),
        (
            "text/html;charset=windows-1252",
            "\u{feff}<p>Café München</p>".as_bytes().to_vec(),
        ),
        ("text/html", "<p>Café München</p>".as_bytes().to_vec()),
    ];
    for (content_type, bytes) in cases {
        let body = decode(&bytes, content_type);
        let mime = content_type.split(';').next().unwrap().trim();
        let page = extract("https://docs.test/guide", mime, &body).unwrap();
        assert_eq!(page.text, "Café München", "{content_type}");
    }
}

#[test]
fn xml_examples_do_not_override_plain_text_or_markdown_charset() {
    let example = "<?xml version=\"1.0\" encoding=\"windows-1252\"?>\nCafé — 東京";
    for content_type in ["text/plain", "text/markdown"] {
        assert_eq!(decode(example.as_bytes(), content_type), example);
        let bytes = utf16le(&format!("\u{feff}{example}"));
        assert_eq!(
            decode(&bytes, &format!("{content_type}; charset=windows-1252")),
            example
        );
    }
    let xml = b"<?xml version=\"1.0\" encoding=\"windows-1252\"?><html><body><p>Caf\xe9</p></body></html>";
    let body = decode(xml, "application/xhtml+xml");
    assert_eq!(
        extract("https://docs.test/guide", "application/xhtml+xml", &body)
            .unwrap()
            .text,
        "Café"
    );
}

#[test]
fn decodes_transport_and_html_meta_but_not_meta_in_plain_text() {
    let latin = b"<meta charset=windows-1252><p>caf\xe9</p>";
    assert!(decode(latin, "text/html").contains("café"));
    assert!(decode(b"caf\xe9", "text/plain; charset=windows-1252").contains("café"));
    assert!(decode(latin, "text/plain").contains('\u{fffd}'));
}

#[test]
fn bom_overrides_a_conflicting_transport_charset() {
    assert_eq!(
        decode(b"\xef\xbb\xbfhello", "text/plain; charset=windows-1252"),
        "hello"
    );
    assert_eq!(decode(b"\xff\xfeh\0i\0", "text/plain; charset=utf-8"), "hi");
}

#[test]
fn xml_declarations_and_utf16_signatures_are_only_used_for_html_and_xml() {
    let xml = b"<?xml version='1.0' encoding='windows-1252'?><p>caf\xe9</p>";
    assert!(decode(xml, "application/xhtml+xml").contains("café"));
    assert!(decode(xml, "text/html").contains("café"));
    assert!(decode(xml, "text/plain").contains('\u{fffd}'));
    let utf16 = b"<\0?\0x\0m\0l\0 \0?\0>\0";
    assert!(decode(utf16, "application/xhtml+xml").starts_with("<?xml"));
}
