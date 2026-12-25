use crate::i18n::Lang;
use serde::{Deserialize, Serialize};
use std::path::PathBuf;

pub const WINDOW: u8 = 2;

#[derive(Clone, Debug, Serialize, Deserialize, PartialEq)]
#[serde(default)]
pub struct Settings {
    pub twitch_channel: String,
    pub tiktok_user: String,
    pub euler_key: String,
    pub use_twitch: bool,
    pub use_tiktok: bool,
    pub osc_host: String,
    pub osc_port: u16,
    pub rows: usize,
    pub max_rows: usize,
    pub window: u8,
    pub hide_commands: bool,
    pub show_icons: bool,
    pub show_emojis: bool,
    pub ignore: String,
    pub auto_connect: bool,
    pub lang: Lang,
    pub ev_subs: bool,
    pub ev_gifted: bool,
    pub ev_bits: bool,
    pub ev_raids: bool,
    pub ev_gifts: bool,
    pub ev_follows: bool,
    pub ev_shares: bool,
}

impl Default for Settings {
    fn default() -> Self {
        Self {
            twitch_channel: String::new(),
            tiktok_user: String::new(),
            euler_key: String::new(),
            use_twitch: true,
            use_tiktok: true,
            osc_host: "127.0.0.1".into(),
            osc_port: 9000,
            rows: crate::layout::ROWS,
            max_rows: 10,
            window: WINDOW,
            hide_commands: true,
            show_icons: true,
            show_emojis: true,
            ignore: "nightbot, streamelements, streamlabs, moobot, fossabot, wizebot".into(),
            auto_connect: false,
            lang: Lang::En,
            ev_subs: true,
            ev_gifted: true,
            ev_bits: true,
            ev_raids: true,
            ev_gifts: true,
            ev_follows: true,
            ev_shares: false,
        }
    }
}

impl Settings {
    pub fn ignored(&self, login: &str, name: &str) -> bool {
        self.ignore
            .split([',', ';', ' '])
            .map(|s| s.trim().trim_start_matches('@').to_lowercase())
            .filter(|s| !s.is_empty())
            .any(|s| s == login.to_lowercase() || s == name.to_lowercase())
    }
}

fn path() -> Option<PathBuf> {
    Some(dirs::config_dir()?.join("NyrexArmChat").join("settings.json"))
}

fn parse(json: &str) -> Option<Settings> {
    let raw: serde_json::Value = serde_json::from_str(json).ok()?;
    let old = raw.get("window").is_none();
    let mut s: Settings = serde_json::from_value(raw).ok()?;
    if old && s.max_rows == 5 {
        s.max_rows = Settings::default().max_rows;
    }
    s.rows = s.rows.clamp(crate::layout::ROWS_MIN, crate::layout::ROWS_MAX);
    Some(s)
}

pub fn load() -> Settings {
    path().and_then(|p| std::fs::read_to_string(p).ok()).and_then(|s| parse(&s)).unwrap_or_default()
}

pub fn save(s: &Settings) {
    if let Some(p) = path() {
        if let Some(dir) = p.parent() {
            let _ = std::fs::create_dir_all(dir);
        }
        if let Ok(json) = serde_json::to_string_pretty(s) {
            let _ = std::fs::write(p, json);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn ignore_list() {
        let s = Settings::default();
        assert!(s.ignored("nightbot", "Nightbot"));
        assert!(s.ignored("x", "StreamElements"));
        assert!(!s.ignored("lukas_vr", "Lukas_VR"));
    }

    #[test]
    fn partial_json_uses_defaults() {
        let s: Settings = serde_json::from_str(r#"{"twitch_channel":"nyrexfur"}"#).unwrap();
        assert_eq!(s.twitch_channel, "nyrexfur");
        assert_eq!(s.osc_port, 9000);
        assert_eq!(s.lang, Lang::En);
    }

    #[test]
    fn old_default_line_limit_moves_up_once() {
        assert_eq!(parse(r#"{"max_rows":5}"#).unwrap().max_rows, 10);
        assert_eq!(parse(r#"{"max_rows":3}"#).unwrap().max_rows, 3);
        assert_eq!(parse(r#"{"max_rows":5,"window":2}"#).unwrap().max_rows, 5);
    }
}
