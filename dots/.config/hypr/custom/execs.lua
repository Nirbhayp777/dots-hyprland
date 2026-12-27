-- Custom autostart entries
hl.on("hyprland.start", function()
    -- Start Sunshine for Moonlight streaming
    hl.exec_cmd("systemctl --user start app-dev.lizardbyte.app.Sunshine")
end)
