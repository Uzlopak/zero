use std::time::Instant;
fn main() {
    let table = std::env::args().nth(1).as_deref() == Some("table");
    let mut html =
        String::from("<html><head><title>Memory probe</title></head><body><main><h1>Article</h1>");
    if table {
        html.push_str("<table><tr><th rowspan='2'>Label</th><td>Value</td></tr><tr><td>More</td></tr></table>");
    }
    let paragraph = "A complete paragraph containing useful information about the subject, with plain words and enough detail to read. ";
    for i in 0..8000 {
        html.push_str(&format!("<p>{i} {paragraph}{paragraph}</p>"));
    }
    html.push_str("</main></body></html>");
    let start = Instant::now();
    let result =
        zero_web_tools::extraction::extract("https://example.org/article", "text/html", &html)
            .unwrap();
    let elapsed = start.elapsed().as_millis();
    let status = std::fs::read_to_string("/proc/self/status").unwrap();
    let peak = status
        .lines()
        .find(|line| line.starts_with("VmHWM:"))
        .unwrap_or("unknown");
    println!(
        "table={table} input={} text={} elapsed_ms={elapsed} {peak}",
        html.len(),
        result.text.len()
    );
}
