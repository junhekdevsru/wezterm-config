local wezterm = require 'wezterm'
local act = wezterm.action

local config = wezterm.config_builder and wezterm.config_builder() or {}

-- Herdr's default visual language: Catppuccin Mocha, flat raised surfaces,
-- blue focus, and semantic state colors.
local c = {
  crust = '#11111b',
  mantle = '#181825',
  base = '#1e1e2e',
  surface0 = '#313244',
  surface1 = '#45475a',
  overlay0 = '#6c7086',
  overlay1 = '#7f849c',
  text = '#cdd6f4',
  subtext0 = '#a6adc8',
  blue = '#89b4fa',
  teal = '#94e2d5',
  green = '#a6e3a1',
  yellow = '#f9e2af',
  peach = '#fab387',
  red = '#f38ba8',
  mauve = '#cba6f7',
}

config.font = wezterm.font_with_fallback {
  'JetBrains Mono',
  'JetBrainsMono Nerd Font',
  'Noto Color Emoji',
}
config.font_size = 14.0
-- Extra vertical room prevents tall Nerd Font glyphs from being clipped by
-- the older WezTerm/XWayland text renderer used on this machine.
config.line_height = 1.18

-- Keep the existing Linux/XWayland behavior for this multi-monitor setup.
config.dpi = 96.0
config.adjust_window_size_when_changing_font_size = false
config.enable_wayland = false
config.default_prog = { '/usr/bin/zsh', '-l' }

config.colors = {
  foreground = c.text,
  background = c.base,
  cursor_bg = c.text,
  cursor_fg = c.base,
  cursor_border = c.text,
  selection_bg = c.surface1,
  selection_fg = c.text,
  split = c.surface1,
  ansi = {
    c.crust, c.red, c.green, c.yellow,
    c.blue, c.mauve, c.teal, c.subtext0,
  },
  brights = {
    c.overlay0, c.red, c.green, c.yellow,
    c.blue, c.mauve, c.teal, c.text,
  },
  tab_bar = {
    background = c.mantle,
    active_tab = { bg_color = c.surface0, fg_color = c.text, intensity = 'Bold' },
    inactive_tab = { bg_color = c.mantle, fg_color = c.overlay1 },
    inactive_tab_hover = { bg_color = c.surface0, fg_color = c.text },
    new_tab = { bg_color = c.mantle, fg_color = c.overlay1 },
    new_tab_hover = { bg_color = c.surface0, fg_color = c.blue },
  },
}

config.window_decorations = 'RESIZE'
config.window_background_opacity = 0.97
config.window_padding = { left = 8, right = 8, top = 6, bottom = 0 }
config.audible_bell = 'Disabled'
config.enable_tab_bar = true
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = false
config.tab_bar_at_bottom = false
config.show_new_tab_button_in_tab_bar = true
config.tab_max_width = 28

config.inactive_pane_hsb = {
  saturation = 0.92,
  brightness = 0.76,
}

local function tab_title(tab)
  local pane = tab.active_pane
  local cwd = pane and pane.current_working_dir
  local path = cwd and (cwd.file_path or tostring(cwd):gsub('^file://', '')) or ''
  path = path:gsub('/+$', '')
  return path:match('([^/]+)$') or (pane and pane.title) or 'shell'
end

-- Herdr-like flat, compact top bar.
wezterm.on('format-tab-title', function(tab, _, _, _, hover, max_width)
  local index = tostring(tab.tab_index + 1)
  local title = wezterm.truncate_right(tab_title(tab), math.max(1, max_width - 7))
  local active = tab.is_active
  local bg = active and c.surface0 or (hover and c.surface0 or c.mantle)
  local fg = active and c.text or (hover and c.text or c.overlay1)
  local marker = active and '●' or '·'

  return {
    { Background = { Color = bg } },
    { Foreground = { Color = active and c.blue or fg } },
    { Text = ' ' .. marker .. ' ' },
    { Foreground = { Color = fg } },
    { Attribute = { Intensity = active and 'Bold' or 'Normal' } },
    { Text = index .. ' ' .. title .. ' ' },
  }
end)

-- Compact context/status area, echoing Herdr's agent rows.
wezterm.on('update-status', function(window, pane)
  local process = pane:get_foreground_process_name() or ''
  process = process:gsub('\\', '/'):match('([^/]+)$') or 'shell'

  window:set_right_status(wezterm.format {
    { Background = { Color = c.mantle } },
    { Foreground = { Color = c.overlay0 } },
    { Text = ' ' .. window:active_workspace() .. '  ' },
    { Foreground = { Color = c.green } },
    { Text = '● ' },
    { Foreground = { Color = c.subtext0 } },
    { Text = process .. ' ' },
  })
end)

-- Preserve the existing layout- and keyboard-friendly bindings.
config.keys = {
  { key = 'phys:V', mods = 'CTRL|SHIFT', action = act.PasteFrom 'Clipboard' },
  { key = 'phys:C', mods = 'CTRL|SHIFT', action = act.CopyTo 'Clipboard' },
  { key = 'Enter', mods = 'ALT', action = act.ToggleFullScreen },
  { key = 'Enter', mods = 'SHIFT', action = act.SendString '\x1b\r' },
  { key = 'w', mods = 'ALT', action = act.CloseCurrentTab { confirm = false } },
  { key = 't', mods = 'ALT', action = act.SpawnTab 'CurrentPaneDomain' },
  { key = 'T', mods = 'ALT|SHIFT', action = act.SplitHorizontal { domain = 'CurrentPaneDomain' } },
  { key = 'D', mods = 'ALT|SHIFT', action = act.SplitVertical { domain = 'CurrentPaneDomain' } },
  { key = 'q', mods = 'ALT', action = act.QuitApplication },
  { key = 'LeftArrow', mods = 'ALT', action = act.ActivateTabRelative(-1) },
  { key = 'RightArrow', mods = 'ALT', action = act.ActivateTabRelative(1) },
  { key = 'h', mods = 'ALT', action = act.ActivatePaneDirection 'Left' },
  { key = 'j', mods = 'ALT', action = act.ActivatePaneDirection 'Down' },
  { key = 'k', mods = 'ALT', action = act.ActivatePaneDirection 'Up' },
  { key = 'l', mods = 'ALT', action = act.ActivatePaneDirection 'Right' },
}

for i = 1, 9 do
  table.insert(config.keys, {
    key = tostring(i),
    mods = 'ALT',
    action = act.ActivateTab(i - 1),
  })
end

return config
