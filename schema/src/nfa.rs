use crate::dfa::{Dfa, LIMIT};
use std::collections::HashMap;

#[derive(Default)]
struct State { epsilon: Vec<usize>, edges: Vec<([u64; 4], usize)> }
pub struct Nfa { states: Vec<State> }
impl Nfa {
    pub fn new() -> Self { Self { states: Vec::new() } }
    pub fn state(&mut self) -> Result<usize, String> {
        if self.states.len() >= 65_536 { return Err("grammar exceeds the NFA state budget".into()); }
        let id = self.states.len(); self.states.push(State::default()); Ok(id)
    }
    pub fn epsilon(&mut self, from: usize, to: usize) { self.states[from].epsilon.push(to); }
    pub fn embed(&mut self, from: usize, to: usize, dfa: &Dfa) -> Result<(), String> {
        if dfa.start == 0 { return Ok(()); }
        let mut ids = vec![0; dfa.next.len()];
        for id in ids.iter_mut().skip(1) { *id = self.state()?; }
        self.epsilon(from, ids[dfa.start as usize]);
        for i in 1..dfa.next.len() {
            if dfa.accept[i] { self.epsilon(ids[i], to); }
            let mut groups = HashMap::<u32, [u64; 4]>::new();
            for byte in 0..256 {
                let target = dfa.next[i][byte];
                if target != 0 { groups.entry(target).or_default()[byte / 64] |= 1u64 << (byte % 64); }
            }
            for (target, bytes) in groups { self.states[ids[i]].edges.push((bytes, ids[target as usize])); }
        }
        Ok(())
    }
    pub fn finish(self, start: usize, end: usize) -> Result<Dfa, String> {
        let mut seen = vec![0u32; self.states.len()];
        let mut generation = 0u32;
        let mut closure = |seeds: Vec<usize>| {
            generation += 1;
            let mut todo = seeds; let mut reached = Vec::new();
            while let Some(id) = todo.pop() {
                if seen[id] == generation { continue; }
                seen[id] = generation; reached.push(id);
                todo.extend(&self.states[id].epsilon);
            }
            reached.sort_unstable(); reached
        };
        let initial = closure(vec![start]);
        let mut keys = HashMap::from([(initial.clone(), 1u32)]);
        let mut sets = vec![initial];
        let mut out = Dfa::none(); out.start = 1; out.next.push([0; 256]); out.accept.push(false);
        let mut total = 0;
        let mut i = 0;
        while i < sets.len() {
            out.accept[i + 1] = sets[i].binary_search(&end).is_ok();
            for byte in 0..256 {
                let mut seeds = Vec::new();
                for &id in &sets[i] {
                    for (bytes, target) in &self.states[id].edges {
                        if bytes[byte / 64] & (1u64 << (byte % 64)) != 0 { seeds.push(*target); }
                    }
                }
                if seeds.is_empty() { continue; }
                let reached = closure(seeds);
                let id = if let Some(&id) = keys.get(&reached) { id } else {
                    total += reached.len();
                    if sets.len() >= LIMIT || total > 2_000_000 {
                        return Err("grammar determinization exceeds the state budget".into());
                    }
                    let id = (sets.len() + 1) as u32;
                    keys.insert(reached.clone(), id); sets.push(reached);
                    out.next.push([0; 256]); out.accept.push(false); id
                };
                out.next[i + 1][byte] = id;
            }
            i += 1;
        }
        Ok(out.trim())
    }
}

pub fn concat(parts: &[Dfa]) -> Result<Dfa, String> {
    let mut nfa = Nfa::new(); let start = nfa.state()?; let mut last = start;
    for part in parts { let next = nfa.state()?; nfa.embed(last, next, part)?; last = next; }
    nfa.finish(start, last)
}
