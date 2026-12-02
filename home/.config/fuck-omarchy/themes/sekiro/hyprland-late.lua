-- Sekiro window look, loaded after my own looknfeel (see ~/.config/hypr/hyprland.lua),
-- so only this theme gets it: square windows with a slim frame like a lacquered sheath.
--   * drawn by skyyframe, my own Hyprland plugin (~/.local/src/skyyframe, built by
--     skyyhyprplugins): 3 rows of 3px "art pixels", a black outline, then vermilion
--     lacquer getting lighter towards the window. Other windows get dim sword steel.
--   * Hyprland's own border and shadow are off while it's there (the plugin is the frame)
--   * group bar tabs drawn by skyyframe too: vermilion (the shown window) and steel
-- Sizes are even so they land on whole screen pixels at scale 1.5.
-- If the plugin is missing or built for another Hyprland (run skyyhyprplugins after an
-- update), the fallback below is a vermilion border with a hard outline.
local lacquer = { "rgb(e8604a)", "rgb(c8402f)", "rgb(8c2c22)", "rgb(4a1712)" }
local steel = { "rgb(505663)", "rgb(353945)", "rgb(252831)", "rgb(121318)" }

hl.config({
  general = {
    border_size = 2,
    col = {
      active_border = { colors = lacquer, angle = 45 },
      inactive_border = { colors = steel, angle = 45 },
    },
  },
  group = {
    col = {
      border_active = { colors = lacquer, angle = 45 },
      border_inactive = { colors = steel, angle = 45 },
    },
    groupbar = {
      height = 8,
      gaps_out = 2, -- 3 screen px (one art pixel) between the tabs and the frame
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
      color = "rgb(08090c)",
      color_inactive = "rgb(08090c)",
    },
  },
})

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
  -- the plugin's own options in a call of their own, so Hyprland's above still
  -- apply if these are refused
  pcall(hl.config, {
    plugin = {
      skyyframe = {
        pixel = 2,
        thickness = 3,
        ramp_active = "e8604a c8402f 8c2c22 4a1712",
        ramp_inactive = "505663 353945 252831 121318",
        outline = "08090c",
        tabs = 1,
        tab_ramp_active = "f4a08c e8604a c8402f 8c2c22 4a1712",
        tab_ramp_inactive = "878c96 5c626f 444956 2f333d 1b1d24",
      },
    },
  })
end
