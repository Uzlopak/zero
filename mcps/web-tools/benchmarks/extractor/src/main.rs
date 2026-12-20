use serde_json::{Value, json};
use std::{
    io::{self, BufRead, Write},
    time::Instant,
};

fn main() {
    let stdin = io::stdin();
    let mut stdout = io::BufWriter::new(io::stdout().lock());
    for line in stdin.lock().lines() {
        let line = line.expect("read input");
        let input: Value = serde_json::from_str(&line).expect("benchmark input JSON");
        let id = input["id"].as_u64().expect("benchmark id");
        if input["ping"] == true {
            writeln!(&mut stdout, "{}", json!({"id":id})).expect("write ping");
            stdout.flush().expect("flush");
            continue;
        }
        let start = Instant::now();
        let result = zero_web_tools::extraction::extract(
            input["url"].as_str().expect("url"),
            input["type"].as_str().expect("content type"),
            input["body"].as_str().expect("body"),
        );
        let elapsed_ms = start.elapsed().as_secs_f64() * 1000.0;
        let value = match result {
            Ok(page) => {
                json!({"id":id,"elapsed_ms":elapsed_ms,"page":{"title":page.title,"text":page.text,"author":page.author,"published":page.published,"links":page.links}})
            }
            Err(error) => json!({"id":id,"elapsed_ms":elapsed_ms,"error":error}),
        };
        serde_json::to_writer(&mut stdout, &value).expect("write output");
        writeln!(&mut stdout).expect("write newline");
        stdout.flush().expect("flush");
    }
}
