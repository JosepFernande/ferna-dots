-- ╔══════════════════════════════════════════════════════════════════════════════╗
-- ║                          GENTLEMAN DOTS - WEZTERM                            ║
-- ║                           Optimized for Neovim                               ║
-- ╚══════════════════════════════════════════════════════════════════════════════╝

local wezterm = require("wezterm")
local config = {}

-- ┌──────────────────────────────────────────────────────────────────────────────┐
-- │                                   FONT                                       │
-- └──────────────────────────────────────────────────────────────────────────────┘

config.font = wezterm.font("JetBrainsMono Nerd Font Mono")
config.font_size = 12.0

-- ┌──────────────────────────────────────────────────────────────────────────────┐
-- │                                  WINDOW                                      │
-- └──────────────────────────────────────────────────────────────────────────────┘

config.window_background_opacity = 0.0
config.win32_system_backdrop = "Acrylic"

config.window_padding = {
	top = 0,
	right = 0,
	left = 0,
	bottom = 0,
}

config.enable_scroll_bar = false
config.hide_tab_bar_if_only_one_tab = true

-- Keep only your current image layer
config.background = {
	{
		source = {
			File = [[C:\Users\jfernandezo\Pictures\wallpaper.jpeg]],
		},
		horizontal_align = "Center",
		vertical_align = "Middle",
		opacity = 0.6,
		hsb = {
			saturation = 0.8,
			brightness = 0.15, -- imagen muy oscura de base
		},
	},
	-- Capa "glass" encima
	{
		source = {
			Color = "#23272e", -- color de tu tema (One Dark: ~#282c34)
		},
		width = "100%",
		height = "100%",
		opacity = 0.7, -- ajusta entre 0.4–0.7
	},
}
-- ┌──────────────────────────────────────────────────────────────────────────────┐
-- │                                  CURSOR                                      │
-- └──────────────────────────────────────────────────────────────────────────────┘

config.default_cursor_style = "SteadyBlock"
config.cursor_blink_rate = 500
config.cursor_blink_ease_in = "Constant"
config.cursor_blink_ease_out = "Constant"

-- ┌──────────────────────────────────────────────────────────────────────────────┐
-- │                            NEOVIM OPTIMIZATIONS                              │
-- └──────────────────────────────────────────────────────────────────────────────┘

-- Terminal & Colors
-- WSL doesn't have wezterm terminfo, so we use xterm-256color there
-- See: https://github.com/Gentleman-Programming/Gentleman.Dots/issues/117
if wezterm.target_triple:find("windows") then
	config.term = "xterm-256color"
else
	config.term = "wezterm"
end
config.enable_csi_u_key_encoding = true

-- Undercurl support (LSP diagnostics, spelling)
config.underline_thickness = 2
config.underline_position = -2

-- Scrollback
config.scrollback_lines = 10000

-- Performance
config.max_fps = 240

-- Image support
config.enable_kitty_graphics = true

-- Input handling
config.use_dead_keys = true
config.send_composed_key_when_left_alt_is_pressed = false
config.send_composed_key_when_right_alt_is_pressed = false

-- ┌──────────────────────────────────────────────────────────────────────────────┐
-- │                              JOSEP THEME                                     │
-- │                   One Dark Pro + Pink (aligned with p10k/tmux)               │
-- └──────────────────────────────────────────────────────────────────────────────┘

config.colors = {
	-- Base Colors (background kept dark for wallpaper blend; foreground aligned to ODP silver)
	foreground = "#abb2bf",
	background = "#06080f",

	-- Cursor (ODP yellow)
	cursor_bg = "#e5c07b",
	cursor_fg = "#06080f",
	cursor_border = "#e5c07b",

	-- Selection
	selection_fg = "#abb2bf",
	selection_bg = "#3d4350",

	-- Normal Colors (One Dark Pro)
	ansi = {
		"#282c34", -- black   (ODP bg)
		"#e06c75", -- red     (ODP red — errors)
		"#98c379", -- green   (ODP green)
		"#e5c07b", -- yellow  (ODP yellow)
		"#61afef", -- blue    (ODP blue — primary)
		"#c678dd", -- magenta (ODP purple — accents)
		"#56b6c2", -- cyan    (ODP cyan)
		"#abb2bf", -- white   (ODP fg silver)
	},

	-- Bright Colors (ODP + pink for alignment with p10k/tmux secondary)
	brights = {
		"#5c6370", -- black   (ODP comment grey)
		"#e06c75", -- red
		"#98c379", -- green
		"#e5c07b", -- yellow
		"#61afef", -- blue
		"#ff79c6", -- magenta (pink — secondary, aligned with p10k/tmux)
		"#56b6c2", -- cyan
		"#abb2bf", -- white
	},
}

-- ┌──────────────────────────────────────────────────────────────────────────────┐
-- │                            WINDOWS (WSL)                                     │
-- └──────────────────────────────────────────────────────────────────────────────┘

config.default_domain = "WSL:Ubuntu"
config.front_end = "OpenGL"

return config