# Changelog

## [0.4.2] - 2026-12-25
- New: After an update, Unity asks to update the avatar with one click, with or without the VRChat menu toggle
- New: The upload stops with a message when Arm Chat on the avatar is still the old version

## [0.4.1] - 2026-12-25
- New: The Unity installer has a "VRChat menu toggle" option; without it the window is only turned on and off in the program
- Fix: Turning the window off now always turns off the whole object, before only the text could disappear while the panel stayed
- Fix: The program no longer turns the window back on after it was turned off in the VRChat menu
- New: The window says "Press Install in Unity, then upload" when only the shader was replaced, and "Update program or reset OSC config" when VRChat does not get all of the text
- Changed: The menu toggle has its own local parameter `ArmChat_Menu`, it is on by default and saved between worlds

## [0.4.0] - 2026-12-25
- Fix: The chat stopped about halfway up the window because the space for the text was full
- Changed: Almost three times as much space for text with 321 local parameters (before 121), they still cost no synced bits
- Changed: The avatar needs the new Unity folder: press Install again and upload the avatar, older avatars only show the preview text with this version
- New: `Placement.default.json` with a default placement on the arm for the first install
- New: When the main menu of an avatar is full, the toggle goes into a submenu "More" together with the last entry, Remove puts it back
- New: Without an own placement, the right arm uses the mirrored placement of the left arm and the other way round
- Fix: FX controllers, parameters and menus from packages are copied into the project first, because changes there would get lost
- Fix: Avatars without any playable layers get a complete layer list
- Fix: Avatars with an Animator Override Controller as FX get a clear message instead of an empty FX

## [0.3.0] - 2026-12-25
- New: Slider for the lines in the window (12 to 32) in the settings, it sets the text size right away without a new upload
- Changed: The text is smaller, the window now has 25 lines of 39 characters by default at the same size (before 15 lines of 23)
- Changed: The preview text in Unity is built into the shader and shows as long as no chat data arrives
- Changed: Text is sent compressed, so about 60 % more fits into the same 121 parameters
- Changed: A message can use up to 10 lines by default (before 5)
- Changed: The avatar needs the new Unity folder: press Install again and upload the avatar, older avatars show wrong characters with this version

## [0.2.5] - 2026-12-16
- Changed: The shader is listed as `!_Nyrex/Avatar/ArmChat` in the shader selection

## [0.2.4] - 2026-12-16
- Changed: Level, team and rank badges use the TikTok dark mode colors, a smaller bold text and a separate icon area
- Changed: The rank badge says "Nr. 1" (German) or "No. 1" (English) when there is room
- Changed: Changes are collected and sent to VRChat at most four times per second instead of after every message
- Changed: The shader reads each character directly instead of copying all values for every pixel, which costs much less GPU time

## [0.2.3] - 2026-12-16
- Fix: TikTok always got "400 Bad Request" because the connection request to Euler Stream had no path

## [0.2.2] - 2026-12-16
- Fix: HTTP 400 from Euler Stream was shown as a wrong key; it now shows the reason Euler sends and tries again every minute
- Changed: Only HTTP 401 and 403 count as a refused key

## [0.2.1] - 2026-12-16
- Fix: TikTok did not connect without a key; Euler Stream needs a free key, the program now says so and links to eulerstream.com
- New: Clear messages when Euler Stream rejects the key or the TikTok user is not live
- New: Paste with Ctrl+V in all text fields
- New: TikTok messages show name, gifter level, team badge and rank (No. 1 to 3) in the first line and the message below, like on TikTok
- Changed: Test message switches between a normal and a TikTok message

## [0.2.0] - 2026-12-16
- New: Badge icons in front of the name for Twitch (broadcaster, moderator, VIP, subscriber, founder, sub gifter, bits, Prime, Turbo, verified, staff, artist) and TikTok (moderator, top gifter, subscriber, friend), at most two per message
- New: Icons in front of events (sub, gift, bits, raid, follow, share)
- New: The about 220 most common emojis are shown in color, skin tones use the default color
- New: Settings to turn icons and emojis off
- New: Icon texture `NyrexArmChat_Icons.png` in the Unity folder

