use crate::problem::{Problem, Result, failure};
use crate::smt::{self, Form};
use serde_json::{Map, Value, json};
use std::{path::Path, process::Stdio, time::Duration};
use tokio::{
    io::{AsyncReadExt, AsyncWriteExt},
    process::Command,
    time::{Instant, timeout_at},
};

const OUTPUT_LIMIT: usize = 32768;
fn remaining(deadline: Instant) -> u64 {
    deadline
        .saturating_duration_since(Instant::now())
        .as_millis()
        .min(30000) as u64
}
fn unknown() -> Value {
    json!({"status":"unknown","verdict":"unknown","reason":"timeout"})
}
fn script(p: &Problem, challenge: bool, named: bool, deadline: Instant, suffix: &str) -> String {
    let mut s = format!(
        "(set-option :timeout {})\n(set-option :smt.threads 1)\n(set-option :parallel.enable false)\n(set-option :produce-unsat-cores true)\n(set-option :print-success false)\n",
        remaining(deadline).max(1)
    );
    for d in &p.declarations {
        s.push_str(d);
        s.push('\n');
    }
    for (i, a) in p.assertions.iter().enumerate() {
        if named {
            s.push_str(&format!(
                "(assert (! {} :named zero_rust_core_{i}))\n",
                a.term
            ));
        } else {
            s.push_str(&format!("(assert {})\n", a.term));
        }
    }
    if challenge {
        if let Some(c) = &p.challenge {
            if named {
                s.push_str(&format!(
                    "(assert (! {c} :named zero_rust_core_{}))\n",
                    p.assertions.len()
                ));
            } else {
                s.push_str(&format!("(assert {c})\n"));
            }
        }
    }
    s.push_str("(check-sat)\n");
    s.push_str(suffix);
    s.push_str("\n(get-info :reason-unknown)\n");
    s
}
fn unknown_reason(output: &str) -> &str {
    if output.contains("(:reason-unknown \"timeout\")")
        || output.contains("(:reason-unknown \"canceled\")")
    {
        "timeout"
    } else {
        "unknown"
    }
}
async fn run(source: String, deadline: Instant, worker: &Path) -> Result<Option<String>> {
    if remaining(deadline) == 0 {
        return Ok(None);
    }
    let mut child = Command::new(worker)
        .arg("--z3-worker")
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::null())
        .kill_on_drop(true)
        .spawn()
        .map_err(|_| failure("engine", "Cannot start the solver worker"))?;
    let task = async {
        let mut stdin = child
            .stdin
            .take()
            .ok_or_else(|| failure("engine", "Cannot open solver input"))?;
        stdin
            .write_all(source.as_bytes())
            .await
            .map_err(|_| failure("engine", "Cannot write solver input"))?;
        drop(stdin);
        let mut stdout = child
            .stdout
            .take()
            .ok_or_else(|| failure("engine", "Cannot open solver output"))?
            .take((OUTPUT_LIMIT + 1) as u64);
        let mut bytes = Vec::new();
        stdout
            .read_to_end(&mut bytes)
            .await
            .map_err(|_| failure("engine", "Cannot read solver output"))?;
        if bytes.len() > OUTPUT_LIMIT {
            return Err(failure("limit", "Output exceeds 32768 characters"));
        }
        let status = child
            .wait()
            .await
            .map_err(|_| failure("engine", "Solver engine stopped"))?;
        let text =
            String::from_utf8(bytes).map_err(|_| failure("engine", "Invalid solver output"))?;
        let text = text.trim_start_matches("success\n").to_owned();
        if !status.success() && text.trim().is_empty() {
            return Err(failure("engine", "Solver engine stopped"));
        }
        if !status.success() && !text.starts_with("unsat\n") && !text.starts_with("unknown\n") {
            return Err(failure(
                "syntax",
                text.trim().chars().take(320).collect::<String>(),
            ));
        }
        Ok(text)
    };
    match timeout_at(deadline, task).await {
        Ok(r) => r.map(Some),
        Err(_) => Ok(None),
    }
}
fn status(output: &str) -> Result<(&str, &str)> {
    let (line, rest) = output.split_once('\n').unwrap_or((output, ""));
    let line = line.trim();
    if !["sat", "unsat", "unknown"].contains(&line) {
        return Err(failure(
            "syntax",
            output.trim().chars().take(320).collect::<String>(),
        ));
    }
    Ok((line, rest))
}
fn values(text: &str) -> Result<Map<String, Value>> {
    let forms = smt::read(text).map_err(|_| failure("engine", "Invalid solver model"))?;
    let Some(Form::List(list)) = forms.first() else {
        return Err(failure("engine", "Invalid solver values"));
    };
    let mut map = Map::new();
    for pair in list {
        let Form::List(items) = pair else {
            return Err(failure("engine", "Invalid solver value"));
        };
        if items.len() != 2 {
            return Err(failure("engine", "Invalid solver value"));
        }
        let Form::Atom(name) = &items[0] else {
            return Err(failure("engine", "Invalid solver name"));
        };
        map.insert(
            name.trim_matches('|').into(),
            Value::String(
                smt::render(&items[1]).map_err(|_| failure("engine", "Invalid solver value"))?,
            ),
        );
    }
    Ok(map)
}
async fn core(
    p: &Problem,
    challenge: bool,
    deadline: Instant,
    worker: &Path,
) -> Option<Vec<String>> {
    // Tracking names must not collide with identifiers in input declarations or terms.
    let all = format!("{:?}{:?}{:?}", p.declarations, p.assertions, p.challenge);
    if all.contains("zero_rust_core_") {
        return None;
    }
    let out = run(
        script(p, challenge, true, deadline, "(get-unsat-core)"),
        deadline,
        worker,
    )
    .await
    .ok()??;
    let (state, rest) = status(&out).ok()?;
    if state != "unsat" {
        return None;
    }
    let forms = smt::read(rest).ok()?;
    let Form::List(items) = forms.first()? else {
        return None;
    };
    let mut result = Vec::new();
    for item in items {
        let Form::Atom(name) = item else { return None };
        let i = name
            .strip_prefix("zero_rust_core_")?
            .parse::<usize>()
            .ok()?;
        if i < p.assertions.len() {
            result.push(p.assertions[i].label.clone());
        } else if challenge && i == p.assertions.len() {
            result.push(
                if p.equivalent {
                    "difference"
                } else {
                    "negated_claim"
                }
                .into(),
            );
        } else {
            return None;
        }
    }
    Some(result)
}
fn add_core(answer: &mut Value, core: Option<Vec<String>>) {
    if let Some(core) = core {
        answer["unsat_core"] = json!(core);
    }
}
pub async fn solve(p: &Problem) -> Result<Value> {
    let worker = std::env::var_os("_ZERO_LOGIC_WORKER_FOR_TESTS")
        .map(Into::into)
        .map(Ok)
        .unwrap_or_else(|| {
            std::env::current_exe().map(|p| {
                p.with_file_name(format!("zero-logic-worker{}", std::env::consts::EXE_SUFFIX))
            })
        })
        .map_err(|_| failure("engine", "Cannot locate the solver worker"))?;
    solve_with_worker(p, &worker).await
}

