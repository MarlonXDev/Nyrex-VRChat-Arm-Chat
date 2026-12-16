use crate::charset::{self, ACCENT};
use crate::i18n::{t, tf, Lang};

pub const COLS: usize = 21;
pub const ROWS: usize = 17;
pub const CELLS: usize = COLS * ROWS;
pub const TEXT_COLS: usize = COLS - 1;
pub const NAME_MAX: usize = 12;

pub const MARK_TWITCH: u8 = 1;
pub const MARK_TIKTOK: u8 = 2;
pub const MARK_SYSTEM: u8 = 3;
pub const MARK_CONT: u8 = 4;
pub const MARK_EVENT: u8 = 8;

pub fn marker_source(m: u8) -> u8 {
    m & 3
}

pub fn marker_cont(m: u8) -> bool {
    m & MARK_CONT != 0
}

pub fn marker_event(m: u8) -> bool {
    m & MARK_EVENT != 0
}

pub type Grid = [u8; CELLS];

#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Source {
    Twitch,
    TikTok,
    System,
}

impl Source {
    pub fn marker(self) -> u8 {
        match self {
            Source::Twitch => MARK_TWITCH,
            Source::TikTok => MARK_TIKTOK,
            Source::System => MARK_SYSTEM,
        }
    }
}

#[derive(Clone, Debug, PartialEq)]
pub enum Kind {
    Chat,
    Sub { months: u32, tier: String },
    SubGift { to: String },
    MassGift { count: u32 },
    Bits(u32),
    Raid(u32),
    Gift { name: String, count: u32 },
    Follow,
    Share,
}

#[derive(Clone, Debug, PartialEq)]
pub struct ChatMessage {
    pub source: Source,
    pub kind: Kind,
    pub id: Option<String>,
    pub login: String,
    pub name: String,
    pub text: String,
}

impl ChatMessage {
    pub fn chat(source: Source, id: Option<String>, login: String, name: String, text: String) -> Self {
        Self { source, kind: Kind::Chat, id, login, name, text }
    }
}

fn tier_suffix(tier: &str) -> String {
    match tier {
        "Prime" => " (Prime)".into(),
        "2000" => " (Tier 2)".into(),
        "3000" => " (Tier 3)".into(),
        _ => String::new(),
    }
}

pub fn event_phrase(lang: Lang, kind: &Kind) -> Option<String> {
    Some(match kind {
        Kind::Chat => return None,
        Kind::Sub { months, tier } if *months > 1 => tf(lang, "ev_sub_months", &[("n", months.to_string())]) + &tier_suffix(tier),
        Kind::Sub { tier, .. } => t(lang, "ev_sub") + &tier_suffix(tier),
        Kind::SubGift { to } => tf(lang, "ev_subgift", &[("to", to.clone())]),
        Kind::MassGift { count: 1 } => t(lang, "ev_massgift_one"),
        Kind::MassGift { count } => tf(lang, "ev_massgift", &[("n", count.to_string())]),
        Kind::Bits(n) => tf(lang, "ev_bits", &[("n", n.to_string())]),
        Kind::Raid(n) => tf(lang, "ev_raid", &[("n", n.to_string())]),
        Kind::Gift { name, count } if *count > 1 => tf(lang, "ev_gift_many", &[("g", name.clone()), ("n", count.to_string())]),
        Kind::Gift { name, .. } => tf(lang, "ev_gift", &[("g", name.clone())]),
        Kind::Follow => t(lang, "ev_follow"),
        Kind::Share => t(lang, "ev_share"),
    })
}

