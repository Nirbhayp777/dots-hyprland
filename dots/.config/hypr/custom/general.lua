-- Pin primary display to full 144Hz (fixed refresh, no VRR dip)
hl.monitor({
    output = "eDP-1",
    mode = "1920x1080@144",
    position = "auto",
    scale = 1
})

hl.config({
    misc = {
        vrr = 0,
    },
})
