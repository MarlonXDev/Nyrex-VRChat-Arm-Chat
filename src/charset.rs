use unicode_normalization::UnicodeNormalization;

use crate::icons;

pub const EXTRA: &str = include_str!("../assets/charset.txt");
pub const EXTRA_START: u8 = 4;
pub const ACCENT: u8 = 128;
pub const ICON: u8 = 127;
pub const PILL_LEVEL: u8 = 1;
pub const PILL_RANK: u8 = 2;
pub const PILL_TEAM_OFF: u8 = 3;
pub const PILL_TEAM: [u8; 3] = [129, 130, 131];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Tok {
    G(u8),
    Icon(u8),
    Break,
}

impl Tok {
    pub fn width(self) -> usize {
        match self {
            Tok::G(_) => 1,
            Tok::Icon(_) => 2,
            Tok::Break => 0,
        }
    }

    pub fn accent(self) -> Tok {
        match self {
            Tok::G(g) => Tok::G(g + ACCENT),
            other => other,
        }
    }
}

pub const SPACE: Tok = Tok::G(0);

fn ignored(c: char) -> bool {
    matches!(c, '\u{fe0e}' | '\u{fe0f}' | '\u{1f3fb}'..='\u{1f3ff}')
}

fn emoji_at(cs: &[char], i: usize) -> Option<(u8, usize)> {
    icons::EMOJI
        .iter()
        .find(|(seq, _)| seq.len() <= cs.len() - i && seq.iter().zip(&cs[i..]).all(|(a, b)| *a == *b as u32))
        .map(|(seq, idx)| (*idx, seq.len()))
}

pub fn glyph_for(c: char) -> Option<u8> {
    if c == ' ' {
        return Some(0);
    }
    if ('!'..='~').contains(&c) {
        return Some(c as u8);
    }
    if let Some(i) = EXTRA.chars().position(|e| e == c) {
        return Some(EXTRA_START + i as u8);
    }
    let mapped = match c {
        '\t' | '\u{a0}' | '\u{2000}'..='\u{200a}' | '\u{3000}' => Some(' '),
        '‘' | '’' | '‚' | '′' | '´' | '`' => Some('\''),
        '“' | '”' | '„' | '″' => Some('"'),
        '–' | '—' | '−' | '‐' => Some('-'),
        '•' | '·' => Some('*'),
        '❤' | '♡' | '💕' | '💖' | '💗' | '💜' | '🩷' | '🖤' | '💙' | '💚' | '💛' | '🧡' | '🤍' => Some('♥'),
        _ => None,
    };
    if let Some(m) = mapped {
        return glyph_for(m);
    }
    let base = c.to_string().nfd().next()?;
    if base != c && base.is_ascii_graphic() {
        return Some(base as u8);
    }
    None
}

pub fn encode(s: &str, emojis: bool) -> Vec<Tok> {
    let cs: Vec<char> = s.nfc().filter(|c| !ignored(*c)).collect();
    let mut out: Vec<Tok> = Vec::with_capacity(cs.len());
    let mut i = 0;
    while i < cs.len() {
        if emojis {
            if let Some((idx, n)) = emoji_at(&cs, i) {
                out.push(Tok::Icon(idx));
                i += n;
                continue;
            }
        }
        let c = cs[i];
        i += 1;
        if c == '\u{200d}' {
            i += 1;
            continue;
        }
        if let Some(g) = glyph_for(c) {
            if g == 0 && matches!(out.last(), None | Some(&SPACE)) {
                continue;
            }
            out.push(Tok::G(g));
        }
    }
    while out.last() == Some(&SPACE) {
        out.pop();
    }
    out
}

pub fn decode_glyph(g: u8) -> char {
    match g {
        0 => ' ',
        33..=126 => g as char,
        _ if g >= EXTRA_START && ((g - EXTRA_START) as usize) < EXTRA.chars().count() => {
            EXTRA.chars().nth((g - EXTRA_START) as usize).unwrap()
        }
        _ => ' ',
    }
}

#[cfg(test)]
pub fn decode(toks: &[Tok]) -> String {
    toks.iter()
        .map(|t| match t {
            Tok::G(g) => decode_glyph(if *g >= ACCENT { g - ACCENT } else { *g }).to_string(),
            Tok::Icon(i) => format!("[{i}]"),
            Tok::Break => "|".to_string(),
        })
        .collect()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn extra_fits() {
        assert_eq!(EXTRA.chars().count(), 28);
        assert!(EXTRA_START as usize + 28 <= 32);
    }

    #[test]
    fn umlauts_and_ascii() {
        assert_eq!(decode(&encode("Grüße, Max!", true)), "Grüße, Max!");
    }

    #[test]
    fn emojis_off_dropped_and_spaces_collapsed() {
        assert_eq!(decode(&encode("  hi 😂😂   du  ", false)), "hi du");
        assert!(encode("😂🔥", false).is_empty());
        assert_eq!(decode(&encode("I ❤ you", false)), "I ♥ you");
    }

    #[test]
    fn emojis_become_icons() {
        let laugh = emoji_at(&['😂'], 0).unwrap().0;
        let fire = emoji_at(&['🔥'], 0).unwrap().0;
        assert_eq!(encode("hi 😂🔥", true), vec![Tok::G(b'h'), Tok::G(b'i'), SPACE, Tok::Icon(laugh), Tok::Icon(fire)]);
        let thumbs = emoji_at(&['👍'], 0).unwrap().0;
        assert_eq!(encode("👍🏽", true), vec![Tok::Icon(thumbs)]);
        let heart = emoji_at(&['❤'], 0).unwrap().0;
        assert_eq!(encode("❤️", true), vec![Tok::Icon(heart)]);
        let pride = emoji_at(&['🏳', '\u{200d}', '🌈'], 0).unwrap().0;
        assert_eq!(encode("🏳️‍🌈", true), vec![Tok::Icon(pride)]);
        assert_eq!(decode(&encode("a 👨‍💻 b", true)), "a b");
    }

    #[test]
    fn icon_indices_are_safe() {
        for (seq, idx) in icons::EMOJI {
            assert!(!seq.is_empty());
            assert!(*idx != 0 && *idx != ICON);
        }
        let mut all: Vec<u8> = icons::EMOJI.iter().map(|(_, i)| *i).collect();
        all.sort();
        all.dedup();
        assert_eq!(all.len(), icons::EMOJI.len());
    }

    #[test]
    fn accents_fold() {
        assert_eq!(decode(&encode("Ångström ţ", true)), "Angström t");
    }
}
