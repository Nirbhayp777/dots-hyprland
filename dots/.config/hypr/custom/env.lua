
local home_dir = os.getenv("HOME")
local xdg_data_dirs_old = os.getenv("XDG_DATA_DIRS") or "/usr/local/share:/usr/share"
hl.env("XDG_DATA_DIRS", home_dir .. "/.local/share:" .. xdg_data_dirs_old)
