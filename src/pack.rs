use crate::charset::{ACCENT, ICON, PILL_LEVEL, PILL_RANK, PILL_TEAM, PILL_TEAM_OFF};
use crate::dict::DICT;
use crate::layout::{Grid, MARK_CONT, MARK_EVENT, PILL_TEXT_MAX};

pub const BYTES: usize = 960;
const FORMAT: u8 = 64;
const COMPLETE: u8 = 165;

const CODE_PILL: u8 = 1;
const CODE_NAME_END: u8 = 2;
const CODE_ACCENT_OFF: u8 = 3;
const PILLS: [u8; 6] = [PILL_LEVEL, PILL_RANK, PILL_TEAM_OFF, PILL_TEAM[0], PILL_TEAM[1], PILL_TEAM[2]];

pub type Packed = [u8; BYTES];

pub fn head_bytes(rows: usize) -> usize {
    1 + rows * 2
}

pub fn text_bytes(rows: usize) -> usize {
    BYTES - 1 - head_bytes(rows)
}

fn entry(i: usize) -> ([u8; 4], usize) {
    let v = DICT[i];
    ([0, 7, 14, 21].map(|s| ((v >> s) & 127) as u8), (v >> 28) as usize + 1)
}

fn compress(glyphs: &[u8], out: &mut Vec<u8>) {
    let n = glyphs.len();
    let mut cost = vec![0usize; n + 1];
    let mut step = vec![(0u8, 1usize); n];
    for i in (0..n).rev() {
        cost[i] = cost[i + 1] + 1;
        step[i] = (glyphs[i], 1);
        for d in 0..DICT.len() {
            let (chars, len) = entry(d);
            if glyphs[i..].starts_with(&chars[..len]) && cost[i + len] + 1 < cost[i] {
                cost[i] = cost[i + len] + 1;
                step[i] = (128 + d as u8, len);
            }
        }
    }
    let mut i = 0;
    while i < n {
        out.push(step[i].0);
        i += step[i].1;
    }
}

pub fn encode_row(row: &[u8]) -> (Vec<u8>, bool) {
    let end = row.iter().rposition(|c| *c != 0 && *c != ACCENT).map_or(1, |p| p + 1).max(1);
    let mut out = Vec::new();
    let mut run: Vec<u8> = Vec::new();
    let mut accent = false;
    let mut starts_accent = None;
    let mut c = 1;
    while c < end {
        let code = row[c];
        if let Some(kind) = PILLS.iter().position(|p| *p == code) {
            compress(&std::mem::take(&mut run), &mut out);
            let text: Vec<u8> = row[c + 1..].iter().copied().take(PILL_TEXT_MAX).take_while(|g| (4..ICON).contains(g)).collect();
            out.extend([CODE_PILL, (kind as u8) << 4 | text.len() as u8]);
            c += 1 + text.len();
            out.extend(text);
            continue;
        }
        if code == ICON {
            compress(&std::mem::take(&mut run), &mut out);
            out.extend([ICON, row[c + 1]]);
            c += 2;
            continue;
        }
        c += 1;
        if code == 0 || code == ACCENT {
            run.push(0);
            continue;
        }
        let is_accent = code > ACCENT;
        accent |= is_accent && starts_accent.is_none();
        starts_accent.get_or_insert(is_accent);
        if accent && !is_accent {
            accent = false;
            compress(&std::mem::take(&mut run), &mut out);
            if code == b':' {
                out.push(CODE_NAME_END);
                continue;
            }
            out.push(CODE_ACCENT_OFF);
        }
        run.push(code & 127);
    }
    compress(&run, &mut out);
    (out, starts_accent == Some(true))
}

pub fn pack(grid: &Grid) -> Packed {
    let mut out = [0u8; BYTES];
    let start = head_bytes(grid.rows);
    out[0] = grid.rows as u8 + FORMAT;
    out[BYTES - 1] = COMPLETE;
    let mut pos = 0;
    for r in 0..grid.rows {
        let row = grid.row(r);
        let mut head = pos as u16;
        if row[0] != 0 {
            let (bytes, starts_accent) = encode_row(row);
            if start + pos + bytes.len() > BYTES - 1 {
                break;
            }
            out[start + pos..start + pos + bytes.len()].copy_from_slice(&bytes);
            pos += bytes.len();
            head |= ((row[0] & 3) as u16) << 10;
            head |= u16::from(row[0] & MARK_CONT != 0) << 12;
            head |= u16::from(row[0] & MARK_EVENT != 0) << 13;
            head |= u16::from(starts_accent) << 14;
        }
        out[1 + r * 2..3 + r * 2].copy_from_slice(&head.to_le_bytes());
    }
    out
}

