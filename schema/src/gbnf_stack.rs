// Device program counters are word offsets. Zero returns to the caller.
// A terminal DFA consumes bytes, a token instruction consumes one whole ID.
use crate::{dfa::Dfa, gbnf_graph::Expr};
use std::collections::{BTreeMap, HashSet};

type Result<T> = std::result::Result<T, String>;
type Rules<'a> = BTreeMap<&'a str, Expr>;

impl Expr {
    // A productive rule has a finite derivation. A nullable rule has an empty one.
    fn derives(&self, ready: &HashSet<&str>, empty: bool) -> bool {
        match self {
            Self::Terminal(s) => !empty || s.is_empty(),
            Self::Token(..) => !empty,
            Self::Call(s) => ready.contains(s.as_str()),
            Self::Seq(parts) => parts.iter().all(|e| e.derives(ready, empty)),
            Self::Alt(parts) => parts.iter().any(|e| e.derives(ready, empty)),
            Self::Repeat(body, min, _) => *min == 0 || body.derives(ready, empty),
        }
    }

    fn guarded(&self, ready: &HashSet<&str>, nullable: &HashSet<&str>) -> bool {
        match self {
            Self::Call(name) => ready.contains(name.as_str()),
            Self::Alt(parts) => parts.iter().all(|e| e.guarded(ready, nullable)),
            Self::Seq(parts) => {
                for part in parts {
                    if !part.guarded(ready, nullable) { return false; }
                    if !part.derives(nullable, true) { break; }
                }
                true
            }
            Self::Repeat(body, _, max) => *max == Some(0) || body.guarded(ready, nullable),
            _ => true,
        }
    }
}

fn closure<'a>(rules: &'a Rules, predicate: impl Fn(&Expr, &HashSet<&str>) -> bool) -> Result<HashSet<&'a str>> {
    let mut ready = HashSet::new();
    let mut work = 0;
    loop {
        let before = ready.len();
        for (&name, expr) in rules {
            work += 1;
            if work > 1_000_000 { return Err("grammar analysis exceeds work limit".into()); }
            if !ready.contains(name) && predicate(expr, &ready) { ready.insert(name); }
        }
        if before == ready.len() { return Ok(ready); }
    }
}

struct Builder<'a> {
    words: Vec<u32>,
    calls: Vec<(usize, &'a str)>,
    nullable: HashSet<&'a str>,
    ranges: Vec<(u32, u32)>,
    work: usize,
}

impl<'a> Builder<'a> {
    fn reserve(&mut self, n: usize) -> Result<u32> {
        let pc = self.words.len();
        if pc + n > 4_194_304 { return Err("grammar program exceeds 16 MiB".into()); }
        self.words.resize(pc + n, 0);
        Ok(pc as u32)
    }

    fn fork(&mut self, a: u32, b: u32) -> Result<u32> {
        if a == b { return Ok(a); }
        let pc = self.reserve(3)?;
        self.words[pc as usize..].copy_from_slice(&[1, a, b]);
        Ok(pc)
    }

    fn emit(&mut self, expr: &'a Expr, to: u32) -> Result<u32> {
        self.work += 1;
        if self.work > 262_144 { return Err("grammar expansion exceeds work limit".into()); }
        match expr {
            Expr::Terminal(s) => {
                if s.is_empty() { return Ok(to); }
                let dfa = Dfa::regex(s)?;
                if dfa.start == 0 { return Err("empty character language".into()); }
                let base = self.reserve(258 * (dfa.next.len() - 1))?;
                let addr = |id: u32| base + 258 * (id - 1);
                for i in 1..dfa.next.len() {
                    let pc = addr(i as u32) as usize;
                    self.words[pc] = 3;
                    self.words[pc + 1] = if dfa.accept[i] { to } else { u32::MAX };
                    for (byte, &id) in dfa.next[i].iter().enumerate() {
                        if id != 0 { self.words[pc + 2 + byte] = addr(id); }
                    }
                }
                Ok(addr(dfa.start))
            }
            Expr::Call(name) => {
                let pc = self.reserve(3)?;
                self.words[pc as usize..].copy_from_slice(&[2, 0, to]);
                self.calls.push((pc as usize + 1, name));
                Ok(pc)
            }
            Expr::Token(negate, ranges) => {
                let pc = self.reserve(4 + 2 * ranges.len())?;
                self.words[pc as usize..pc as usize + 4].copy_from_slice(&[4, to, *negate as u32, ranges.len() as u32]);
                for (i, &(lo, hi)) in ranges.iter().enumerate() {
                    let at = pc as usize + 4 + 2 * i;
                    self.words[at..at + 2].copy_from_slice(&[lo, hi]);
                }
                self.ranges.extend_from_slice(ranges);
                Ok(pc)
            }
            Expr::Seq(parts) => {
                let mut next = to;
                for part in parts.iter().rev() { next = self.emit(part, next)?; }
                Ok(next)
            }
            Expr::Alt(parts) => {
                let mut next = self.emit(&parts[0], to)?;
                for part in &parts[1..] {
                    let branch = self.emit(part, to)?;
                    next = self.fork(next, branch)?;
                }
                Ok(next)
            }
            Expr::Repeat(body, min, max) => {
                let mut next = to;
                if let Some(max) = max {
                    for _ in *min..*max {
                        let head = self.emit(body, next)?;
                        next = self.fork(head, to)?;
                    }
                } else {
                    if body.derives(&self.nullable, true) { return Err("unbounded repetition of an empty match".into()); }
                    next = self.reserve(3)?;
                    let first = self.emit(body, next)?;
                    self.words[next as usize..next as usize + 3].copy_from_slice(&[1, first, to]);
                }
                for _ in 0..*min { next = self.emit(body, next)?; }
                Ok(next)
            }
        }
    }
}

pub fn compile(rules: &Rules) -> Result<Vec<u32>> {
    if closure(rules, |e, known| e.derives(known, false))?.len() != rules.len() {
        return Err("recursive rule has no finite derivation".into());
    }
    let nullable = closure(rules, |e, known| e.derives(known, true))?;
    if closure(rules, |e, known| e.guarded(known, &nullable))?.len() != rules.len() {
        return Err("left recursion can re-enter a rule without consuming input".into());
    }
    let mut b = Builder { words: vec![0, 0, 2, 0], calls: vec![], ranges: vec![], nullable, work: 0 };
    let mut entries = BTreeMap::new();
    for (&name, expr) in rules { entries.insert(name, b.emit(expr, 0)?); }
    for (at, name) in b.calls.drain(..) { b.words[at] = entries[name]; }
    b.words[1] = entries["root"];
    b.ranges.sort_unstable();
    b.ranges.dedup();
    let table = b.reserve(1 + b.ranges.len() * 2)?;
    b.words[3] = table;
    b.words[table as usize] = b.ranges.len() as u32;
    let start = b.words.len() - b.ranges.len() * 2;
    for (dst, (lo, hi)) in b.words[start..].chunks_exact_mut(2).zip(b.ranges) {
        dst.copy_from_slice(&[lo, hi]);
    }
    Ok(b.words)
}
