use regex_automata::{dfa::{dense, Automaton}, Anchored, Input};
use std::collections::{HashMap, VecDeque};

pub const LIMIT: usize = 8192;
#[derive(Clone)]
pub struct Dfa {
    pub next: Vec<[u32; 256]>,
    pub accept: Vec<bool>,
    pub start: u32,
}

#[cfg(test)]
mod tests {
    use super::*;
    fn accepts(dfa: &Dfa, bytes: &[u8]) -> bool {
        let state = bytes.iter().fold(dfa.start, |state, &byte| dfa.next[state as usize][byte as usize]);
        dfa.accept[state as usize]
    }
    #[test]
    fn products_and_concatenation() {
        let number = Dfa::regex("[0-9]+").unwrap();
        let zero = Dfa::literal(b"0");
        let nonzero = number.product(&zero, Op::Minus).unwrap();
        assert!(accepts(&nonzero, b"1")); assert!(!accepts(&nonzero, b"0"));
        let joined = crate::nfa::concat(&[Dfa::literal(b"["), nonzero, Dfa::literal(b"]")]).unwrap();
        assert!(accepts(&joined, b"[12]")); assert!(!accepts(&joined, b"[0]"));
        assert!(!accepts(&joined, b"[1]garbage"));
        let either = joined.product(&Dfa::literal(b"null"), Op::Or).unwrap();
        assert!(accepts(&either, b"null")); assert!(accepts(&either, b"[2]"));
        let both = either.product(&Dfa::regex(".{4}").unwrap(), Op::And).unwrap();
        assert!(accepts(&both, b"null")); assert!(!accepts(&both, b"[2]"));
    }
}
#[derive(Clone, Copy)]
pub enum Op { And, Or, Minus }
impl Dfa {
    pub fn accepts(&self, bytes: &[u8]) -> bool {
        let state = bytes.iter().fold(self.start, |state, &byte| self.next[state as usize][byte as usize]);
        self.accept[state as usize]
    }
    pub fn none() -> Self { Self { next: vec![[0; 256]], accept: vec![false], start: 0 } }
    pub fn literal(bytes: &[u8]) -> Self {
        let mut out = Self::none();
        out.next.resize(bytes.len() + 2, [0; 256]);
        out.accept.resize(bytes.len() + 2, false);
        out.start = 1;
        for (i, &byte) in bytes.iter().enumerate() { out.next[i + 1][byte as usize] = (i + 2) as u32; }
        out.accept[bytes.len() + 1] = true;
        out
    }
    pub fn regex(source: &str) -> Result<Self, String> {
        let regex = dense::Builder::new()
            .configure(dense::Config::new().dfa_size_limit(Some(32 << 20)))
            .build(&format!("\\A(?:{source})\\z")).map_err(|e| e.to_string())?;
        let initial = regex.start_state_forward(&Input::new(b"").anchored(Anchored::Yes)).map_err(|e| e.to_string())?;
        let mut out = Self::none();
        let mut ids = HashMap::new();
        ids.insert(initial.as_usize(), 1u32);
        let mut states = vec![initial];
        out.next.push([0; 256]); out.accept.push(false); out.start = 1;
        let mut i = 0;
        while i < states.len() {
            let state = states[i];
            out.accept[i + 1] = regex.is_match_state(regex.next_eoi_state(state));
            for byte in 0..256 {
                let next = regex.next_state(state, byte as u8);
                if regex.is_dead_state(next) { continue; }
                if regex.is_quit_state(next) { return Err("unsupported regex quit state".into()); }
                let id = if let Some(&id) = ids.get(&next.as_usize()) { id } else {
                    if states.len() >= LIMIT { return Err("grammar exceeds the DFA state limit".into()); }
                    let id = (states.len() + 1) as u32;
                    ids.insert(next.as_usize(), id); states.push(next);
                    out.next.push([0; 256]); out.accept.push(false); id
                };
                out.next[i + 1][byte] = id;
            }
            i += 1;
        }
        Ok(out.trim())
    }
    pub fn product(&self, rhs: &Self, op: Op) -> Result<Self, String> {
        let initial = (self.start, rhs.start);
        let mut states = vec![initial];
        let mut ids = HashMap::from([(initial, 1u32)]);
        let mut out = Self::none();
        out.start = 1; out.next.push([0; 256]); out.accept.push(false);
        let mut i = 0;
        while i < states.len() {
            let (a, b) = states[i];
            let (aa, bb) = (self.accept[a as usize], rhs.accept[b as usize]);
            out.accept[i + 1] = match op { Op::And => aa && bb, Op::Or => aa || bb, Op::Minus => aa && !bb };
            for byte in 0..256 {
                let pair = (self.next[a as usize][byte], rhs.next[b as usize][byte]);
                let dead = match op { Op::And => pair.0 == 0 || pair.1 == 0,
                    Op::Or => pair == (0, 0), Op::Minus => pair.0 == 0 };
                if dead { continue; }
                let id = if let Some(&id) = ids.get(&pair) { id } else {
                    if states.len() >= LIMIT { return Err("grammar product exceeds the DFA state limit".into()); }
                    let id = (states.len() + 1) as u32;
                    ids.insert(pair, id); states.push(pair); out.next.push([0; 256]); out.accept.push(false); id
                };
                out.next[i + 1][byte] = id;
            }
            i += 1;
        }
        Ok(out.trim())
    }
    pub fn trim(self) -> Self {
        let mut incoming = vec![Vec::new(); self.next.len()];
        for (from, row) in self.next.iter().enumerate().skip(1) {
            let mut targets = row.to_vec(); targets.sort_unstable(); targets.dedup();
            for target in targets { if target != 0 { incoming[target as usize].push(from); } }
        }
        let mut live = self.accept.clone(); live[0] = false;
        let mut work: VecDeque<_> = live.iter().enumerate().filter_map(|(i, &yes)| yes.then_some(i)).collect();
        while let Some(to) = work.pop_front() {
            for &from in &incoming[to] { if !live[from] { live[from] = true; work.push_back(from); } }
        }
        if !live[self.start as usize] { return Self::none(); }
        let mut out = Self::none(); let mut ids = vec![0u32; live.len()];
        for (i, &yes) in live.iter().enumerate() { if yes {
            ids[i] = out.next.len() as u32; out.next.push([0; 256]); out.accept.push(self.accept[i]);
        } }
        for (i, &yes) in live.iter().enumerate() { if yes {
            for byte in 0..256 { out.next[ids[i] as usize][byte] = ids[self.next[i][byte] as usize]; }
        } }
        out.start = ids[self.start as usize]; out
    }
    pub fn words(&self) -> Vec<u32> {
        let counted = self.next.iter().flatten().any(|&edge| edge >= 0x4000);
        let mut words = vec![self.next.len() as u32, self.start, u32::from(counted), 0];
        words.extend(self.accept.iter().map(|&yes| yes as u32));
        for row in &self.next { words.extend(row); }
        words
    }
}
