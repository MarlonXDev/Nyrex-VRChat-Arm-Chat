#![cfg_attr(not(test), windows_subsystem = "windows")]

mod app;
mod charset;
mod config;
mod dict;
mod hub;
mod i18n;
mod icons;
mod layout;
mod pack;
mod tiktok;
mod twitch;
mod update;

fn main() -> eframe::Result {
    app::run()
}
