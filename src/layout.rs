use crate::charset::{self, ACCENT};

pub const COLS: usize = 40;
pub const ROWS: usize = 10;
pub const CELLS: usize = COLS * ROWS;
pub const TEXT_COLS: usize = COLS - 1;
pub const NAME_MAX: usize = 16;

pub const MARK_TWITCH: u8 = 1;
pub const MARK_TIKTOK: u8 = 2;
pub const MARK_SYSTEM: u8 = 3;
pub const MARK_CONT: u8 = 4;

pub fn marker_source(m: u8) -> u8 {
    m & 3
}

pub fn marker_cont(m: u8) -> bool {
    m & MARK_CONT != 0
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
pub struct ChatMessage {
    pub source: Source,
    pub id: Option<String>,
    pub login: String,
    pub name: String,
    pub text: String,
}

fn wrap(name: &[u8], text: &[u8], max_rows: usize) -> Vec<Vec<u8>> {
    let mut words: Vec<Vec<u8>> = Vec::new();
    if !name.is_empty() {
        let mut w: Vec<u8> = name.iter().take(NAME_MAX).map(|g| g + ACCENT).collect();
        while w.last() == Some(&ACCENT) {
            w.pop();
        }
        w.push(b':');
        words.push(w);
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

pub fn message_rows(msg: &ChatMessage, max_rows: usize) -> Vec<[u8; COLS]> {
    let name = charset::encode(&msg.name);
    let text = charset::encode(&msg.text);
    let marker = msg.source.marker();
    wrap(&name, &text, max_rows.max(1))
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

pub fn build_grid<'a, I>(messages: I, max_rows: usize) -> Grid
where
    I: DoubleEndedIterator<Item = &'a ChatMessage>,
{
    let mut rows: Vec<[u8; COLS]> = Vec::new();
    for msg in messages.rev() {
        let mut r = message_rows(msg, max_rows);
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
        ChatMessage { source: Source::Twitch, id: None, login: name.to_lowercase(), name: name.into(), text: text.into() }
    }

    #[test]
    fn short_message_bottom_row() {
        let m = vec![msg("Kev", "welche welt ist das?")];
        let g = build_grid(m.iter(), 3);
        assert_eq!(row_text(&g, ROWS - 1), "Kev: welche welt ist das?");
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
        let m = vec![msg("Lukas_VR", "yo der beat ist richtig krank heute, mach weiter so bitte")];
        let g = build_grid(m.iter(), 3);
        let lines: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        assert_eq!(lines.len(), 2);
        assert_eq!(g[(ROWS - 2) * COLS], MARK_TWITCH);
        assert_eq!(g[(ROWS - 1) * COLS], MARK_TWITCH | MARK_CONT);
        for l in &lines {
            assert!(l.chars().count() <= TEXT_COLS);
        }
        assert_eq!(lines.join(" "), "Lukas_VR: yo der beat ist richtig krank heute, mach weiter so bitte");
    }

    #[test]
    fn long_word_breaks_and_truncates() {
        let m = vec![msg("x", &"a".repeat(200))];
        let g = build_grid(m.iter(), 3);
        let lines: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        assert_eq!(lines.len(), 3);
        assert!(lines[2].ends_with('…'));
        assert!(lines.iter().all(|l| l.chars().count() <= TEXT_COLS));
    }

    #[test]
    fn newest_at_bottom_and_overflow() {
        let m: Vec<ChatMessage> = (0..12).map(|i| msg(&format!("u{i}"), "hi")).collect();
        let g = build_grid(m.iter(), 3);
        assert_eq!(row_text(&g, ROWS - 1), "u11: hi");
        assert_eq!(row_text(&g, 0), "u2: hi");
    }

    #[test]
    fn long_name_cut() {
        let m = vec![msg("AVeryVeryLongUserName123", "ok")];
        let g = build_grid(m.iter(), 3);
        assert_eq!(row_text(&g, ROWS - 1), "AVeryVeryLongUse: ok");
    }

    #[test]
    fn emoji_only_message_keeps_name() {
        let m = vec![msg("zoe", "🔥🔥")];
        let g = build_grid(m.iter(), 3);
        assert_eq!(row_text(&g, ROWS - 1), "zoe:");
    }
}
