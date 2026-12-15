use sha2::{Digest, Sha256};
use std::io::{Read, Write};
use std::path::{Path, PathBuf};
use std::sync::{Arc, Mutex};
use std::time::Duration;

pub const REPO: &str = "MarlonXDev/Nyrex-VRChat-Arm-Chat";
pub const VERSION: &str = env!("CARGO_PKG_VERSION");
const AGENT: &str = concat!("NyrexArmChat/", env!("CARGO_PKG_VERSION"));

#[derive(Clone, Debug, PartialEq)]
pub struct Release {
    pub version: String,
    pub page: String,
    pub setup_url: String,
    pub setup_name: String,
    pub setup_size: u64,
    pub sums_url: Option<String>,
}

#[derive(Clone, Debug, PartialEq)]
pub enum State {
    Idle,
    Checking,
    UpToDate,
    Available(Release),
    Downloading { release: Release, done: u64, total: u64 },
    Installing(Release),
    Failed(Fail),
}

#[derive(Clone, Debug, PartialEq)]
pub enum Fail {
    Offline,
    Other(String),
}

#[derive(Clone)]
pub struct Updater {
    state: Arc<Mutex<State>>,
}

pub fn parse_version(v: &str) -> Option<(u64, u64, u64)> {
    let v = v.trim().trim_start_matches(['v', 'V']);
    let core = v.split(['-', '+']).next()?;
    let mut it = core.split('.').map(|p| p.parse::<u64>().ok());
    Some((it.next()??, it.next().flatten().unwrap_or(0), it.next().flatten().unwrap_or(0)))
}

pub fn is_newer(remote: &str, local: &str) -> bool {
    match (parse_version(remote), parse_version(local)) {
        (Some(r), Some(l)) => r > l,
        _ => false,
    }
}

pub fn release_from_json(v: &serde_json::Value) -> Option<Release> {
    if v.get("draft").and_then(|d| d.as_bool()).unwrap_or(false) || v.get("prerelease").and_then(|d| d.as_bool()).unwrap_or(false) {
        return None;
    }
    let tag = v.get("tag_name")?.as_str()?;
    let assets = v.get("assets")?.as_array()?;
    let name_is =
        |a: &&serde_json::Value, n: &str| a.get("name").and_then(|x| x.as_str()).map(|x| x.eq_ignore_ascii_case(n)).unwrap_or(false);
    let setup = assets.iter().find(|a| {
        let n = a.get("name").and_then(|x| x.as_str()).unwrap_or("").to_ascii_lowercase();
        n.ends_with(".exe") && n.contains("setup")
    })?;
    let sums = assets.iter().find(|a| name_is(a, "SHA256SUMS.txt"));
    Some(Release {
        version: tag.trim_start_matches(['v', 'V']).to_string(),
        page: v.get("html_url").and_then(|b| b.as_str()).unwrap_or("").to_string(),
        setup_url: setup.get("browser_download_url")?.as_str()?.to_string(),
        setup_name: setup.get("name")?.as_str()?.to_string(),
        setup_size: setup.get("size").and_then(|s| s.as_u64()).unwrap_or(0),
        sums_url: sums.and_then(|s| s.get("browser_download_url")).and_then(|u| u.as_str()).map(str::to_string),
    })
}

fn short_error(e: ureq::Error) -> String {
    match e {
        ureq::Error::Status(code, _) => format!("GitHub {code}"),
        ureq::Error::Transport(t) => t.kind().to_string(),
    }
}

pub fn expected_hash(sums: &str, file: &str) -> Option<String> {
    sums.lines().find_map(|l| {
        let mut it = l.split_whitespace();
        let h = it.next()?;
        let f = it.next()?.trim_start_matches('*');
        f.eq_ignore_ascii_case(file).then(|| h.to_ascii_lowercase())
    })
}

fn agent() -> ureq::Agent {
    ureq::AgentBuilder::new()
        .try_proxy_from_env(true)
        .timeout_connect(Duration::from_secs(10))
        .timeout_read(Duration::from_secs(30))
        .build()
}

