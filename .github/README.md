<div align="center">
    <h1>【 end_4's Hyprland dotfiles — Custom Fork 】</h1>
</div>

> [!NOTE]
> Fork of [end-4/dots-hyprland](https://github.com/end-4/dots-hyprland) with custom desktop media/lyrics widgets, an `ani-cli` streaming sidebar, a unified black + Material accent UI overhaul, a redesigned lock screen, and streamlined defaults. The installation method is unchanged.
>
> **Why:** I was on my semester break getting bored, found these cool dots, and felt like a few things were missing — so I built them out and customized the setup to my liking.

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
   - **Fresh-machine caveats**:
     - Install `cava`, `ani-cli`, `mpv`, `yt-dlp` (or `ffmpeg`), `wf-recorder`, and `fastfetch` manually (the upstream installer dependency lists are unmodified).
     - Review and adjust `dots/.config/hypr/custom/` if the new machine does not use `eDP-1` at `1920x1080@144`, Sunshine, `sidra`, or `flameshot`.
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
    <h2>• credits & links •</h2>
</div>

- **Upstream showcase video**: [YouTube](https://www.youtube.com/watch?v=RPwovTInagE)
- **Upstream sponsor**: https://github.com/sponsors/end-4
- **Previous upstream styles**: `ii-ags` branch (AGS) and `archive` branch (EWW: m3ww, NovelKnock, Hybrid, Windoes)

### Thank you
 - [@clsty](https://github.com/clsty) for making the dotfiles accessible by taking care of the install script and many other things
 - [@midn8hustlr](https://github.com/midn8hustlr) for greatly improving the color generation system
 - [@outfoxxed](https://github.com/outfoxxed/) for being extremely supportive in my Quickshell journey
 - Quickshell: [Soramane](https://github.com/caelestia-dots/shell/), [FridayFaerie](https://github.com/FridayFaerie/quickshell), [nydragon](https://github.com/nydragon/nysh)
 - AGS: [Aylur](https://github.com/Aylur/dotfiles/tree/ags-pre-ts), [kotontrion](https://github.com/kotontrion/dotfiles)
 - EWW: [fufexan](https://github.com/fufexan/dotfiles)

### Inspirations / Copying
 - Inspiration: osu!lazer (Hybrid), Windows 11 (Windoes), AvdanOS (NovelKnock), Material Design 3 (m3ww & later)
 - Copying: Absolutely, feel free. Just follow the license and it's all good
 
