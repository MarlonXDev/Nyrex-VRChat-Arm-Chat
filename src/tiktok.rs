use std::time::Duration;

use futures_util::StreamExt;
use serde_json::Value;
use tokio::sync::mpsc::UnboundedSender;
use tokio_tungstenite::tungstenite::Message;

use crate::hub::{ConnState, Detail, Event};
use crate::icons;
use crate::layout::{ChatMessage, Kind, Source, Team};

pub fn clean_user(s: &str) -> String {
    let s = s.trim().trim_end_matches('/');
    let s = s.trim_end_matches("/live");
    let s = s.rsplit('/').next().unwrap_or(s);
    s.trim_start_matches('@').to_string()
}

fn encode_query(s: &str) -> String {
    let mut out = String::new();
    for b in s.bytes() {
        match b {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' | b'-' | b'_' | b'.' | b'~' => out.push(b as char),
            _ => out.push_str(&format!("%{b:02X}")),
        }
    }
    out
}

pub fn ws_url(user: &str, api_key: &str) -> String {
    let mut url = format!("wss://ws.eulerstream.com/?uniqueId={}", encode_query(&clean_user(user)));
    if !api_key.trim().is_empty() {
        url.push_str(&format!("&apiKey={}", encode_query(api_key.trim())));
    }
    url
}

fn str_of(v: &Value) -> Option<String> {
    match v {
        Value::String(s) if !s.is_empty() => Some(s.clone()),
        Value::Number(n) => Some(n.to_string()),
        _ => None,
    }
}

fn user_of(d: &Value) -> (String, String) {
    let user = if d["user"].is_object() { &d["user"] } else { d };
    let login = str_of(&user["uniqueId"]).or_else(|| str_of(&user["displayId"])).unwrap_or_default();
    let name = str_of(&user["nickname"]).or_else(|| str_of(&user["nickName"])).unwrap_or_else(|| login.clone());
    (login.to_lowercase(), name)
}

fn badges_of(d: &Value) -> Vec<u8> {
    let user = if d["user"].is_object() { &d["user"] } else { d };
    let identity = &d["userIdentity"];
    let scenes: String = ["badges", "badgeList", "userBadges"]
        .iter()
        .filter_map(|k| user[*k].as_array().or_else(|| d[*k].as_array()))
        .flatten()
        .map(|b| b.to_string().to_ascii_uppercase())
        .collect();
    let host = truthy(&identity["isAnchor"]);
    let moderator = truthy(&d["isModerator"])
        || truthy(&user["isModerator"])
        || truthy(&identity["isModeratorOfAnchor"])
        || scenes.contains("ADMIN")
        || scenes.contains("MODERATOR");
    let top = rank_of(d) == 0 && (d["topGifterRank"].as_u64().unwrap_or(0) > 0 || scenes.contains("RANK_LIST"));
    let subscriber = truthy(&d["isSubscriber"])
        || truthy(&user["isSubscriber"])
        || truthy(&identity["isSubscriberOfAnchor"])
        || scenes.contains("SUBSCRIBER");
    let friend = truthy(&identity["isMutualFollowingWithAnchor"]) || d["followRole"].as_u64() == Some(2);
    let mut out = Vec::new();
    for (on, icon) in [
        (host, icons::BROADCASTER),
        (moderator, icons::TT_MODERATOR),
        (top, icons::TT_TOP_GIFTER),
        (subscriber, icons::TT_SUBSCRIBER),
        (friend, icons::TT_FRIEND),
    ] {
        if on {
            out.push(icon);
        }
    }
    out
}

fn first_number(s: &str) -> Option<u64> {
    let digits: String = s.chars().skip_while(|c| !c.is_ascii_digit()).take_while(|c| c.is_ascii_digit()).collect();
    digits.parse().ok()
}

pub fn rank_of(d: &Value) -> u8 {
    let pick = |n: u64| if (1..=3).contains(&n) { n as u8 } else { 0 };
    if let Some(n) = d["topGifterRank"].as_u64() {
        return pick(n);
    }
    let user = if d["user"].is_object() { &d["user"] } else { d };
    for b in ["badges", "badgeList"].iter().filter_map(|k| user[*k].as_array()).flatten() {
        let scene = &b["badgeScene"];
        let rank_badge = scene.as_u64() == Some(6)
            || scene.as_str().is_some_and(|s| s.contains("RANK_LIST"))
            || b["badgePriorityType"].as_u64() == Some(50)
            || b["badgePriorityType"].as_str().is_some_and(|s| s.contains("RANK_LIST"));
        if !rank_badge {
            continue;
        }
        let mut texts: Vec<String> = Vec::new();
        for v in [&b["combine"]["str"], &b["str"]["str"], &b["text"]["defaultPattern"], &b["logExtra"]["level"]] {
            if let Some(s) = str_of(v) {
                texts.push(s);
            }
        }
        if let Some(p) = b["text"]["pieces"].as_array() {
            texts.extend(p.iter().filter_map(str_of));
        }
        if let Some(n) = texts.iter().find_map(|t| first_number(t)) {
            return pick(n);
        }
    }
    0
}

