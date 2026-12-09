-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.g.autoformat = false -- formatear sólo con <leader>cf
vim.g.snacks_animate = false -- sin animaciones de snacks

vim.opt.statuscolumn = ""
vim.opt.signcolumn = "yes:2" -- Diagnóstico y cambio de Git en la misma línea.

vim.opt.foldmethod = "manual"
vim.opt.foldexpr = "0"
vim.opt.foldcolumn = "0"
vim.opt.foldenable = false

vim.opt.clipboard = "" -- Sólo las teclas explícitas usan el portapapeles del sistema.
