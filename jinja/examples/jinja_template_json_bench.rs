// Both arms take the same MiniJinja Value and filter arguments used by Inkling.
#[path = "../src/tojson.rs"]
mod production;

use minijinja::value::Kwargs;
use minijinja::{Environment, Error, ErrorKind, Value};
use serde_json::json;
use std::hint::black_box;
use std::time::Instant;

fn serde_filter(value: Value, args: Kwargs) -> Result<String, Error> {
    let sort = args.get::<Option<bool>>("sort_keys")?.unwrap_or(false);
    let separators = args.get::<Option<Vec<String>>>("separators")?;
    args.assert_all_used()?;
    // Inkling uses default separators only for scalar strings, and compact
    // separators for containers. Both cases can use serde_json's compact writer.
    if !matches!(separators.as_deref(), Some([a, b]) if a == "," && b == ":")
        && !(separators.is_none() && value.as_str().is_some())
    {
        return Err(Error::new(
            ErrorKind::InvalidOperation,
            "unsupported benchmark fixture",
        ));
    }
    let encode_error = |e| Error::new(ErrorKind::InvalidOperation, format!("{e}"));
    if sort {
        let mut ordered = serde_json::to_value(value).map_err(encode_error)?;
        ordered.sort_all_objects();
        serde_json::to_string(&ordered).map_err(encode_error)
    } else {
        serde_json::to_string(&value).map_err(encode_error)
    }
}

fn batch(run: &impl Fn() -> Result<Value, Error>, count: usize) -> Result<f64, Error> {
    let start = Instant::now();
    for _ in 0..count {
        black_box(run()?);
    }
    Ok(start.elapsed().as_secs_f64() * 1e9 / count as f64)
}

fn median(samples: &mut [f64]) -> f64 {
    samples.sort_by(f64::total_cmp);
    (samples[(samples.len() - 1) / 2] + samples[samples.len() / 2]) / 2.0
}

fn compare(name: &str, value: Value, sort: bool, scalar: bool) -> Result<(), Error> {
    let mut env = Environment::new();
    env.add_filter("simd", production::tojson);
    env.add_filter("serde", serde_filter);
    let state = env.empty_state();
    let mut args = vec![value];
    if !scalar {
        let mut options = vec![("separators", Value::from(vec![",", ":"]))];
        if sort {
            options.push(("sort_keys", true.into()));
        }
        args.push(Kwargs::from_iter(options).into());
    }
    let simd = || state.apply_filter("simd", black_box(&args));
    let serde = || state.apply_filter("serde", black_box(&args));
    let result = simd()?;
    assert_eq!(result, serde()?, "output byte mismatch for {name}");
    let bytes = result.as_str().expect("JSON string").len();
    let iterations = (150_000 / bytes.max(1)).clamp(100, 4_000);
    batch(&simd, 32)?;
    batch(&serde, 32)?;
    let (mut a, mut b, mut ratios) = (Vec::new(), Vec::new(), Vec::new());
    for block in 0..16 {
        let (s, r) = if block % 2 == 0 {
            (batch(&simd, iterations)?, batch(&serde, iterations)?)
        } else {
            let r = batch(&serde, iterations)?;
            (batch(&simd, iterations)?, r)
        };
        a.push(s);
        b.push(r);
        ratios.push(s / r);
    }
    println!("{name:20} bytes={bytes:4} blocks=16 iterations={iterations:4} simdjson_ns={:.1} serde_json_ns={:.1} simd_over_serde={:.3}",
        median(&mut a), median(&mut b), median(&mut ratios));
    Ok(())
}

fn main() -> Result<(), Error> {
    compare("tool_key", Value::from("temperature"), false, true)?;
    compare(
        "arguments",
        Value::from_serialize(json!({
            "city": "Zürich <&>", "days": [1, 2, 3], "extra": {"unit": "°C", "brief": true}
        })),
        false,
        false,
    )?;
    for size in [1, 8, 32] {
        let tools: Vec<_> = (0..size).map(|i| json!({
            "type": "function", "parameters": {
                "type": "object", "required": ["city"],
                "properties": {"days": {"type": "integer"}, "city": {"type": "string"}}
            }, "name": format!("weather_{i}"), "description": "Forecast in °C for Zürich <&>"
        })).collect();
        compare(
            &format!("tool_declarations_{size}"),
            Value::from_serialize(tools),
            true,
            false,
        )?;
    }
    Ok(())
}
