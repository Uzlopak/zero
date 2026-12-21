use serde_json::{Value, json};
use std::io::{BufRead, BufReader, Write};
use std::process::{Command, Stdio};

#[test]
fn stdio_initializes_lists_and_executes_the_tool() {
    let mut child = Command::new(env!("CARGO_BIN_EXE_zero-calculator"))
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .unwrap();
    let mut input = child.stdin.take().unwrap();
    let mut output = BufReader::new(child.stdout.take().unwrap());
    fn send(input: &mut impl Write, value: Value) {
        writeln!(input, "{value}").unwrap();
        input.flush().unwrap();
    }
    fn read(output: &mut impl BufRead) -> Value {
        let mut line = String::new();
        assert!(output.read_line(&mut line).unwrap() > 0);
        serde_json::from_str(&line).unwrap()
    }
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-03-26","capabilities":{},"clientInfo":{"name":"test","version":"1"}}}),
    );
    assert_eq!(read(&mut output)["id"], 1);
    send(
        &mut input,
        json!({"jsonrpc":"2.0","method":"notifications/initialized"}),
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}),
    );
    let listed = read(&mut output);
    assert_eq!(listed["result"]["tools"][0]["name"], "calculate");
    let input_file: Value = serde_json::from_str(
        &std::fs::read_to_string(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/schemas/calculate.schema.json"
        ))
        .unwrap(),
    )
    .unwrap();
    let output_file: Value = serde_json::from_str(
        &std::fs::read_to_string(concat!(
            env!("CARGO_MANIFEST_DIR"),
            "/schemas/calculate.output.schema.json"
        ))
        .unwrap(),
    )
    .unwrap();
    assert_eq!(listed["result"]["tools"][0]["inputSchema"], input_file);
    assert_eq!(listed["result"]["tools"][0]["outputSchema"], output_file);
    let schema = &listed["result"]["tools"][0]["inputSchema"];
    let validator = jsonschema::validator_for(schema).unwrap();
    for (args, valid) in [
        (json!({"expression":"1"}), true),
        (
            json!({"expression":"1", "operation":"base", "toBase":16}),
            true,
        ),
        (
            json!({"expression":"x=1", "operation":"solve", "variable":"x"}),
            true,
        ),
        (json!({"expression":"1", "operation":"base"}), false),
        (
            json!({"expression":"1", "operation":"base", "toBase":16, "variable":"x"}),
            false,
        ),
        (
            json!({"expression":"1", "operation":"evaluate", "fromBase":10}),
            false,
        ),
        (
            json!({"expression":"1", "operation":"solve", "toBase":10}),
            false,
        ),
        (json!({"expression":"1", "variable":"x"}), false),
        (
            json!({"expression":"72", "operation":"convert", "fromUnit":"km/h", "toUnit":"m/s"}),
            true,
        ),
        (
            json!({"expression":"72", "operation":"convert", "fromUnit":"km/h"}),
            false,
        ),
        (json!({"expression":"1", "fromUnit":"m"}), false),
        (json!({"expression":"x^2-1", "operation":"factor"}), true),
        (
            json!({"expression":"sqrt(2)", "operation":"approximate", "precision":50}),
            true,
        ),
        (
            json!({"expression":"1", "operation":"approximate", "precision":101}),
            false,
        ),
        (json!({"expression":"1", "precision":20}), false),
        (
            json!({"expression":"1", "operation":"convert", "fromUnit":"m", "toUnit":"cm", "precision":5}),
            false,
        ),
    ] {
        assert_eq!(validator.is_valid(&args), valid, "{args}");
    }
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"0.1+0.2"}}}),
    );
    let result = read(&mut output);
    assert_eq!(
        result["result"]["structuredContent"],
        json!({"result":"0.3","fraction":"3/10"})
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"1/0"}}}),
    );
    let error = read(&mut output);
    assert_eq!(error["result"]["isError"], true);
    assert_eq!(
        error["result"]["structuredContent"]["code"],
        "division_by_zero"
    );
    assert_eq!(
        error["result"]["structuredContent"]["message"],
        "Division by zero"
    );
    assert!(
        error["result"]["structuredContent"]["hint"]
            .as_str()
            .is_some()
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":5,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"(x+1)^2","operation":"differentiate"}}}),
    );
    assert_eq!(
        read(&mut output)["result"]["structuredContent"]["result"],
        "2*x + 2"
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":6,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"2*x+1=0","operation":"solve"}}}),
    );
    assert_eq!(
        read(&mut output)["result"]["structuredContent"],
        json!({"result":"x = -1/2","solutions":["-1/2"]})
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":7,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"x=x+1","operation":"solve"}}}),
    );
    assert_eq!(
        read(&mut output)["result"]["structuredContent"],
        json!({"result":"No solutions","solutions":[]})
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":8,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"x=x","operation":"solve"}}}),
    );
    assert_eq!(
        read(&mut output)["result"]["structuredContent"],
        json!({"result":"All values of x"})
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":9,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"x^2-9=0","operation":"solve"}}}),
    );
    assert_eq!(
        read(&mut output)["result"]["structuredContent"],
        json!({"result":"x = -3 or x = 3","solutions":["-3","3"]})
    );
    send(
        &mut input,
        json!({"jsonrpc":"2.0","id":10,"method":"tools/call","params":{"name":"calculate","arguments":{"expression":"x^2-2=0","operation":"solve"}}}),
    );
    let irrational = read(&mut output);
    let solutions = irrational["result"]["structuredContent"]["solutions"]
        .as_array()
        .unwrap();
    assert_eq!(solutions.len(), 2);
    assert!(
        solutions
            .iter()
            .all(|solution| solution.as_str().unwrap().contains("sqrt("))
    );
    drop(input);
    assert!(child.wait().unwrap().success());
}
