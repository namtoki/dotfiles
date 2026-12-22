local wezterm = require("wezterm")
local config = wezterm.config_builder()

config.font = wezterm.font("FiraCode Nerd Font")
config.font_size = 12
config.window_decorations = "NONE"
config.window_background_opacity = 0.9
config.enable_tab_bar = false

config.colors = {
  foreground = "#dcd7ba",
  background = "#1f1f28",
  cursor_bg = "#dcd7ba",
  cursor_fg = "#1f1f28",
  cursor_border = "#dcd7ba",
  selection_bg = "#dcd7ba",
  selection_fg = "#1f1f28",
  ansi = {
    "#090618", "#c34043", "#76946a", "#c0a36e",
    "#7e9cd8", "#957fb8", "#6a9589", "#c8c093",
  },
  brights = {
    "#727169", "#e82424", "#98bb6c", "#e6c384",
    "#7fb4ca", "#938aa9", "#7aa89f", "#dcd7ba",
  },
}

config.keys = {
  { key = "Space", mods = "CTRL", action = wezterm.action.SendString(string.char(0)) },
}

if wezterm.target_triple:find("windows") then
  config.front_end = "WebGpu"
  config.default_prog = { "wsl.exe", "--cd", "~", "--exec", "zsh", "-l" }
end

wezterm.on("gui-startup", function(cmd)
  local _, _, window = wezterm.mux.spawn_window(cmd or {})
  window:gui_window():maximize()
end)

return config
