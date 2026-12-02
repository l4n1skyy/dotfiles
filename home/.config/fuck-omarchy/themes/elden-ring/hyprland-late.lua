-- Elden Ring window look, loaded after my own looknfeel (see ~/.config/hypr/hyprland.lua),
-- so only this theme gets it: square windows with a smooth border coloured like
-- the blade of a frost greatsword (pale frost edge, deep slate blue middle, teal
-- at the far end), a wrapped-hilt grey for other windows, and a thin hard outline.
-- With skyyframe loaded the border is its smooth shaded frame (blade shading and
-- frost); without it, Hyprland's plain gradient.
local moon = { "rgb(6d9eab)", "rgb(3b647b)", "rgb(263c4f)", "rgb(2e4b62)", "rgb(458b90)" }
local night = { "rgb(343d4c)", "rgb(1d2430)" }

hl.config({
  general = {
    border_size = 4,
    col = {
      active_border = { colors = moon, angle = 45 },
      inactive_border = { colors = night, angle = 45 },
    },
  },
  group = {
    col = {
      border_active = { colors = moon, angle = 45 },
      border_inactive = { colors = night, angle = 45 },
    },
    groupbar = {
      height = 8,
      gaps_out = 2,
    },
  },
  decoration = {
    rounding = 0,
    shadow = {
      enabled = true,
      sharp = true,
      range = 2,
      render_power = 1,
      offset = { 0, 0 },
      color = "rgb(05070e)",
      color_inactive = "rgb(05070e)",
    },
  },
})

-- The group bar tabs are pixel art by skyyframe, my own Hyprland plugin (built by
-- skyyhyprplugins), which draws the frame too. Without the plugin the tabs are
-- Hyprland's own, with its border and the shadow outline.
local frame = os.getenv("HOME") .. "/.local/lib/hyprland-plugins/skyyframe.so"
if pcall(hl.plugin.load, frame) then
  pcall(hl.config, {
    general = { border_size = 0 },
    decoration = { shadow = { enabled = false } },
    -- Hyprland's own group bar stays (its layout and clicks) but invisible; skyyframe
    -- paints the tabs over it
    group = { groupbar = { col = { active = "rgba(00000000)", inactive = "rgba(00000000)",
                                   locked_active = "rgba(00000000)", locked_inactive = "rgba(00000000)" } } },
  })
  pcall(hl.config, {
    plugin = {
      skyyframe = {
        pixel = 2,
        thickness = 3,
        smooth = 1,
        -- across the frame, outer edge first
        ramp_active = "8fc4c8 458b90 2e4b62 1d2f40 3b647b",
        ramp_inactive = "4a5466 343d4c 1d2430",
        outline = "05070e",
        tabs = 1,
        -- the tabs: engraved brass blades, black ones for the other windows
        tab_blade = 1,
        tab_ramp_active = "eadfb2 c4b285 a4936a 75684b 9d8c63 65583a",
        tab_ramp_inactive = "55555e 2b2b31 1d1d22 121215",
        tab_rune_active = "2a2314",
        tab_rune_inactive = "857247",
      },
    },
  })
end
