use crate::problem::{Problem, Result, Task, chars, failure};
use serde::Deserialize;
use std::collections::{HashMap, HashSet};
#[derive(Deserialize)]
#[serde(deny_unknown_fields)]
struct Input {
    slot_start: i64,
    slot_end: i64,
    tasks: Vec<Task>,
    timeout_ms: Option<u64>,
}
fn time(n: i64) -> Result<i64> {
    if !(0..=1_000_000_000).contains(&n) {
        Err(failure(
            "input",
            "Times must be integers from 0 to 1000000000",
        ))
    } else {
        Ok(n)
    }
}
pub fn parse(v: serde_json::Value) -> Result<Problem> {
    let x: Input = serde_json::from_value(v).map_err(|_| failure("input", "Invalid arguments"))?;
    if x.tasks.is_empty() || x.tasks.len() > 32 || time(x.slot_start)? >= time(x.slot_end)? {
        return Err(failure(
            "input",
            "Supply 1 to 32 tasks and a positive scheduling window",
        ));
    }
    let ids: HashMap<_, _> = x
        .tasks
        .iter()
        .enumerate()
        .map(|(i, t)| (t.name.as_str(), i))
        .collect();
    if ids.len() != x.tasks.len() {
        return Err(failure("input", "Task names must be unique"));
    }
    let mut p = Problem {
        timeout_ms: x.timeout_ms.unwrap_or(5000),
        tasks: x.tasks.clone(),
        ..Default::default()
    };
    if !(1..=30000).contains(&p.timeout_ms) {
        return Err(failure("input", "timeout_ms must be 1 to 30000"));
    }
    let end = |i: usize| format!("(+ t{i} {})", x.tasks[i].duration);
    let before = |i: usize, j: usize| format!("(<= {} t{j})", end(i));
    for (i, t) in x.tasks.iter().enumerate() {
        if t.name.trim().is_empty()
            || chars(&t.name) > 64
            || time(t.duration)? == 0
            || t.resource
                .as_ref()
                .is_some_and(|s| s.trim().is_empty() || chars(s) > 64)
        {
            return Err(failure(
                "input",
                "Use nonempty names and positive durations",
            ));
        }
        p.declare(&format!("t{i}"), "Int");
        let start = x.slot_start.max(time(t.earliest.unwrap_or(x.slot_start))?);
        let stop = x.slot_end.min(time(t.latest.unwrap_or(x.slot_end))?);
        p.add(
            format!("(and (>= t{i} {start}) (<= {} {stop}))", end(i)),
            format!("window: {}", t.name),
        );
        if let Some(after) = &t.after {
            let mut seen = HashSet::new();
            if after.len() > 31 {
                return Err(failure("input", "Too many predecessor tasks"));
            }
            for name in after {
                if !seen.insert(name) || name.is_empty() || chars(name) > 64 {
                    return Err(failure("input", "Invalid predecessor task"));
                }
                let j = *ids.get(name.as_str()).ok_or_else(|| {
                    failure("input", "Expected a different existing predecessor task")
                })?;
                if i == j {
                    return Err(failure(
                        "input",
                        "Expected a different existing predecessor task",
                    ));
                }
                p.add(before(j, i), format!("before: {} / {}", name, t.name));
            }
        }
        for j in 0..i {
            if t.resource.as_deref().unwrap_or("default")
                == x.tasks[j].resource.as_deref().unwrap_or("default")
            {
                p.add(
                    format!("(or {} {})", before(j, i), before(i, j)),
                    format!("exclusive: {} / {}", x.tasks[j].name, t.name),
                );
            }
        }
    }
    Ok(p)
}