fn badge_list(d: &Value) -> Vec<&Value> {
    let user = if d["user"].is_object() { &d["user"] } else { d };
    ["badges", "badgeList"].iter().filter_map(|k| user[*k].as_array()).flatten().collect()
}

fn scene_is(b: &Value, id: u64, name: &str) -> bool {
    let s = &b["badgeScene"];
    s.as_u64() == Some(id) || s.as_str().is_some_and(|v| v.contains(name)) || b["badgeSceneType"].as_str().is_some_and(|v| v.contains(name))
}

fn badge_number(b: &Value) -> Option<u64> {
    [&b["logExtra"]["level"], &b["combine"]["str"], &b["str"]["str"], &b["text"]["defaultPattern"]]
        .into_iter()
        .filter_map(str_of)
        .find_map(|t| first_number(&t))
}

fn num(v: &Value) -> Option<u64> {
    v.as_u64().or_else(|| v.as_str().and_then(|s| s.trim().parse().ok()))
}

pub fn level_of(d: &Value) -> u8 {
    let user = if d["user"].is_object() { &d["user"] } else { d };
    let n = num(&user["payGrade"]["level"])
        .or_else(|| num(&d["gifterLevel"]))
        .or_else(|| badge_list(d).into_iter().filter(|b| scene_is(b, 8, "USER_GRADE")).find_map(badge_number))
        .unwrap_or(0);
    n.min(99) as u8
}

pub fn team_of(d: &Value) -> Option<Team> {
    let user = if d["user"].is_object() { &d["user"] } else { d };
    let club = &user["fansClub"]["data"];
    let info = &user["fansClubInfo"];
    let badge = badge_list(d).into_iter().find(|b| scene_is(b, 10, "FANS"));
    let name = str_of(&club["clubName"])
        .or_else(|| str_of(&info["fansClubName"]))
        .or_else(|| badge.and_then(|b| str_of(&b["combine"]["str"]).or_else(|| str_of(&b["str"]["str"]))))?;
    if name.chars().all(|c| c.is_ascii_digit()) {
        return None;
    }
    let level = num(&club["level"]).or_else(|| num(&info["fansLevel"])).or_else(|| badge.and_then(badge_number)).unwrap_or(1);
    let active = !truthy(&info["isSleeping"]) && num(&club["userFansClubStatus"]) != Some(2);
    Some(Team { name, level: level.clamp(1, 255) as u8, active })
}

fn id_of(d: &Value) -> Option<String> {
    str_of(&d["common"]["msgId"]).or_else(|| str_of(&d["msgId"])).or_else(|| str_of(&d["common"]["msg_id"]))
}

fn truthy(v: &Value) -> bool {
    match v {
        Value::Bool(b) => *b,
        Value::Number(n) => n.as_i64().unwrap_or(0) != 0,
        Value::String(s) => s == "true" || s == "1",
        _ => false,
    }
}

fn gift_kind(d: &Value) -> Option<Kind> {
    let name = str_of(&d["giftName"])
        .or_else(|| str_of(&d["giftDetails"]["giftName"]))
        .or_else(|| str_of(&d["gift"]["name"]))
        .or_else(|| str_of(&d["gift"]["giftName"]))
        .or_else(|| str_of(&d["extendedGiftInfo"]["name"]))?;
    let gift_type =
        d["giftType"].as_i64().or_else(|| d["giftDetails"]["giftType"].as_i64()).or_else(|| d["gift"]["type"].as_i64()).unwrap_or(0);
    let streak_end = truthy(&d["repeatEnd"]) || truthy(&d["repeat_end"]);
    if gift_type == 1 && !streak_end {
        return None;
    }
    let count = d["repeatCount"].as_u64().or_else(|| d["comboCount"].as_u64()).unwrap_or(1).max(1) as u32;
    Some(Kind::Gift { name, count })
}