impl Updater {
    pub fn new() -> Self {
        Self { state: Arc::new(Mutex::new(State::Idle)) }
    }

    pub fn get(&self) -> State {
        self.state.lock().map(|s| s.clone()).unwrap_or(State::Idle)
    }

    fn set(&self, s: State) {
        if let Ok(mut g) = self.state.lock() {
            *g = s;
        }
    }

    pub fn check(&self, quiet: bool, repaint: Arc<dyn Fn() + Send + Sync>) {
        let before = self.get();
        if matches!(before, State::Checking | State::Downloading { .. } | State::Installing(_)) {
            return;
        }
        if quiet && matches!(before, State::Available(_)) {
            return;
        }
        if !quiet {
            self.set(State::Checking);
        }
        let me = self.clone();
        std::thread::spawn(move || {
            let url = format!("https://api.github.com/repos/{REPO}/releases/latest");
            let res = agent().get(&url).set("User-Agent", AGENT).set("Accept", "application/vnd.github+json").call();
            let next = match res {
                Ok(r) => match r.into_json::<serde_json::Value>() {
                    Ok(v) => match release_from_json(&v) {
                        Some(rel) if is_newer(&rel.version, VERSION) => State::Available(rel),
                        _ => State::UpToDate,
                    },
                    Err(e) => State::Failed(Fail::Other(e.to_string())),
                },
                Err(ureq::Error::Status(404, _)) => State::UpToDate,
                Err(ureq::Error::Status(code, _)) => State::Failed(Fail::Other(format!("GitHub {code}"))),
                Err(ureq::Error::Transport(_)) => State::Failed(Fail::Offline),
            };
            if quiet && matches!(next, State::Failed(_)) {
                if matches!(me.get(), State::Checking) {
                    me.set(State::Idle);
                }
            } else {
                me.set(next);
            }
            repaint();
        });
    }

    pub fn install(&self, release: Release, before_restart: Box<dyn FnOnce() + Send>, repaint: Arc<dyn Fn() + Send + Sync>) {
        if matches!(self.get(), State::Downloading { .. } | State::Installing(_)) {
            return;
        }
        self.set(State::Downloading { release: release.clone(), done: 0, total: release.setup_size });
        let me = self.clone();
        std::thread::spawn(move || {
            let result = me.download(&release, &repaint).and_then(|setup| {
                me.set(State::Installing(release.clone()));
                repaint();
                run_setup(&setup, before_restart)
            });
            if let Err(e) = result {
                me.set(State::Failed(Fail::Other(e)));
            }
            repaint();
        });
    }

    fn download(&self, release: &Release, repaint: &Arc<dyn Fn() + Send + Sync>) -> Result<PathBuf, String> {
        let dir = std::env::temp_dir().join("NyrexArmChat-update");
        std::fs::create_dir_all(&dir).map_err(|e| e.to_string())?;
        let name: String = release.setup_name.chars().filter(|c| c.is_ascii_alphanumeric() || matches!(c, '.' | '-' | '_')).collect();
        let target = dir.join(if name.is_empty() { "NyrexArmChat-Setup.exe".to_string() } else { name });
        let expected = match &release.sums_url {
            Some(u) => {
                let text =
                    agent().get(u).set("User-Agent", AGENT).call().map_err(|e| e.to_string())?.into_string().map_err(|e| e.to_string())?;
                Some(expected_hash(&text, &release.setup_name).ok_or("SHA256SUMS.txt has no entry for the setup")?)
            }
            None => None,
        };
        let resp = agent().get(&release.setup_url).set("User-Agent", AGENT).call().map_err(short_error)?;
        let total = resp.header("Content-Length").and_then(|v| v.parse().ok()).unwrap_or(release.setup_size);
        let mut reader = resp.into_reader();
        let mut file = std::fs::File::create(&target).map_err(|e| e.to_string())?;
        let mut hasher = Sha256::new();
        let mut buf = vec![0u8; 64 * 1024];
        let mut done = 0u64;
        let mut head = Vec::new();
        loop {
            let n = reader.read(&mut buf).map_err(|e| e.to_string())?;
            if n == 0 {
                break;
            }
            if head.len() < 2 {
                head.extend_from_slice(&buf[..n.min(2)]);
            }
            hasher.update(&buf[..n]);
            file.write_all(&buf[..n]).map_err(|e| e.to_string())?;
            done += n as u64;
            self.set(State::Downloading { release: release.clone(), done, total });
            repaint();
        }
        drop(file);
        let hash: String = hasher.finalize().iter().map(|b| format!("{b:02x}")).collect();
        let bad = if !head.starts_with(b"MZ") {
            Some("the download is not a Windows program")
        } else if expected.as_ref().is_some_and(|e| *e != hash) {
            Some("checksum does not match")
        } else {
            None
        };
        if let Some(b) = bad {
            let _ = std::fs::remove_file(&target);
            return Err(b.into());
        }
        Ok(target)
    }
}

