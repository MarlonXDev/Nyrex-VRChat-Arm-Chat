use std::time::Duration;

use futures_util::StreamExt;
use serde_json::Value;
use tokio::sync::mpsc::UnboundedSender;
use tokio_tungstenite::tungstenite::Message;

use crate::hub::{ConnState, Detail, Event};
use crate::icons;
use crate::layout::{ChatMessage, Kind, Source};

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
    let mut url = format!("wss://ws.eulerstream.com?uniqueId={}", encode_query(&clean_user(user)));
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
    let top = d["topGifterRank"].as_u64().unwrap_or(0) > 0 || scenes.contains("RANK_LIST") || scenes.contains("RANKLIST");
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
    loop {
        let _ = tx.send(Event::Status(Source::TikTok, ConnState::Connecting, Detail::None));
        match session(&user, &api_key, &tx).await {
            Ok(reason) => {
                let _ = tx.send(Event::Status(Source::TikTok, ConnState::Error, reason));
                backoff = 15;
            }
            Err(e) => {
                let _ = tx.send(Event::Status(Source::TikTok, ConnState::Error, e));
            }
        }
        tokio::time::sleep(Duration::from_secs(backoff)).await;
        backoff = (backoff * 2).min(90);
    }
}

async fn session(user: &str, api_key: &str, tx: &UnboundedSender<Event>) -> Result<Detail, Detail> {
    let url = ws_url(user, api_key);
    let (mut ws, _) = tokio::time::timeout(Duration::from_secs(15), tokio_tungstenite::connect_async(url))
        .await
        .map_err(|_| Detail::Timeout)?
        .map_err(|e| Detail::ConnectFailed(e.to_string()))?;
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
                    Some(f) => Detail::Closed(u16::from(f.code), f.reason.to_string()),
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
        assert_eq!(parse_payload(&v)[0].badges, vec![icons::TT_TOP_GIFTER, icons::TT_FRIEND]);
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
        assert_eq!(ws_url("@nyrexfur", ""), "wss://ws.eulerstream.com?uniqueId=nyrexfur");
        assert_eq!(ws_url("nyrexfur", "ab c"), "wss://ws.eulerstream.com?uniqueId=nyrexfur&apiKey=ab%20c");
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
