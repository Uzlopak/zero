use minijinja::machinery::{ast::*, parse, parse_expr, tokenize, Span, Token};
use minijinja::{Error, ErrorKind};
use std::collections::BTreeMap;
use std::hash::{DefaultHasher, Hash, Hasher};

// Mark predicate expressions in the parsed tree. A condition can be nested in a
// macro argument, a filter, a loop guard or another condition in an expression.
#[derive(Default)]
struct Conditions(Vec<Span>);

impl Conditions {
    fn args(&mut self, args: &[CallArg]) {
        for arg in args {
            let (CallArg::Pos(v) | CallArg::Kwarg(_, v) | CallArg::PosSplat(v) | CallArg::KwargSplat(v)) = arg;
            self.expr(v);
        }
    }

    fn condition(&mut self, e: &Expr) {
        self.0.push(e.span());
        self.expr(e);
    }

    fn expr(&mut self, e: &Expr) {
        match e {
            Expr::IfExpr(n) => {
                self.condition(&n.test_expr);
                self.expr(&n.true_expr);
                if let Some(v) = &n.false_expr { self.expr(v); }
            }
            Expr::Slice(n) => {
                self.expr(&n.expr);
                for v in [&n.start, &n.stop, &n.step].into_iter().flatten() { self.expr(v); }
            }
            Expr::UnaryOp(n) => self.expr(&n.expr),
            Expr::BinOp(n) => { self.expr(&n.left); self.expr(&n.right); }
            Expr::Compare(n) => { self.expr(&n.expr); for op in &n.ops { self.expr(&op.expr); } }
            Expr::Filter(n) => { if let Some(v) = &n.expr { self.expr(v); } self.args(&n.args); }
            Expr::Test(n) => { self.expr(&n.expr); self.args(&n.args); }
            Expr::GetAttr(n) => self.expr(&n.expr),
            Expr::GetItem(n) => { self.expr(&n.expr); self.expr(&n.subscript_expr); }
            Expr::Call(n) => { self.expr(&n.expr); self.args(&n.args); }
            Expr::List(n) => { for v in &n.items { self.expr(v); } }
            Expr::Map(n) => { for v in n.keys.iter().chain(&n.values) { self.expr(v); } }
            Expr::Var(_) | Expr::Const(_) => {}
        }
    }

    fn macro_body(&mut self, n: &Macro) {
        for v in &n.defaults { self.expr(v); }
        self.body(&n.body);
    }

    fn body(&mut self, stmts: &[Stmt]) {
        for stmt in stmts {
            match stmt {
                Stmt::Template(n) => self.body(&n.children),
                Stmt::EmitExpr(n) => self.expr(&n.expr),
                Stmt::IfCond(n) => { self.condition(&n.expr); self.body(&n.true_body); self.body(&n.false_body); }
                Stmt::ForLoop(n) => {
                    self.expr(&n.iter);
                    if let Some(v) = &n.filter_expr { self.condition(v); }
                    self.body(&n.body);
                    self.body(&n.else_body);
                }
                Stmt::Set(n) => self.expr(&n.expr),
                Stmt::SetBlock(n) => { if let Some(f) = &n.filter { self.expr(f); } self.body(&n.body); }
                Stmt::WithBlock(n) => { for (_, v) in &n.assignments { self.expr(v); } self.body(&n.body); }
                Stmt::Macro(n) => self.macro_body(n),
                Stmt::CallBlock(n) => { self.args(&n.call.args); self.macro_body(&n.macro_decl); }
                Stmt::FilterBlock(n) => { self.expr(&n.filter); self.body(&n.body); }
                Stmt::AutoEscape(n) => { self.expr(&n.enabled); self.body(&n.body); }
                Stmt::Block(n) => self.body(&n.body),
                Stmt::Import(n) => self.expr(&n.expr),
                Stmt::FromImport(n) => self.expr(&n.expr),
                Stmt::Include(n) => self.expr(&n.name),
                Stmt::Extends(n) => self.expr(&n.name),
                Stmt::Do(n) => self.args(&n.call.args),
                Stmt::EmitRaw(_) | Stmt::Break(_) | Stmt::Continue(_) => {}
            }
        }
    }
}

pub fn instrument(source: String, name: &str) -> Result<String, Error> {
    let root = parse(&source, name, Default::default(), Default::default())?;
    let mut conditions = Conditions::default();
    conditions.body(std::slice::from_ref(&root));
    if conditions.0.is_empty() { return Ok(source); }
    let tokens = tokenize(&source, false, Default::default(), Default::default())
        .collect::<Result<Vec<_>, _>>()?;
    let mut keywords = Vec::new();
    for (index, (token, span)) in tokens.iter().enumerate() {
        if matches!(token, Token::Ident("if" | "elif"))
            && !index.checked_sub(1).is_some_and(|i| matches!(tokens[i].0, Token::Dot)) {
            keywords.push(*span);
        }
    }
    conditions.0.sort_by_key(|s| s.end_offset);
    let mut edits = BTreeMap::<usize, String>::new();
    for span in conditions.0 {
        // AST spans for comparisons may include 'if', tests may start at the
        // test name, and grouping parentheses may end outside the node. Bound
        // the expression with actual lexer tokens and verify it parses alone.
        let invalid = || Error::new(ErrorKind::SyntaxError, "cannot locate Jinja conditional");
        let key = keywords.iter().rposition(|k| k.start_offset <= span.start_offset).ok_or_else(invalid)?;
        let start = keywords.remove(key).end_offset as usize;
        let mut end = span.end_offset as usize;
        let mut pos = tokens.partition_point(|(_, s)| s.end_offset <= span.end_offset);
        while parse_expr(&source[start..end]).is_err() {
            let (Token::ParenClose, s) = tokens.get(pos).ok_or_else(invalid)? else { return Err(invalid()); };
            end = s.end_offset as usize;
            pos += 1;
        }
        let mut hash = DefaultHasher::new();
        (name, start, end).hash(&mut hash);
        let id = hash.finish() >> 1;
        edits.entry(start).or_default().push_str("((");
        // Children were visited after parents. Close the most nested predicate first.
        edits.entry(end).or_default().insert_str(0, &format!(")|__zero_condition({id}))"));
    }
    let mut out = String::new();
    let mut start = 0;
    for (offset, edit) in edits {
        out.push_str(&source[start..offset]);
        out.push_str(&edit);
        start = offset;
    }
    out.push_str(&source[start..]);
    Ok(out)
}