#[cfg(test)]
pub fn unpack(p: &Packed) -> Grid {
    let head = |r: usize| u16::from_le_bytes([p[1 + r * 2], p[2 + r * 2]]) as usize;
    let mut grid = Grid::new((p[0] - FORMAT) as usize);
    let (rows, cols, start) = (grid.rows, grid.cols, head_bytes(grid.rows));
    for r in 0..rows {
        let h = head(r);
        if (h >> 10) & 3 == 0 {
            continue;
        }
        let mut pos = h & 1023;
        let end = if r + 1 < rows { head(r + 1) & 1023 } else { text_bytes(rows) };
        let mut accent = (h >> 14) & 1 == 1;
        let row = grid.row_mut(r);
        row[0] = ((h >> 10) & 15) as u8;
        let mut c = 1;
        while pos < end && c < cols {
            let code = p[start + pos];
            pos += 1;
            match code {
                CODE_PILL => {
                    let info = p[start + pos];
                    let len = (info & 15) as usize;
                    row[c] = PILLS[(info >> 4) as usize];
                    row[c + 1..c + 1 + len].copy_from_slice(&p[start + pos + 1..start + pos + 1 + len]);
                    pos += 1 + len;
                    c += 1 + len;
                }
                ICON => {
                    row[c] = ICON;
                    row[c + 1] = p[start + pos];
                    pos += 1;
                    c += 2;
                }
                CODE_ACCENT_OFF => accent = false,
                CODE_NAME_END => {
                    accent = false;
                    row[c] = b':';
                    c += 1;
                }
                _ => {
                    let (chars, len) = if code >= 128 { entry((code - 128) as usize) } else { ([code, 0, 0, 0], 1) };
                    for g in &chars[..len] {
                        row[c] = if accent && *g != 0 { g + ACCENT } else { *g };
                        c += 1;
                    }
                }
            }
        }
    }
    grid
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::charset::{decode_glyph, encode};
    use crate::i18n::Lang;
    use crate::icons;
    use crate::layout::{build_grid, row_text, ChatMessage, Kind, Opts, Source, Team, COLS, ROWS, ROWS_MAX, ROWS_MIN};

    const LINES: [&str; 12] = [
        "Hey Nyrex, ich hab gestern deinen Stream gesehen und wollte mal fragen, wie lange du schon in VRChat Welten baust? Das sieht richtig krass aus!",
        "yo this drop is insane 🔥🔥 what's the name of the track??",
        "Kannst du mir vielleicht erklären, wie du die Lichter mit der Musik verbunden hast? Ich versuche das seit Wochen und bekomme es einfach nicht hin :(",
        "lol", "xD", "grüße aus Österreich 😍",
        "I've been watching you for like two hours now and honestly this is the best furry rave I have ever seen on Twitch, keep it up!",
        "https://example.com/watch?v=dQw4w9WgXcQ&t=42", "AAAAAAAAAAAAAAAAAAAAAAAAAAAA", "wann ist das nächste Event?", "ok: ja: nein", "1234567890 #!$%&/()=",
    ];

    fn chat() -> Vec<ChatMessage> {
        let mut v = Vec::new();
        for (i, l) in LINES.iter().enumerate() {
            let tt = i % 2 == 1;
            let src = if tt { Source::TikTok } else { Source::Twitch };
            let mut m = ChatMessage::chat(src, None, "u".into(), ["Kev", "Plot Gone:Wild", "Lukas_VR", "Mia"][i % 4].into(), (*l).into());
            m.badges = if i % 3 == 0 { vec![icons::MODERATOR, icons::VIP] } else { vec![] };
            if tt {
                m.level = (i * 7) as u8;
                m.rank = (i % 4) as u8;
                m.team = Some(Team { name: "Wild".into(), level: 1 + (i % 3) as u8, active: i % 4 == 1 });
            }
            if i % 5 == 4 {
                m.kind = Kind::Sub { months: 5, tier: "2000".into() };
            }
            v.push(m);
        }
        v
    }

    fn plain(g: &Grid) -> Vec<u8> {
        g[..].iter().map(|c| if *c == ACCENT { 0 } else { *c }).collect()
    }

    #[test]
    fn round_trip() {
        let all = chat();
        for from in 0..all.len() {
            for to in from + 1..=all.len() {
                for max_rows in [1, 3, 10, ROWS] {
                    for rows in [ROWS_MIN, 15, ROWS, ROWS_MAX] {
                        let g = build_grid(all[from..to].iter(), &Opts { rows, ..Opts::new(max_rows, Lang::De) });
                        assert_eq!(plain(&unpack(&pack(&g))), plain(&g));
                    }
                }
            }
        }
    }

    #[test]
    fn last_byte_marks_complete_data() {
        for rows in [ROWS_MIN, ROWS, ROWS_MAX] {
            assert_eq!(pack(&Grid::new(rows))[BYTES - 1], COMPLETE);
        }
    }

    #[test]
    fn dictionary_is_valid() {
        for i in 0..DICT.len() {
            let (chars, len) = entry(i);
            assert!((2..=4).contains(&len));
            assert!(chars[..len].iter().all(|g| *g == 0 || (4..ICON).contains(g) && decode_glyph(*g) != ' '));
        }
    }

    #[test]
    fn incompressible_text_keeps_newest_rows() {
        let noise = "qjxzvkQJXZWK7391".repeat(12);
        let v: Vec<ChatMessage> =
            (0..8).map(|i| ChatMessage::chat(Source::Twitch, None, "u".into(), format!("user{i}"), noise.clone())).collect();
        let g = build_grid(v.iter(), &Opts::new(5, Lang::En));
        assert_eq!(plain(&unpack(&pack(&g))), plain(&g));
        assert_ne!(g[(ROWS - 1) * COLS], 0);
        assert_eq!(g[0], 0);
    }

    #[test]
    fn holds_much_more_text_than_before() {
        let long = LINES[0].to_owned() + " " + LINES[2] + " " + LINES[6];
        let m = [ChatMessage::chat(Source::Twitch, None, "k".into(), "Kev".into(), long.clone())];
        let g = build_grid(m.iter(), &Opts::new(ROWS, Lang::De));
        let shown: String = (0..ROWS).map(|r| row_text(&g, r)).collect::<String>().replace(' ', "");
        assert!(encode(&long, true).len() > 400);
        assert_eq!(shown, format!("Kev:{}", long.replace(' ', "")));
    }
}