fn social_kind(d: &Value) -> Option<Kind> {
    let label = [&d["displayType"], &d["common"]["displayText"]["key"], &d["common"]["displayText"]["displayType"], &d["label"]]
        .iter()
        .filter_map(|v| v.as_str())
        .collect::<Vec<_>>()
        .join(" ")
        .to_ascii_lowercase();
    if label.contains("follow") {
        Some(Kind::Follow)
    } else if label.contains("share") {
        Some(Kind::Share)
    } else {
        None
    }
}

fn message_from(kind_name: &str, d: &Value) -> Option<ChatMessage> {
    let t = kind_name.to_ascii_lowercase();
    let (login, name) = user_of(d);
    let id = id_of(d);
    let (kind, text) = if t == "chat" || t.ends_with("chatmessage") {
        (Kind::Chat, str_of(&d["comment"]).or_else(|| str_of(&d["content"]))?)
    } else if t == "gift" || t.ends_with("giftmessage") {
        (gift_kind(d)?, String::new())
    } else if t == "follow" {
        (Kind::Follow, String::new())
    } else if t == "share" {
        (Kind::Share, String::new())
    } else if t.ends_with("socialmessage") || t == "social" {
        (social_kind(d)?, String::new())
    } else if t == "subscribe" || t.ends_with("subnotifymessage") {
        (Kind::Sub { months: d["subMonth"].as_u64().unwrap_or(0) as u32, tier: String::new() }, String::new())
    } else {
        return None;
    };
    if name.is_empty() {
        return None;
    }
    let mut msg = ChatMessage::chat(Source::TikTok, id, login, name, text);
    msg.kind = kind;
    msg.badges = badges_of(d);
    msg.rank = rank_of(d);
    msg.level = level_of(d);
    msg.team = team_of(d);
    Some(msg)
}

pub fn parse_payload(v: &Value) -> Vec<ChatMessage> {
    let items: Vec<&Value> = if let Some(arr) = v["messages"].as_array() {
        arr.iter().collect()
    } else if let Some(arr) = v.as_array() {
        arr.iter().collect()
    } else {
        vec![v]
    };
    items
        .into_iter()
        .filter_map(|m| {
            let t = m["type"].as_str().or_else(|| m["method"].as_str()).or_else(|| m["event"].as_str()).unwrap_or("");
            let d = if m["data"].is_object() { &m["data"] } else { m };
            message_from(t, d)
        })
        .collect()
}

pub async fn run(user: String, api_key: String, tx: UnboundedSender<Event>) {
    let mut backoff = 5u64;
    if api_key.trim().is_empty() {
        let _ = tx.send(Event::Status(Source::TikTok, ConnState::Error, Detail::NeedKey));
        return;
    }
    loop {
        let _ = tx.send(Event::Status(Source::TikTok, ConnState::Connecting, Detail::None));
        let result = session(&user, api_key.trim(), &tx).await;
        let detail = match result {
            Ok(d) => {
                backoff = 15;
                d
            }
            Err(d) => d,
        };
        let stop = matches!(detail, Detail::BadKey(_));
        if matches!(detail, Detail::NotLive | Detail::Refused(..)) {
            backoff = 60;
        }
        let _ = tx.send(Event::Status(Source::TikTok, ConnState::Error, detail));
        if stop {
            return;
        }
        tokio::time::sleep(Duration::from_secs(backoff)).await;
        backoff = (backoff * 2).min(90);
    }
}

pub fn refusal_text(body: &[u8]) -> String {
    let text = String::from_utf8_lossy(body).to_string();
    let msg = serde_json::from_str::<Value>(&text)
        .ok()
        .and_then(|v| ["message", "error", "reason", "detail"].iter().find_map(|k| v[*k].as_str().map(String::from)))
        .unwrap_or(text);
    let msg: String = msg.split_whitespace().collect::<Vec<_>>().join(" ");
    if msg.chars().count() > 120 {
        msg.chars().take(117).collect::<String>() + "..."
    } else {
        msg
    }
}

pub fn close_detail(code: u16, reason: String) -> Detail {
    match code {
        4404 | 4005 => Detail::NotLive,
        4401 | 4403 => Detail::BadKey(code),
        4400 => Detail::Refused(code, reason),
        _ => Detail::Closed(code, reason),
    }
}

