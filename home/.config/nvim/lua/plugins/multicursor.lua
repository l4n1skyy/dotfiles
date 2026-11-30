-- Multiple cursors: https://github.com/jake-stewart/multicursor.nvim
-- Keys picked to avoid LazyVim defaults (<leader>n/s/x/a, S = flash, <Up>/<Down>, <C-Up>/<C-Down>).
-- Descriptions start with "Multicursor:" so they can be searched in Menu > Learn > Neovim.
return {
  {
    "jake-stewart/multicursor.nvim",
    branch = "1.0",
    event = "VeryLazy",
    config = function()
      local mc = require("multicursor-nvim")
      mc.setup()

      local function set(modes, lhs, rhs, desc)
        vim.keymap.set(modes, lhs, rhs, { desc = desc and ("Multicursor: " .. desc) })
      end

      -- Add cursors
      set({ "n", "x" }, "<C-n>", function() mc.matchAddCursor(1) end, "add cursor at next match of word/selection")
      set({ "n", "x" }, "<S-Down>", function() mc.lineAddCursor(1) end, "add cursor below")
      set({ "n", "x" }, "<S-Up>", function() mc.lineAddCursor(-1) end, "add cursor above")
      set("n", "<C-LeftMouse>", mc.handleMouse, "add/remove cursor (Ctrl+click)")
      set("n", "<C-LeftDrag>", mc.handleMouseDrag)
      set("n", "<C-LeftRelease>", mc.handleMouseRelease)
      set({ "n", "x" }, "<C-q>", mc.toggleCursor, "freeze cursors (only main moves) / add cursor here")

      -- <leader>m group
      set({ "n", "x" }, "<leader>mn", function() mc.matchAddCursor(1) end, "add next match")
      set({ "n", "x" }, "<leader>mN", function() mc.matchAddCursor(-1) end, "add previous match")
      set({ "n", "x" }, "<leader>ms", function() mc.matchSkipCursor(1) end, "skip next match")
      set({ "n", "x" }, "<leader>mS", function() mc.matchSkipCursor(-1) end, "skip previous match")
      set({ "n", "x" }, "<leader>mA", mc.matchAllAddCursors, "add cursor at every match (replace all)")
      set({ "n", "x" }, "<leader>mj", function() mc.lineSkipCursor(1) end, "skip line down")
      set({ "n", "x" }, "<leader>mk", function() mc.lineSkipCursor(-1) end, "skip line up")
      set({ "n", "x" }, "<leader>mo", mc.addCursorOperator, "cursor on each line of a motion (e.g. ip)")
      set("n", "<leader>ma", mc.alignCursors, "align cursors into one column")
      set("n", "<leader>mr", mc.restoreCursors, "restore cleared cursors")
      set("x", "<leader>mm", mc.matchCursors, "cursors at regex matches in selection")
      set("x", "<leader>mx", mc.splitCursors, "split selection by regex")

      -- Insert/append on every line of a visual selection (like <C-v>I)
      set("x", "I", mc.insertVisual, "insert on each selected line")
      set("x", "A", mc.appendVisual, "append on each selected line")

      -- Only active while there are multiple cursors
      local function clearOrEnable()
        if not mc.cursorsEnabled() then
          mc.enableCursors()
        else
          mc.clearCursors()
        end
      end
      local layer = {
        { { "n", "x" }, "<Left>", mc.prevCursor, "previous cursor" },
        { { "n", "x" }, "<Right>", mc.nextCursor, "next cursor" },
        { { "n", "x" }, "<leader>md", mc.deleteCursor, "delete main cursor" },
        { "n", "<Esc>", clearOrEnable, "back to one cursor (or unfreeze after <C-q>)" },
      }
      mc.addKeymapLayer(function(layerSet)
        for _, k in ipairs(layer) do
          layerSet(k[1], k[2], k[3], { desc = "Multicursor: " .. k[4] })
        end
      end)

      -- Layer maps only exist while several cursors are active, so list them
      -- for Menu > Learn > Neovim (skyymenu-nvim reads this).
      local docs = vim.g.skyy_keymap_docs or {}
      for _, k in ipairs(layer) do
        for _, mode in ipairs(type(k[1]) == "table" and k[1] or { k[1] }) do
          docs[#docs + 1] = { mode = mode, lhs = k[2], desc = "Multicursor (several cursors): " .. k[4] }
        end
      end
      vim.g.skyy_keymap_docs = docs
    end,
  },
  {
    "folke/which-key.nvim",
    optional = true,
    opts = { spec = { { "<leader>m", group = "multicursor", mode = { "n", "x" } } } },
  },
}
