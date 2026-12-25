use crate::charset::{self, Tok, ICON, PILL_LEVEL, PILL_RANK, PILL_TEAM, PILL_TEAM_OFF, SPACE};
use crate::i18n::{t, tf, Lang};
use crate::icons;
use crate::pack;

pub const ROWS: usize = 25;
pub const ROWS_MIN: usize = 12;
pub const ROWS_MAX: usize = 32;
#[cfg(test)]
pub const COLS: usize = 40;
#[cfg(test)]
pub const TEXT_COLS: usize = COLS - 1;
pub const NAME_MAX: usize = 12;
pub const BADGES_MAX: usize = 2;
pub const PILL_TEXT_MAX: usize = 4;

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

pub fn cols_for(rows: usize) -> usize {
    (rows * 8 + 2) / 5
}

#[derive(Clone, Debug, PartialEq)]
pub struct Grid {
    pub rows: usize,
    pub cols: usize,
    cells: Vec<u8>,
}

impl Grid {
    pub fn new(rows: usize) -> Self {
        let rows = rows.clamp(ROWS_MIN, ROWS_MAX);
        let cols = cols_for(rows);
        Self { rows, cols, cells: vec![0; rows * cols] }
    }

    pub fn row(&self, r: usize) -> &[u8] {
        &self.cells[r * self.cols..(r + 1) * self.cols]
    }

    pub fn row_mut(&mut self, r: usize) -> &mut [u8] {
        &mut self.cells[r * self.cols..(r + 1) * self.cols]
    }
}

impl<I: std::slice::SliceIndex<[u8]>> std::ops::Index<I> for Grid {
    type Output = I::Output;

    fn index(&self, i: I) -> &I::Output {
        &self.cells[i]
    }
}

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
    pub badges: Vec<u8>,
    pub rank: u8,
    pub level: u8,
    pub team: Option<Team>,
}

#[derive(Clone, Debug, PartialEq)]
pub struct Team {
    pub name: String,
    pub level: u8,
    pub active: bool,
}