## [0.1.10] - 2026-12-16
- Changed: Messages fill every line up to the end and continue on the next line, also in the middle of a word
- Changed: The text goes almost to the edge of the window, smaller margin and corners

## [0.1.9] - 2026-12-16
- Changed: The window is a bit wider with 15 lines of 23 characters (121 parameters)
- Changed: Install sets the width of the window from its height, so the text always fills it

## [0.1.8] - 2026-12-16
- Changed: The window is upright and narrow with 17 lines of 20 characters and smaller text (120 parameters)
- Changed: The shader takes the width and height from the size of the window, so the text keeps its shape after scaling
- New: Install saves the placement of the window to `Placement.default.json` in the ArmChat folder and uses it for the first install on other avatars; width and height are both kept
- Changed: Default for "Lines per message" is 5

## [0.1.7] - 2026-12-16
- Fix: The chat text stayed on "waiting for chat" on avatars with d4rk Avatar Optimizer; install adds the window to its exclusions and Remove takes it out again
- Changed: The shader reads the chat from plain material properties, so it also works when a tool rewrites the shader

## [0.1.6] - 2026-12-16
- Changed: The window has 9 lines with 32 characters (96 parameters)
- New: Install keeps the position, rotation and size of the window already placed on the avatar and saves it as the default for the next installs (Assets/NyrexFur/ArmChat/Placement.json)
- Changed: The window is a bit bigger the first time it is taken over from an older install

## [0.1.5] - 2026-12-16
- Changed: The program writes the chat straight into 80 local avatar parameters with 3 characters each, a single Direct blend tree shows them, so it works with Write Defaults on and off and with VRCFury
- Changed: The window has 8 lines with 30 characters
- Removed: Block pointer and the "Pause while sending" setting

## [0.1.4] - 2026-12-16
- Fix: The chat shows in VRChat on avatars with Write Defaults on and with VRCFury; the Arm Chat layers are placed at the top of the FX controller and layer indices of the avatar are moved along
- Removed: The 400 helper parameters from 0.1.3, the avatar uses 18 local parameters again

## [0.1.3] - 2026-12-16
- Fix: The chat stayed empty in VRChat on avatars with Write Defaults on, for example with VRCFury
- New: The program turns the window on the arm on when it connects
- New: Button to show or hide the window on the arm
- Changed: The placeholder line also shows in VRChat until the program sends the chat

## [0.1.2] - 2026-12-16
- Changed: The chat window stands upright on the forearm and faces you when you hold your arm like a watch
- New: The window shows "Arm Chat: waiting for the program..." until the program sends the chat, so it can be placed in Unity

## [0.1.1] - 2026-12-16
- New: Events in the window with a gold bar: Twitch subs, resubs, gifted subs, gift bombs, bits and raids, TikTok gifts, follows, shares and subscriptions
- New: Events tab to turn each event type on or off, with a test event
- New: Tabs for Chat, Events and Settings
- New: Event color in the Unity shader
- New: App icon for the program, taskbar and setup

## [0.1.0] - 2026-12-16
- New: Twitch chat without login and TikTok LIVE chat through Euler Stream
- New: Chat window on the avatar's forearm over OSC, 10 lines with 40 characters, a colored bar per message (purple for Twitch, pink for TikTok)
- New: Long messages wrap at word borders and are cut off after a set number of lines
- New: Messages deleted by Twitch moderators and banned users disappear from the window
- New: Bot commands and chosen names can be hidden
- New: Unity installer under Tools > NyrexFur > Arm Chat with local-only parameters, backup and remove
- New: English and German, English by default
- New: Setup and update bar when a new version is out