fn wrap(name: &[u8], phrase: &[u8], text: &[u8], max_rows: usize) -> Vec<Vec<u8>> {
    let mut words: Vec<Vec<u8>> = Vec::new();
    if !name.is_empty() {
        let mut w: Vec<u8> = name.iter().take(NAME_MAX).map(|g| g + ACCENT).collect();
        while w.last() == Some(&ACCENT) {
            w.pop();
        }
        words.push(w);
    }
    for w in phrase.split(|g| *g == 0).filter(|w| !w.is_empty()) {
        words.push(w.iter().map(|g| g + ACCENT).collect());
    }
    if let Some(last) = words.last_mut() {
        if phrase.is_empty() || !text.is_empty() {
            last.push(b':');
        }
    }
    for w in text.split(|g| *g == 0).filter(|w| !w.is_empty()) {
        words.push(w.to_vec());
    }

    let mut rows: Vec<Vec<u8>> = Vec::new();
    let mut cur: Vec<u8> = Vec::new();
    for mut w in words {
        loop {
            let sep = usize::from(!cur.is_empty());
            if cur.len() + sep + w.len() <= TEXT_COLS {
                if sep == 1 {
                    cur.push(0);
                }
                cur.extend_from_slice(&w);
                break;
            }
            if w.len() > TEXT_COLS {
                let room = TEXT_COLS.saturating_sub(cur.len() + sep);
                if cur.is_empty() || room >= 3 {
                    if sep == 1 {
                        cur.push(0);
                    }
                    cur.extend_from_slice(&w[..room]);
                    w = w[room..].to_vec();
                }
            }
            rows.push(std::mem::take(&mut cur));
        }
    }
    if !cur.is_empty() {
        rows.push(cur);
    }
    if rows.len() > max_rows {
        rows.truncate(max_rows);
        let last = rows.last_mut().unwrap();
        let ell = charset::glyph_for('…').unwrap();
        if last.len() >= TEXT_COLS {
            last.truncate(TEXT_COLS - 1);
        }
        while last.last() == Some(&0) {
            last.pop();
        }
        last.push(ell);
    }
    rows
}

pub fn message_rows(msg: &ChatMessage, max_rows: usize, lang: Lang) -> Vec<[u8; COLS]> {
    let name = charset::encode(&msg.name);
    let phrase = event_phrase(lang, &msg.kind).map(|p| charset::encode(&p)).unwrap_or_default();
    let text = charset::encode(&msg.text);
    let marker = msg.source.marker() | if msg.kind == Kind::Chat { 0 } else { MARK_EVENT };
    wrap(&name, &phrase, &text, max_rows.max(1))
        .into_iter()
        .enumerate()
        .map(|(i, r)| {
            let mut row = [0u8; COLS];
            row[0] = if i == 0 { marker } else { marker | MARK_CONT };
            for (j, g) in r.iter().take(TEXT_COLS).enumerate() {
                row[j + 1] = *g;
            }
            row
        })
        .collect()
}

pub fn build_grid<'a, I>(messages: I, max_rows: usize, lang: Lang) -> Grid
where
    I: DoubleEndedIterator<Item = &'a ChatMessage>,
{
    let mut rows: Vec<[u8; COLS]> = Vec::new();
    for msg in messages.rev() {
        let mut r = message_rows(msg, max_rows, lang);
        while let Some(row) = r.pop() {
            rows.push(row);
            if rows.len() == ROWS {
                break;
            }
        }
        if rows.len() == ROWS {
            break;
        }
    }
    let mut grid = [0u8; CELLS];
    let offset = ROWS - rows.len();
    for (k, row) in rows.iter().rev().enumerate() {
        let r = offset + k;
        grid[r * COLS..(r + 1) * COLS].copy_from_slice(row);
    }
    grid
}

#[cfg(test)]
pub fn row_text(grid: &Grid, row: usize) -> String {
    grid[row * COLS + 1..(row + 1) * COLS]
        .iter()
        .map(|c| charset::decode_glyph(if *c >= ACCENT { c - ACCENT } else { *c }))
        .collect::<String>()
        .trim_end()
        .to_string()
}

#[cfg(test)]
mod tests {
    use super::*;

    fn msg(name: &str, text: &str) -> ChatMessage {
        ChatMessage::chat(Source::Twitch, None, name.to_lowercase(), name.into(), text.into())
    }

