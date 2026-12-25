# Nyrex Arm Chat

Shows your Twitch and TikTok chat as a chat window on the forearm of your VRChat avatar. The program reads the chat and sends it to your avatar over OSC. Since the window is part of the avatar, your stream camera sees it too, so viewers can tell what you are reading.

## Download

Get `NyrexArmChat-Setup-x.y.z.exe` and `NyrexArmChat-Unity-x.y.z.zip` from the [Releases page](https://github.com/MarlonXDev/Nyrex-VRChat-Arm-Chat/releases/latest). The setup installs for your user only and needs no admin rights. Windows 10 and 11, 64 bit.

Windows SmartScreen may warn because the setup is not code-signed: choose "More info", then "Run anyway". `SHA256SUMS.txt` on the release page lets you check the download.

The program looks for a new version on start and every 30 minutes. A bar at the top shows when one is out, one click installs it and restarts the program.

## Unity

1. Unpack `NyrexArmChat-Unity-x.y.z.zip` and copy the `ArmChat` folder anywhere under `Assets` in your avatar project. The setup also puts a copy next to the program.
2. Open `Tools > NyrexFur > Arm Chat`, drop in your avatar, pick an arm, choose whether you want a toggle in the VRChat menu and press **Install**.
3. The `ArmChat` object now stands upright on the forearm and faces you when you hold your arm like a watch. Move, rotate and scale it as you like. The width always follows the height so the text fits. When you press **Install** again, it keeps your placement and saves it to `Placement.default.json` in the `ArmChat` folder, which is used for the first install on other avatars.
4. Upload the avatar.

The installer backs up your FX controller, parameters and menu to `Assets/NyrexFur/ArmChat/Generated/<Avatar>/Backup_...` first. **Remove** takes everything out again. If the main menu is already full, the toggle goes into a submenu "More" together with the last entry. It works on any humanoid PC avatar; the window is not visible on Quest and Android.

The window shows 25 lines with 39 characters by default. The slider **Lines in the window** in the program settings changes that from 12 to 32 lines right away, without a new upload; more lines mean smaller text. The text is compressed, so rare characters, links and random letters take more room than normal chat and the oldest lines drop out earlier. Program and avatar have to match: after an update that changes the window, press **Install** again and upload the avatar. All 321 parameters (`ArmChat_On` and `ArmChat_P0` to `ArmChat_P319`, plus `ArmChat_Menu` with the menu toggle) are local only and cost no synced bits. It works with Write Defaults on and off. VRChat allows 8192 parameters in total, the limit of 256 only counts for synced ones. Only you and your own view or stream camera see the window, other players don't.

If the avatar uses d4rk Avatar Optimizer, the installer puts the window on its exclusion list. Without that, the optimizer rewrites the window shader on upload and the text never changes.

## VRChat

1. Turn on OSC: Action Menu > Options > OSC > Enabled.
2. If you used the avatar with OSC before, press Action Menu > Options > OSC > **Reset Config** and reload the avatar, so VRChat knows the new parameters.
3. Press **Connect** in the program. It turns the window on by itself, **Hide on arm** turns the whole window off. If you installed the **Arm Chat** toggle in your VRChat menu, it does the same; the window shows when both are on.

## Program

Enter your Twitch channel and/or TikTok username and press **Connect**. Twitch doesn't need to be open in a browser. TikTok goes through [Euler Stream](https://www.eulerstream.com) and needs a free key from there, enter it as **TikTok key**. Any TikTok or Twitch name works, not only your own, so you can also show the chat of a friend's stream. TikTok only works while that stream is live.

The **Events** tab picks which events show up besides normal messages: Twitch subs, gifted subs, bits and raids, TikTok gifts, follows and shares. Events get a gold bar. Twitch follows are not available without logging in, so they are not shown.

Badges show up as small icons in front of the name: broadcaster, moderator, VIP, subscriber, founder, sub gifter, bits, Prime, Turbo, verified, staff and artist on Twitch, and moderator, top gifter, subscriber and friend on TikTok. At most two per message. Channel specific sub badges use the general subscriber icon. Events get an icon too. The about 220 most common emojis are shown in color, emotes like Kappa stay as text. TikTok messages look like on TikTok: the first line shows the gifter level, the team badge (orange while active, grey while paused), the name and the No. 1 to 3 rank, the message follows below. Both can be turned off in **Settings**.

**Test message** shows whether anything arrives on your arm.

Settings are stored in `%APPDATA%\NyrexArmChat\settings.json`.

## Building

```
cargo build --release
```

The setup is built with [Inno Setup](https://jrsoftware.org/isinfo.php): `ISCC.exe /DAppVersion=x.y.z installer\setup.iss`.

## License

MIT

Emoji graphics from [Twemoji](https://github.com/jdecked/twemoji), licensed under [CC-BY 4.0](https://creativecommons.org/licenses/by/4.0/).
