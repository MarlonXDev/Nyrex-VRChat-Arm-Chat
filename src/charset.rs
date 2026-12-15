use unicode_normalization::UnicodeNormalization;

pub const EXTRA: &str = include_str!("../assets/charset.txt");
pub const EXTRA_START: u8 = 4;
pub const ACCENT: u8 = 128;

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

pub fn encode(s: &str) -> Vec<u8> {
    let mut out: Vec<u8> = Vec::with_capacity(s.len());
    for c in s.nfc() {
        if let Some(g) = glyph_for(c) {
            if g == 0 && (out.is_empty() || *out.last().unwrap() == 0) {
                continue;
            }
            out.push(g);
        }
    }
    while out.last() == Some(&0) {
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

pub fn code_to_float(code: u8) -> f32 {
    let v = if code > 127 { code as i32 - 255 } else { code as i32 };
    v as f32 / 127.0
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
        let e = encode("Grüße, Max!");
        let back: String = e.iter().map(|g| decode_glyph(*g)).collect();
        assert_eq!(back, "Grüße, Max!");
    }

    #[test]
    fn emojis_dropped_and_spaces_collapsed() {
        let e = encode("  hi 😂😂   du  ");
        let back: String = e.iter().map(|g| decode_glyph(*g)).collect();
        assert_eq!(back, "hi du");
        assert_eq!(encode("😂🔥"), Vec::<u8>::new());
    }

    #[test]
    fn accents_fold() {
        let back: String = encode("Ångström ţ").iter().map(|g| decode_glyph(*g)).collect();
        assert_eq!(back, "Angström t");
        let back: String = encode("I ❤ you").iter().map(|g| decode_glyph(*g)).collect();
        assert_eq!(back, "I ♥ you");
    }

    #[test]
    fn float_roundtrip() {
        for code in 0u8..=254 {
            let f = code_to_float(code);
            assert!((-1.0..=1.0).contains(&f));
            let synced = (f * 127.0).round() as i32;
            let back = if synced < 0 { synced + 255 } else { synced };
            assert_eq!(back as u8, code);
        }
    }
}