async fn session(user: &str, api_key: &str, tx: &UnboundedSender<Event>) -> Result<Detail, Detail> {
    let url = ws_url(user, api_key);
    let (mut ws, _) = tokio::time::timeout(Duration::from_secs(15), tokio_tungstenite::connect_async(url))
        .await
        .map_err(|_| Detail::Timeout)?
        .map_err(|e| match &e {
            tokio_tungstenite::tungstenite::Error::Http(r) => {
                let code = r.status().as_u16();
                if matches!(code, 401 | 403) {
                    Detail::BadKey(code)
                } else {
                    Detail::Refused(code, refusal_text(r.body().as_deref().unwrap_or_default()))
                }
            }
            _ => Detail::ConnectFailed(e.to_string()),
        })?;
    let _ = tx.send(Event::Status(Source::TikTok, ConnState::Connected, Detail::Joined(format!("@{}", clean_user(user)))));
    let mut unknown_binary = false;
    while let Some(msg) = ws.next().await {
        let msg = msg.map_err(|e| Detail::Io(e.to_string()))?;
        let text = match msg {
            Message::Text(t) => t.to_string(),
            Message::Binary(b) => match String::from_utf8(b.to_vec()) {
                Ok(s) => s,
                Err(_) => {
                    if !unknown_binary {
                        unknown_binary = true;
                        let _ = tx.send(Event::Status(Source::TikTok, ConnState::Connected, Detail::UnknownFormat));
                    }
                    continue;
                }
            },
            Message::Close(c) => {
                return Ok(match c {
                    Some(f) => close_detail(u16::from(f.code), f.reason.to_string()),
                    None => Detail::Closed(0, String::new()),
                });
            }
            _ => continue,
        };
        let Ok(v) = serde_json::from_str::<Value>(&text) else { continue };
        for m in parse_payload(&v) {
            let _ = tx.send(Event::Message(m));
        }
    }
    Ok(Detail::Ended)
}

#[cfg(test)]
mod tests {
    use super::*;
    use serde_json::json;

    #[test]
    fn euler_batch() {
        let v = json!({"messages":[
            {"type":"WebcastChatMessage","data":{"comment":"hii nyrex","user":{"uniqueId":"mira.fox","nickname":"Mira 🦊"},"common":{"msgId":"7392094459690748497"}}},
            {"type":"WebcastLikeMessage","data":{"count":5}},
            {"type":"WebcastChatMessage","data":{"comment":"gg","user":{"uniqueId":"nightowl"}}}
        ]});
        let m = parse_payload(&v);
        assert_eq!(m.len(), 2);
        assert_eq!(m[0].name, "Mira 🦊");
        assert_eq!(m[0].login, "mira.fox");
        assert_eq!(m[0].text, "hii nyrex");
        assert_eq!(m[0].id.as_deref(), Some("7392094459690748497"));
        assert_eq!(m[1].name, "nightowl");
        assert!(m[0].badges.is_empty());
    }

    #[test]
    fn tiktok_badges() {
        let v = json!({"type":"WebcastChatMessage","data":{"comment":"hi","user":{"uniqueId":"a","badges":[{"badgeSceneType":"BADGE_SCENE_TYPE_ADMIN"}]},"userIdentity":{"isSubscriberOfAnchor":true}}});
        assert_eq!(parse_payload(&v)[0].badges, vec![icons::TT_MODERATOR, icons::TT_SUBSCRIBER]);
        let v = json!({"event":"chat","data":{"comment":"hi","uniqueId":"b","isModerator":false,"topGifterRank":1,"followRole":2}});
        let m = &parse_payload(&v)[0];
        assert_eq!(m.badges, vec![icons::TT_FRIEND]);
        assert_eq!(m.rank, 1);
    }

    #[tokio::test]
    async fn handshake_request_has_path() {
        use tokio::io::AsyncReadExt;
        let l = tokio::net::TcpListener::bind("127.0.0.1:0").await.unwrap();
        let port = l.local_addr().unwrap().port();
        let server = tokio::spawn(async move {
            let (mut s, _) = l.accept().await.unwrap();
            let mut b = vec![0u8; 512];
            let n = s.read(&mut b).await.unwrap();
            String::from_utf8_lossy(&b[..n]).lines().next().unwrap_or_default().to_string()
        });
        let url = ws_url("@wildeswolfi", "k").replace("wss://ws.eulerstream.com", &format!("ws://127.0.0.1:{port}"));
        let _ = tokio::time::timeout(Duration::from_secs(2), tokio_tungstenite::connect_async(url)).await;
        assert_eq!(server.await.unwrap(), "GET /?uniqueId=wildeswolfi&apiKey=k HTTP/1.1");
    }

