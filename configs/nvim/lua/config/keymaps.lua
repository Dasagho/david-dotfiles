-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

map("i", "<M-a>", function()
  vim.lsp.inline_completion.get()
end, { desc = "Accept Copilot Inline Suggestion" })

-- Quitar mover líneas con Alt-j/k (en normal los reutiliza herdr-splits para redimensionar)
for _, mode in ipairs({ "i", "v" }) do
  for _, lhs in ipairs({ "<A-j>", "<A-k>" }) do
    pcall(vim.keymap.del, mode, lhs)
  end
end

-- herdr-splits: moverse entre splits de nvim y paneles de herdr
local ss = require("herdr-splits")
map("n", "<C-h>", ss.move_cursor_left, { desc = "Go to Left Window/Pane" })
map("n", "<C-j>", ss.move_cursor_down, { desc = "Go to Lower Window/Pane" })
map("n", "<C-k>", ss.move_cursor_up, { desc = "Go to Upper Window/Pane" })
map("n", "<C-l>", ss.move_cursor_right, { desc = "Go to Right Window/Pane" })
-- redimensionar
map("n", "<A-h>", ss.resize_left, { desc = "Resize Left" })
map("n", "<A-j>", ss.resize_down, { desc = "Resize Down" })
map("n", "<A-k>", ss.resize_up, { desc = "Resize Up" })
map("n", "<A-l>", ss.resize_right, { desc = "Resize Right" })

map({ "n", "x" }, "<leader>y", '"+y', { desc = "Yank to Clipboard" })
map("n", "<leader>Y", '"+y$', { desc = "Yank to EOL to Clipboard" })
map({ "n", "x" }, "<leader>p", '"+p', { desc = "Paste from Clipboard" })
map({ "n", "x" }, "<leader>P", '"+P', { desc = "Paste before from Clipboard" })
