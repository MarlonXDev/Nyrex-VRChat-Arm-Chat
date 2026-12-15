use std::time::Duration;

use futures_util::StreamExt;
use serde_json::Value;
use tokio::sync::mpsc::UnboundedSender;
use tokio_tungstenite::tungstenite::Message;

use crate::hub::{ConnState, Detail, Event};
use crate::layout::{ChatMessage, Source};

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

fn chat_from(d: &Value) -> Option<ChatMessage> {
    let text = str_of(&d["comment"]).or_else(|| str_of(&d["content"]))?;
    let user = if d["user"].is_object() { &d["user"] } else { d };
    let login = str_of(&user["uniqueId"]).or_else(|| str_of(&user["displayId"])).unwrap_or_default();
    let name = str_of(&user["nickname"]).or_else(|| str_of(&user["nickName"])).unwrap_or_else(|| login.clone());
    let id = str_of(&d["common"]["msgId"]).or_else(|| str_of(&d["msgId"])).or_else(|| str_of(&d["common"]["msg_id"]));
    Some(ChatMessage { source: Source::TikTok, id, login: login.to_lowercase(), name, text })
}

fn is_chat_type(t: &str) -> bool {
    let t = t.to_ascii_lowercase();
    t == "chat" || t.ends_with("chatmessage")
}

pub fn parse_payload(v: &Value) -> Vec<ChatMessage> {
    let mut out = Vec::new();
    let items: Vec<&Value> = if let Some(arr) = v["messages"].as_array() {
        arr.iter().collect()
    } else if let Some(arr) = v.as_array() {
        arr.iter().collect()
    } else {
        vec![v]
    };
    for m in items {
        let t = m["type"].as_str().or_else(|| m["method"].as_str()).or_else(|| m["event"].as_str()).unwrap_or("");
        if !is_chat_type(t) {
            continue;
        }
        let d = if m["data"].is_object() { &m["data"] } else { m };
        if let Some(c) = chat_from(d) {
            out.push(c);
        }
    }
    out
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
}