    #[test]
    fn short_message_bottom_row() {
        let m = vec![msg("Kev", "welche welt?")];
        let g = build_grid(m.iter(), 3, Lang::En);
        assert_eq!(row_text(&g, ROWS - 1), "Kev: welche welt?");
        assert_eq!(g[(ROWS - 1) * COLS], MARK_TWITCH);
        assert_eq!(g[(ROWS - 1) * COLS + 1], b'K' + ACCENT);
        assert_eq!(g[(ROWS - 1) * COLS + 4], b':');
        for r in 0..ROWS - 1 {
            assert_eq!(row_text(&g, r), "");
            assert_eq!(g[r * COLS], 0);
        }
    }

    #[test]
    fn wraps_on_words() {
        let m = vec![msg("Lukas_VR", "yo der beat ist richtig krank heute, mach weiter so")];
        let g = build_grid(m.iter(), 5, Lang::En);
        let lines: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        let n = lines.len();
        assert!(n >= 3 && n <= 5);
        assert_eq!(g[(ROWS - n) * COLS], MARK_TWITCH);
        for r in ROWS - n + 1..ROWS {
            assert_eq!(g[r * COLS], MARK_TWITCH | MARK_CONT);
        }
        for l in &lines {
            assert!(l.chars().count() <= TEXT_COLS);
        }
        assert_eq!(lines.join(" "), "Lukas_VR: yo der beat ist richtig krank heute, mach weiter so");
    }

    #[test]
    fn long_word_breaks_and_truncates() {
        let m = vec![msg("x", &"a".repeat(200))];
        let g = build_grid(m.iter(), 3, Lang::En);
        let lines: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        assert_eq!(lines.len(), 3);
        assert!(lines[2].ends_with('…'));
        assert!(lines.iter().all(|l| l.chars().count() <= TEXT_COLS));
    }

    #[test]
    fn newest_at_bottom_and_overflow() {
        let m: Vec<ChatMessage> = (0..ROWS + 3).map(|i| msg(&format!("u{i}"), "hi")).collect();
        let g = build_grid(m.iter(), 3, Lang::En);
        assert_eq!(row_text(&g, ROWS - 1), format!("u{}: hi", ROWS + 2));
        assert_eq!(row_text(&g, 0), "u3: hi");
    }

    #[test]
    fn long_name_cut() {
        let m = vec![msg("AVeryVeryLongUserName123", "ok")];
        let g = build_grid(m.iter(), 3, Lang::En);
        assert_eq!(row_text(&g, ROWS - 1), "AVeryVeryLon: ok");
    }

    #[test]
    fn emoji_only_message_keeps_name() {
        let m = vec![msg("zoe", "🔥🔥")];
        let g = build_grid(m.iter(), 3, Lang::En);
        assert_eq!(row_text(&g, ROWS - 1), "zoe:");
    }

    #[test]
    fn events_have_gold_marker_and_phrase() {
        let mut e = msg("Kev", "");
        e.kind = Kind::Sub { months: 5, tier: "1000".into() };
        let g = build_grid([e.clone()].iter(), 3, Lang::En);
        assert_eq!(format!("{} {}", row_text(&g, ROWS - 2), row_text(&g, ROWS - 1)), "Kev subscribed for 5 months");
        assert_eq!(g[(ROWS - 2) * COLS], MARK_TWITCH | MARK_EVENT);
        assert_eq!(g[(ROWS - 2) * COLS + 5], b's' + ACCENT);
        e.text = "hype!".into();
        let g = build_grid([e.clone()].iter(), 3, Lang::De);
        let all: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        assert_eq!(all.join(" "), "Kev abonniert seit 5 Monaten: hype!");
        e.kind = Kind::Gift { name: "Rose".into(), count: 5 };
        e.source = Source::TikTok;
        e.text.clear();
        let g = build_grid([e].iter(), 3, Lang::En);
        assert_eq!(row_text(&g, ROWS - 1), "Kev sent Rose x5");
        assert_eq!(g[(ROWS - 1) * COLS], MARK_TIKTOK | MARK_EVENT);
    }
}