fn run_setup(setup: &Path, before_restart: Box<dyn FnOnce() + Send>) -> Result<(), String> {
    #[cfg(windows)]
    {
        std::process::Command::new(setup)
            .args(["/SILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/CLOSEAPPLICATIONS", "/NOCANCEL"])
            .spawn()
            .map_err(|e| e.to_string())?;
        before_restart();
        std::process::exit(0);
    }
    #[cfg(not(windows))]
    {
        let _ = (setup, before_restart);
        Err(format!("https://github.com/{REPO}/releases/latest"))
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn versions() {
        assert!(is_newer("v0.2.0", "0.1.9"));
        assert!(is_newer("0.1.10", "0.1.9"));
        assert!(is_newer("1.0.0", "0.9.9"));
        assert!(!is_newer("v0.1.0", "0.1.0"));
        assert!(!is_newer("0.1.0", "0.2.0"));
        assert_eq!(parse_version("v1.2.3-beta"), Some((1, 2, 3)));
    }

    #[test]
    fn release_json() {
        let v = serde_json::json!({
            "tag_name": "v0.2.0",
            "html_url": "https://github.com/x/y/releases/tag/v0.2.0",
            "assets": [
                {"name": "NyrexArmChat-Unity-0.2.0.zip", "size": 99, "browser_download_url": "https://e/unity.zip"},
                {"name": "NyrexArmChat-Setup-0.2.0.exe", "size": 1234, "browser_download_url": "https://e/setup.exe"},
                {"name": "SHA256SUMS.txt", "size": 10, "browser_download_url": "https://e/sums"}
            ]
        });
        let r = release_from_json(&v).unwrap();
        assert_eq!(r.version, "0.2.0");
        assert_eq!(r.setup_url, "https://e/setup.exe");
        assert_eq!(r.setup_name, "NyrexArmChat-Setup-0.2.0.exe");
        assert_eq!(r.setup_size, 1234);
        assert_eq!(r.sums_url.as_deref(), Some("https://e/sums"));
        assert!(release_from_json(&serde_json::json!({"tag_name": "v1", "assets": []})).is_none());
        assert!(release_from_json(&serde_json::json!({"tag_name": "v1", "prerelease": true, "assets": [{"name": "NyrexArmChat-Setup-1.0.0.exe", "browser_download_url": "x"}]})).is_none());
    }

    #[test]
    fn sums_lookup() {
        let s = "abc123  NyrexArmChat-Setup-0.2.0.exe\ndef456  NyrexArmChat-Unity-0.2.0.zip\n";
        assert_eq!(expected_hash(s, "NyrexArmChat-Setup-0.2.0.exe").as_deref(), Some("abc123"));
        assert_eq!(expected_hash("ABC *NyrexArmChat-Setup-0.2.0.exe", "NyrexArmChat-Setup-0.2.0.exe").as_deref(), Some("abc"));
        assert_eq!(expected_hash(s, "other.exe"), None);
    }
}
