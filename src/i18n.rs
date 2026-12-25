use serde::{Deserialize, Serialize};

#[derive(Clone, Copy, Debug, Default, PartialEq, Eq, Serialize, Deserialize)]
pub enum Lang {
    #[default]
    #[serde(rename = "en")]
    En,
    #[serde(rename = "de")]
    De,
}

impl Lang {
    pub const ALL: [Lang; 2] = [Lang::En, Lang::De];

    pub fn name(self) -> &'static str {
        match self {
            Lang::En => "English",
            Lang::De => "Deutsch",
        }
    }
}

const STRINGS: &[(&str, &str, &str)] = &[
    ("channel_hint", "Channel name", "Kanalname"),
    ("user_hint", "@username", "@benutzername"),
    ("tiktok_key", "TikTok key", "TikTok-Key"),
    ("required", "required for TikTok", "nötig für TikTok"),
    ("key_note", "free at eulerstream.com", "kostenlos auf eulerstream.com"),
    ("connect", "Connect", "Verbinden"),
    ("disconnect", "Disconnect", "Trennen"),
    ("test", "Test message", "Testnachricht"),
    ("test_tip", "Sends a test message to the window so you can see if everything arrives.", "Schickt eine Probe-Nachricht aufs Fenster, um zu sehen, ob alles ankommt."),
    ("test_text", "Hello from the arm! 👋🔥 ({n}s)", "Hallo vom Arm! äöü ß 👋🔥 ({n}s)"),
    ("clear", "Clear", "Leeren"),
    ("clear_tip", "Removes all messages from the window.", "Löscht alle Nachrichten im Fenster."),
    ("resend", "Resend", "Neu senden"),
    ("resend_tip", "Sends the whole window to VRChat again, for example after switching avatars.", "Schickt den ganzen Inhalt nochmal an VRChat, zum Beispiel nach einem Avatarwechsel."),
    ("show_arm", "Show on arm", "Am Arm zeigen"),
    ("show_arm_tip", "Turns the chat window on your avatar on.", "Schaltet das Chatfenster am Avatar ein."),
    ("hide_arm", "Hide on arm", "Am Arm ausblenden"),
    ("hide_arm_tip", "Turns the chat window on your avatar off.", "Schaltet das Chatfenster am Avatar aus."),
    ("st_off", "off", "aus"),
    ("st_connecting", "connecting…", "verbinde …"),
    ("st_connected", "connected", "verbunden"),
    ("st_error", "error", "Fehler"),
    ("d_timeout", "connection timed out", "Zeitüberschreitung beim Verbinden"),
    ("d_connect_failed", "could not connect: {e}", "Verbindung fehlgeschlagen: {e}"),
    ("d_server_closed", "the server closed the connection", "Der Server hat die Verbindung getrennt"),
    ("d_no_data", "no more data, reconnecting", "Keine Daten mehr, verbinde neu"),
    ("d_unknown_format", "connected, but the data format is unknown", "verbunden, aber Datenformat unbekannt"),
    ("d_closed", "disconnected ({c})", "getrennt ({c})"),
    ("d_closed_reason", "disconnected: {r} ({c})", "getrennt: {r} ({c})"),
    ("d_ended", "connection ended", "Verbindung beendet"),
    ("d_need_key", "needs a free Euler Stream key, see below", "braucht einen kostenlosen Euler-Stream-Key, siehe unten"),
    ("d_bad_key", "Euler Stream refused the key ({c}), check it", "Euler Stream lehnt den Key ab ({c}), bitte prüfen"),
    (
        "d_refused",
        "Euler Stream refused ({c}): is the name right and the stream live? Trying again",
        "Euler Stream lehnt ab ({c}): Name richtig und gerade live? Neuer Versuch",
    ),
    ("d_refused_reason", "Euler Stream: {r} ({c}), trying again", "Euler Stream: {r} ({c}), neuer Versuch"),
    ("d_not_live", "not live right now, trying again in a minute", "gerade nicht live, neuer Versuch in einer Minute"),
    ("osc_to", "OSC to {a}", "OSC an {a}"),
    ("osc_sent", "last sent {n}s ago", "zuletzt gesendet vor {n}s"),
    ("osc_error", "error: {e}", "Fehler: {e}"),
    ("sec_display", "What the window shows", "Was im Fenster angezeigt wird"),
    ("rows", "Lines in the window (text size)", "Zeilen im Fenster (Schriftgröße)"),
    (
        "rows_hint",
        "More lines make the text smaller and show more messages, above about 25 hardly any more fit. Works right away, no new upload. Now {n} lines of {c} characters.",
        "Mehr Zeilen machen die Schrift kleiner und zeigen mehr Nachrichten, ab etwa 25 passt kaum noch mehr rein. Wirkt sofort, ohne neuen Upload. Jetzt {n} Zeilen mit je {c} Zeichen.",
    ),
    ("max_rows", "Lines per message, at most", "Höchstens so viele Zeilen pro Nachricht"),
    (
        "max_rows_hint",
        "Longer messages are cut off with … so one message does not fill the whole window. The window has {n} lines.",
        "Lange Nachrichten werden danach mit … abgeschnitten, damit eine Nachricht nicht das ganze Fenster füllt. Das Fenster hat {n} Zeilen.",
    ),
    ("commands", "Bot commands", "Bot-Befehle"),
    ("hide", "hide", "ausblenden"),
    ("show", "show", "anzeigen"),
    ("icons", "Icons", "Icons"),
    (
        "icons_hint",
        "Badges in front of the name (broadcaster, mod, VIP, sub and more) and a symbol in front of events.",
        "Abzeichen vor dem Namen (Streamer, Mod, VIP, Abo und mehr) und ein Symbol vor Events.",
    ),
    ("emojis", "Emojis", "Emojis"),
    (
        "emojis_hint",
        "The most common emojis are shown in color. Twitch and 7TV emotes like Kappa stay as text.",
        "Die häufigsten Emojis werden farbig angezeigt. Twitch- und 7TV-Emotes wie Kappa bleiben als Text.",
    ),
    (
        "commands_hint",
        "Messages starting with ! (for example !song or !discord) are not shown.",
        "Nachrichten, die mit ! anfangen (zum Beispiel !song oder !discord), werden nicht angezeigt.",
    ),
    ("ignore", "Never show these names", "Diese Namen nie anzeigen"),
    ("ignore_hint", "For example bots. Separate names with commas.", "Zum Beispiel Bots. Mehrere Namen mit Komma trennen."),
    ("sec_vrchat", "Connection to VRChat", "Verbindung zu VRChat"),
    ("address", "Address and port", "Adresse und Port"),
    (
        "address_hint",
        "Usually 127.0.0.1 and 9000. Only change this if VRChat runs on another PC or you use a different OSC port.",
        "Normal ist 127.0.0.1 und 9000. Nur ändern, wenn VRChat auf einem anderen PC läuft oder du einen anderen OSC-Port eingestellt hast.",
    ),
    ("sec_program", "Program", "Programm"),
    ("language", "Language", "Sprache"),
    ("language_hint", "Only changes the program, not the chat.", "Ändert nur das Programm, nicht den Chat."),
    ("auto_connect", "Connect automatically", "Automatisch verbinden"),
    ("on", "on", "an"),
    ("auto_connect_hint", "Connect to Twitch and TikTok as soon as the program opens.", "Beim Öffnen des Programms sofort mit Twitch und TikTok verbinden."),
    ("updates", "Updates", "Updates"),
    ("version", "Version {v}", "Version {v}"),
    ("check_updates", "Check for updates", "Nach Updates suchen"),
    ("checking", "Checking…", "Suche …"),
    ("up_to_date", "You have the latest version.", "Du hast die neueste Version."),
    ("bar_available", "Version {v} is available.", "Version {v} ist verfügbar."),
    ("bar_update", "Update now", "Jetzt updaten"),
    ("bar_notes", "What's new", "Was ist neu"),
    ("bar_later", "Later", "Später"),
    ("bar_downloading", "Downloading version {v}… {p}%", "Version {v} wird geladen … {p}%"),
    ("bar_installing", "Installing version {v}, the program restarts…", "Version {v} wird installiert, das Programm startet neu …"),
    ("bar_failed", "Update failed: {e}", "Update fehlgeschlagen: {e}"),
    ("bar_retry", "Try again", "Nochmal versuchen"),
    ("check_failed", "Could not check for updates: {e}", "Update-Suche fehlgeschlagen: {e}"),
    ("offline", "no connection to GitHub", "keine Verbindung zu GitHub"),
    ("tab_chat", "Chat", "Chat"),
    ("tab_events", "Events", "Events"),
    ("tab_settings", "Settings", "Einstellungen"),
    (
        "events_intro",
        "Choose which events show up in the window besides normal messages. Events get a gold bar.",
        "Wähle, welche Events neben den normalen Nachrichten im Fenster erscheinen. Events bekommen einen goldenen Strich.",
    ),
    ("evs_subs", "Subs", "Subs"),
    ("evs_subs_hint", "New subs and resubs with months, also TikTok subscriptions.", "Neue Subs und Resubs mit Monaten, auch TikTok-Abos."),
    ("evs_gifted", "Gifted subs", "Verschenkte Subs"),
    ("evs_gifted_hint", "Single gifted subs and gift bombs, shown once per bomb.", "Einzelne geschenkte Subs und Sub-Bomben, pro Bombe nur eine Zeile."),
    ("evs_bits", "Bits", "Bits"),
    ("evs_bits_hint", "Cheers with the amount and the message.", "Cheers mit Anzahl und Nachricht."),
    ("evs_raids", "Raids", "Raids"),
    ("evs_raids_hint", "Who raids you and with how many viewers.", "Wer dich raidet und mit wie vielen Zuschauern."),
    (
        "evs_twitch_follow_note",
        "Twitch follows are not shown, Twitch only sends them to programs that log in with your account.",
        "Twitch-Follows werden nicht angezeigt, die schickt Twitch nur an Programme, die sich mit deinem Konto anmelden.",
    ),
    ("evs_gifts", "Gifts", "Gifts"),
    ("evs_gifts_hint", "Gifts with name and amount, combos once at the end.", "Gifts mit Name und Anzahl, Combos erst am Ende als eine Zeile."),
    ("evs_follows", "Follows", "Follows"),
    ("evs_follows_hint", "New followers during your live.", "Neue Follower während deines Lives."),
    ("evs_shares", "Shares", "Shares"),
    ("evs_shares_hint", "When someone shares your live. Can get busy.", "Wenn jemand dein Live teilt. Kann viel werden."),
    ("test_event", "Test event", "Test-Event"),
    ("test_event_tip", "Shows a sample sub in the window.", "Zeigt ein Beispiel-Sub im Fenster."),
    ("ev_sub", "subscribed", "hat abonniert"),
    ("ev_sub_months", "subscribed for {n} months", "abonniert seit {n} Monaten"),
    ("ev_subgift", "gifted a sub to {to}", "hat {to} ein Abo geschenkt"),
    ("ev_massgift_one", "gifted 1 sub", "hat 1 Abo verschenkt"),
    ("ev_massgift", "gifted {n} subs", "hat {n} Abos verschenkt"),
    ("ev_bits", "cheered {n} bits", "hat {n} Bits gecheert"),
    ("ev_raid", "raided with {n} viewers", "raidet mit {n} Zuschauern"),
    ("ev_gift", "sent {g}", "hat {g} geschickt"),
    ("ev_gift_many", "sent {g} x{n}", "hat {g} x{n} geschickt"),
    ("ev_follow", "followed", "folgt jetzt"),
    ("ev_share", "shared the stream", "hat den Stream geteilt"),
];

