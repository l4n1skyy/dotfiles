-- Blasphemous window look, loaded after my own looknfeel (see ~/.config/hypr/hyprland.lua),
-- so only this theme gets it: square windows framed like the game's pixel art.
--   * the frame is drawn by skyyframe, my own Hyprland plugin (~/.local/src/skyyframe,
--     built by skyyhyprplugins): 4 rows of 3px "art pixels" around each window, a near-black
--     outline, then the Penitent One's cloak colours getting lighter towards the window,
--     top/left lit and bottom/right in shadow, with short random streaks of lighter and
--     darker pixels like hand-placed pixel shading. Other windows get the hood's steel,
--     dimmed so they sit back.
--   * Hyprland's own border and shadow are off while it's there (the plugin is the frame)
--   * group bar tabs drawn by skyyframe too, in the same pixel style but silver like the capirote (the
--     shown window) and dark steel (the others), 12 screen px = 4 pixel rows of 3 px
-- Sizes are even so they land on whole screen pixels at scale 1.5.
-- If the plugin is missing or built for another Hyprland (run skyyhyprplugins after an
-- update), the fallback below is a cloak-coloured border with a hard outline.
local cloak = { "rgb(ef9f6c)", "rgb(8d4038)", "rgb(8d4038)", "rgb(6c273c)", "rgb(6c273c)",
                "rgb(6c273c)", "rgb(37152d)", "rgb(37152d)", "rgb(260e1c)" }
local steel = { "rgb(55565f)", "rgb(25262c)", "rgb(25262c)", "rgb(19161b)", "rgb(100d11)" }

hl.config({
  general = {
    border_size = 2,
    col = {
      active_border = { colors = cloak, angle = 45 },
      inactive_border = { colors = steel, angle = 45 },
    },
  },
  group = {
    col = {
      border_active = { colors = cloak, angle = 45 },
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
      color = "rgb(0a0807)",
      color_inactive = "rgb(0a0807)",
    },
  },
})

local frame = os.getenv("HOME") .. "/.local/lib/hyprland-plugins/skyyframe.so"
if pcall(hl.plugin.load, frame) then
  pcall(hl.config, {
    general = { border_size = 0 },
    decoration = { shadow = { enabled = false } },
    -- Hyprland's own group bar stays (its layout and clicks) but invisible; skyyframe
    -- paints the tabs over it: silver (the capirote and orb) for the shown window, dark steel for the rest
    group = { groupbar = { col = { active = "rgba(00000000)", inactive = "rgba(00000000)",
                                   locked_active = "rgba(00000000)", locked_inactive = "rgba(00000000)" } } },
  })
  -- the plugin's own options in a call of their own, so Hyprland's above still
  -- apply if these are refused
  pcall(hl.config, {
    plugin = {
      skyyframe = {
        pixel = 2,
        thickness = 4,
        ramp_active = "ef9f6c 8d4038 6c273c 37152d 260e1c",
        ramp_inactive = "55565f 393a42 25262c 19161b 100d11", -- dim steel: unfocused windows recede
        outline = "0a0807",
        tabs = 1,
        tab_ramp_active = "e6f0f2 c0d5d8 abb0b6 6f6e7e 34373e",
        tab_ramp_inactive = "6f6e7e 56556a 3d404a 2a2b33 18131a",
      },
    },
  })
end
