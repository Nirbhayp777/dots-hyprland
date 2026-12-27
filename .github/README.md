<div align="center">
    <h1>【 end_4's Hyprland dotfiles — Custom Fork 】</h1>
    <h3></h3>
</div>

<div align="center"> 

![](https://img.shields.io/github/last-commit/Nirbhayp777/dots-hyprland?&style=for-the-badge&color=8ad7eb&logo=git&logoColor=D9E0EE&labelColor=1E202B)
![](https://img.shields.io/github/repo-size/Nirbhayp777/dots-hyprland?color=86dbce&label=SIZE&logo=protondrive&style=for-the-badge&logoColor=D9E0EE&labelColor=1E202B)

</div>

> [!NOTE]
> Fork of [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) with custom desktop media/lyrics widgets, an `ani-cli` streaming sidebar, a unified black + Material accent UI overhaul, a redesigned lock screen, and streamlined defaults. The installation method is unchanged.

<div align="center">
    <h2>• overview •</h2>
    <h3></h3>
</div>

> [!WARNING]  
> Hyprland 0.55 update:
> If your distro has not shipped Hyprland 0.55 and/or you're not ready for it, you should switch to the Pre-Hyprland Luaification release (or not update yet, if you're going to do that). See the wiki for more info: [Install](https://ii.clsty.link/en/ii-qs/01setup/#automated-installation) | [Update](https://ii.clsty.link/en/ii-qs/01setup/#updating)

<details> 
  <summary>What this is/isn't</summary>

  - Technically, configuration files
  - Realistically, mostly the custom graphical shell
  - NOT a system setup script: no graphic drivers, no zram setup, etc.
  
</details>

<div align="center">
    <h2>• fork changes & new features •</h2>
    <h3></h3>
</div>

### Added Features
- **Desktop Music Widget & Live Synced Lyrics** (`DesktopMusicWidget.qml`, `MarqueeText.qml`, `LyricsService.qml`, `fetch_lyrics.py`)
  - Solid Material accent player card that smoothly morphs between a vertical poster card (with wallpaper-blended synced lyrics on the right) and a top-center horizontal bar when idle, locked, or when lyrics are hidden/unavailable.
  - Fetches synced/plain lyrics from [LRCLIB](https://lrclib.net/) with local caching (`~/.cache/quickshell/lyrics`), LRC timestamp parsing, instrumental detection, and title/artist cleanup.
  - Toggle desktop media widgets (`Super`+`Shift`+`H`) or lyrics (`Super`+`Shift`+`L`) via global shortcuts.
- **Animated Cat Mascot** (`IdleMascot.qml`)
  - Vsync-locked `FrameAnimation` Canvas mascot with smoothly blended `sleep`, `dance`, and `paused` moods, thought cloud when idle, and floating mood particles.
- **Desktop Cava Audio Visualizer** (`DesktopCavaBars.qml`)
  - 108-bar bottom-edge visualizer configured for 144 Hz (`scripts/cava/raw_output_config.txt`), integrated with `Background.qml` and bass-level tracking; skips scenegraph writes when hidden.
- **Anime Streaming Sidebar** (`Anime.qml`, `AniCli.qml`, `ani-cli-helper.sh`, `AnimePixelFooter.qml`)
  - Replaces the upstream Booru browser with an `ani-cli`-backed client featuring Continue Watching history, watched-episode tracking, search, episode grid with filtering, skeleton loaders, keyboard navigation, shortcuts sheet, `mpv` playback, and `yt-dlp`/`ffmpeg` downloads.
  - Includes an interactive retro pixel-art Tanjiro & Nezuko parallax footer (~5.4 FPS; click for headpat/heart animation).

### Visual & UI Changes
- **Unified Black + Accent Palette**: Added `colBar*` tokens in `Appearance.qml` and `FadingSeparator.qml`, applying a cohesive pure-black + Material primary accent theme with `DropShadow` across the bar, popups, sys tray menu, OSD, notifications, overview, search, sidebars, calendar, todo, pomodoro/stopwatch, quick toggles/sliders, bluetooth, wifi, volume mixer, and translator.
- **Redesigned Lock Screen** (`LockSurface.qml`): Three translucent glass islands matching the shell palette, with an embedded interactive `DesktopMusicWidget` (lyrics disabled).
- **Dynamic Scrollable Overview** (`OverviewWidget.qml`, `OverviewWindow.qml`): Horizontally scrollable workspace strip (up to 6 visible columns) with auto-scroll, wheel scrolling, row/column separators, fallback window cards, and sharper icons.
- **Refined Bar & Quick Toggles**: Compact `★` special workspace pill, single-tab header in `SidebarLeftContent.qml`, power profile notifications and accent coloring (`PowerProfilesToggle.qml`, `AndroidPowerProfileToggle.qml`, `UtilButtons.qml`), and opaque primary active window border in the Hyprland matugen template.

### Removed from Upstream
- **AI Chat**: Removed `Ai.qml`, `services/ai/*`, `defaults/ai`, `AiChat.qml`, `sidebarLeft/aiChat/*`, and AI config/policy UI.
- **Booru**: Removed `Booru.qml`, `BooruResponseData.qml`, `sidebarLeft/anime/Booru*.qml`, and booru config/state entries.
- **Bar Media & Floating Media Controls**: Removed `bar/Media.qml` and `modules/ii/mediaControls/*` (replaced by the desktop music widget).
- **Toggles & Services**: Removed `EasyEffects`, `GameMode`, and `IdleInhibitor` services/toggles, plus `pavucontrol` rules/keybind and autostart for `easyeffects`.

### Hyprland, Scripts & Fixes
- **Hyprland (`hypr/hyprland/`, `hypr/custom/`, `hypridle.conf`)**:
  - `custom/general.lua` pins `eDP-1` to `1920x1080@144` with `misc.vrr = 0`; `custom/execs.lua` starts Sunshine; `custom/variables.lua` sets `thunar` and `firefox`; `custom/env.lua` prepends `~/.local/share` to `XDG_DATA_DIRS`.
  - `custom/keybinds.lua`: `Super`+`W` (Firefox), `Super`+`C` (VS Code), `Super`+`M` (Apple Music / `sidra`), `F11` (fullscreen), `Super`+`Print` (Flameshot), screen recording binds, `Super`+`Shift`+`H` (toggle media widgets), `Super`+`Shift`+`L` (toggle lyrics).
  - `hyprland/keybinds.lua`: moved Google Lens to `Super`+`Shift`+`G`, set `Super`+`F` to maximize, and added `repeating = true` on workspace navigation/move binds.
  - `hyprland/general.lua`: `dim_special = 0.0`; disabled `special:special` extra gaps; disabled inactivity lock/DPMS/suspend listeners in `hypridle.conf`.
  - `hyprland.lua`: optional `is_file_exists` guard around `require("hyprland-gui")` so fresh installs without HyprMod work cleanly.
- **Reliability & Bug Fixes**: Null-safe `Audio.sink?.audio`, `VolumeMixerEntry.qml`, and `ToolbarTabBar.qml`; improved `MprisController.qml` player selection; `Translation.qml` generated-file handling; `NotificationPopup.qml` `notifications.monitor` key; `record.sh` adds `~/.local/bin` to `PATH` and targets the default sink's monitor; fixed `ani-cli-helper.sh` history deletion (`local` outside function), `Anime.qml` `onFocusChanged` handler, `DesktopMusicWidget.qml` `lyricsHidden` binding, and `LockSurface.qml` shadow samples.
- **Additional external tools used by fork features**: `cava`, `ani-cli`, `mpv`, `yt-dlp` (or `ffmpeg`), `wf-recorder`, and `fastfetch` (for the interactive fish greeting).

<details> 
  <summary>Notable features (from upstream)</summary>
     
  - **Overview**: Shows open apps with live previews
  - **QoL**: screen translation, anti-flashbang, Google Lens
  - **Material themes**: Choose your wallpaper, done, enjoy
  - **Transparent installation**: Every command is shown before it's run
</details>

<details> 
  <summary>Installation</summary>

   - **IMPORTANT: Hyprland 0.55 Update**: If your distro has not shipped Hyprland 0.55 and/or you're not ready for it, you should switch to the Pre-Hyprland Luaification release. See [the wiki](https://ii.clsty.link/en/ii-qs/01setup/) for more info
   - Clone this fork with submodules and run the unchanged upstream installer:
     ```bash
     git clone --recursive https://github.com/Nirbhayp777/dots-hyprland.git
     cd dots-hyprland
     ./setup install
     ```
   - See [the upstream wiki](https://ii.clsty.link/en/ii-qs/01setup/) for more details
   - **Keybinds**: Should be somewhat familiar to Windows or GNOME users. Important ones:
     - `Super`+`/` = keybind list
     - `Super`+`Enter` = terminal
     - `Super`+`Shift`+`H` = hide/show desktop media widgets
     - `Super`+`Shift`+`L` = toggle lyrics


</details>

<details>
  <summary>Software overview</summary>

  | Software | Purpose |
  | ------------- | ------------- |
  | [Hyprland](https://github.com/hyprwm/hyprland) | The compositor (manages and renders windows) |
  | [Quickshell](https://quickshell.outfoxxed.me/) | A QtQuick-based widget system, used for the status bar, sidebars, etc. |
  | Others | See [deps-info.md](https://github.com/end-4/dots-hyprland/blob/main/sdata/deps-info.md) |

</details>

<details>
    <summary>Discord</summary>
        <a href="https://discord.gg/GtdRBXgMwq"> Server link</a> | I hope this provides a friendlier environment for support without needing me to personally accept every friend request/DM. For real issues, prefer GitHub

</details>

<div align="center">
    <h2>• screenshots •</h2>
    <h3></h3>
</div>

<div align="center">
    <img src="assets/illogical-impulse.svg" alt="illogical-impulse logo" style="float:left; width:400;">
</div>

Widget system: Quickshell | Support: Yes

[Showcase video](https://www.youtube.com/watch?v=RPwovTInagE)

| AI, settings app | Some widgets |
|:---|:---------------|
| <img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/5d4e7d07-d0b4-4406-a4c9-ed7ba90e3fe4" /> | <img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/6a32395f-9437-4192-8faf-2951a9e84cbe" /> |
| Window management | wow look its orange |
| <img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/c51bed8b-3670-4d4c-9074-873be224fb8e" /> | <img width="1920" height="1080" alt="image" src="https://github.com/user-attachments/assets/98703a66-0743-439f-a721-cef7afa6ab95" /> |

<div align="center">
    <h2>• thank you •</h2>
    <h3></h3>
</div>

 - [@clsty](https://github.com/clsty) for making the dotfiles accessible by taking care of the install script and many other things
 - [@midn8hustlr](https://github.com/midn8hustlr) for greatly improving the color generation system
 - [@outfoxxed](https://github.com/outfoxxed/) for being extremely supportive in my Quickshell journey
 - Quickshell: [Soramane](https://github.com/caelestia-dots/shell/), [FridayFaerie](https://github.com/FridayFaerie/quickshell), [nydragon](https://github.com/nydragon/nysh)
 - AGS: [Aylur](https://github.com/Aylur/dotfiles/tree/ags-pre-ts), [kotontrion](https://github.com/kotontrion/dotfiles)
 - EWW: [fufexan](https://github.com/fufexan/dotfiles)

<div align="center">
    <h2>• stonks •</h2>
    <h3></h3>
</div>

- I promise not to attempt an +ULTRARICOSHOT irl... Coins can go here: https://github.com/sponsors/end-4
- Tentacle cat hub twinkle internet points (without the sketchy style because i dont like that one)

[![Star history](https://repostars.dev/api/og?repos=end-4%2Fdots-hyprland&theme=dark)](https://repostars.dev/?repos=end-4%2Fdots-hyprland&theme=sakura)


---

<div align="center">
    <h2>• previous styles •</h2>
    <h3></h3>
</div>

- **Unsupported!**
- **Source**: illogical-impulse AGS in `ii-ags` branch, others in `archive` branch.
- List is in reverse chronological order

### illogical-impulse (AGS)

Widget system: AGS | Support: No

| AI | Common widgets |
|:---|:---------------|
| ![image](https://github.com/user-attachments/assets/9d7af13f-89ef-470d-ba78-d2288b79cf60) | ![image](https://github.com/end-4/dots-hyprland/assets/97237370/406b72b6-fa38-4f0d-a6c4-4d7d5d5ddcb7) |
| Window management | Weeb power |
| ![image](https://github.com/user-attachments/assets/02983b9b-79ba-4c25-8717-90bef2357ae5) | ![image](https://github.com/user-attachments/assets/bbb332ec-962a-4e88-a95b-486d0bd8ce76) |

#### m3ww

Widget system: EWW | Support: No

<a href="https://streamable.com/85ch8x">
<img src="https://github.com/end-4/dots-hyprland/assets/97237370/09533e64-b6d7-47eb-a840-ee90c6776adf" alt="Material Eww!">
</a>

#### NovelKnock

Widget system: EWW | Support: No

<a href="https://streamable.com/7vo61k">
<img src="https://github.com/end-4/dots-hyprland/assets/97237370/42903d03-bf6f-49d4-be7f-dd77e6cb389d" alt="Desktop Preview">
</a>

#### Hybrid

Widget system: EWW | Support: No

<a href="https://streamable.com/4oogot">
<img src="https://github.com/end-4/dots-hyprland/assets/97237370/190deb1e-f6f5-46ce-8cf0-9b39944c079d" alt="click the circles!">
</a>

#### Windoes

Widget system: EWW | Support: No

<a href="https://streamable.com/5qx614">
<img src="https://github.com/end-4/dots-hyprland/assets/97237370/b15317b1-f295-49f5-b90c-fb6328b8d886" alt="Desktop Preview">
</a>



<div align="center">
    <h2>• inspirations/copying •</h2>
    <h3></h3>
</div>

 - Inspiration: osu!lazer (Hybrid), Windows 11 (Windoes), AvdanOS (NovelKnock), Material Design 3 (m3ww & later)
 - Copying: Absolutely, feel free. Just follow the license and it's all good
 