pub async fn solve_with_worker(p: &Problem, worker: &Path) -> Result<Value> {
    let deadline = Instant::now() + Duration::from_millis(p.timeout_ms);
    if p.challenge.is_some() && !p.assertions.is_empty() {
        let Some(out) = run(script(p, false, false, deadline, ""), deadline, worker).await? else {
            return Ok(unknown());
        };
        let (s, _) = status(&out)?;
        match s {
            "unknown" => {
                return Ok(
                    json!({"status":"unknown","verdict":"unknown","reason":unknown_reason(&out)}),
                );
            }
            "unsat" => {
                let mut answer = json!({"status":"unsat","verdict":"inconsistent"});
                add_core(&mut answer, core(p, false, deadline, worker).await);
                return Ok(answer);
            }
            _ => {}
        }
    }
    let suffix = if p.smt {
        "(get-model)".into()
    } else if !p.variables.is_empty() {
        format!(
            "(get-value ({}))",
            p.variables
                .keys()
                .map(|n| format!("|{n}|"))
                .collect::<Vec<_>>()
                .join(" ")
        )
    } else {
        String::new()
    };
    let Some(out) = run(script(p, true, false, deadline, &suffix), deadline, worker).await? else {
        return Ok(unknown());
    };
    let (state, rest) = status(&out)?;
    if state == "unknown" {
        return Ok(json!({"status":"unknown","verdict":"unknown","reason":unknown_reason(&out)}));
    }
    if state == "unsat" {
        let verdict = if p.challenge.is_some() {
            if p.equivalent { "equivalent" } else { "valid" }
        } else if !p.tasks.is_empty() {
            "infeasible"
        } else {
            "unsatisfiable"
        };
        let mut answer = json!({"status":"unsat","verdict":verdict});
        add_core(
            &mut answer,
            core(p, p.challenge.is_some(), deadline, worker).await,
        );
        return Ok(answer);
    }
    if p.smt {
        let model = rest
            .rsplit_once("\n(:reason-unknown ")
            .map_or(rest, |(model, _)| model);
        return Ok(json!({"status":"sat","verdict":"satisfiable","model":model.trim()}));
    }
    let map = if p.variables.is_empty() {
        Map::new()
    } else {
        values(rest)?
    };
    if !p.tasks.is_empty() {
        let mut timeline = Vec::new();
        for (i, t) in p.tasks.iter().enumerate() {
            let start = map
                .get(&format!("t{i}"))
                .and_then(Value::as_str)
                .and_then(|s| s.parse::<i64>().ok())
                .ok_or_else(|| failure("engine", "Invalid start time from solver"))?;
            timeline.push(json!({"task":t.name,"start":start,"end":start+t.duration}));
        }
        timeline.sort_by_key(|v| {
            (
                v["start"].as_i64().unwrap_or(0),
                v["end"].as_i64().unwrap_or(0),
            )
        });
        return Ok(json!({"status":"sat","verdict":"feasible","schedule":timeline}));
    }
    let verdict = if p.challenge.is_some() {
        if p.equivalent {
            "different"
        } else {
            "counterexample"
        }
    } else {
        "satisfiable"
    };
    Ok(json!({"status":"sat","verdict":verdict,"assignments":map}))
}
