use crate::dfa::Dfa;
use crate::grammar_leaves::state;

// Each nesting path has its own continuation. All keys in one object share
// the same loop. Duplicate names are rejected by the final JSON parser.
struct Map {
    key: Dfa,
    scalar: Dfa,
}
impl Map {
    fn container(&self, graph: &mut Dfa, object: bool, depth: usize, end: u32) -> Result<u32, String> {
        let first = state(graph)?;
        let entry = state(graph)?;
        let after = state(graph)?;
        let close = if object { b'}' } else { b']' } as usize;
        graph.next[after as usize][close] = end;
        graph.next[after as usize][b',' as usize] = entry;
        let value = if object {
            let value = state(graph)?;
            embed(graph, &self.key, entry, value)?;
            value
        } else { entry };
        embed(graph, &self.scalar, value, after)?;
        if depth > 1 {
            for (byte, child) in [(b'{',true),(b'[',false)] {
                let nested = self.container(graph,child,depth-1,after)?;
                graph.next[value as usize][byte as usize] = nested;
            }
        }
        graph.next[first as usize] = graph.next[entry as usize];
        graph.next[first as usize][close] = end;
        Ok(first)
    }
}

// Numbers can be both accepting and extendable. A delimiter commits an
// accepting prefix, while a digit or decimal point continues the number.
fn embed(graph: &mut Dfa, part: &Dfa, start: u32, end: u32) -> Result<(), String> {
    let mut ids = vec![0; part.next.len()];
    for (i,id) in ids.iter_mut().enumerate().skip(1) {
        *id = if i == part.start as usize { start }
            else if part.accept[i] && part.next[i].iter().all(|&target| target==0) { end }
            else { state(graph)? };
    }
    for (i,row) in part.next.iter().enumerate().skip(1) {
        let id = ids[i] as usize;
        if part.accept[i] && ids[i]!=end { graph.next[id] = graph.next[end as usize]; }
        for (byte,&to) in row.iter().enumerate() {
            if to!=0 { graph.next[id][byte] = ids[to as usize]; }
        }
    }
    Ok(())
}

pub fn build(graph: &mut Dfa, end: u32) -> Result<u32, String> {
    let string = format!("\"{}*\"",crate::grammar_string::UNIT);
    let key = Dfa::regex(&format!("{string}:"))?;
    let scalar = Dfa::regex(&format!(r#"{string}|true|false|null|0|-?[1-9][0-9]*|-?(?:0|[1-9][0-9]*)\.[0-9]*[1-9]"#))?;
    Map { key, scalar }.container(graph,true,4,end)
}