    #[test]
    fn refusal_reasons() {
        assert_eq!(refusal_text(br#"{"message":"The requested streamer is not live."}"#), "The requested streamer is not live.");
        assert_eq!(refusal_text(b"Bad   Request\n"), "Bad Request");
        assert_eq!(refusal_text(b""), "");
        assert!(matches!(close_detail(4404, String::new()), Detail::NotLive));
        assert!(matches!(close_detail(4401, String::new()), Detail::BadKey(4401)));
        assert!(matches!(close_detail(4400, "x".into()), Detail::Refused(4400, _)));
    }

    #[test]
    fn tiktok_level_team_rank() {
        let v = json!({"type":"WebcastChatMessage","data":{"comment":"War tbh n versehen","user":{
            "uniqueId":"plotgonewild","nickname":"PlotGoneWild",
            "payGrade":{"level":"5"},
            "fansClub":{"data":{"clubName":"Wild","level":2,"userFansClubStatus":1}},
            "badges":[{"badgeScene":6,"combine":{"str":"Nr. 1"}}]}}});
        let m = &parse_payload(&v)[0];
        assert_eq!(m.level, 5);
        assert_eq!(m.team, Some(Team { name: "Wild".into(), level: 2, active: true }));
        assert_eq!(m.rank, 1);
        let v = json!({"type":"WebcastChatMessage","data":{"comment":"x","user":{"uniqueId":"a",
            "fansClubInfo":{"fansClubName":"Wild","fansLevel":"7","isSleeping":true},
            "badges":[{"badgeScene":8,"logExtra":{"level":"23"}}]}}});
        let m = &parse_payload(&v)[0];
        assert_eq!(m.level, 23);
        assert_eq!(m.team, Some(Team { name: "Wild".into(), level: 7, active: false }));
        assert_eq!(m.rank, 0);
    }

    #[test]
    fn connector_style_flat() {
        let v = json!({"event":"chat","data":{"comment":"welche welt?","uniqueId":"kev","nickname":"Kev"}});
        let m = parse_payload(&v);
        assert_eq!(m.len(), 1);
        assert_eq!(m[0].name, "Kev");
    }

    #[test]
    fn url_building() {
        assert_eq!(clean_user("https://www.tiktok.com/@nyrexfur/live"), "nyrexfur");
        assert_eq!(ws_url("@nyrexfur", ""), "wss://ws.eulerstream.com/?uniqueId=nyrexfur");
        assert_eq!(ws_url("nyrexfur", "ab c"), "wss://ws.eulerstream.com/?uniqueId=nyrexfur&apiKey=ab%20c");
    }

    #[test]
    fn gifts_follows_shares() {
        let v = json!({"messages":[
            {"type":"WebcastGiftMessage","data":{"giftType":1,"repeatCount":3,"repeatEnd":0,"giftDetails":{"giftName":"Rose"},"user":{"uniqueId":"zoe","nickname":"Zoe"}}},
            {"type":"WebcastGiftMessage","data":{"giftType":1,"repeatCount":5,"repeatEnd":1,"giftDetails":{"giftName":"Rose"},"user":{"uniqueId":"zoe","nickname":"Zoe"}}},
            {"type":"WebcastGiftMessage","data":{"giftType":2,"repeatCount":1,"gift":{"name":"Galaxy"},"user":{"uniqueId":"kev","nickname":"Kev"}}},
            {"type":"WebcastSocialMessage","data":{"displayType":"pm_mt_msg_viewer_follow","user":{"uniqueId":"a","nickname":"A"}}},
            {"type":"WebcastSocialMessage","data":{"common":{"displayText":{"key":"pm_mt_guidance_share"}},"user":{"uniqueId":"b","nickname":"B"}}},
            {"type":"WebcastLikeMessage","data":{"user":{"uniqueId":"c","nickname":"C"}}}
        ]});
        let m = parse_payload(&v);
        assert_eq!(m.len(), 4);
        assert_eq!(m[0].kind, Kind::Gift { name: "Rose".into(), count: 5 });
        assert_eq!(m[1].kind, Kind::Gift { name: "Galaxy".into(), count: 1 });
        assert_eq!(m[2].kind, Kind::Follow);
        assert_eq!(m[3].kind, Kind::Share);
        let c = parse_payload(&json!({"event":"follow","data":{"uniqueId":"x","nickname":"X"}}));
        assert_eq!(c[0].kind, Kind::Follow);
    }
}
