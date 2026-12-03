-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
-- Opcoes visuais e de comportamento
vim.opt.relativenumber = false
vim.g.autoformat = false

vim.opt.list = true

vim.opt.listchars = {
  tab = "· ",
  trail = "·",
  nbsp = "·",
}

vim.opt.fillchars:append({ vert = "|", eob = " " })
require("config.appearance").setup()
