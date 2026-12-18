use crate::{dfa::Dfa, nfa::Nfa};
use std::collections::{BTreeMap, HashMap};

type Result<T> = std::result::Result<T, String>;
pub enum Expr {
    Terminal(String),
    Call(String),
    Token(bool, Vec<(u32, u32)>),
    Alt(Vec<Expr>),
    Seq(Vec<Expr>),
    Repeat(Box<Expr>, usize, Option<usize>),
}

impl Expr {
    fn has_tokens(&self) -> bool {
        match self {
            Self::Token(..) => true,
            Self::Alt(parts) | Self::Seq(parts) => parts.iter().any(Self::has_tokens),
            Self::Repeat(body, ..) => body.has_tokens(),
            _ => false,
        }
    }
    fn references<'a>(&'a self, names: &mut Vec<&'a str>) {
        match self {
            Self::Call(name) => names.push(name),
            Self::Alt(parts) | Self::Seq(parts) => {
                for part in parts { part.references(names); }
            }
            Self::Repeat(body, ..) => body.references(names),
            Self::Terminal(_) | Self::Token(..) => {}
        }
    }
}

// One named rule can return to several distinct suffixes. Sharing its graph
// is safe only when both the continuation and the remaining depth agree.
type Frame<'a> = (&'a str, usize, u32);
struct Builder<'a> {
    graph: Nfa,
    starts: HashMap<Frame<'a>, usize>,
    pending: Vec<(Frame<'a>, usize)>,
    terminals: HashMap<&'a str, Dfa>,
    work: usize,
}

impl<'a> Builder<'a> {
    fn call(&mut self, key: Frame<'a>) -> Result<usize> {
        if let Some(&state) = self.starts.get(&key) { return Ok(state); }
        let start = self.graph.state()?;
        self.starts.insert(key, start);
        if key.2 > 0 { self.pending.push((key, start)); }
        Ok(start)
    }

    fn emit(&mut self, expr: &'a Expr, to: usize, depth: u32) -> Result<usize> {
        self.work += 1;
        if self.work > 262_144 { return Err("grammar expansion exceeds the work limit".into()); }
        match expr {
            Expr::Token(..) => Err("unexpected token in byte grammar".into()),
            Expr::Terminal(text) => {
                let from = self.graph.state()?;
                if !self.terminals.contains_key(text.as_str()) {
                    self.terminals.insert(text, Dfa::regex(text)?);
                }
                self.graph.embed(from, to, &self.terminals[text.as_str()])?;
                Ok(from)
            }
            Expr::Call(name) => self.call((name, to, depth)),
            Expr::Seq(parts) => {
                let mut next = to;
                for part in parts.iter().rev() { next = self.emit(part, next, depth)?; }
                Ok(next)
            }
            Expr::Alt(choices) => {
                let from = self.graph.state()?;
                for branch in choices {
                    let first = self.emit(branch, to, depth)?;
                    self.graph.epsilon(from, first);
                }
                Ok(from)
            }
            Expr::Repeat(body, min, max) => {
                let mut next = to;
                if let Some(count) = max {
                    for _ in *min..*count {
                        let head = self.graph.state()?;
                        let first = self.emit(body, next, depth)?;
                        self.graph.epsilon(head, first);
                        self.graph.epsilon(head, to);
                        next = head;
                    }
                } else {
                    next = self.graph.state()?;
                    let first = self.emit(body, next, depth)?;
                    self.graph.epsilon(next, first);
                    self.graph.epsilon(next, to);
                }
                for _ in 0..*min { next = self.emit(body, next, depth)?; }
                Ok(next)
            }
        }
    }
}

pub fn compile(rules: &BTreeMap<&str, Expr>, depth: u32) -> Result<Vec<u32>> {
    if !rules.contains_key("root") { return Err("missing root rule".into()); }
    if depth > 64 { return Err("grammar depth exceeds 64".into()); }
    // Topological removal also checks unused rules and avoids recursive host
    // calls for adversarially long chains. Never silently bound a recursive input.
    let mut incoming = HashMap::new();
    let mut users: HashMap<&str, Vec<&str>> = HashMap::new();
    let mut ready = Vec::new();
    for (&name, expr) in rules {
        let mut refs = Vec::new();
        expr.references(&mut refs);
        if refs.is_empty() { ready.push((name, 1u32)); }
        incoming.insert(name, refs.len());
        for target in refs {
            if !rules.contains_key(target) { return Err(format!("undefined rule '{target}'")); }
            users.entry(target).or_default().push(name);
        }
    }
    let mut levels = HashMap::new();
    while let Some((name, level)) = ready.pop() {
        levels.insert(name, level);
        if let Some(parents) = users.get(name) {
            for &parent in parents {
                let height = levels.entry(parent).or_insert(1);
                *height = (*height).max(level + 1);
                let remaining = incoming.get_mut(parent).ok_or("missing rule")?;
                *remaining -= 1;
                if *remaining == 0 { ready.push((parent, *height)); }
            }
        }
    }
    let tokens = rules.values().any(Expr::has_tokens);
    if tokens && depth > 0 { return Err("omit --grammar-depth when using token rules".into()); }
    if tokens || (depth == 0 && incoming.values().any(|&count| count > 0)) {
        return crate::gbnf_stack::compile(rules);
    }
    let bound = if depth != 0 { depth } else { levels["root"] };
    let mut builder = Builder {
        graph: Nfa::new(), pending: Vec::new(), starts: HashMap::new(), terminals: HashMap::new(), work: 0,
    };
    let end = builder.graph.state()?;
    let start = builder.call(("root", end, bound))?;
    while let Some(((name, destination, remaining), from)) = builder.pending.pop() {
        let first = builder.emit(&rules[name], destination, remaining - 1)?;
        builder.graph.epsilon(from, first);
    }
    // Determinization prunes paths that reach the depth bound without a
    // complete derivation. The GPU uses its ordinary mask and prefix commit.
    let result = builder.graph.finish(start, end)?;
    if result.start == 0 { return Err("grammar accepts no strings within the requested depth".into()); }
    Ok(result.words())
}