impl ChatMessage {
    pub fn chat(source: Source, id: Option<String>, login: String, name: String, text: String) -> Self {
        Self { source, kind: Kind::Chat, id, login, name, text, badges: Vec::new(), rank: 0, level: 0, team: None }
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

pub fn event_icon(kind: &Kind) -> Option<u8> {
    Some(match kind {
        Kind::Chat => return None,
        Kind::Sub { .. } => icons::EV_SUB,
        Kind::SubGift { .. } | Kind::MassGift { .. } | Kind::Gift { .. } => icons::EV_GIFT,
        Kind::Bits(_) => icons::EV_BITS,
        Kind::Raid(_) => icons::EV_RAID,
        Kind::Follow => icons::EV_FOLLOW,
        Kind::Share => icons::EV_SHARE,
    })
}

#[derive(Clone, Copy, Debug)]
pub struct Opts {
    pub rows: usize,
    pub max_rows: usize,
    pub lang: Lang,
    pub icons: bool,
    pub emojis: bool,
}

impl Opts {
    #[cfg(test)]
    pub fn new(max_rows: usize, lang: Lang) -> Self {
        Self { rows: ROWS, max_rows, lang, icons: true, emojis: true }
    }
}

fn width(toks: &[Tok]) -> usize {
    toks.iter().map(|t| t.width()).sum()
}

fn tokens(msg: &ChatMessage, opts: &Opts) -> Vec<Tok> {
    let mut out: Vec<Tok> = Vec::new();
    if opts.icons {
        if let Some(i) = event_icon(&msg.kind) {
            out.extend([Tok::Icon(i), SPACE]);
        } else if !msg.badges.is_empty() {
            out.extend(msg.badges.iter().take(BADGES_MAX).map(|b| Tok::Icon(*b)));
            out.push(SPACE);
        }
    }

    if msg.source == Source::TikTok && msg.kind == Kind::Chat {
        return tiktok_tokens(msg, opts);
    }
    let mut out: Vec<Tok> = out;
    let mut name: Vec<Tok> = Vec::new();
    for tok in charset::encode(&msg.name, opts.emojis) {
        if width(&name) + tok.width() > NAME_MAX {
            break;
        }
        name.push(tok);
    }
    while name.last() == Some(&SPACE) {
        name.pop();
    }
    out.extend(name.iter().map(|t| t.accent()));

    let phrase = event_phrase(opts.lang, &msg.kind).map(|p| charset::encode(&p, false)).unwrap_or_default();
    let text = charset::encode(&msg.text, opts.emojis);
    if !phrase.is_empty() {
        if !name.is_empty() {
            out.push(SPACE);
        }
        out.extend(phrase.iter().map(|t| if *t == SPACE { SPACE } else { t.accent() }));
    }
    if (phrase.is_empty() || !text.is_empty()) && !(name.is_empty() && phrase.is_empty()) {
        out.push(Tok::G(b':'));
    }
    if !text.is_empty() {
        out.push(SPACE);
        out.extend(text);
    }
    out
}

fn pill(code: u8, text: &str) -> Vec<Tok> {
    let mut v = vec![Tok::G(code)];
    v.extend(charset::encode(text, false).into_iter().filter(|t| matches!(t, Tok::G(g) if *g >= 4 && *g < ICON)).take(PILL_TEXT_MAX));
    v
}

fn name_tokens(msg: &ChatMessage, opts: &Opts, max: usize) -> Vec<Tok> {
    let mut name: Vec<Tok> = Vec::new();
    for tok in charset::encode(&msg.name, opts.emojis) {
        if width(&name) + tok.width() > max {
            break;
        }
        name.push(tok);
    }
    while name.last() == Some(&SPACE) {
        name.pop();
    }
    name.iter().map(|t| t.accent()).collect()
}

fn tiktok_tokens(msg: &ChatMessage, opts: &Opts) -> Vec<Tok> {
    let text_cols = cols_for(opts.rows) - 1;
    let mut icons_part: Vec<Tok> = Vec::new();
    let mut level: Vec<Tok> = Vec::new();
    let mut team: Vec<Tok> = Vec::new();
    let mut rank: Vec<Tok> = Vec::new();
    if opts.icons {
        icons_part = msg.badges.iter().take(BADGES_MAX).map(|b| Tok::Icon(*b)).collect();
        if msg.level > 0 {
            level = pill(PILL_LEVEL, &msg.level.to_string());
        }
        if let Some(t) = &msg.team {
            let code = if t.active { PILL_TEAM[(t.level.clamp(1, 3) - 1) as usize] } else { PILL_TEAM_OFF };
            team = pill(code, &t.name);
        }
        if (1..=3).contains(&msg.rank) {
            let label = match opts.lang {
                Lang::De => format!("Nr.{}", msg.rank),
                _ => format!("No.{}", msg.rank),
            };
            rank = pill(PILL_RANK, &label);
        }
    }
    let mut name = name_tokens(msg, opts, NAME_MAX);
    let build = |icons_part: &[Tok], level: &[Tok], team: &[Tok], name: &[Tok], rank: &[Tok]| -> Vec<Tok> {
        let mut out: Vec<Tok> = Vec::new();
        out.extend_from_slice(icons_part);
        out.extend_from_slice(level);
        out.extend_from_slice(team);
        let last_pill = if !team.is_empty() {
            team.len() - 1
        } else if !level.is_empty() {
            level.len() - 1
        } else {
            0
        };
        if !out.is_empty() && (last_pill < 3 || name.is_empty()) {
            out.push(SPACE);
        }
        out.extend_from_slice(name);
        if !rank.is_empty() {
            out.push(SPACE);
            out.extend_from_slice(rank);
        }
        out
    };
    let mut header = build(&icons_part, &level, &team, &name, &rank);
    for step in 0..5 {
        if width(&header) <= text_cols {
            break;
        }
        match step {
            0 if !rank.is_empty() => rank = pill(PILL_RANK, &msg.rank.to_string()),
            0 => {}
            1 => team.clear(),
            2 => icons_part.clear(),
            3 => level.clear(),
            _ => {
                let room = text_cols - (width(&header) - width(&name));
                name = name_tokens(msg, opts, room);
            }
        }
        header = build(&icons_part, &level, &team, &name, &rank);
    }
    let text = charset::encode(&msg.text, opts.emojis);
    if !text.is_empty() {
        header.push(Tok::Break);
        header.extend(text);
    }
    header
}

fn wrap(flat: &[Tok], max_rows: usize, text_cols: usize) -> Vec<Vec<Tok>> {
    let mut rows: Vec<Vec<Tok>> = Vec::new();
    let mut cur: Vec<Tok> = Vec::new();
    for &tok in flat {
        if tok == Tok::Break {
            while cur.last() == Some(&SPACE) {
                cur.pop();
            }
            rows.push(std::mem::take(&mut cur));
            continue;
        }
        if width(&cur) + tok.width() > text_cols {
            while cur.last() == Some(&SPACE) {
                cur.pop();
            }
            rows.push(std::mem::take(&mut cur));
        }
        if cur.is_empty() && tok == SPACE {
            continue;
        }
        cur.push(tok);
    }
    while cur.last() == Some(&SPACE) {
        cur.pop();
    }
    if !cur.is_empty() {
        rows.push(cur);
    }
    if rows.len() > max_rows {
        rows.truncate(max_rows);
        let last = rows.last_mut().unwrap();
        while width(last) > text_cols - 1 {
            last.pop();
        }
        while last.last() == Some(&SPACE) {
            last.pop();
        }
        last.push(Tok::G(charset::glyph_for('…').unwrap()));
    }
    rows
}

pub fn message_rows(msg: &ChatMessage, opts: &Opts) -> Vec<Vec<u8>> {
    let cols = cols_for(opts.rows);
    let marker = msg.source.marker() | if msg.kind == Kind::Chat { 0 } else { MARK_EVENT };
    let flat = tokens(msg, opts);
    let extra = usize::from(flat.contains(&Tok::Break));
    wrap(&flat, opts.max_rows.max(1) + extra, cols - 1)
        .into_iter()
        .enumerate()
        .map(|(i, r)| {
            let mut row = vec![0u8; cols];
            row[0] = if i == 0 { marker } else { marker | MARK_CONT };
            let mut c = 1;
            for tok in r {
                match tok {
                    Tok::G(g) => {
                        row[c] = g;
                        c += 1;
                    }
                    Tok::Icon(i) => {
                        row[c] = ICON;
                        row[c + 1] = i;
                        c += 2;
                    }
                    Tok::Break => {}
                }
            }
            row
        })
        .collect()
}

pub fn build_grid<'a, I>(messages: I, opts: &Opts) -> Grid
where
    I: DoubleEndedIterator<Item = &'a ChatMessage>,
{
    let mut grid = Grid::new(opts.rows);
    let opts = &Opts { rows: grid.rows, ..*opts };
    let mut rows: Vec<Vec<u8>> = Vec::new();
    let mut room = pack::text_bytes(grid.rows);
    'fill: for msg in messages.rev() {
        for row in message_rows(msg, opts).into_iter().rev() {
            let cost = pack::encode_row(&row).0.len();
            if rows.len() == grid.rows || cost > room {
                break 'fill;
            }
            room -= cost;
            rows.push(row);
        }
    }
    let offset = grid.rows - rows.len();
    for (k, row) in rows.iter().rev().enumerate() {
        grid.row_mut(offset + k).copy_from_slice(row);
    }
    grid
}

#[cfg(test)]
pub fn row_text(grid: &Grid, row: usize) -> String {
    let cells = &grid.row(row)[1..];
    let mut out = String::new();
    let mut i = 0;
    while i < cells.len() {
        let c = cells[i];
        if c == ICON {
            out.push_str(&format!("[{}]", cells[i + 1]));
            i += 2;
            continue;
        }
        out.push(charset::decode_glyph(if c >= charset::ACCENT { c - charset::ACCENT } else { c }));
        i += 1;
    }
    out.trim_end().to_string()
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::charset::ACCENT;

    fn msg(name: &str, text: &str) -> ChatMessage {
        ChatMessage::chat(Source::Twitch, None, name.to_lowercase(), name.into(), text.into())
    }

    #[test]
    fn short_message_bottom_row() {
        let m = vec![msg("Kev", "welche welt?")];
        let g = build_grid(m.iter(), &Opts::new(3, Lang::En));
        assert_eq!(row_text(&g, ROWS - 1), "Kev: welche welt?");
        assert_eq!(g[(ROWS - 1) * COLS], MARK_TWITCH);
        assert_eq!(g[(ROWS - 1) * COLS + 1], b'K' + ACCENT);
        assert_eq!(g[(ROWS - 1) * COLS + 4], b':');
        for r in 0..ROWS - 1 {
            assert_eq!(row_text(&g, r), "");
            assert_eq!(g[r * COLS], 0);
        }
    }

    fn squash(s: &str) -> String {
        s.chars().filter(|c| *c != ' ').collect()
    }

    #[test]
    fn fills_lines() {
        let m = vec![msg(
            "Lukas_VR",
            "yo der beat ist richtig krank heute, mach weiter so und spiel den noch mal, der ist so gut dass alle tanzen",
        )];
        let g = build_grid(m.iter(), &Opts::new(5, Lang::En));
        let lines: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        let n = lines.len();
        assert!(n >= 3 && n <= 5);
        assert_eq!(g[(ROWS - n) * COLS], MARK_TWITCH);
        for r in ROWS - n + 1..ROWS {
            assert_eq!(g[r * COLS], MARK_TWITCH | MARK_CONT);
        }
        for l in &lines[..n - 1] {
            assert!(l.chars().count() >= TEXT_COLS - 1 && l.chars().count() <= TEXT_COLS);
        }
        assert_eq!(
            squash(&lines.concat()),
            squash("Lukas_VR: yo der beat ist richtig krank heute, mach weiter so und spiel den noch mal, der ist so gut dass alle tanzen")
        );
    }

    #[test]
    fn long_word_breaks_and_truncates() {
        let m = vec![msg("x", &"a".repeat(200))];
        let g = build_grid(m.iter(), &Opts::new(3, Lang::En));
        let lines: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        assert_eq!(lines.len(), 3);
        assert!(lines[2].ends_with('…'));
        assert!(lines.iter().all(|l| l.chars().count() <= TEXT_COLS));
    }

    #[test]
    fn newest_at_bottom_and_overflow() {
        let m: Vec<ChatMessage> = (0..ROWS + 3).map(|i| msg(&format!("u{i}"), "hi")).collect();
        let g = build_grid(m.iter(), &Opts::new(3, Lang::En));
        assert_eq!(row_text(&g, ROWS - 1), format!("u{}: hi", ROWS + 2));
        assert_eq!(row_text(&g, 0), "u3: hi");
    }

    #[test]
    fn long_name_cut() {
        let m = vec![msg("AVeryVeryLongUserName123", "ok")];
        let g = build_grid(m.iter(), &Opts::new(3, Lang::En));
        assert_eq!(row_text(&g, ROWS - 1), "AVeryVeryLon: ok");
    }

    #[test]
    fn emoji_only_message_keeps_name() {
        let m = vec![msg("zoe", "🔥🔥")];
        let mut o = Opts::new(3, Lang::En);
        o.emojis = false;
        assert_eq!(row_text(&build_grid(m.iter(), &o), ROWS - 1), "zoe:");
        let fire = icons::EMOJI.iter().find(|(s, _)| *s == [0x1F525]).unwrap().1;
        let g = build_grid(m.iter(), &Opts::new(3, Lang::En));
        assert_eq!(row_text(&g, ROWS - 1), format!("zoe: [{fire}][{fire}]"));
        assert_eq!(g[(ROWS - 1) * COLS + 6], ICON);
        assert_eq!(g[(ROWS - 1) * COLS + 7], fire);
    }

    #[test]
    fn badges_and_icons_never_split() {
        let mut m = msg("Kev", &"🔥".repeat(30));
        m.badges = vec![icons::MODERATOR, icons::VIP, icons::SUBSCRIBER];
        let g = build_grid([m.clone()].iter(), &Opts::new(5, Lang::En));
        let first = (0..ROWS).find(|r| g[r * COLS] != 0).unwrap();
        assert_eq!(&g[first * COLS + 1..first * COLS + 6], &[ICON, icons::MODERATOR, ICON, icons::VIP, 0]);
        for r in 0..ROWS {
            let cells = &g[r * COLS + 1..(r + 1) * COLS];
            let mut i = 0;
            while i < cells.len() {
                if cells[i] == ICON {
                    assert!(i + 1 < cells.len());
                    i += 2;
                } else {
                    i += 1;
                }
            }
        }
        let mut o = Opts::new(5, Lang::En);
        o.icons = false;
        let g = build_grid([m].iter(), &o);
        let first = (0..ROWS).find(|r| g[r * COLS] != 0).unwrap();
        assert_eq!(g[first * COLS + 1], b'K' + ACCENT);
    }

    #[test]
    fn tiktok_name_row_then_message() {
        let mut m = ChatMessage::chat(Source::TikTok, None, "p".into(), "PlotGoneWild".into(), "War tbh n versehen".into());
        m.level = 5;
        m.rank = 1;
        m.team = Some(Team { name: "Wild".into(), level: 2, active: true });
        let g = build_grid([m.clone()].iter(), &Opts::new(3, Lang::De));
        let r0 = ROWS - 2;
        assert_eq!(g[r0 * COLS], MARK_TIKTOK);
        let row = &g[r0 * COLS + 1..(r0 + 1) * COLS];
        assert_eq!(&row[..7], &[PILL_LEVEL, b'5', PILL_TEAM[1], b'W', b'i', b'l', b'd']);
        assert_eq!(row[7], b'P' + ACCENT);
        assert_eq!(&row[19..25], &[0, PILL_RANK, b'N', b'r', b'.', b'1']);
        assert_eq!(row_text(&g, ROWS - 1), "War tbh n versehen");
        assert_eq!(g[(ROWS - 1) * COLS], MARK_TIKTOK | MARK_CONT);

        m.name = "AVeryVeryLongUser".into();
        m.badges = vec![icons::TT_MODERATOR];
        let g = build_grid([m.clone()].iter(), &Opts::new(3, Lang::De));
        let row = &g[r0 * COLS + 1..(r0 + 1) * COLS];
        assert_eq!(&row[..6], &[ICON, icons::TT_MODERATOR, PILL_LEVEL, b'5', PILL_TEAM[1], b'W']);
        assert!(row.contains(&PILL_RANK));

        m.team.as_mut().unwrap().active = false;
        m.badges.clear();
        m.name = "Mia".into();
        let g = build_grid([m].iter(), &Opts::new(3, Lang::De));
        assert_eq!(g[r0 * COLS + 3], PILL_TEAM_OFF);
        let row = &g[r0 * COLS + 1..(r0 + 1) * COLS];
        assert_eq!(&row[7..15], &[b'M' + ACCENT, b'i' + ACCENT, b'a' + ACCENT, 0, PILL_RANK, b'N', b'r', b'.']);
    }

    #[test]
    fn every_window_size_fits() {
        for rows in ROWS_MIN..=ROWS_MAX {
            let mut o = Opts::new(5, Lang::De);
            o.rows = rows;
            let mut m = ChatMessage::chat(Source::TikTok, None, "p".into(), "PlotGoneWild".into(), "War tbh n versehen 🔥".repeat(4));
            m.level = 27;
            m.rank = 1;
            m.badges = vec![icons::TT_MODERATOR];
            m.team = Some(Team { name: "Wild".into(), level: 2, active: true });
            let g = build_grid([m].iter(), &o);
            assert_eq!((g.rows, g.cols), (rows, cols_for(rows)));
            assert_eq!(g.row(rows - 1)[0], MARK_TIKTOK | MARK_CONT);
        }
        assert_eq!(cols_for(ROWS), COLS);
    }

    #[test]
    fn events_have_gold_marker_and_phrase() {
        let mut e = msg("Kevin_the_VJ", "");
        e.kind = Kind::Sub { months: 555, tier: "1000".into() };
        let g = build_grid([e.clone()].iter(), &Opts::new(3, Lang::En));
        assert_eq!(
            squash(&format!("{}{}", row_text(&g, ROWS - 2), row_text(&g, ROWS - 1))),
            squash(&format!("[{}]Kevin_the_VJ subscribed for 555 months", icons::EV_SUB))
        );
        assert_eq!(g[(ROWS - 2) * COLS], MARK_TWITCH | MARK_EVENT);
        assert_eq!(g[(ROWS - 2) * COLS + 1], ICON);
        assert_eq!(g[(ROWS - 2) * COLS + 2], icons::EV_SUB);
        assert_eq!(g[(ROWS - 2) * COLS + 17], b's' + ACCENT);
        e.text = "hype!".into();
        let g = build_grid([e.clone()].iter(), &Opts::new(3, Lang::De));
        let all: Vec<String> = (0..ROWS).map(|r| row_text(&g, r)).filter(|s| !s.is_empty()).collect();
        assert_eq!(squash(&all.concat()), squash(&format!("[{}]Kevin_the_VJ abonniert seit 555 Monaten: hype!", icons::EV_SUB)));
        e.kind = Kind::Gift { name: "Rose".into(), count: 5 };
        e.source = Source::TikTok;
        e.text.clear();
        let g = build_grid([e].iter(), &Opts::new(3, Lang::En));
        assert_eq!(row_text(&g, ROWS - 1), format!("[{}] Kevin_the_VJ sent Rose x5", icons::EV_GIFT));
        assert_eq!(g[(ROWS - 1) * COLS], MARK_TIKTOK | MARK_EVENT);
    }
}
