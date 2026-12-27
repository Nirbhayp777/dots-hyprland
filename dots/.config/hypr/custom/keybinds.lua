hl.bind("CTRL+SUPER+ALT+Slash", hl.dsp.exec_cmd("xdg-open ~/.config/hypr/custom/keybinds.lua"), {description = "Edit user keybinds"} )

-- Migrated from HyprMod (hyprland-gui.lua)
hl.unbind("SUPER + W")
hl.bind("SUPER + W", hl.dsp.exec_cmd("firefox"), { description = "App: Firefox" })

hl.unbind("SUPER + C")
hl.bind("SUPER + C", hl.dsp.exec_cmd("code"), { description = "App: VS Code" })

hl.bind("F11", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }), { description = "Window: Fullscreen" })

hl.bind("SUPER + Print", hl.dsp.exec_cmd("flameshot gui"), { description = "Screen: Flameshot screenshot" })

-- Apple Music
hl.unbind("SUPER + M")
hl.bind("SUPER + M", hl.dsp.exec_cmd("gtk-launch sidra"), { description = "App: Apple Music" })

-- Screen recording
hl.bind("SUPER + SHIFT + R", hl.dsp.global("quickshell:regionRecord"), { locked = true, description = "Record region" })
hl.bind("CTRL + ALT + R", hl.dsp.exec_cmd("~/.config/quickshell/ii/scripts/videos/record.sh --fullscreen"), { locked = true, description = "Record screen" })
hl.bind("SUPER + ALT + SHIFT + R", hl.dsp.exec_cmd("~/.config/quickshell/ii/scripts/videos/record.sh --fullscreen --sound"), { locked = true, description = "Record screen with sound" })

-- Media widgets visibility toggle
hl.bind("SUPER + SHIFT + H", hl.dsp.global("quickshell:mediaWidgetsToggle"), { description = "Media: Hide/show desktop media widgets" })

-- Lyrics visibility toggle (overrides default Session: Sleep)
hl.unbind("SUPER + SHIFT + L")
hl.bind("SUPER + SHIFT + L", hl.dsp.global("quickshell:lyricsToggle"), { description = "Media: Toggle lyrics" })