pub fn t(lang: Lang, key: &str) -> String {
    STRINGS
        .iter()
        .find(|(k, _, _)| *k == key)
        .map(|(_, en, de)| match lang {
            Lang::En => *en,
            Lang::De => *de,
        })
        .unwrap_or(key)
        .to_string()
}

pub fn tf(lang: Lang, key: &str, args: &[(&str, String)]) -> String {
    let mut s = t(lang, key);
    for (k, v) in args {
        s = s.replace(&format!("{{{k}}}"), v);
    }
    s
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn keys_unique_and_filled() {
        for (i, (k, en, de)) in STRINGS.iter().enumerate() {
            assert!(!en.is_empty() && !de.is_empty(), "{k}");
            assert!(STRINGS.iter().skip(i + 1).all(|(o, _, _)| o != k), "duplicate {k}");
        }
    }

    #[test]
    fn placeholders_match() {
        for (k, en, de) in STRINGS {
            let ph = |s: &str| {
                let mut v: Vec<String> = s.split('{').skip(1).filter_map(|p| p.split('}').next().map(str::to_string)).collect();
                v.sort();
                v
            };
            assert_eq!(ph(en), ph(de), "{k}");
        }
    }

    #[test]
    fn default_is_english() {
        assert_eq!(Lang::default(), Lang::En);
        assert_eq!(tf(Lang::En, "version", &[("v", "1.2.3".into())]), "Version 1.2.3");
        assert_eq!(t(Lang::De, "connect"), "Verbinden");
    }
}
