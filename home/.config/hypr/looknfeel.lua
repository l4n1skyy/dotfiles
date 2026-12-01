-- Personal appearance and layout overrides converted from looknfeel.conf.
hl.config({
	general = {
		gaps_in = 2,
		gaps_out = 4,
		layout = "master",
	},

	scrolling = {
		column_width = 0.50,
	},

	decoration = {
		rounding = 3,
	},

	group = {
		-- Square pixel-art tabs, no titles: a 6px "gradient" strip that groupbar.lua
		-- colours row by row (light top rows, body, darker rows, outline); no separate
		-- indicator line. Sizes are even, so they land on whole screen pixels at
		-- scale 1.5 (6 -> 9 px, 4 -> 6 px). The colours come from
		-- the theme: the sync-groupbar-active-color theme hook writes groupbar.lua.
		groupbar = {
			font_family = "CozetteVector",
			render_titles = false,
			gradients = true,
			height = 6,
			indicator_height = 0,
			indicator_gap = 0,
			rounding = 0,
			gradient_rounding = 0,
			round_only_edges = false,
			gradient_round_only_edges = false,
			gaps_in = 4,
			gaps_out = 4,
			keep_upper_gap = false,
		},
	},

	master = {
		mfact = 0.50,
		orientation = "right",
		new_status = "master",
	},
})

hl.window_rule({
	name = "steam-client-maximize",
	match = {
		class = "^steam$",
		initial_class = "^steam$",
	},
	maximize = true,
})

hl.curve("wind", { type = "bezier", points = { { 0.05, 0.9 }, { 0.1, 1 } } })
hl.curve("winIn", { type = "bezier", points = { { 0.1, 1.05 }, { 0.1, 1 } } })
hl.curve("winOut", { type = "bezier", points = { { 0.3, -0.3 }, { 0.1, 1 } } })
hl.curve("liner", { type = "bezier", points = { { 1, 1 }, { 1, 1 } } })

hl.animation({ leaf = "windows", enabled = true, speed = 6, bezier = "wind", style = "slide" })
hl.animation({ leaf = "windowsIn", enabled = true, speed = 6, bezier = "winIn", style = "slide" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 5, bezier = "winOut", style = "slide" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 5, bezier = "wind", style = "slide" })
hl.animation({ leaf = "border", enabled = true, speed = 1, bezier = "liner" })
hl.animation({ leaf = "fade", enabled = true, speed = 10, bezier = "default" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 5, bezier = "wind" })
